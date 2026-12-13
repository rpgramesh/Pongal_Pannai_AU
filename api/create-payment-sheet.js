const { validateCart } = require("./_catalog");
const { getStripe, sendError } = require("./_stripe");

// Same endpoint shape as the local Express server, so the Flutter app can
// use the Vercel deployment with --dart-define=STRIPE_API_BASE_URL=https://...
module.exports = async function handler(request, response) {
  if (request.method !== "POST") {
    return response.status(405).json({ error: "Method not allowed" });
  }
  try {
    const cart = validateCart(request.body && request.body.items);
    const email = String(request.body && request.body.email || "").trim();
    const stripe = getStripe();
    const paymentIntent = await stripe.paymentIntents.create({
      amount: cart.total,
      currency: "aud",
      automatic_payment_methods: { enabled: true },
      description: `Pongal Paanai AU: ${cart.lines.map((line) => `${line.name} x ${line.quantity}`).join(", ")}`,
      receipt_email: email || undefined,
      metadata: {
        source: "pongal-paanai-mobile",
        items: cart.lines.map((line) => `${line.name} x ${line.quantity}`).join(", ").slice(0, 500),
        item_ids: cart.lines.map((line) => `${line.id}:${line.quantity}`).join(","),
        delivery_cents: String(cart.delivery),
      },
    });
    return response.status(200).json({
      paymentIntent: paymentIntent.client_secret,
      amount: cart.total,
      currency: "aud",
    });
  } catch (error) {
    return sendError(response, 400, error);
  }
};
