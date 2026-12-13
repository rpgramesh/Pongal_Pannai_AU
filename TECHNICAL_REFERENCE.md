# Pongal Paanai AU — Technical Reference & Test Cases

Last updated: 13 December 2026 (Australia/Melbourne)
Owner: Ramesh Periyasamy
Purpose: one future-reference document for architecture, accounts, configuration,
deployment, payments, orders, email, troubleshooting, and step-by-step test cases.

> Security rule: never paste secret values into chat, GitHub, or this document.
> Secrets live only in Vercel Environment Variables or on Ramesh's Mac.
> Public values (Google Web Client ID, Stripe publishable key) are safe to record.

---

## 1. What the product is

- Shop selling Pongal / Makara Sankranti pots and kits in Australia.
- Festivals: Thai Pongal (Tamil) and Makara Sankranti (Andhra Pradesh / Telangana),
  Friday 15 January 2027 in Australian capital cities.
- Languages: English, Tamil (தமிழ்), Telugu (తెలుగు). Product cards always show
  Tamil and Telugu names together.
- One Flutter codebase for Android, iPhone, and Flutter Web. Do not maintain a
  separate website codebase.
- First-release decisions (do not reintroduce without Ramesh asking):
  - No Facebook sign-in (no Meta app needed).
  - No Firebase Admin / pay-as-you-go plan. Products are managed in code.
  - Guest checkout plus Google sign-in.
  - Stripe test keys first; live keys only after real products/prices/stock and
    end-to-end testing.

## 2. Live addresses and repositories

| Item | Value |
|---|---|
| Live website | https://pongal-paanai-au.vercel.app |
| Seller orders page | https://pongal-paanai-au.vercel.app/orders.html |
| GitHub repo | https://github.com/rpgramesh/Pongal_Pannai_AU (branch `main`) |
| Vercel project | `pongal-paanai-au` (team `rpgramesh-gmailcoms-projects`) |
| Firebase project | `Pongal Paanai AU` (project number 530860223289) |
| Stripe account | "New business" (`acct_1QBwJkE0ghrxrBld`), AUD |
| Android package | `au.com.pongalpaanai.pongal_paanai_au` |
| Mac project folders used | `/Users/admin/Desktop/AllMobApps/pongal_one_flutter_mobile_web_vercel`, later GitHub clone `Pongal_Pannai_AU_github` |

## 3. Architecture

```text
Flutter app (lib/main.dart)
  Android / iOS  ---- Stripe Payment Sheet (card, Apple Pay, Google Pay)
  Web (Vercel)   ---- Stripe Checkout redirect (card, Apple Pay, Link, Google Pay on Chrome/Android)
        |
        v
Vercel API functions (api/*.js)  ---- Stripe API (server-side pricing)
        |                         ---- Google tokeninfo (verify ID token)
        |                         ---- Resend API (order emails, when key set)
        v
Stripe = order record for first release (paid Checkout sessions + PaymentIntents)
```

- Server calculates prices from `api/_catalog.js`; the app never sends prices.
- Catalog copies that must stay aligned when products/prices change:
  `lib/main.dart`, `api/_catalog.js`, `shared/catalog.json`, `server/index.js`.
- Local Express server (`server/`, port 4243) is only for local mobile testing.
  Production uses the Vercel `/api` functions.

## 4. Project files that matter

