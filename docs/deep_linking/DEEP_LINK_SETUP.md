# Mini Store Android App Links & Deep Linking Guide

## 1. Domain & URL Formats
- **Domain**: `https://invoxpert.myeventz.in`
- **Path Prefix**: `/e-cart`
- **Android Package Name**: `com.mini_store_new_app`
- **Supported URL Formats**:
  - **Store / Company link**:
    `https://invoxpert.myeventz.in/e-cart/{CustId}/{CompanyUkeyID}`
    Example: `https://invoxpert.myeventz.in/e-cart/T7U457/Hw2-gkcEZf45-r81-1769671542176`
  - **Product Details link (path)**:
    `https://invoxpert.myeventz.in/e-cart/{CustId}/{CompanyUkeyID}/{ProductId}`
  - **Product Details link (query parameter)**:
    `https://invoxpert.myeventz.in/e-cart/{CustId}/{CompanyUkeyID}?productId={ProductId}`

---

## 2. Hosting `.well-known/assetlinks.json` (Task 3)
Upload [`docs/deep_linking/.well-known/assetlinks.json`](.well-known/assetlinks.json) to the E-Cart web server at:

`https://invoxpert.myeventz.in/.well-known/assetlinks.json`

Requirements:
- Must be served over **HTTPS** with a valid SSL certificate (`HTTP 200`, no redirects).
- Response header `Content-Type: application/json`.
- Debug SHA-256 fingerprint (from current developer keystore `androiddebugkey`):
  `41:C1:E7:11:8F:39:6D:47:4E:CD:53:15:0D:27:86:28:01:0E:14:9C:2A:A0:C8:63:E6:31:E5:51:E0:B4:1A:C4`

Verify hosting via:
```bash
curl -i https://invoxpert.myeventz.in/.well-known/assetlinks.json
```

---

## 3. Application Installation Fallback (Task 6)
When the Mini Store app is **not installed**, Android automatically opens `https://invoxpert.myeventz.in/e-cart/...` in the user's browser instead of the app.

Include [`ecart_fallback_snippet.html`](ecart_fallback_snippet.html) on the E-Cart web page so Android visitors see an **Open / Install App** banner that:
- Launches the installed app via an `intent://` URI, or
- Redirects to Google Play Store (`https://play.google.com/store/apps/details?id=com.mini_store_new_app`) when the app is not installed.

---

## 4. Testing with Debug APK (Task 7)
1. Build and install the debug APK:
   ```bash
   flutter build apk --debug
   adb install -r build/app/outputs/flutter-apk/app-debug.apk
   ```
2. Trigger deep links via ADB:
   - **Store / Company link (terminated, background, or running)**:
     ```bash
     adb shell am start -a android.intent.action.VIEW -d "https://invoxpert.myeventz.in/e-cart/T7U457/Hw2-gkcEZf45-r81-1769671542176" com.mini_store_new_app
     ```
   - **Product Details link**:
     ```bash
     adb shell am start -a android.intent.action.VIEW -d "https://invoxpert.myeventz.in/e-cart/T7U457/Hw2-gkcEZf45-r81-1769671542176/<ITEM_UKEY_ID>" com.mini_store_new_app
     ```
3. Check Android App Links domain verification status (Android 12+):
   ```bash
   adb shell pm verify-app-links --re-verify com.mini_store_new_app
   adb shell pm get-app-links com.mini_store_new_app
   ```
   *(Once `assetlinks.json` is live on `invoxpert.myeventz.in`, `invoxpert.myeventz.in` will report `verified`.)*

---

## 5. Production Configuration After Play Store Release (Task 8)
1. **Configure Release Signing**: Replace the debug signing config in `android/app/build.gradle.kts` with your release upload keystore (`key.properties`).
2. **Get Production SHA-256 Fingerprints**:
   - In **Google Play Console** → **Release** → **Setup** → **App signing**, copy the **App signing key certificate SHA-256 fingerprint**.
   - Also keep your local upload/release keystore SHA-256 if testing signed release APKs directly (`keytool -list -v -keystore <release.jks> -alias <alias>`).
3. **Update `assetlinks.json` on `invoxpert.myeventz.in`**:
   Add the Play App Signing SHA-256 fingerprint to `sha256_cert_fingerprints` in `https://invoxpert.myeventz.in/.well-known/assetlinks.json`:
   ```json
   [
     {
       "relation": ["delegate_permission/common.handle_all_urls"],
       "target": {
         "namespace": "android_app",
         "package_name": "com.mini_store_new_app",
         "sha256_cert_fingerprints": [
           "<PLAY_APP_SIGNING_SHA256>",
           "<UPLOAD_OR_DEBUG_SHA256_IF_NEEDED>"
         ]
       }
     }
   ]
   ```
4. **Verify Live Production App Links**:
   - Install the app from Google Play on a test device.
   - Run `adb shell pm get-app-links com.mini_store_new_app` and confirm `invoxpert.myeventz.in: verified`.
   - Tap `https://invoxpert.myeventz.in/e-cart/T7U457/Hw2-gkcEZf45-r81-1769671542176` from WhatsApp/Chrome/Notes and verify it opens directly in Mini Store without a browser disambiguation prompt.
