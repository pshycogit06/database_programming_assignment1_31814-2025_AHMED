-- =====================================================================
-- SOKO MARKETPLACE — Database Schema & Sample Data
-- =====================================================================
-- Business Scenario: Multi-vendor e-commerce marketplace.
-- Vendors register on the platform and list products.
-- Customers place orders, and each order can contain multiple items.
-- The platform tracks vendor performance, product categories,
-- and order history for analytics.
-- =====================================================================

-- Enable foreign key enforcement for SQLite
PRAGMA foreign_keys = ON;

-- =====================================================================
-- TABLE 1: Vendors
-- Stores seller/vendor information.
-- =====================================================================
CREATE TABLE IF NOT EXISTS vendors (
    vendor_id       INTEGER PRIMARY KEY AUTOINCREMENT,
    vendor_name     TEXT    NOT NULL,
    email           TEXT    NOT NULL UNIQUE,
    phone           TEXT,
    country         TEXT    NOT NULL DEFAULT 'Rwanda',
    city            TEXT,
    join_date       DATE    NOT NULL,
    account_status  TEXT    NOT NULL DEFAULT 'active'
                          CHECK (account_status IN ('active','suspended','inactive')),
    tier            TEXT    NOT NULL DEFAULT 'standard'
                          CHECK (tier IN ('basic','standard','premium','enterprise')),
    shipping_fee    REAL    NOT NULL DEFAULT 5.0,
    commission_rate REAL    NOT NULL DEFAULT 0.10,
    total_products  INTEGER DEFAULT 0,
    rating          REAL    DEFAULT 0.0 CHECK (rating >= 0 AND rating <= 5)
);

-- =====================================================================
-- TABLE 2: Products
-- Items listed for sale by vendors. Includes categorization.
-- =====================================================================
CREATE TABLE IF NOT EXISTS products (
    product_id      INTEGER PRIMARY KEY AUTOINCREMENT,
    vendor_id       INTEGER NOT NULL,
    product_name    TEXT    NOT NULL,
    category        TEXT    NOT NULL,
    subcategory     TEXT,
    unit_price      REAL    NOT NULL CHECK (unit_price > 0),
    stock_quantity  INTEGER NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0),
    listed_date     DATE    NOT NULL,
    product_status  TEXT    NOT NULL DEFAULT 'active'
                          CHECK (product_status IN ('active','discontinued','out_of_stock')),
    weight_kg       REAL,
    rating          REAL    DEFAULT 0.0 CHECK (rating >= 0 AND rating <= 5),
    FOREIGN KEY (vendor_id) REFERENCES vendors(vendor_id)
);

-- =====================================================================
-- TABLE 3: Orders (order headers)
-- Each order represents a customer purchase from a vendor.
-- =====================================================================
CREATE TABLE IF NOT EXISTS orders (
    order_id        INTEGER PRIMARY KEY AUTOINCREMENT,
    product_id      INTEGER NOT NULL,
    vendor_id       INTEGER NOT NULL,
    customer_name   TEXT    NOT NULL,
    customer_email  TEXT,
    quantity        INTEGER NOT NULL CHECK (quantity > 0),
    unit_price_paid REAL    NOT NULL CHECK (unit_price_paid > 0),
    order_date      DATE    NOT NULL,
    order_status    TEXT    NOT NULL DEFAULT 'pending'
                          CHECK (order_status IN ('pending','shipped','delivered','cancelled','returned')),
    payment_method  TEXT    NOT NULL DEFAULT 'credit_card'
                          CHECK (payment_method IN ('credit_card','mobile_money','bank_transfer','cash_on_delivery')),
    shipping_city   TEXT,
    shipping_fee    REAL    DEFAULT 0.0,
    discount_applied REAL   DEFAULT 0.0 CHECK (discount_applied >= 0),
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    FOREIGN KEY (vendor_id)  REFERENCES vendors(vendor_id)
);

