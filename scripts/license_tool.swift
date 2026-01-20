#!/usr/bin/env swift
import Foundation
import CryptoKit

struct LicensePayload: Codable {
    let productId: String
    let email: String
    let issuedAt: Int
    let expiresAt: Int?
    let licenseType: String
}

func printUsage() {
    print("""
    Usage:
      ./scripts/license_tool.swift generate-keys
      ./scripts/license_tool.swift sign <privateKeyBase64> <email>
      ./scripts/license_tool.swift sign <privateKeyBase64> <email> --expires <unixTimestamp>
    """)
}

let args = CommandLine.arguments
guard args.count >= 2 else {
    printUsage()
    exit(1)
}

switch args[1] {
case "generate-keys":
    let key = P256.Signing.PrivateKey()
    let publicKey = key.publicKey
    let privateKeyBase64 = key.rawRepresentation.base64EncodedString()
    let publicKeyBase64 = publicKey.x963Representation.base64EncodedString()
    print("PRIVATE_KEY_BASE64=\(privateKeyBase64)")
    print("PUBLIC_KEY_BASE64=\(publicKeyBase64)")
case "sign":
    guard args.count >= 4 else {
        printUsage()
        exit(1)
    }
    let privateKeyBase64 = args[2]
    let email = args[3]
    var expiresAt: Int? = nil
    if args.count == 6, args[4] == "--expires", let ts = Int(args[5]) {
        expiresAt = ts
    }
    guard let privateKeyData = Data(base64Encoded: privateKeyBase64),
          let privateKey = try? P256.Signing.PrivateKey(rawRepresentation: privateKeyData) else {
        print("Invalid private key.")
        exit(1)
    }
    let payload = LicensePayload(
        productId: "SmartWebP",
        email: email,
        issuedAt: Int(Date().timeIntervalSince1970),
        expiresAt: expiresAt,
        licenseType: "lifetime"
    )
    let payloadData = try JSONEncoder().encode(payload)
    let signature = try privateKey.signature(for: payloadData)
    let token = payloadData.base64EncodedString() + "." + signature.derRepresentation.base64EncodedString()
    print(token)
default:
    printUsage()
    exit(1)
}
