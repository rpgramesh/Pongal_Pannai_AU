const { catalog } = require("./_catalog");
const { getStripe, sendError } = require("./_stripe");

// Account orders: the customer signs in with Google, the app sends the Google
// ID token, and we return only paid orders placed with that account's email.
// Emails listed in ADMIN_EMAILS (comma separated) are admin accounts and see
// every order.
async function verifyGoogleUser(request) {
  const header = String(request.headers.authorization || "");
  const idToken = header.startsWith("Bearer ") ? header.slice(7) : "";
  if (!idToken) return null;
  const response = await fetch(
    `https://oauth2.googleapis.com/tokeninfo?id_token=${encodeURIComponent(idToken)}`
  );
  if (!response.ok) return null;
  const info = await response.json();
  const allowedAudiences = [
    process.env.GOOGLE_WEB_CLIENT_ID,
    process.env.GOOGLE_SERVER_CLIENT_ID,
  ].filter(Boolean);
  if (allowedAudiences.length && !allowedAudiences.includes(info.aud)) return null;
  if (info.email_verified !== "true" && info.email_verified !== true) return null;
  if (!info.email) return null;
  return { email: String(info.email).toLowerCase(), name: info.name || "" };
}

function addressText(address) {
  if (!address) return "";
  return [address.line1, address.line2, address.city, address.state,
    address.postal_code, address.country].filter(Boolean).join(", ");
}

function parseItems(session) {
  const raw = (session.metadata && session.metadata.item_ids) || "";
  if (raw) {
    return raw.split(",").map((part) => {
      const [id, qty] = part.split(":");
      return { id, quantity: Number(qty) || 1, name: catalog[id] ? catalog[id].name : id };
    }).filter((item) => catalog[item.id]);
  }
  const byName = {};
  for (const [id, product] of Object.entries(catalog)) byName[product.name] = id;
  const lines = session.line_items ? session.line_items.data : [];
  return lines
    .map((line) => ({ id: byName[line.description], quantity: line.quantity, name: line.description }))
    .filter((item) => item.id);
}

module.exports = async function handler(request, response) {
  if (request.method !== "GET") {
    return response.status(405).json({ error: "Method not allowed" });
  }
  try {
    const user = await verifyGoogleUser(request);
    if (!user) {
      return response.status(401).json({ error: "Sign in with Google to see your orders" });
    }
    const adminEmails = (process.env.ADMIN_EMAILS ||
      "srmtechau@gmail.com,rpgramesh@gmail.com")
      .split(",").map((e) => e.trim().toLowerCase()).filter(Boolean);
    const isAdmin = adminEmails.includes(user.email);

    const sessions = await getStripe().checkout.sessions.list({
      limit: 100,
      expand: ["data.line_items"],
    });
    const orders = sessions.data
      .filter((s) => s.payment_status === "paid")
      .filter((s) => {
        if (isAdmin) return true;
        const email = ((s.customer_details && s.customer_details.email) ||
          s.customer_email || "").toLowerCase();
        return email === user.email;
      })
      .map((s) => ({
        id: s.id,
        created: s.created,
        customerName: (s.shipping_details && s.shipping_details.name) ||
          (s.customer_details && s.customer_details.name) || "",
        email: (s.customer_details && s.customer_details.email) || "",
        phone: (s.customer_details && s.customer_details.phone) || "",
        address: addressText(s.shipping_details && s.shipping_details.address),
        items: parseItems(s),
        itemsText: (s.metadata && s.metadata.items) || "",
        totalCents: s.amount_total,
        currency: (s.currency || "aud").toUpperCase(),
      }));
    return response.status(200).json({ email: user.email, isAdmin, orders });
  } catch (error) {
    return sendError(response, 500, error);
  }
};