-- Index for performance on common query patterns
CREATE INDEX idx_products_vendor   ON products(vendor_id);
CREATE INDEX idx_products_category ON products(category);
CREATE INDEX idx_orders_vendor     ON orders(vendor_id);
CREATE INDEX idx_orders_product    ON orders(product_id);
CREATE INDEX idx_orders_date       ON orders(order_date);
CREATE INDEX idx_orders_status     ON orders(order_status);

-- =====================================================================
-- SAMPLE DATA: Vendors (20 rows)
-- =====================================================================
INSERT INTO vendors (vendor_name, email, phone, country, city, join_date, account_status, tier, shipping_fee, commission_rate, total_products, rating) VALUES
('Kigali Tech Hub',       'info@kigalitech.rw',     '+250788100001', 'Rwanda', 'Kigali',     '2023-01-15', 'active',    'premium',   2.50, 0.08, 45, 4.7),
('Rwandan Crafts Co-op',  'sales@rwandancrafts.rw', '+250788100002', 'Rwanda', 'Kigali',     '2023-03-20', 'active',    'standard',  3.00, 0.10, 28, 4.5),
('Lake Kivu Fresh',       'order@lakekivufresh.rw', '+250788100003', 'Rwanda', 'Rubavu',     '2023-02-10', 'active',    'standard',  4.00, 0.10, 18, 4.3),
('East African Styles',   'hello@eastafrican.rw',   '+250788100004', 'Rwanda', 'Kigali',     '2023-05-05', 'active',    'premium',   2.00, 0.07, 52, 4.8),
('Mountain Tea Exports',  'tea@mountaintea.rw',     '+250788100005', 'Rwanda', 'Musanze',    '2023-04-01', 'active',    'enterprise',1.50, 0.06, 15, 4.9),
('Rwanda Eco Build',      'info@rwandaecobuild.rw','+250788100006', 'Rwanda', 'Kigali',     '2023-06-12', 'active',    'standard',  5.00, 0.10, 22, 4.2),
('Nyamirambo Fashion',    'style@nyamirambo.rw',    '+250788100007', 'Rwanda', 'Kigali',     '2023-07-18', 'active',    'basic',     3.50, 0.12, 12, 4.0),
('Volcano Souvenirs',     'gifts@volcanosouv.rw',   '+250788100008', 'Rwanda', 'Musanze',    '2023-08-01', 'active',    'basic',     4.50, 0.12, 10, 3.8),
('Akagera Natural Goods', 'nature@akagera.rw',      '+250788100009', 'Rwanda', 'Kayonza',    '2023-09-10', 'suspended', 'standard',  6.00, 0.10, 8,  3.5),
('Kigali Electronics',    'shop@kigalielec.rw',     '+250788100010', 'Rwanda', 'Kigali',     '2023-10-01', 'active',    'premium',   2.00, 0.08, 60, 4.6),
('Rusizi Agro Products',  'farm@rusiziagro.rw',     '+250788100011', 'Rwanda', 'Rusizi',     '2024-01-05', 'active',    'standard',  3.50, 0.10, 20, 4.1),
('Kigali Books & Media',  'books@kigalibooks.rw',   '+250788100012', 'Rwanda', 'Kigali',     '2024-02-14', 'active',    'basic',     2.50, 0.12, 35, 4.4),
('Ubumwe Household Goods','info@ubumwe.rw',         '+250788100013', 'Rwanda', 'Kigali',     '2024-03-01', 'active',    'standard',  4.00, 0.10, 16, 4.0),
('Gisenyi Beauty Supply', 'beauty@gisenyi.rw',      '+250788100014', 'Rwanda', 'Rubavu',     '2024-03-20', 'active',    'basic',     3.00, 0.12, 14, 3.9),
('Kigali Fresh Produce',  'fresh@kigalifresh.rw',   '+250788100015', 'Rwanda', 'Kigali',     '2024-04-10', 'active',    'standard',  5.00, 0.10, 25, 4.2),
('Rwanda Art Gallery',    'art@rwandaart.rw',       '+250788100016', 'Rwanda', 'Kigali',     '2024-05-01', 'active',    'basic',     3.00, 0.12, 9,  4.3),
('Tech Solutions Ltd',    'info@techsolutions.rw',  '+250788100017', 'Rwanda', 'Kigali',     '2024-05-15', 'inactive',  'standard',  2.50, 0.10, 30, 4.1),
('Handmade Rwanda',       'craft@handmade.rw',      '+250788100018', 'Rwanda', 'Huye',       '2024-06-01', 'active',    'standard',  3.00, 0.10, 11, 4.6),
('Kivu Coffee Roasters',  'coffee@kivucoffee.rw',   '+250788100019', 'Rwanda', 'Rubavu',     '2024-06-20', 'active',    'premium',   1.50, 0.07, 7,  4.8),
('Kigali Pet Supplies',   'pets@kigalipets.rw',     '+250788100020', 'Rwanda', 'Kigali',     '2024-07-01', 'active',    'basic',     4.00, 0.12, 13, 3.7);

