const Stripe = require("stripe");

function getStripe() {
  if (!process.env.STRIPE_SECRET_KEY) {
    throw new Error("STRIPE_SECRET_KEY is not configured in Vercel");
  }
  return new Stripe(process.env.STRIPE_SECRET_KEY);
}

function sendError(response, status, error) {
  console.error(error);
  return response.status(status).json({
    error: error && error.message ? error.message : "Request failed",
  });
}

module.exports = { getStripe, sendError };