| File | Purpose |
|---|---|
| `lib/main.dart` | Whole Flutter UI: Home, Shop, Kit, Cart, Account, My orders, Seller orders |
| `lib/google_sign_in_button_web.dart` / `_stub.dart` | Web Google button |
| `pubspec.yaml` | Dependencies: flutter_stripe, google_sign_in (+web), http, url_launcher, shared_preferences |
| `api/config.js` | Returns publishable key + Google client ID to the app |
| `api/create-checkout-session.js` | Web Stripe Checkout (shipping AU, phone, metadata items + item_ids) |
| `api/create-payment-sheet.js` | Mobile Stripe Payment Sheet intent |
| `api/webhook.js` | Verifies Stripe signature; on `checkout.session.completed` sends order emails |
| `api/_email.js` | Branded customer + seller emails via Resend |
| `api/orders.js` | Seller orders API (Bearer `ADMIN_TOKEN`) |
| `api/my-orders.js` | Account orders API (verified Google ID token; admin emails see all) |
| `api/order-details.js` | Customer confirmation lookup by Checkout session id |
| `api/_catalog.js` | Server catalog, delivery rule, free-gift validation |
| `web/orders.html` | Seller orders web page |
| `web/index.html`, `web/manifest.json`, `web/privacy.html`, `web/terms.html` | Web shell and draft legal pages |
| `vercel.json`, `vercel-build.sh`, `package.json` | Vercel build: clones Flutter stable, `flutter build web --release`, output `build/web` |
| `APPLE_GOOGLE_PAY_SETUP.md`, `AUTH_SETUP.md`, `FEATURE_PARITY.md` | Setup notes |

## 5. Products, prices, delivery (sample data — replace before live selling)

| ID | Product | Price AUD |
|---|---|---:|
| clay-lid | Natural Clay Paanai with Lid | 29.99 |
| clay-small | Decorated Clay Paanai 1.5L | 24.99 |
| clay-large | Hand-Painted Family Paanai 5L | 39.99 |
| family-kit | Family Pongal Kit Complete Box | 49.99 |
| sankranti-kit | Makara Sankranti Family Kit Complete Box | 49.99 |
| bronze | Vengala Paanai Bronze 2.5L | 149.00 |
| uruli | Bronze Uruli Serving & Decor | 89.00 |
| diffuser | Induction Diffuser Plate | 19.99 |
| ingredient-pack | Sakkarai Pongal Ingredient Pack | 18.00 |
| turmeric-kolam-set | Turmeric, Kumkum & Kolam Set (kit extra) | 7.00 |
| decor-set | Sugarcane Decor & Banana Leaf Mat (kit extra) | 9.00 |
| free-vilaku | Free Vilaku — Clay Oil Lamp | 0 |
| free-camphor | Free Camphor Pack | 0 |
| free-turmeric-kumkum | Free Turmeric & Kumkum Pack | 0 |

Rules:
- Delivery A$9.95; free at A$79 or more.
- Free gifts: maximum 1 of each per paid order; checkout requires a paid item.
- Clay pots do not work directly on induction cooktops; shop includes a cooktop
  guide and an induction diffuser product.
- Still unknown: real pot type/material, sizes, stock, buying/selling prices,
  pickup suburb, delivery area, legal business name/ABN for the shop, contact email.

## 6. Environment variables (Vercel → pongal-paanai-au → Settings → Environment Variables)

| Variable | Where the value comes from | Secret? | Status 13 Dec 2026 |
|---|---|---|---|
| `STRIPE_PUBLISHABLE_KEY` | Stripe test API keys, `pk_test_...` | No | Set |
| `STRIPE_SECRET_KEY` | Stripe test API keys, `sk_test_...` | YES | Set by Ramesh (Production) |
| `STRIPE_WEBHOOK_SECRET` | Stripe test webhook destination signing secret, `whsec_...` | YES | Set (test value) |
| `GOOGLE_WEB_CLIENT_ID` | Firebase Authentication → Google → Web SDK configuration | No | Set: `530860223289-ov3a5pbp1rv741qo0vmfoumh4g63lb3e.apps.googleusercontent.com` |
| `GOOGLE_SERVER_CLIENT_ID` | Same Web client ID | No | Set |
| `NEXT_PUBLIC_SITE_URL` | `https://pongal-paanai-au.vercel.app` | No | Set |
| `ADMIN_TOKEN` | Seller password chosen by Ramesh for `/orders.html` | YES | Set by Ramesh |
| `ADMIN_EMAILS` | Comma-separated admin Google emails (default `srmtechau@gmail.com,rpgramesh@gmail.com`) | No | Optional, default works |
| `RESEND_API_KEY` | Resend dashboard API key, `re_...` | YES | Not set yet — email inactive until set |
| `ORDER_NOTIFY_EMAIL` | Seller email for new-order notifications | No | Not set yet |
| `EMAIL_FROM` | Verified-domain sender, e.g. `Pongal Paanai AU <orders@yourdomain>` | No | Optional; default `onboarding@resend.dev` (test only) |

