# Google sign-in setup

Facebook sign-in is intentionally skipped for the first release, so no Meta app, Facebook App ID, or Client Token is needed. The Flutter code includes Google sign-in and guest checkout. Google sign-in will not work until you register this app with Google/Firebase and add your own IDs. Do not use Delhi Nights IDs for this new app unless you intentionally want the same Firebase project.

Suggested Android package / iOS bundle ID:

```text
au.com.pongalpaanai.pongal_paanai_au
```

Use the exact package name from `android/app/build.gradle.kts` (`applicationId`) and the exact iOS bundle ID from Xcode. If they are different, register those exact values.

## Google sign-in

1. Create or choose a Firebase project for Pongal Paanai AU, or use Google Cloud Console OAuth.
2. Add an Android app with the exact package name.
3. Add SHA-1 and SHA-256 fingerprints for debug and release signing keys.
4. Add an iOS app with the exact bundle ID if you will release on iOS.
5. Download `google-services.json` for Android and `GoogleService-Info.plist` for iOS if using Firebase.
6. Copy the Web OAuth client ID. This is the server client ID.
7. Run with your IDs:

```bash
flutter run -d emulator-5554 \
  --dart-define=GOOGLE_SERVER_CLIENT_ID=YOUR_WEB_CLIENT_ID.apps.googleusercontent.com
```

For iOS, also pass the iOS client ID if your setup requires it:

```bash
flutter run \
  --dart-define=GOOGLE_SERVER_CLIENT_ID=YOUR_WEB_CLIENT_ID.apps.googleusercontent.com \
  --dart-define=GOOGLE_IOS_CLIENT_ID=YOUR_IOS_CLIENT_ID.apps.googleusercontent.com
```

Add the reversed iOS client ID as a URL scheme in `ios/Runner/Info.plist` when Google/Firebase gives it to you.

## Testing

- Test Google sign-in on the Android emulator with a Google account signed in.
- Test Google sign-in cancellation, sign-out, and signing in again.
- Confirm the Account tab shows name, email and photo, and the Cart receipt email is pre-filled.

## Production notes

- Publish a privacy policy and data deletion instructions before public release.
- If Facebook or another third-party sign-in is added later for iOS, plan to add Sign in with Apple as well.
- For real orders, verify Google tokens on your server or connect Firebase Authentication; do not trust only the profile shown in the app.

## If you see these two errors

- `Bad state: init() has already been called`: Google sign-in was initialized more than once in the same app run, often after a failed first attempt or hot restart. The updated `lib/main.dart` caches the initialization Future and treats an already-initialized plugin as ready. Fully stop and restart the app after replacing `main.dart`; hot reload is not enough.
- Facebook `window.FB` errors should no longer occur because Facebook sign-in and its SDK were removed for the first release.

For Android testing, start an emulator first, then run:

```bash
flutter devices
flutter run -d emulator-5554
```

Replace `emulator-5554` with the Android device ID shown by `flutter devices` if it is different. Use the Android emulator for mobile sign-in and payment testing.

## Website Google sign-in

For Flutter Web on Vercel, add the Web OAuth client ID as `GOOGLE_WEB_CLIENT_ID` and `GOOGLE_SERVER_CLIENT_ID` in Vercel Environment Variables. The build script passes them to Flutter with `--dart-define`. Add the Vercel domain, for example `https://your-project.vercel.app`, to that Web client's Authorized JavaScript origins in Google Cloud. The same Web client ID is the `GOOGLE_SERVER_CLIENT_ID` used by Flutter.
