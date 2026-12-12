# Apple Pay and Google Pay - Pongal Paanai AU

## Already done in code
- Mobile Stripe Payment Sheet enables Apple Pay (AU) and Google Pay (AU/AUD).
- Google Pay testEnv is automatic: pk_test_ = test, pk_live_ = live.
- Apple merchant identifier in code: merchant.au.com.pongalpaanai.app
  Override at build time with --dart-define=APPLE_PAY_MERCHANT_ID=merchant.your.id
- Website Stripe Checkout: payment method domain pongal-paanai-au.vercel.app
  registered in Stripe live mode; apple_pay and google_pay status active.

## Still required before real wallet payments work
1. Add Stripe keys in Vercel: STRIPE_PUBLISHABLE_KEY and STRIPE_SECRET_KEY.
   Test first with pk_test_/sk_test_, then live keys after testing.
2. In Stripe Dashboard Test mode, register the same domain under
   Settings > Payments > Payment method domains, so Apple Pay/Google Pay
   also appear in test Checkout.
3. Apple Pay in iPhone app:
   - Apple Developer > Certificates, Identifiers & Profiles > Identifiers >
     Merchant IDs > create merchant.au.com.pongalpaanai.app
   - Xcode > Runner target > Signing & Capabilities > + Capability > Apple Pay >
     select that Merchant ID.
   - Stripe Dashboard > Settings > Payments > Apple Pay > add the Merchant ID
     and complete the certificate steps Stripe shows.
   - Test on a real iPhone with a card in Apple Wallet (simulator is limited).
4. Google Pay in Android app:
   - In android/app/src/main/AndroidManifest.xml inside <application>, add:
     <meta-data android:name="com.google.android.gms.wallet.api.enabled" android:value="true" />
   - Test on Android emulator/device with Google Pay set up. Test mode uses
     Google Pay test environment automatically with pk_test_ keys.
5. In Stripe Dashboard > Settings > Payments, confirm Cards, Apple Pay and
   Google Pay are enabled for the account.
