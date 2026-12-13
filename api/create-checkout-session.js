const { validateCart } = require("./_catalog");
const { getStripe, sendError } = require("./_stripe");

module.exports = async function handler(request, response) {
  if (request.method !== "POST") {
    return response.status(405).json({ error: "Method not allowed" });
  }
  try {
    const cart = validateCart(request.body && request.body.items);
    const email = String(request.body && request.body.email || "").trim();
    const origin = process.env.NEXT_PUBLIC_SITE_URL ||
      `${request.headers["x-forwarded-proto"] || "https"}://${request.headers.host}`;
    const stripe = getStripe();
    const session = await stripe.checkout.sessions.create({
      mode: "payment",
      currency: "aud",
      customer_email: email || undefined,
      phone_number_collection: { enabled: true },
      shipping_address_collection: { allowed_countries: ["AU"] },
      line_items: cart.lines.map((line) => ({
        quantity: line.quantity,
        price_data: {
          currency: "aud",
          unit_amount: line.amount,
          product_data: { name: line.name },
        },
      })),
      shipping_options: [{
        shipping_rate_data: {
          type: "fixed_amount",
          fixed_amount: { amount: cart.delivery, currency: "aud" },
          display_name: cart.delivery === 0 ? "Free standard delivery" : "Standard delivery",
        },
      }],
      success_url: `${origin}/?checkout=success&session_id={CHECKOUT_SESSION_ID}`,
      cancel_url: `${origin}/?checkout=cancelled`,
      metadata: {
        source: "pongal-paanai-website",
        items: cart.lines.map((line) => `${line.name} x ${line.quantity}`).join(", ").slice(0, 500),
        item_ids: cart.lines.map((line) => `${line.id}:${line.quantity}`).join(","),
        delivery_cents: String(cart.delivery),
      },
    });
    return response.status(200).json({ url: session.url });
  } catch (error) {
    return sendError(response, 400, error);
  }
};
