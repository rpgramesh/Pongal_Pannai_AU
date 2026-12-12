// Shared sample catalog for website Stripe Checkout and mobile Payment Sheet.
// Prices are AUD cents. Update this file and lib/main.dart together when real
// products and prices are confirmed.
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

const FREE_DELIVERY_THRESHOLD_CENTS = 7900;
const STANDARD_DELIVERY_CENTS = 995;

function validateCart(items) {
  if (!Array.isArray(items) || items.length === 0 || items.length > 30) {
    throw new Error("Cart is empty or invalid");
  }
  const merged = new Map();
  for (const item of items) {
    const id = String((item && item.id) || "");
    const quantity = Number(item && item.quantity);
    if (!catalog[id] || !Number.isInteger(quantity) || quantity < 1 || quantity > 20) {
      throw new Error("Invalid cart item");
    }
    merged.set(id, (merged.get(id) || 0) + quantity);
    if (merged.get(id) > 20) throw new Error("Invalid cart quantity");
    if (catalog[id].amount === 0 && merged.get(id) > 1) {
      throw new Error("Free gift limit: 1 per order");
    }
  }
  const lines = [...merged.entries()].map(([id, quantity]) => ({
    id,
    quantity,
    ...catalog[id],
    lineAmount: catalog[id].amount * quantity,
  }));
  const subtotal = lines.reduce((sum, line) => sum + line.lineAmount, 0);
  if (subtotal <= 0) {
    throw new Error("Free gifts require a paid item in the cart");
  }
  const delivery = subtotal >= FREE_DELIVERY_THRESHOLD_CENTS ? 0 : STANDARD_DELIVERY_CENTS;
  return { lines, subtotal, delivery, total: subtotal + delivery };
}

module.exports = {
  catalog,
  validateCart,
  FREE_DELIVERY_THRESHOLD_CENTS,
  STANDARD_DELIVERY_CENTS,
};
