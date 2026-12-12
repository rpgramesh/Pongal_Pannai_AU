require("dotenv").config();

const cors = require("cors");
const express = require("express");
const Stripe = require("stripe");

const publishableKey = process.env.STRIPE_PUBLISHABLE_KEY;
const secretKey = process.env.STRIPE_SECRET_KEY;
const webhookSecret = process.env.STRIPE_WEBHOOK_SECRET;
const port = Number(process.env.PORT || 4243);

if (!publishableKey || !secretKey) {
  console.error("Missing STRIPE_PUBLISHABLE_KEY or STRIPE_SECRET_KEY in server/.env");
  process.exit(1);
}

const stripe = new Stripe(secretKey);
const app = express();

// Prices are in AUD cents. The server, not the app, decides the amount.
const catalog = {
  "clay-lid": { name: "Natural Clay Paanai with Lid", amount: 2999 },
  "clay-small": { name: "Decorated Clay Paanai - 1.5L", amount: 2499 },
  "clay-large": { name: "Hand-Painted Family Paanai - 5L", amount: 3999 },
  "family-kit": { name: "Family Pongal Kit - Complete Box", amount: 4999 },
  "sankranti-kit": { name: "Makara Sankranti Family Kit - Complete Box", amount: 4999 },
  bronze: { name: "Vengala Paanai - Bronze 2.5L", amount: 14900 },
  uruli: { name: "Bronze Uruli - Serving & Decor", amount: 8900 },
  diffuser: { name: "Induction Diffuser Plate", amount: 1999 },
  "ingredient-pack": { name: "Sakkarai Pongal Ingredient Pack", amount: 1800 },
  "free-vilaku": { name: "Free Vilaku - Clay Oil Lamp", amount: 0 },
  "free-camphor": { name: "Free Camphor Pack", amount: 0 },
  "free-turmeric-kumkum": { name: "Free Turmeric & Kumkum Pack", amount: 0 },
  "turmeric-kolam-set": { name: "Turmeric, Kumkum & Kolam Set", amount: 700 },
  "decor-set": { name: "Sugarcane Decor & Banana Leaf Mat", amount: 900 },
};

app.post(
  "/webhook",
  express.raw({ type: "application/json" }),
  (request, response) => {
    if (!webhookSecret) {
      return response.status(200).json({ received: true, webhookConfigured: false });
    }

    let event;
    try {
      event = stripe.webhooks.constructEvent(
        request.body,
        request.headers["stripe-signature"],
        webhookSecret
      );
    } catch (error) {
      console.error("Webhook signature failed:", error.message);
      return response.status(400).send("Webhook signature verification failed");
    }

    if (event.type === "payment_intent.succeeded") {
      const paymentIntent = event.data.object;
      console.log("Payment succeeded:", paymentIntent.id, paymentIntent.amount, paymentIntent.currency);
      // Production: mark the matching order as paid here.
    }

    return response.json({ received: true });
  }
);

app.use(cors());
app.use(express.json());

app.get("/config", (_request, response) => {
  response.json({ publishableKey });
});

app.post("/create-payment-sheet", async (request, response) => {
  try {
    const items = Array.isArray(request.body.items) ? request.body.items : [];
    const email = typeof request.body.email === "string" ? request.body.email.trim() : "";

    if (items.length === 0) {
      return response.status(400).json({ error: "Cart is empty" });
    }

    let subtotal = 0;
    const summary = [];
    const quantities = new Map();

    for (const item of items) {
      const product = catalog[item.id];
      const quantity = Number(item.quantity);
      if (!product || !Number.isInteger(quantity) || quantity < 1 || quantity > 20) {
        return response.status(400).json({ error: "Invalid cart item" });
      }
      quantities.set(item.id, (quantities.get(item.id) || 0) + quantity);
      if (product.amount === 0 && quantities.get(item.id) > 1) {
        return response.status(400).json({ error: "Free gift limit: 1 per order" });
      }
      subtotal += product.amount * quantity;
      summary.push(`${product.name} x ${quantity}`);
    }

    if (subtotal <= 0) {
      return response.status(400).json({ error: "Free gifts require a paid item in the cart" });
    }

    const delivery = subtotal >= 7900 ? 0 : 995;
    const amount = subtotal + delivery;

    const paymentIntent = await stripe.paymentIntents.create({
      amount,
      currency: "aud",
      automatic_payment_methods: { enabled: true },
      description: `Pongal Paanai AU: ${summary.join(", ")}`,
      receipt_email: email || undefined,
      metadata: {
        items: summary.join(", ").slice(0, 500),
        delivery_cents: String(delivery),
      },
    });

    return response.json({
      paymentIntent: paymentIntent.client_secret,
      amount,
      currency: "aud",
    });
  } catch (error) {
    console.error("Create payment sheet failed:", error.message);
    return response.status(500).json({ error: "Could not start payment" });
  }
});

app.listen(port, () => {
  console.log(`Pongal Paanai payment server running on http://localhost:${port}`);
});
