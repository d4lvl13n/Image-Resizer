# Next.js Licensing Backend Spec (Stripe + Offline Keys)

This document specifies the backend flow to issue offline license keys after Stripe payment.

## Goal

- Generate and email a signed license key when a payment succeeds.
- Keys are verified **offline** by the mac app using the embedded public key.
- No online checks are required in the app.

## High-Level Flow

1) User pays via Stripe Payment Link.
2) Stripe sends `checkout.session.completed` to webhook.
3) Backend verifies webhook signature.
4) Backend generates a signed license token for the buyer email.
5) Backend stores a record (email, key, createdAt, stripeSessionId).
6) Backend emails the key to the buyer.

## Product Assumptions

- Product ID in payload: `ImageBatchWebPConverter`
- License type: `lifetime`
- Expires: `null` (no expiry)

## License Token Format

```
payloadBase64.signatureBase64
```

- `payloadBase64` is JSON-encoded `LicensePayload`, then Base64.
- `signatureBase64` is ECDSA P-256 signature of the payload bytes, in DER format, then Base64.

### Payload Schema

```json
{
  "productId": "ImageBatchWebPConverter",
  "email": "buyer@example.com",
  "issuedAt": 1730000000,
  "expiresAt": null,
  "licenseType": "lifetime"
}
```

Notes:
- `issuedAt` is Unix timestamp (seconds).
- `expiresAt` is optional (Unix timestamp) or `null`.

## Keys

- P-256 ECDSA keypair.
- Public key is embedded in the mac app (`LicenseManager.publicKeyBase64`).
- Private key stays on the server.

Key format in backend:

- **Private key**: raw 32-byte P-256 private key, Base64.
- **Public key**: x9.63 representation, Base64 (uncompressed).

Use the existing script to generate keys:

```bash
./scripts/license_tool.swift generate-keys
```

### Server Environment Vars

- `LICENSE_PRIVATE_KEY_BASE64` (required)
- `STRIPE_WEBHOOK_SECRET` (required)
- `MAIL_PROVIDER_API_KEY` (required)
- `MAIL_FROM` (required)
- `APP_NAME` (optional, default: ImageBatchWebPConverter)

## Stripe Webhook Endpoint

### Route

`POST /api/stripe/webhook`

### Events to handle

- `checkout.session.completed`

### Required data

- Buyer email: `session.customer_details.email` (preferred) or `session.customer_email`
- Stripe session ID: `session.id`
- Amount: optional for record keeping

### Steps

1) Verify Stripe signature using `STRIPE_WEBHOOK_SECRET`.
2) Extract buyer email; if missing, log and return 200.
3) Check if session already processed (idempotency).
4) Generate license token.
5) Store record (email, token, sessionId, createdAt).
6) Send email with the token.
7) Return 200.

## Token Generation (Node)

Use Node `crypto` and `ecdsa-with-SHA256`.

Pseudo-code:

```js
const crypto = require("crypto");

const payload = {
  productId: "ImageBatchWebPConverter",
  email,
  issuedAt: Math.floor(Date.now() / 1000),
  expiresAt: null,
  licenseType: "lifetime"
};

const payloadJson = JSON.stringify(payload);
const payloadBytes = Buffer.from(payloadJson, "utf8");

// Private key is raw 32 bytes Base64. Convert to PEM.
const privRaw = Buffer.from(process.env.LICENSE_PRIVATE_KEY_BASE64, "base64");
const privateKeyPem = toPkcs8Pem(privRaw); // see below

const signature = crypto.sign("sha256", payloadBytes, privateKeyPem); // DER output
const token = payloadBytes.toString("base64") + "." + signature.toString("base64");
```

### P-256 raw private key to PKCS8 PEM

You must convert the raw 32-byte private key into PKCS8 for Node `crypto.sign`.
The easiest path is to store a PKCS8 PEM directly on the server, or to wrap it.

Recommended: store PKCS8 PEM in env var (Base64), avoid conversions.

If you must convert from raw:

- Use a small helper lib like `@noble/curves` or `jose` to handle P-256 keys cleanly.
- Or generate a PEM once and store that instead of raw.

## Email Content

Subject:

```
Your ImageBatchWebPConverter License Key
```

Body (plain text):

```
Thanks for your purchase.

To activate:
1) Open the app
2) Window -> Enter License...
3) Paste the key below

<LICENSE_KEY>

If you need help, reply to this email.
```

## Storage

Minimal DB record:

```
{
  email: string,
  licenseKey: string,
  stripeSessionId: string,
  createdAt: timestamp
}
```

Add a unique index on `stripeSessionId` to guarantee idempotency.

## Idempotency

Use `stripeSessionId` to avoid double emails if Stripe retries the webhook.

Pseudo:

```js
if (db.findBySessionId(session.id)) return 200;
```

## Security Notes

- Keep the private key secret.
- Verify Stripe signature.
- Do not log full license keys in plaintext in logs.

## Testing

1) Use Stripe CLI to forward webhooks.
2) Trigger a test checkout session.
3) Confirm a key is generated and emailed.
4) Paste in app -> should unlock license.

## App Verification Summary

The mac app:

- Verifies the signature using the public key.
- Validates `productId`.
- Optionally rejects expired `expiresAt`.
- Stores key in Keychain.

No server call is needed at runtime.
