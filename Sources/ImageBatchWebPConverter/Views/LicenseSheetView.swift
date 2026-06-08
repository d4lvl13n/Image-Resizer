import SwiftUI
import Utils

struct LicenseSheetView: View {
    @ObservedObject var licenseManager: LicenseManager
    @Binding var isPresented: Bool
    
    @State private var licenseKey: String = ""
    @State private var message: String? = nil
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("License")
                    .font(.system(size: 20, weight: .semibold, design: .rounded))
                Spacer()
                Button("Close") {
                    isPresented = false
                }
                .buttonStyle(.borderless)
            }
            
            statusSection
            
            VStack(alignment: .leading, spacing: 8) {
                Text("License key")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)
                
                TextField("Paste your license key", text: $licenseKey)
                    .textFieldStyle(.roundedBorder)
            }
            
            if let message {
                Text(message)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)
            }
            
            HStack {
                Button("Activate") {
                    let result = licenseManager.activate(licenseKey: licenseKey)
                    message = result.message
                    if result.success {
                        licenseKey = ""
                        isPresented = false
                    }
                }
                .buttonStyle(.borderedProminent)
                
                Spacer()
                
                if licenseManager.isLicensed {
                    Button("Deactivate License") {
                        licenseManager.deactivate()
                        message = "License deactivated."
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
        .padding(24)
        .frame(width: 520)
        .background(PremiumStyle.backgroundGradient)
        .onAppear {
            licenseManager.refreshStatus()
        }
    }
    
    @ViewBuilder
    private var statusSection: some View {
        if licenseManager.isLicensed {
            HStack(spacing: 8) {
                Image(systemName: "checkmark.seal.fill")
                    .foregroundStyle(.green)
                Text("Licensed to \(licenseManager.licenseEmail)")
                    .font(.system(size: 13, weight: .medium))
            }
        } else if licenseManager.isTrialExpired {
            HStack(spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
                Text("Trial expired. Please enter a license key.")
                    .font(.system(size: 13, weight: .medium))
            }
        } else {
            HStack(spacing: 8) {
                Image(systemName: "clock.fill")
                    .foregroundStyle(PremiumStyle.accent)
                Text("Trial: \(licenseManager.trialDaysRemaining) days remaining")
                    .font(.system(size: 13, weight: .medium))
            }
        }
    }
}