After changing any environment variable, redeploy before testing.
Verify public config: open https://pongal-paanai-au.vercel.app/api/config
(it must show the Google client ID and a `pk_test_` key; never secrets).

## 7. Google sign-in setup (done and working)

1. Firebase Console → project **Pongal Paanai AU** → Authentication →
   Sign-in method → **Google: Enabled**, support email selected.
2. Same page → Web SDK configuration → Web client ID (recorded above).
   Lesson learned: copy the ID with Cmd+A / Cmd+C. Reading it from a screenshot
   caused one extra digit and error `401 invalid_client`.
3. Firebase Authentication → Settings → Authorized domains must include
   `pongal-paanai-au.vercel.app` (plus default localhost/firebaseapp/web.app).
4. Google Cloud Console → APIs & Services → Credentials → select project
   **Pongal Paanai AU** (not SRMTechAU — wrong project shows "No OAuth clients")
   → Web client → Authorized JavaScript origins:
   - `https://pongal-paanai-au.vercel.app`
   - `http://localhost:3000`
5. Public-facing project name should be `Pongal Paanai AU`, not `project-530860223289`.
6. Web uses Google's rendered button; mobile uses `authenticate()`.
   Guest browsing/checkout always remains available.
7. The app stores the Google ID token; `api/my-orders.js` verifies it with
   Google tokeninfo and checks the audience equals the Web/Server client ID.

## 8. Stripe setup (test mode done; live mode later)

1. Stripe Dashboard → **Test mode** → account **New business**.
2. API keys: https://dashboard.stripe.com/test/apikeys
   Publishable `pk_test_...` may be shared; secret `sk_test_...` goes only into Vercel.
3. Webhooks: https://dashboard.stripe.com/test/webhooks → **Add destination**
   - Endpoint: `https://pongal-paanai-au.vercel.app/api/webhook`
   - Events: `checkout.session.completed`, `payment_intent.succeeded`
   - Reveal signing secret `whsec_...` → Vercel `STRIPE_WEBHOOK_SECRET`.
   - Test and live modes have different webhook secrets. The live secret must be
     restored when switching to live keys.
4. Payment method domain `pongal-paanai-au.vercel.app` is registered in live mode
   (Apple Pay + Google Pay active). Register it in test mode too if wallet buttons
   do not appear in test Checkout.
5. Apple Pay button appears in Safari; Google Pay appears in Chrome/Android.
   Neither appearing on Mac Safari for Google Pay is normal.
6. Stripe does **not** send customer receipt emails in test mode. For live mode:
   Stripe Settings → Emails → enable **Successful payments** (and Refunds).
7. Test cards: success `4242 4242 4242 4242` expiry `12/34` CVC `123` postcode `3000`;
   decline `4000 0000 0000 0002`; 3D Secure `4000 0025 0000 3155`.

### Mobile wallet remaining setup
- Apple Pay: create Merchant ID `merchant.au.com.pongalpaanai.app` in Apple
  Developer, add Apple Pay capability in Xcode, complete Stripe Apple Pay setup,
  test on a real iPhone with Apple Wallet card. ABN alone is not enough for an
  Apple Organisation account (needs D-U-N-S + legal entity; sole trader = Individual).
- Google Pay Android: add to `android/app/src/main/AndroidManifest.xml`:
  `com.google.android.gms.wallet.api.enabled = true`.
- Android `MainActivity` must extend `FlutterFragmentActivity`; themes must be
  MaterialComponents descendants; INTERNET permission required.
- Debug signing SHA-1 `B7:E8:28:67:7B:5F:1C:6B:87:D8:D4:C0:E3:C7:54:2F:B3:13:0D:FA`.
  Create a proper upload key before Google Play release and register its SHA
  fingerprints. Never commit keystores or `key.properties`.

## 9. Orders: who sees what

