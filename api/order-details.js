const { catalog } = require("./_catalog");
const { getStripe, sendError } = require("./_stripe");

// Customer order confirmation. The Checkout session id in the success URL
// acts as the customer's receipt reference; only paid sessions are returned.
function addressText(address) {
  if (!address) return "";
  return [address.line1, address.line2, address.city, address.state,
    address.postal_code, address.country].filter(Boolean).join(", ");
}

function parseItemIds(metadata, lineItems) {
  const raw = (metadata && metadata.item_ids) || "";
  if (raw) {
    return raw.split(",").map((part) => {
      const [id, qty] = part.split(":");
      return { id, quantity: Number(qty) || 1, name: catalog[id] ? catalog[id].name : id };
    }).filter((item) => catalog[item.id]);
  }
  // Orders placed before item_ids metadata existed: match by product name.
  const byName = {};
  for (const [id, product] of Object.entries(catalog)) byName[product.name] = id;
  return (lineItems || [])
    .map((line) => ({ id: byName[line.description], quantity: line.quantity, name: line.description }))
    .filter((item) => item.id);
}

module.exports = async function handler(request, response) {
  if (request.method !== "GET") {
    return response.status(405).json({ error: "Method not allowed" });
  }
  const sessionId = String((request.query && request.query.session_id) || "");
  if (!sessionId.startsWith("cs_")) {
    return response.status(400).json({ error: "Missing checkout session" });
  }
  try {
    const session = await getStripe().checkout.sessions.retrieve(sessionId, {
      expand: ["line_items"],
    });
    if (session.payment_status !== "paid") {
      return response.status(402).json({ error: "Payment not completed" });
    }
    const lineItems = session.line_items ? session.line_items.data : [];
    return response.status(200).json({
      order: {
        id: session.id,
        created: session.created,
        customerName: (session.shipping_details && session.shipping_details.name) ||
          (session.customer_details && session.customer_details.name) || "",
        email: (session.customer_details && session.customer_details.email) || "",
        phone: (session.customer_details && session.customer_details.phone) || "",
        address: addressText(session.shipping_details && session.shipping_details.address),
        items: parseItemIds(session.metadata, lineItems),
        itemsText: (session.metadata && session.metadata.items) ||
          lineItems.map((l) => `${l.description} x ${l.quantity}`).join(", "),
        totalCents: session.amount_total,
        currency: (session.currency || "aud").toUpperCase(),
      },
    });
  } catch (error) {
    return sendError(response, 500, error);
  }
};
