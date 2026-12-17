const express = require("express");
const cors = require("cors");
const path = require("path");

const app = express();
const PORT = process.env.PORT || 3001;

app.use(cors());
app.use(express.json());

const menu = [
  { id: 1, name: "Classic Burger", category: "Mains", price: 129, description: "Beef patty, cheese, lettuce and house sauce", color: "orange" },
  { id: 2, name: "Chicken Rice Bowl", category: "Mains", price: 145, description: "Grilled chicken, rice and garden vegetables", color: "green" },
  { id: 3, name: "Creamy Carbonara", category: "Mains", price: 155, description: "Pasta with cream sauce, bacon and parmesan", color: "yellow" },
  { id: 4, name: "Margherita Pizza", category: "Mains", price: 199, description: "Tomato, mozzarella and fresh basil", color: "red" },
  { id: 5, name: "Iced Matcha Latte", category: "Drinks", price: 95, description: "Ceremonial matcha with fresh milk", color: "green" },
  { id: 6, name: "Chocolate Shake", category: "Drinks", price: 110, description: "Chocolate ice cream and whipped cream", color: "brown" },
  { id: 7, name: "French Fries", category: "Sides", price: 75, description: "Golden fries with sea salt", color: "yellow" },
  { id: 8, name: "Garden Salad", category: "Sides", price: 85, description: "Mixed greens with citrus vinaigrette", color: "green" }
];

const orders = [];

app.get("/api/menu", (_req, res) => res.json(menu));

app.post("/api/orders", (req, res) => {
  const { customerName, pickupLocation, items, paymentMethod } = req.body;
  if (!customerName || !pickupLocation || !Array.isArray(items) || items.length === 0) {
    return res.status(400).json({ error: "Customer, pickup location, and items are required." });
  }

  const orderItems = items.map((item) => {
    const menuItem = menu.find((entry) => entry.id === item.id);
    if (!menuItem) throw new Error(`Unknown menu item: ${item.id}`);
    return { ...menuItem, quantity: item.quantity || 1 };
  });

  const order = {
    id: `CE-${String(Date.now()).slice(-6)}`,
    customerName,
    pickupLocation,
    paymentMethod: paymentMethod || "Cash",
    items: orderItems,
    total: orderItems.reduce((sum, item) => sum + item.price * item.quantity, 0),
    status: "Preparing",
    createdAt: new Date().toISOString()
  };
  orders.unshift(order);
  res.status(201).json(order);
});

app.get("/api/orders", (_req, res) => res.json(orders));

app.get("/api/orders/:id", (req, res) => {
  const order = orders.find((entry) => entry.id === req.params.id);
  if (!order) return res.status(404).json({ error: "Order not found." });
  res.json(order);
});

app.patch("/api/orders/:id/status", (req, res) => {
  const order = orders.find((entry) => entry.id === req.params.id);
  if (!order) return res.status(404).json({ error: "Order not found." });
  const allowed = ["Preparing", "Ready", "Completed"];
  if (!allowed.includes(req.body.status)) return res.status(400).json({ error: "Invalid status." });
  order.status = req.body.status;
  res.json(order);
});

app.use(express.static(path.join(__dirname, "client", "dist")));
app.get("*", (_req, res) => {
  const index = path.join(__dirname, "client", "dist", "index.html");
  res.sendFile(index, (error) => {
    if (error) res.status(404).send("Run npm run build first.");
  });
});

app.listen(PORT, () => console.log(`CampusEats API running at http://localhost:${PORT}`));
