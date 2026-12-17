PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS menu_items;

CREATE TABLE menu_items (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    category TEXT NOT NULL,
    price INTEGER NOT NULL CHECK (price >= 0),
    description TEXT NOT NULL,
    emoji TEXT NOT NULL
);

CREATE TABLE orders (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    customer_name TEXT NOT NULL,
    pickup_location TEXT NOT NULL,
    payment_method TEXT NOT NULL,
    total INTEGER NOT NULL CHECK (total >= 0),
    status TEXT NOT NULL CHECK (status IN ('Preparing', 'Ready', 'Completed')),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE order_items (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    order_id INTEGER NOT NULL,
    menu_item_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price INTEGER NOT NULL CHECK (unit_price >= 0),
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (menu_item_id) REFERENCES menu_items(id)
);

CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_order_items_order_id ON order_items(order_id);

INSERT INTO menu_items (id, name, category, price, description, emoji) VALUES
    (1, 'Classic Burger', 'Mains', 129, 'Beef patty, cheese, lettuce and house sauce', '🍔'),
    (2, 'Chicken Rice Bowl', 'Mains', 145, 'Grilled chicken, rice and garden vegetables', '🍗'),
    (3, 'Creamy Carbonara', 'Mains', 155, 'Pasta with cream sauce, bacon and parmesan', '🍝'),
    (4, 'Margherita Pizza', 'Mains', 199, 'Tomato, mozzarella and fresh basil', '🍕'),
    (5, 'Iced Matcha Latte', 'Drinks', 95, 'Matcha with fresh milk', '🥤'),
    (6, 'Chocolate Shake', 'Drinks', 110, 'Chocolate ice cream and whipped cream', '🥤'),
    (7, 'French Fries', 'Sides', 75, 'Golden fries with sea salt', '🍟'),
    (8, 'Garden Salad', 'Sides', 85, 'Mixed greens with citrus vinaigrette', '🥗');
