// Branded order emails via Resend. Active only when RESEND_API_KEY is set in
// Vercel; otherwise Stripe's own receipt setting is the fallback.
function esc(value) {
  return String(value || "").replace(/[&<>"']/g, (c) => ({
    "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;",
  }[c]));
}

function addressText(address) {
  if (!address) return "";
  return [address.line1, address.line2, address.city, address.state,
    address.postal_code, address.country].filter(Boolean).join(", ");
}

async function sendEmail({ to, subject, html, idempotencyKey }) {
  const response = await fetch("https://api.resend.com/emails", {
    method: "POST",
    headers: {
      Authorization: `Bearer ${process.env.RESEND_API_KEY}`,
      "Content-Type": "application/json",
      ...(idempotencyKey ? { "Idempotency-Key": idempotencyKey } : {}),
    },
    body: JSON.stringify({
      from: process.env.EMAIL_FROM || "Pongal Paanai AU <onboarding@resend.dev>",
      to: [to],
      subject,
      html,
    }),
  });
  if (!response.ok) {
    throw new Error(`Resend failed ${response.status}: ${await response.text()}`);
  }
}

async function sendOrderEmails(session, eventId) {
  if (!process.env.RESEND_API_KEY) return { skipped: true };
  const name = (session.shipping_details && session.shipping_details.name) ||
    (session.customer_details && session.customer_details.name) || "Customer";
  const email = (session.customer_details && session.customer_details.email) || "";
  const phone = (session.customer_details && session.customer_details.phone) || "";
  const address = addressText(session.shipping_details && session.shipping_details.address);
  const items = (session.metadata && session.metadata.items) || "";
  const total = `${(session.currency || "aud").toUpperCase()} $${(session.amount_total / 100).toFixed(2)}`;
  const rows = [
    ["Order", session.id],
    ["Name", name],
    ["Email", email],
    ["Phone", phone],
    ["Deliver to", address],
    ["Items", items],
    ["Total paid", total],
  ].filter(([, value]) => value)
    .map(([label, value]) => `<p><strong>${esc(label)}:</strong> ${esc(value)}</p>`)
    .join("");

  if (email) {
    await sendEmail({
      to: email,
      subject: "Pongalo Pongal! Your Pongal Paanai AU order is confirmed",
      html: `<h2>Order confirmed - Pongalo Pongal!</h2>
        <p>Vanakkam ${esc(name)}, thank you for your order. ` +
        `உங்கள் ஆர்டர் உறுதி செய்யப்பட்டது. మీ ఆర్డర్ ధృవీకరించబడింది.</p>${rows}
        <p>We will contact you about delivery before Thai Pongal / Makara Sankranti (15 Jan 2027).</p>`,
      idempotencyKey: `${eventId}-customer`,
    });
  }
  const sellerEmail = process.env.ORDER_NOTIFY_EMAIL;
  if (sellerEmail && sellerEmail !== email) {
    await sendEmail({
      to: sellerEmail,
      subject: `New Pongal Paanai AU order - ${total}`,
      html: `<h2>New paid order</h2>${rows}`,
      idempotencyKey: `${eventId}-seller`,
    });
  }
  return { sent: true };
}

module.exports = { sendOrderEmails };