| View | Who | How it works |
|---|---|---|
| Order confirmation popup | Customer, immediately after payment | Web: success URL `?checkout=success&session_id=cs_...` → `api/order-details.js`. Mobile: built from cart snapshot. Shows name/email/phone/address/items/total + Reorder |
| My orders (Account tab) | Signed-in account holder | Google ID token verified server-side; only orders whose checkout email equals the account email |
| My orders as admin | `srmtechau@gmail.com`, `rpgramesh@gmail.com` | Same page shows **all** customer orders with "Admin account" heading |
| Seller orders page | Seller with token | `/orders.html` + `ADMIN_TOKEN`; also Account → Seller orders in app |
| Stripe Dashboard → Payments | Seller | Source of truth for payments, refunds, receipts |

- Order history/Reorder: Reorder adds the same items to cart (free gift capped at 1,
  stock respected) and opens the Cart tab.
- Device-local history (shared_preferences) is also saved at payment time as a
  fallback record; account orders come from Stripe and work on any device.
- Email: webhook sends branded confirmation (English/Tamil/Telugu) to the customer
  and a new-order email to `ORDER_NOTIFY_EMAIL`, via Resend, only when
  `RESEND_API_KEY` is set. Until a domain is verified in Resend, the default
  `onboarding@resend.dev` sender can only deliver to the Resend account owner's email.

## 10. Deployment procedure

Website (Vercel):
1. Make code changes; keep catalog copies aligned.
2. Deploy to Vercel production project `pongal-paanai-au`.
3. Wait until deployment state is **READY** — never tell the customer "live" while
   BUILDING. Hard-refresh with Cmd+Shift+R to bypass cache.
4. Verify: site loads, hero image loads, `/api/config` correct, checkout creates
   a `cs_test_` session in test mode.
5. Push the same files to GitHub `main` so GitHub, Vercel, and mobile zip stay in sync.

