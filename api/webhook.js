const { getStripe } = require("./_stripe");

module.exports.config = { api: { bodyParser: false } };

function readRawBody(request) {
  return new Promise((resolve, reject) => {
    const chunks = [];
    request.on("data", (chunk) => chunks.push(chunk));
    request.on("end", () => resolve(Buffer.concat(chunks)));
    request.on("error", reject);
  });
}

module.exports = async function handler(request, response) {
  if (request.method !== "POST") {
    return response.status(405).json({ error: "Method not allowed" });
  }
  if (!process.env.STRIPE_WEBHOOK_SECRET) {
    return response.status(200).json({ received: true, webhookConfigured: false });
  }
  try {
    const rawBody = await readRawBody(request);
    const event = getStripe().webhooks.constructEvent(
      rawBody,
      request.headers["stripe-signature"],
      process.env.STRIPE_WEBHOOK_SECRET
    );
    if (event.type === "checkout.session.completed" || event.type === "payment_intent.succeeded") {
      console.log("Paid Pongal order event:", event.type, event.data.object.id);
    }
    return response.status(200).json({ received: true });
  } catch (error) {
    console.error("Webhook failed:", error.message);
    return response.status(400).send("Webhook signature verification failed");
  }
};
