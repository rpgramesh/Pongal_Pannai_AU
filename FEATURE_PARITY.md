# Pongal Paanai AU — one Flutter codebase

The separate HTML website has been removed. The same Flutter UI in
`lib/main.dart` now runs on Android, iOS and web.

## How it works

| Area | Mobile | Web |
|---|---|---|
| UI | Same Flutter screens | Same Flutter screens, responsive desktop layout with NavigationRail |
| Catalog | Shared Dart catalog | Same shared Dart catalog |
| Product photos | Flutter assets | Same Flutter assets |
| Kit builder/cart | Same code | Same code |
| Google sign-in | Native `authenticate()` | Google-rendered web button + authentication events |
| Guest checkout | Yes | Yes |
| Stripe payment | Payment Sheet | Stripe Checkout redirect |
| Backend | Vercel `/api` or local Express server | Same-origin Vercel `/api` |
| Deployment | Google Play / App Store | Flutter Web build on Vercel |

Only small platform-specific pieces differ: Google web button rendering,
Stripe Checkout redirect on web, and Payment Sheet on mobile. There is no
separate HTML shop frontend to maintain.

## Shared catalog

Canonical reference: `shared/catalog.json`.

Implementation copies that must stay aligned:

- Flutter UI: `lib/main.dart`
- Vercel API: `api/_catalog.js`
- Optional local mobile payment server: `server/index.js`


## Still needed before live selling

1. Real product photos, sizes, stock, prices, pickup suburb and delivery area.
2. Stripe test keys in Vercel, then live keys after end-to-end testing.
3. Google Web OAuth client ID and authorized Vercel domain.
4. Stripe webhook secret and a database/admin process to save paid orders.
5. Final privacy policy, terms, business name, ABN and contact email.
6. Production mobile signing keys and store listings.
