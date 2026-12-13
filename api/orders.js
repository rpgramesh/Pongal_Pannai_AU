const crypto = require("crypto");
const { getStripe, sendError } = require("./_stripe");

// Seller-only order list. Stripe is the order record for the first release:
// every paid website Checkout session and mobile PaymentIntent is listed with
// customer, items, delivery address and total. Protected by ADMIN_TOKEN.
function authorized(request) {
  const expected = process.env.ADMIN_TOKEN || "";
  const header = String(request.headers.authorization || "");
  const provided = header.startsWith("Bearer ") ? header.slice(7) : "";
  if (!expected || !provided || expected.length !== provided.length) return false;
  return crypto.timingSafeEqual(Buffer.from(expected), Buffer.from(provided));
}

function addressText(address) {
  if (!address) return "";
  return [address.line1, address.line2, address.city, address.state,
    address.postal_code, address.country].filter(Boolean).join(", ");
}

module.exports = async function handler(request, response) {
  if (request.method !== "GET") {
    return response.status(405).json({ error: "Method not allowed" });
  }
  if (!process.env.ADMIN_TOKEN) {
    return response.status(503).json({ error: "ADMIN_TOKEN is not set in Vercel yet" });
  }
  if (!authorized(request)) {
    return response.status(401).json({ error: "Wrong seller token" });
  }
  try {
    const stripe = getStripe();
    const sessions = await stripe.checkout.sessions.list({
      limit: 50,
      expand: ["data.line_items"],
    });
    const orders = sessions.data
      .filter((s) => s.payment_status === "paid")
      .map((s) => ({
        id: s.id,
        source: "website",
        created: s.created,
        customerName: (s.shipping_details && s.shipping_details.name) ||
          (s.customer_details && s.customer_details.name) || "",
        email: (s.customer_details && s.customer_details.email) || s.customer_email || "",
        phone: (s.customer_details && s.customer_details.phone) || "",
        address: addressText(s.shipping_details && s.shipping_details.address),
        items: (s.metadata && s.metadata.items) ||
          (s.line_items ? s.line_items.data.map((l) => `${l.description} x ${l.quantity}`).join(", ") : ""),
        totalCents: s.amount_total,
        currency: (s.currency || "aud").toUpperCase(),
      }));

    const intents = await stripe.paymentIntents.list({ limit: 50 });
    for (const pi of intents.data) {
      if (pi.status !== "succeeded") continue;
      if (!pi.metadata || pi.metadata.source !== "pongal-paanai-mobile") continue;
      orders.push({
        id: pi.id,
        source: "mobile app",
        created: pi.created,
        customerName: "",
        email: pi.receipt_email || "",
        phone: "",
        address: "",
        items: pi.metadata.items || pi.description || "",
        totalCents: pi.amount_received || pi.amount,
        currency: (pi.currency || "aud").toUpperCase(),
      });
    }
    orders.sort((a, b) => b.created - a.created);
    return response.status(200).json({ orders });
  } catch (error) {
    return sendError(response, 500, error);
  }
};
