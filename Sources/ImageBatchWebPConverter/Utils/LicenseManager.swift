import Foundation
import CryptoKit

@MainActor
public final class LicenseManager: ObservableObject {
    public static let shared = LicenseManager()
    
    private struct LicensePayload: Codable {
        let productId: String
        let email: String
        let issuedAt: Int
        let expiresAt: Int?
        let licenseType: String
    }
    
    private enum StorageKey {
        static let licenseKey = "licenseKey"
        static let trialStartDate = "trialStartDate"
        static let trialStartFallback = "trialStartDateFallback"
        static let licenseFallback = "licenseKeyFallback"
    }
    
    @Published public private(set) var isLicensed = false
    @Published public private(set) var trialStartDate: Date? = nil
    @Published public private(set) var trialDaysRemaining: Int = 0
    @Published public private(set) var isTrialExpired = false
    @Published public private(set) var licenseEmail: String = ""
    
    private let trialLengthDays = 7
    private let productId = "SmartWebP"
    // Replace with your PUBLIC_KEY_BASE64 from scripts/license_tool.swift generate-keys.
    private let publicKeyBase64 = "BK3vb+DBqmvMTDCqTKhEqfRmSfxpRhWX0HF2FCtOfAkDIx0ePjJcJeKFs1RRWQDbptfPSQEU3VnictWbXTSjSMU="
    
    private init() {
        ensureTrialStarted()
        refreshStatus()
    }
    
    public var canConvert: Bool {
        isLicensed || !isTrialExpired
    }
    
    public func activate(licenseKey: String) -> (success: Bool, message: String) {
        let trimmed = licenseKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let payload = verifyLicenseKey(trimmed) else {
            return (false, "Invalid license key.")
        }
        
        KeychainStore.set(trimmed, forKey: StorageKey.licenseKey)
        UserDefaults.standard.set(trimmed, forKey: StorageKey.licenseFallback)
        isLicensed = true
        isTrialExpired = false
        trialDaysRemaining = 0
        licenseEmail = payload.email
        return (true, "License activated for \(payload.email).")
    }
    
    public func deactivate() {
        KeychainStore.remove(StorageKey.licenseKey)
        UserDefaults.standard.removeObject(forKey: StorageKey.licenseFallback)
        isLicensed = false
        licenseEmail = ""
        refreshStatus()
    }
    
    public func refreshStatus() {
        if let key = storedLicenseKey(), let payload = verifyLicenseKey(key) {
            isLicensed = true
            licenseEmail = payload.email
        } else {
            isLicensed = false
            licenseEmail = ""
        }
        
        let now = Date()
        let startDate = trialStartDate ?? now
        let elapsed = now.timeIntervalSince(startDate)
        let totalSeconds = Double(trialLengthDays) * 86_400
        let remainingSeconds = max(0, totalSeconds - elapsed)
        let remainingDays = Int(ceil(remainingSeconds / 86_400))
        
        trialDaysRemaining = isLicensed ? 0 : remainingDays
        isTrialExpired = !isLicensed && elapsed >= totalSeconds
    }
    
    public func ensureTrialStarted() {
        if trialStartDate != nil {
            return
        }
        
        if let storedDate = storedTrialDate() {
            trialStartDate = storedDate
        } else {
            let now = Date()
            trialStartDate = now
            storeTrialDate(now)
        }
    }
    
    private func storedLicenseKey() -> String? {
        KeychainStore.get(StorageKey.licenseKey) ??
        UserDefaults.standard.string(forKey: StorageKey.licenseFallback)
    }
    
    private func storedTrialDate() -> Date? {
        if let iso = KeychainStore.get(StorageKey.trialStartDate) {
            return ISO8601DateFormatter().date(from: iso)
        }
        if let iso = UserDefaults.standard.string(forKey: StorageKey.trialStartFallback) {
            return ISO8601DateFormatter().date(from: iso)
        }
        return nil
    }
    
    private func storeTrialDate(_ date: Date) {
        let iso = ISO8601DateFormatter().string(from: date)
        KeychainStore.set(iso, forKey: StorageKey.trialStartDate)
        UserDefaults.standard.set(iso, forKey: StorageKey.trialStartFallback)
    }
    
    private func verifyLicenseKey(_ licenseKey: String) -> LicensePayload? {
        let parts = licenseKey.split(separator: ".")
        guard parts.count == 2,
              let payloadData = Data(base64Encoded: String(parts[0])),
              let signatureData = Data(base64Encoded: String(parts[1])) else {
            return nil
        }
        
        guard let publicKeyData = Data(base64Encoded: publicKeyBase64),
              let publicKey = try? P256.Signing.PublicKey(x963Representation: publicKeyData),
              let signature = try? P256.Signing.ECDSASignature(derRepresentation: signatureData) else {
            return nil
        }
        
        guard publicKey.isValidSignature(signature, for: payloadData) else {
            return nil
        }
        
        guard let payload = try? JSONDecoder().decode(LicensePayload.self, from: payloadData),
              payload.productId == productId else {
            return nil
        }
        
        if let expiresAt = payload.expiresAt {
            if Int(Date().timeIntervalSince1970) > expiresAt {
                return nil
            }
        }
        
        return payload
    }
}