-- =====================================================================
-- SAMPLE DATA: Products (25 rows across various categories)
-- =====================================================================
INSERT INTO products (vendor_id, product_name, category, subcategory, unit_price, stock_quantity, listed_date, product_status, weight_kg, rating) VALUES
(1, 'HP Laptop 15.6"',       'Electronics', 'Computers',     450000, 12, '2023-02-01', 'active', 2.5, 4.5),
(1, 'Logitech Mouse',        'Electronics', 'Accessories',    15000, 30, '2023-02-10', 'active', 0.2, 4.3),
(2, 'Agaseke Basket Large',  'Handicrafts', 'Baskets',        35000, 20, '2023-04-01', 'active', 0.8, 4.7),
(2, 'Cow Horn Jewelry Set',  'Handicrafts', 'Jewelry',        25000, 15, '2023-04-05', 'active', 0.3, 4.4),
(3, 'Fresh Tilapia (1kg)',   'Food',       'Fish',            5000,  50, '2023-02-20', 'active', 1.0, 4.2),
(3, 'Lake Kivu Sambaza',     'Food',       'Fish',            3500,  40, '2023-03-01', 'active', 0.5, 4.1),
(4, 'Kitenge Dress - Modern','Fashion',    'Women',           45000, 25, '2023-05-15', 'active', 0.4, 4.8),
(4, 'Dashiki Shirt',         'Fashion',    'Men',             22000, 40, '2023-05-20', 'active', 0.3, 4.6),
(5, 'Premium Green Tea (250g)','Food',     'Tea',             8000,  100,'2023-04-10', 'active', 0.3, 4.9),
(5, 'Black Tea Collection',  'Food',       'Tea',            12000, 60, '2023-04-15', 'active', 0.4, 4.8),
(6, 'Eco-friendly Bricks',   'Building',   'Materials',       1200,  500,'2023-07-01', 'active', 3.0, 4.0),
(6, 'Bamboo Flooring (sqm)', 'Building',   'Flooring',        25000, 80, '2023-07-10', 'active', 8.0, 4.3),
(7, 'Traditional Umushanana', 'Fashion',   'Women',           55000, 10, '2023-08-01', 'active', 0.6, 4.2),
(8, 'Gorilla Figurine',      'Handicrafts','Souvenirs',       12000, 30, '2023-08-15', 'active', 0.2, 3.9),
(9, 'Natural Honey (500ml)',  'Food',      'Honey',           7000,  20, '2023-09-20', 'discontinued', 0.7, 3.6),
(10,'Smartphone X200',       'Electronics','Phones',          350000, 15, '2023-10-15', 'active', 0.3, 4.7),
(10,'Bluetooth Speaker',     'Electronics','Audio',           55000, 25, '2023-11-01', 'active', 0.8, 4.5),
(11,'Organic Maize Flour',   'Food',       'Grains',          3000,  80, '2024-01-10', 'active', 2.0, 4.1),
(12,'English Dictionary',    'Books',      'Reference',        8000, 40, '2024-02-20', 'active', 1.2, 4.5),
(12,'Children Storybook Set','Books',      'Children',         15000, 25, '2024-03-01', 'active', 0.9, 4.3),
(15,'Banana Bunch (1kg)',    'Food',       'Fruits',           2000,  100,'2024-04-15', 'active', 1.0, 4.0),
(16,'Oil Painting - Landscape','Art',      'Paintings',        85000, 5,  '2024-05-10', 'active', 2.0, 4.6),
(18,'Handwoven Table Mat',   'Handicrafts','Textiles',         8500,  30, '2024-06-10', 'active', 0.3, 4.5),
(19,'Arabica Coffee 1kg',    'Food',       'Coffee',           15000, 50, '2024-07-01', 'active', 1.0, 4.9),
(20,'Dog Food Premium (5kg)','Pet Supplies','Food',            32000, 20, '2024-07-15', 'active', 5.0, 3.8);

