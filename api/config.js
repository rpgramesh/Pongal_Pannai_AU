module.exports = function handler(request, response) {
  if (request.method !== "GET") {
    return response.status(405).json({ error: "Method not allowed" });
  }
  return response.status(200).json({
    googleClientId: process.env.GOOGLE_WEB_CLIENT_ID || "",
    publishableKey: process.env.STRIPE_PUBLISHABLE_KEY || "",
  });
};