Mobile (Ramesh's Mac):
1. Apply the latest update zip only. Never apply an older zip over newer
   `lib/main.dart` — it removes newer features.
2. Run with straight quotes only (curly quotes break Dart/Terminal):
   ```bash
   flutter pub get
   flutter analyze
   flutter run -d chrome --web-port 3000
   ```
3. Android emulator / iPhone run for mobile checks; send screenshots for layout checks.
4. Ramesh has only an iPhone (no Android phone): Android testing via emulator.

Google Play timing warning: a new app needs 12 testers opted in continuously for
14 days before production access. For a 15 Jan 2027 festival launch, recruit
15–20 Android testers early; keep web ordering as the main/backup path.

## 11. Troubleshooting quick reference

| Symptom | Cause / fix |
|---|---|
| Google `Error 401: invalid_client` | Client ID copied wrong. Copy exact ID from Firebase Web SDK configuration |
| Google origin error | Add site origin in Google Cloud Credentials → Web client → Authorized JavaScript origins; wait a few minutes |
| Credentials page shows no OAuth clients | Wrong Google Cloud project selected (must be Pongal Paanai AU) |
| Stripe webhook page has no "Developers → Webhooks" menu | Use search "Webhooks" or https://dashboard.stripe.com/test/webhooks → Add destination |
| Payment works but webhook fails | `STRIPE_WEBHOOK_SECRET` is for the other mode (live vs test). Replace with the active mode's signing secret and redeploy |
| No receipt email in test mode | Normal Stripe behaviour. Use Resend branded email, or test receipts in live mode |
| Google Pay button missing on Mac Safari | Normal. Test in Chrome or Android |
| Added-to-cart bar stays on screen | SnackBar with action needs `persist: false` (fixed) |
| Product images blank/gradient | Deployment missed image files. Redeploy complete source and verify image URLs return 200 |
| `flutter analyze` shows old warnings | Mac still running old `main.dart`; re-copy the latest file |
| Chrome crash "ClientID not set" | Google Web Client ID missing in build defines; guest mode must skip Google init |

---

## 12. Test cases

How to use: run in order after each deployment. Record Pass/Fail, date, device/browser,
and screenshot for failures. Use Stripe test mode until the live-launch checklist.

### A. Website basics
| ID | Steps | Expected result |
|---|---|---|
| A1 | Open https://pongal-paanai-au.vercel.app, hard-refresh Cmd+Shift+R | Home loads; hero clay paanai background; countdown Days/Hours/Mins/Secs ticking to 15 Jan 2027 |
| A2 | Check hero right side on desktop | Chips: Australia-wide delivery, Breakage promise, Tamil + Telugu; panels: Thai Pongal, Makara Sankranti; Festival favourites visible without long scroll |
| A3 | Resize to phone width / open on iPhone | Bottom navigation; hero items stack neatly; no overlap or cut-off buttons |
| A4 | Switch language EN → தமிழ் → తెలుగు | Navigation, hero, shop labels change; product cards always show Tamil + Telugu names |
| A5 | Scroll Home | Festival favourites, cooktop guide, postcode checker, FAQ all render with images |

### B. Shop and cart
| ID | Steps | Expected result |
|---|---|---|
| B1 | Shop tab → Add to Cart on Natural Clay Paanai | "added to cart" bar appears and hides after about 1 second; cart badge = 1 |
| B2 | Add Free Vilaku, then try adding it again | First add works; second shows "Free gift limit: 1 per order" |
| B3 | Cart with only free gifts | Checkout blocked: paid item required |
| B4 | Cart: clay-lid x1 + free vilaku | Subtotal A$29.99, delivery A$9.95, total A$39.94 |
| B5 | Cart total at/over A$79 (e.g. bronze uruli) | Delivery becomes free |
| B6 | Change quantities + / −, remove item | Totals update; stock limit respected |
| B7 | Build Your Kit: choose pot + extras → add | Each component appears separately in cart with correct total |
| B8 | Postcode checker: enter 3338, then an invalid postcode | Correct delivery-zone message / validation message |

### C. Google sign-in and account
| ID | Steps | Expected result |
|---|---|---|
| C1 | Account tab as guest | Google button visible; guest browsing/checkout message shown |
| C2 | Sign in with Google (rpgramesh@gmail.com) | Signed-in card with name/email/photo; no error |
| C3 | Sign out, then sign in again | Works both times; fresh account token issued |
| C4 | Checkout while signed in | Receipt email pre-filled with account email |
| C5 | Sign in with a non-admin Google account | Account works; My orders shows only that account's orders |

### D. Card payment (Stripe test mode)
| ID | Steps | Expected result |
|---|---|---|
| D1 | Cart clay-lid → Checkout | Redirects to Stripe Sandbox Checkout; total A$39.94; shipping Australia; phone field present |
| D2 | Pay `4242 4242 4242 4242`, 12/34, CVC 123 | Payment succeeds; returns to shop; "Order confirmed" popup with full details |
| D3 | Pay with decline card `4000 0000 0000 0002` | Decline message; cart not cleared; no order created |
| D4 | Pay with 3D Secure card `4000 0025 0000 3155` | Authentication step appears; completing it succeeds |
| D5 | Cancel on Stripe page | Returns to shop; "Checkout cancelled" message; cart still present |
| D6 | Stripe Dashboard (Test) → Payments | Successful payment listed with customer, shipping, items metadata |
| D7 | Stripe → Webhooks → destination → deliveries | `checkout.session.completed` delivery shows 200/succeeded |

### E. Wallets
| ID | Steps | Expected result |
|---|---|---|
| E1 | Open Checkout in Safari (Mac/iPhone) | Apple Pay button visible at top |
| E2 | Open Checkout in Chrome/Android | Google Pay button visible |
| E3 | Complete wallet test payment where supported | Success + confirmation popup like D2 |
| E4 | Mobile app checkout (emulator/device) | Payment Sheet shows card; Apple/Google Pay per platform setup in section 8 |

### F. Order confirmation, history, reorder
| ID | Steps | Expected result |
|---|---|---|
| F1 | After D2, read confirmation popup | Order id, name, email, phone, delivery address, items, total all correct |
| F2 | Account → My orders (signed in as buyer) | The order appears under that account email |
| F3 | Sign in as a different Google account → My orders | Buyer's order does NOT appear |
| F4 | Sign in as admin (srmtechau@ or rpgramesh@) → My orders | "Admin account" heading; ALL customer orders listed |
| F5 | My orders → Reorder | Same items added to cart; Cart tab opens; free gift capped at 1 |
| F6 | Guest → My orders | Prompt to sign in with Google; no customer data shown |
| F7 | Open `/api/my-orders` without sign-in | Error: "Sign in with Google to see your orders" (no data leak) |

### G. Seller orders
| ID | Steps | Expected result |
|---|---|---|
| G1 | Open /orders.html, enter wrong token | "Wrong seller token"; no orders shown |
| G2 | Enter correct ADMIN_TOKEN | All paid orders with customer/email/phone/address/items/total, newest first |
| G3 | App Account → Seller orders with token | Same list in mobile app |
| G4 | New test payment, refresh seller orders | New order appears at top |

### H. Email
| ID | Steps | Expected result |
|---|---|---|
| H1 | Before RESEND_API_KEY is set: test payment | No branded email (expected); confirmation popup still works |
| H2 | Set RESEND_API_KEY + ORDER_NOTIFY_EMAIL in Vercel, redeploy, test payment with Resend account email | Customer confirmation email arrives with full details |
| H3 | Same payment | Seller "New paid order" email arrives at ORDER_NOTIFY_EMAIL |
| H4 | Resend domain verified + EMAIL_FROM set, pay with another email | Customer email arrives from shop sender address |
| H5 | Live mode: Stripe Settings → Emails enabled, real payment | Stripe receipt email arrives |

### I. Mobile app (Mac)
| ID | Steps | Expected result |
|---|---|---|
| I1 | Apply latest zip → `flutter pub get` → `flutter analyze` | No issues found |
| I2 | `flutter run -d chrome --web-port 3000` | Shop loads; EN/Tamil/Telugu; Add to Cart; countdown; free gifts |
| I3 | Android emulator run | App opens; Google sign-in; cart; Payment Sheet test payment |
| I4 | iPhone run | App opens; layout correct; Apple Pay per section 8 setup |
| I5 | Mobile My orders / Seller orders | Same behaviour as F and G |

### J. Regression after every deployment
| ID | Check | Expected result |
|---|---|---|
| J1 | Deployment state | READY before announcing live |
| J2 | `/api/config` | Correct Google client ID; `pk_test_` in test mode |
| J3 | Hero + product images | All return 200, no blank/gradient cards |
| J4 | One `4242` test payment | Confirmation popup + seller orders + My orders all show it |
| J5 | GitHub main | Latest files pushed; commit recorded |

## 13. Live-launch checklist (before real selling)

- [ ] Real products, photos, sizes, stock, prices confirmed and catalogs updated
- [ ] Pickup suburb, delivery area, delivery fees/timing confirmed
- [ ] Business name, ABN, contact email on site; privacy policy and terms finalised
- [ ] Stripe live keys in Vercel; live webhook secret restored; live payment method domain verified
- [ ] Stripe receipt emails enabled; Resend domain verified and EMAIL_FROM set
- [ ] One real small live payment + refund tested end to end
- [ ] Apple Merchant ID + Xcode capability; Android wallet meta-data; production signing keys
- [ ] Google Play closed test: 12+ testers for 14 days (recruit 15–20) if Android launch is required
- [ ] App Store / Play listings, screenshots, privacy declarations
- [ ] Order fulfilment process: who packs, delivery partner, breakage promise process

## 14. Key history (condensed)

- 11 Dec 2026: idea, modern premium prototype, kit concept, induction warning.
- 12 Dec 2026: one Flutter codebase decision; Sankranti + Telugu added; Facebook
  skipped; Firebase Admin rejected (pay-as-you-go); GitHub repo created; Vercel live.
- 13 Dec 2026: merged hero with right-side chips/panels; Google sign-in fixed and
  working; Stripe test keys + test webhook; successful A$39.94 test payment
  (Apple Pay/Link/Card visible); seller orders page; order confirmation popup;
  order history + Reorder; account-based My orders with admin view; branded
  Resend email built (awaiting API key).