-- =====================================================================
-- SAMPLE DATA: Orders (35 rows — rich enough for aggregate analysis)
-- =====================================================================
INSERT INTO orders (product_id, vendor_id, customer_name, customer_email, quantity, unit_price_paid, order_date, order_status, payment_method, shipping_city, shipping_fee, discount_applied) VALUES
(1,  1,  'Alice Mukamana',  'alice@example.com',    1, 450000, '2024-01-10', 'delivered', 'credit_card',    'Kigali',   2.50, 0),
(2,  1,  'Bob Habimana',    'bob@example.com',      2, 15000,  '2024-01-12', 'delivered', 'mobile_money',   'Kigali',   2.50, 1000),
(3,  2,  'Claire Uwimana',  'claire@example.com',   1, 35000,  '2024-01-15', 'delivered', 'credit_card',    'Kigali',   3.00, 0),
(4,  2,  'David Mugisha',   'david@example.com',    1, 25000,  '2024-01-20', 'delivered', 'mobile_money',   'Musanze',  3.00, 0),
(5,  3,  'Eve Uwase',       'eve@example.com',      3, 5000,   '2024-01-25', 'delivered', 'cash_on_delivery','Rubavu',  4.00, 0),
(7,  4,  'Frank Niyonzima', 'frank@example.com',    2, 45000,  '2024-02-01', 'delivered', 'credit_card',    'Kigali',   2.00, 2000),
(8,  4,  'Grace Uwimbabazi','grace@example.com',    1, 22000,  '2024-02-05', 'delivered', 'mobile_money',   'Kigali',   2.00, 0),
(9,  5,  'Henry Nkusi',     'henry@example.com',    5, 8000,   '2024-02-10', 'delivered', 'bank_transfer',  'Musanze',  1.50, 2000),
(10, 5,  'Irene Nyiraneza', 'irene@example.com',    3, 12000,  '2024-02-15', 'delivered', 'credit_card',    'Kigali',   1.50, 1000),
(11, 6,  'Jean Pierre',     'jp@example.com',       100,1200,  '2024-02-20', 'delivered', 'cash_on_delivery','Kigali',  5.00, 0),
(12, 6,  'Kevin Kagame',    'kevin@example.com',    10, 25000,  '2024-03-01', 'delivered', 'bank_transfer',  'Kigali',   5.00, 5000),
(13, 7,  'Liliane Uwimana', 'lili@example.com',     1, 55000,  '2024-03-05', 'delivered', 'mobile_money',   'Kigali',   3.50, 0),
(14, 8,  'Michelle Tuyisabe','michelle@example.com',2, 12000,  '2024-03-10', 'delivered', 'credit_card',    'Musanze',  4.50, 0),
(15, 9,  'Nathan Munyaneza','nathan@example.com',   3, 7000,   '2024-03-15', 'cancelled', 'mobile_money',   'Kayonza',  6.00, 500),
(16, 10, 'Olivia Uzamukunda','olivia@example.com',  1, 350000, '2024-03-20', 'delivered', 'credit_card',    'Kigali',   2.00, 0),
(17, 10, 'Patrick Karera',  'patrick@example.com',  2, 55000,  '2024-03-25', 'delivered', 'mobile_money',   'Kigali',   2.00, 3000),
(18, 11, 'Queen Niyitegeka','queen@example.com',    10, 3000,  '2024-04-01', 'delivered', 'cash_on_delivery','Rusizi',  3.50, 0),
(19, 12, 'Robert Byiringiro','robert@example.com',   1, 8000,   '2024-04-05', 'delivered', 'credit_card',    'Kigali',   2.50, 0),
(20, 12, 'Sandrine Nyiraneza','sandrine@example.com',2, 15000,  '2024-04-10', 'delivered', 'mobile_money',   'Kigali',   2.50, 1000),
(21, 15, 'Thierry Hakizimana','thierry@example.com', 6, 2000,   '2024-04-15', 'delivered', 'cash_on_delivery','Kigali',  5.00, 0),
(22, 16, 'Uwimana Alice',   'uwimana@example.com',  1, 85000,  '2024-04-20', 'delivered', 'bank_transfer',  'Kigali',   3.00, 0),
(23, 18, 'Valence Habimana','valence@example.com',  4, 8500,   '2024-04-25', 'delivered', 'mobile_money',   'Huye',     3.00, 2000),
(24, 19, 'Willy Nshimiyimana','willy@example.com',  3, 15000,  '2024-05-01', 'delivered', 'credit_card',    'Rubavu',   1.50, 3000),
(25, 20, 'Xavier Mugabo',   'xavier@example.com',   1, 32000,  '2024-05-05', 'shipped',   'credit_card',    'Kigali',   4.00, 0),
(1,  1,  'Yvonne Ishimwe',  'yvonne@example.com',   1, 450000, '2024-05-10', 'shipped',   'mobile_money',   'Kigali',   2.50, 10000),
(3,  2,  'Zoe Mukankubito', 'zoe@example.com',      2, 35000,  '2024-05-15', 'pending',   'credit_card',    'Kigali',   3.00, 0),
(5,  3,  'Alice Mukamana',  'alice@example.com',    2, 5000,   '2024-05-20', 'pending',   'mobile_money',   'Rubavu',   4.00, 0),
(7,  4,  'Bob Habimana',    'bob@example.com',      1, 45000,  '2024-05-25', 'delivered', 'credit_card',    'Kigali',   2.00, 0),
(9,  5,  'Claire Uwimana',  'claire@example.com',   2, 8000,   '2024-06-01', 'delivered', 'bank_transfer',  'Musanze',  1.50, 0),
(11, 6,  'David Mugisha',   'david@example.com',    50, 1200,  '2024-06-05', 'returned',  'cash_on_delivery','Kigali', 5.00, 0),
(16, 10, 'Eve Uwase',       'eve@example.com',      1, 350000, '2024-06-10', 'shipped',   'credit_card',    'Kigali',   2.00, 0),
(18, 11, 'Frank Niyonzima', 'frank@example.com',    20, 3000,  '2024-06-15', 'delivered', 'bank_transfer',  'Rusizi',   3.50, 2000),
(21, 15, 'Grace Uwimbabazi','grace@example.com',    12, 2000,  '2024-06-20', 'shipped',   'mobile_money',   'Kigali',   5.00, 0),
(24, 19, 'Henry Nkusi',     'henry@example.com',    5, 15000,  '2024-06-25', 'pending',   'credit_card',    'Rubavu',   1.50, 5000),
(22, 16, 'Irene Nyiraneza', 'irene@example.com',    1, 85000,  '2024-06-28', 'delivered', 'mobile_money',   'Kigali',   3.00, 0);
