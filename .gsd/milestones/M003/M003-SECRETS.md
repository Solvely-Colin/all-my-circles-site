# Secrets Manifest

**Milestone:** M003
**Generated:** 2026-03-14 11:53 EDT

### STRIPE_SECRET_KEY

**Service:** Stripe
**Dashboard:** https://dashboard.stripe.com/apikeys
**Format hint:** `sk_test_...` or `sk_live_...`
**Status:** skipped
**Destination:** dotenv

1. Sign in to the Stripe Dashboard and switch to the correct account and mode (test or live).
2. Open **Developers → API keys**.
3. Reveal the secret key and copy it into the local environment file used by the backend/web billing runtime.

### STRIPE_PUBLISHABLE_KEY

**Service:** Stripe
**Dashboard:** https://dashboard.stripe.com/apikeys
**Format hint:** `pk_test_...` or `pk_live_...`
**Status:** skipped
**Destination:** dotenv

1. Sign in to the Stripe Dashboard and switch to the correct account and mode (test or live).
2. Open **Developers → API keys**.
3. Copy the publishable key for the web checkout/paywall surface.

### STRIPE_WEBHOOK_SECRET

**Service:** Stripe
**Dashboard:** https://dashboard.stripe.com/webhooks
**Format hint:** `whsec_...`
**Status:** skipped
**Destination:** dotenv

1. Sign in to the Stripe Dashboard and open **Developers → Webhooks**.
2. Create or select the webhook endpoint that will receive subscription and checkout lifecycle events.
3. Reveal the endpoint signing secret and copy it into the backend environment.

### APP_STORE_CONNECT_ISSUER_ID

**Service:** App Store Connect
**Dashboard:** https://appstoreconnect.apple.com/access/integrations/api
**Format hint:** UUID
**Status:** skipped
**Destination:** dotenv

1. Sign in to App Store Connect with access to the app’s server API credentials.
2. Open **Users and Access → Integrations → App Store Connect API**.
3. Copy the issuer ID shown for the account into the backend environment.

### APP_STORE_CONNECT_KEY_ID

**Service:** App Store Connect
**Dashboard:** https://appstoreconnect.apple.com/access/integrations/api
**Format hint:** 10-character uppercase alphanumeric ID
**Status:** skipped
**Destination:** dotenv

1. Sign in to App Store Connect and open **Users and Access → Integrations → App Store Connect API**.
2. Create or select the in-app purchase/server API key intended for StoreKit entitlement reconciliation.
3. Copy the key ID into the backend environment.

### APP_STORE_CONNECT_PRIVATE_KEY

**Service:** App Store Connect
**Dashboard:** https://appstoreconnect.apple.com/access/integrations/api
**Format hint:** `.p8` private key content or base64-encoded `.p8`
**Status:** skipped
**Destination:** dotenv

1. Sign in to App Store Connect and open **Users and Access → Integrations → App Store Connect API**.
2. Create or download the private key associated with the selected server API key.
3. Store the `.p8` contents securely in the backend environment, using base64 encoding if the runtime expects single-line env values.
