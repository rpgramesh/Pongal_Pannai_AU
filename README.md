# Pongal Paanai AU - one Flutter app for mobile and web

Modern premium Flutter prototype for selling Pongal pots and Pongal kits in Australia.

Included:
- Home screen with Thai Pongal countdown to 15 January 2027
- Shop with sample products and prices in AUD
- Build Your Kit screen with live price calculation
- Cart with quantity controls, delivery fee and free delivery over A$79
- English / Tamil toggle for key labels
- Australian postcode checker
- Cooktop guide, including the induction warning for clay pots
- Stripe Payment Sheet checkout in AUD, with card, Apple Pay and Google Pay options
- Google sign-in and guest checkout; signed-in email pre-fills the cart receipt email. Facebook sign-in is intentionally skipped for the first release.
- Node.js payment server in `server/`; the server calculates the amount from its own catalog

Never put the Stripe secret key in the Flutter app or commit `server/.env` to GitHub.

## 1. Create the Flutter platform folders

If you already unzipped the source and see "AndroidManifest.xml could not be found", the Android/iOS platform folders have not been created yet. Back up `lib/main.dart` and `pubspec.yaml`, run `flutter create --org au.com.pongalpaanai --project-name pongal_paanai_au --platforms=android,ios .`, then restore the two backed-up files before `flutter pub get`. The manifest should then exist at `android/app/src/main/AndroidManifest.xml`.


This zip contains the Flutter source code, `pubspec.yaml`, and the payment server.
Create the Android/iOS platform folders once with Flutter, then copy this source in:

```bash
cd ~/Desktop
flutter create --org au.com.pongalpaanai --project-name pongal_paanai_au pongal_paanai_flutter
cp /path/to/pongal_paanai_app/lib/main.dart pongal_paanai_flutter/lib/main.dart
cp /path/to/pongal_paanai_app/pubspec.yaml pongal_paanai_flutter/pubspec.yaml
cp -R /path/to/pongal_paanai_app/server pongal_paanai_flutter/server
cp /path/to/pongal_paanai_app/AUTH_SETUP.md pongal_paanai_flutter/AUTH_SETUP.md
cd pongal_paanai_flutter
flutter pub get
```

## 2. Google setup

Follow `AUTH_SETUP.md` before testing Google sign-in. You need your own Google OAuth/Firebase IDs for this app. No Meta app is needed for the first release because Facebook sign-in is skipped.

## 3. Android setup for Stripe

In `android/app/src/main/kotlin/.../MainActivity.kt`, use `FlutterFragmentActivity`:

```kotlin
import io.flutter.embedding.android.FlutterFragmentActivity

class MainActivity : FlutterFragmentActivity()
```

In `android/app/src/main/AndroidManifest.xml`, make sure internet permission is present:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

Use an AppCompat or MaterialComponents descendant theme for the launch/normal themes in
`android/app/src/main/res/values/styles.xml` and `values-night/styles.xml`, for example:

```xml
<style name="LaunchTheme" parent="Theme.AppCompat.Light.NoActionBar">
```

For iOS, set the deployment target to iOS 15.0 or higher. Apple Pay also needs an Apple Merchant ID and entitlement before real Apple Pay payments; card payment can be tested first.

## 4. Start the payment server

Use Stripe **test** keys first. Do not share the secret key in chat.

```bash
cd ~/Desktop/pongal_paanai_flutter/server
cp .env.example .env
```

Edit `server/.env` and replace the two placeholder keys with your Stripe test publishable and secret keys. Keep `PORT=4243`.

Then run:

```bash
npm install
npm start
```

Check it in another Terminal tab:

```bash
curl -fsS http://localhost:4243/config | wc -c
```

## 5. Run the app

Android emulator reaches your Mac server at `http://10.0.2.2:4243`, which is already the app default for Android.

```bash
cd ~/Desktop/pongal_paanai_flutter
flutter analyze
flutter run -d emulator-5554
```

For a real phone or hosted server, pass the HTTPS server URL:

```bash
flutter run --dart-define=STRIPE_API_BASE_URL=https://your-server.example.com
```

## 6. Test payment

Add a product to cart, open Cart, tap **Pay securely**, and use Stripe test card:

- Success: `4242 4242 4242 4242`, expiry `12/34`, CVC `123`, postcode `3000`
- Decline: `4000 0000 0000 0002`
- 3D Secure: `4000 0025 0000 3155`

After a successful test, check Stripe Dashboard in test mode. The cart clears in the app after Payment Sheet succeeds.

## Production steps still needed

1. Replace sample products, photos, prices and stock with real products in both the app and `server/index.js` catalog.
2. Host the payment server over HTTPS; do not use localhost for released apps.
3. Configure the Stripe webhook and save paid orders in a database when `payment_intent.succeeded` arrives.
4. Add delivery address, pickup, order confirmation email/SMS and an admin order screen.
5. Set up Apple Merchant ID for Apple Pay and production Google Pay.
6. Switch from Stripe test keys to live keys only after end-to-end testing.

## One Flutter codebase for mobile and web

The same Flutter UI runs on Android, iOS and web. There is no separate HTML shop frontend. On desktop web widths, the app uses a side NavigationRail and wider product grid; on phones it uses the bottom NavigationBar.

Test web locally:

```bash
flutter pub get
flutter analyze
flutter run -d chrome --web-port 3000 \
  --dart-define=GOOGLE_WEB_CLIENT_ID=YOUR_WEB_CLIENT_ID.apps.googleusercontent.com \
  --dart-define=GOOGLE_SERVER_CLIENT_ID=YOUR_WEB_CLIENT_ID.apps.googleusercontent.com \
  --dart-define=STRIPE_API_BASE_URL=https://your-project.vercel.app/api
```

Build web:

```bash
flutter build web --release \
  --dart-define=STRIPE_API_BASE_URL=/api \
  --dart-define=GOOGLE_WEB_CLIENT_ID=YOUR_WEB_CLIENT_ID.apps.googleusercontent.com \
  --dart-define=GOOGLE_SERVER_CLIENT_ID=YOUR_WEB_CLIENT_ID.apps.googleusercontent.com
```

## Vercel deployment

Import this project root into Vercel. Do not set Root Directory to a website folder.

- Framework Preset: Other
- Build Command: `bash vercel-build.sh`
- Output Directory: `build/web`
- Environment variables: see `.env.example`

`vercel-build.sh` installs Flutter stable in the Vercel build environment, builds Flutter Web, and Vercel serves the `/api` Stripe functions from the same project.

