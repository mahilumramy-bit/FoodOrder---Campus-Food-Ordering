import React, { useEffect, useMemo, useState } from "react";
import { createRoot } from "react-dom/client";
import "./styles.css";

const API = "http://localhost:3001";

function App() {
  const [menu, setMenu] = useState([]);
  const [category, setCategory] = useState("All");
  const [cart, setCart] = useState([]);
  const [view, setView] = useState("menu");
  const [orders, setOrders] = useState([]);
  const [activeOrder, setActiveOrder] = useState(null);
  const [form, setForm] = useState({ customerName: "", pickupLocation: "Library Cafe", paymentMethod: "Cash" });

  useEffect(() => {
    fetch(`${API}/api/menu`).then((res) => res.json()).then(setMenu).catch(console.error);
  }, []);

  const categories = ["All", ...new Set(menu.map((item) => item.category))];
  const filtered = category === "All" ? menu : menu.filter((item) => item.category === category);
  const cartCount = cart.reduce((sum, item) => sum + item.quantity, 0);
  const cartTotal = useMemo(() => cart.reduce((sum, item) => sum + item.price * item.quantity, 0), [cart]);

  function addToCart(item) {
    setCart((current) => {
      const found = current.find((entry) => entry.id === item.id);
      return found
        ? current.map((entry) => entry.id === item.id ? { ...entry, quantity: entry.quantity + 1 } : entry)
        : [...current, { ...item, quantity: 1 }];
    });
  }

  function changeQuantity(id, amount) {
    setCart((current) => current
      .map((item) => item.id === id ? { ...item, quantity: item.quantity + amount } : item)
      .filter((item) => item.quantity > 0));
  }

  async function checkout(event) {
    event.preventDefault();
    const response = await fetch(`${API}/api/orders`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        ...form,
        items: cart.map(({ id, quantity }) => ({ id, quantity }))
      })
    });
    if (!response.ok) return;
    const order = await response.json();
    setActiveOrder(order);
    setCart([]);
    setView("tracking");
  }

  async function loadOrders() {
    const response = await fetch(`${API}/api/orders`);
    setOrders(await response.json());
  }

  async function updateStatus(id, status) {
    await fetch(`${API}/api/orders/${id}/status`, {
      method: "PATCH",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ status })
    });
    loadOrders();
  }

  function openAdmin() {
    loadOrders();
    setView("admin");
  }

  return (
    <div className="app">
      <header>
        <button className="brand" onClick={() => setView("menu")} aria-label="CampusEats home">
          <span className="brand-mark">C</span>
          <span>Campus<span>Eats</span></span>
        </button>
        <nav>
          <button className={view === "menu" ? "active" : ""} onClick={() => setView("menu")}>Menu</button>
          <button onClick={openAdmin}>Admin</button>
          <button className="cart-button" onClick={() => setView("cart")} aria-label={`Cart with ${cartCount} items`}>
            <span>Cart</span><b>{cartCount}</b>
          </button>
        </nav>
      </header>

      <main>
        {view === "menu" && (
          <>
            <section className="hero">
              <div>
                <p className="eyebrow">Fresh from campus kitchens</p>
                <h1>What are you craving?</h1>
                <p>Skip the line. Order ahead and pick up when it’s ready.</p>
              </div>
              <div className="hero-badge"><strong>15–20</strong><span>min pickup</span></div>
            </section>
            <div className="category-row">
              {categories.map((item) => (
                <button key={item} className={category === item ? "active" : ""} onClick={() => setCategory(item)}>{item}</button>
              ))}
            </div>
            <section className="menu-grid">
              {filtered.map((item) => (
                <article className="food-card" key={item.id}>
                  <div className={`food-image ${item.color}`}><span>{item.category === "Drinks" ? "🥤" : item.category === "Sides" ? "🥗" : "🍽️"}</span></div>
                  <div className="food-content">
                    <div className="food-heading"><h3>{item.name}</h3><strong>₱{item.price}</strong></div>
                    <p>{item.description}</p>
                    <button onClick={() => addToCart(item)}>Add to cart <span>+</span></button>
                  </div>
                </article>
              ))}
            </section>
          </>
        )}

        {view === "cart" && (
          <section className="cart-page">
            <div>
              <button className="back" onClick={() => setView("menu")}>← Continue shopping</button>
              <h1>Your cart</h1>
              {cart.length === 0 ? (
                <div className="empty"><span>🛒</span><h2>Your cart is empty</h2><button onClick={() => setView("menu")}>Browse the menu</button></div>
              ) : cart.map((item) => (
                <div className="cart-item" key={item.id}>
                  <div className={`mini-food ${item.color}`}>{item.category === "Drinks" ? "🥤" : "🍽️"}</div>
                  <div className="cart-item-name"><h3>{item.name}</h3><span>₱{item.price}</span></div>
                  <div className="quantity">
                    <button onClick={() => changeQuantity(item.id, -1)}>−</button>
                    <b>{item.quantity}</b>
                    <button onClick={() => changeQuantity(item.id, 1)}>+</button>
                  </div>
                </div>
              ))}
            </div>
            {cart.length > 0 && (
              <aside className="checkout-card">
                <h2>Checkout</h2>
                <form onSubmit={checkout}>
                  <label>Name<input required value={form.customerName} onChange={(e) => setForm({ ...form, customerName: e.target.value })} placeholder="Your name" /></label>
                  <label>Pickup location
                    <select value={form.pickupLocation} onChange={(e) => setForm({ ...form, pickupLocation: e.target.value })}>
                      <option>Library Cafe</option><option>Student Center</option><option>Science Building</option>
                    </select>
                  </label>
                  <label>Payment
                    <select value={form.paymentMethod} onChange={(e) => setForm({ ...form, paymentMethod: e.target.value })}>
                      <option>Cash</option><option>Campus Card</option><option>GCash</option>
                    </select>
                  </label>
                  <div className="total"><span>Total</span><strong>₱{cartTotal}</strong></div>
                  <button className="place-order" type="submit">Place order</button>
                </form>
              </aside>
            )}
          </section>
        )}

        {view === "tracking" && activeOrder && (
          <section className="tracking-page">
            <div className="success-mark">✓</div>
            <p className="eyebrow">Order confirmed</p>
            <h1>We’re on it, {activeOrder.customerName}!</h1>
            <p>Order <strong>{activeOrder.id}</strong> · Estimated in 15–20 minutes</p>
            <div className="progress">
              {["Preparing", "Ready", "Completed"].map((status, index) => (
                <div key={status} className={["Preparing", "Ready", "Completed"].indexOf(activeOrder.status) >= index ? "done" : ""}>
                  <span>{index + 1}</span><b>{status}</b>
                </div>
              ))}
            </div>
            <div className="pickup"><span>Pickup at</span><strong>{activeOrder.pickupLocation}</strong></div>
            <button className="place-order" onClick={() => setView("menu")}>Order something else</button>
          </section>
        )}

        {view === "admin" && (
          <section className="admin-page">
            <div className="admin-heading"><div><p className="eyebrow">Kitchen dashboard</p><h1>Active orders</h1></div><button onClick={loadOrders}>Refresh</button></div>
            {orders.length === 0 ? <div className="empty"><h2>No orders yet</h2><p>New orders will appear here.</p></div> :
              <div className="orders-list">{orders.map((order) => (
                <article className="order-card" key={order.id}>
                  <div className="order-top"><div><span>{order.id}</span><h3>{order.customerName}</h3></div><strong>₱{order.total}</strong></div>
                  <p>{order.items.map((item) => `${item.quantity}× ${item.name}`).join(", ")}</p>
                  <div className="order-footer"><span>📍 {order.pickupLocation}</span>
                    <select value={order.status} onChange={(e) => updateStatus(order.id, e.target.value)}>
                      <option>Preparing</option><option>Ready</option><option>Completed</option>
                    </select>
                  </div>
                </article>
              ))}</div>}
          </section>
        )}
      </main>
    </div>
  );
}

createRoot(document.getElementById("root")).render(<App />);
