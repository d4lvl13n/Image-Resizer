# Licensing (Offline Keys + 7‑Day Trial)

This app uses **offline license keys** and a **7‑day trial**. There is no online validation. All checks happen locally.

## Overview

- **Trial** starts on first launch and lasts **7 days**.
- **License keys** are signed offline and verified locally using a public key embedded in the app.
- License data is stored in **Keychain** (primary) with a **UserDefaults fallback**.
- Trial state is also stored in Keychain to survive uninstall/reinstall.

## Data Stored on the User’s Mac

- **Keychain**
  - `licenseKey` (full signed license token)
  - `trialStartDate` (ISO 8601 date string)
- **UserDefaults** (fallback)
  - `licenseKeyFallback`
  - `trialStartDateFallback`

## Trial Rules

- Trial starts automatically on first launch.
- The app allows conversions until the trial expires.
- When expired, conversions are blocked and the license sheet is shown.
- Trial date is stored in Keychain to discourage trial resets.

## License Key Format

A license key is two base64 segments:

```
payloadBase64.signatureBase64
```

`payloadBase64` is a JSON payload encoded with `JSONEncoder`, then base64‑encoded.  
`signatureBase64` is a **P‑256 ECDSA signature** of the payload, encoded in DER format and base64‑encoded.

### Payload Structure

```json
{
  "productId": "ImageBatchWebPConverter",
  "email": "user@example.com",
  "issuedAt": 1730000000,
  "expiresAt": null,
  "licenseType": "lifetime"
}
```

Notes:
- `expiresAt` is optional (Unix timestamp). If present and in the past, the key is invalid.
- `productId` must match the app’s `productId`.

## Key Generation & Signing

Use the helper script:

```bash
./scripts/license_tool.swift generate-keys
```

This prints:

- `PRIVATE_KEY_BASE64` (keep secret)
- `PUBLIC_KEY_BASE64` (embed in the app)

Update:

```
Sources/ImageBatchWebPConverter/Utils/LicenseManager.swift
```

Replace `publicKeyBase64` with your new public key.

Sign a license key:

```bash
./scripts/license_tool.swift sign <PRIVATE_KEY_BASE64> user@example.com
```

Optional expiry:

```bash
./scripts/license_tool.swift sign <PRIVATE_KEY_BASE64> user@example.com --expires 1760000000
```

## App Integration

- License entry is available in the **Window** menu:
  - `Enter License…` (Cmd+K)
  - `Deactivate License`
- The license sheet is also shown when a trial is expired and the user attempts conversion.

## What to Send to Users

After purchase, email the user a license key string.

Example email snippet:

```
Thanks for your purchase!  

Paste your license key into: Window → Enter License…  

<PASTE LICENSE KEY HERE>
```

## Security Notes

- This is a **deterrent**, not bulletproof DRM.
- Without online checks, keys can be shared; that’s a product decision.
- Keychain storage makes re‑trials harder after uninstall.

## Common Operations

Reset trial during testing:

```bash
defaults delete com.yourdomain.ImageBatchWebPConverter trialStartDateFallback
security delete-generic-password -s com.yourdomain.ImageBatchWebPConverter -a trialStartDate
```

Clear license during testing:

```bash
defaults delete com.yourdomain.ImageBatchWebPConverter licenseKeyFallback
security delete-generic-password -s com.yourdomain.ImageBatchWebPConverter -a licenseKey
```
