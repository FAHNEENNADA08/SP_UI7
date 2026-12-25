import os
import re
import json
import pyotp
from config import Config
from db import ensure_database_and_schema, db_session, get_connection
from services.auth_service import hash_secret, generate_recovery_codes
from services.excel_service import _ensure_workbook
from services.inventory_service import sync_all_low_stock_alerts
from seed_data import PRODUCT_OVERRIDES, discover_product_images

DEFAULT_DIMENSIONS = {
    "Home & Wall Decor": (160.0, 140.0, 45.0, 185.0),
    "Keychains & Tags": (58.0, 32.0, 6.0, 18.0),
    "Organizers & Trays": (180.0, 130.0, 55.0, 210.0),
    "Reading & Stationery": (145.0, 45.0, 4.0, 24.0),
    "Tech & PC Accessories": (120.0, 95.0, 65.0, 145.0),
    "Miscellaneous & Custom Tools": (140.0, 75.0, 18.0, 95.0),
}

DEFAULT_FEATURES = {
    "Home & Wall Decor": [
        "0.12mm ultra-fine layer precision",
        "Rich studio-grade matte & silk finish",
        "Hand-inspected in our Mumbai workshop",
        "Ready to display or gift",
    ],
    "Keychains & Tags": [
        "High-contrast crisp 3D relief",
        "Durable everyday-carry filament",
        "Includes rust-resistant keyring hardware",
        "Custom colourways from live filament stock",
    ],
    "Organizers & Trays": [
        "Modular desk & vanity architecture",
        "Smooth bevelled interior compartments",
        "Sturdy weighted base geometry",
        "Precision-calibrated fit tolerances",
    ],
    "Reading & Stationery": [
        "Feather-thin page-friendly profile",
        "Flex-resilient PETG & PLA blends",
        "Clean botanical & architectural cuts",
        "Ideal gift for avid readers",
    ],
    "Tech & PC Accessories": [
        "Heat-tolerant PETG & reinforced PLA+",
        "Engineered structural rigidity",
        "Clean cable & airflow clearances",
        "Tailored for modern desk & PC setups",
    ],
    "Miscellaneous & Custom Tools": [
        "Calibrated dimensional accuracy",
        "Workshop-grade rigid polymer build",
        "Crisp embossed metric markings",
        "Customisable CAD dimensions on request",
    ],
}

NAME_CUSTOM_SKUS = {
    "HWD-ALD-001", "HWD-DNP-001", "HWD-LBX-001", "HWD-LTH-001", "HWD-NWD-001", "HWD-PLP-001",
    "KCT-FLK-001", "KCT-NFC-001", "KCT-PRK-001", "KCT-PRK-002", "KCT-PUF-001", "KCT-QRT-001",
    "MCT-MDL-001", "TPC-IEM-001",
}


def slugify_text(text: str) -> str:
    s = re.sub(r"[^a-z0-9]+", "-", (text or "").lower()).strip("-")
    return s or "product"


def generate_unique_slug(cur, desired_text: str, exclude_product_id: int | None = None) -> str:
    base = slugify_text(desired_text)[:170]
    candidate = base
    suffix = 2
    while True:
        if exclude_product_id is not None:
            cur.execute("SELECT id FROM products WHERE slug = %s AND id != %s", (candidate, exclude_product_id))
        else:
            cur.execute("SELECT id FROM products WHERE slug = %s", (candidate,))
        if cur.fetchone() is None:
            return candidate
        candidate = f"{base}-{suffix}"
        suffix += 1


def _try_restore_backup_if_fresh() -> bool:
    backup_sql = os.path.join(Config.BASE_DIR, "shadowz_print_backup.sql")
    if not os.path.exists(backup_sql):
        return False

    conn = get_connection(include_db=False)
    try:
        with conn.cursor() as cur:
            cur.execute(
                f"CREATE DATABASE IF NOT EXISTS `{Config.MYSQL_DATABASE}` "
                "CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci"
            )
            cur.execute(
                "SELECT COUNT(*) AS cnt FROM information_schema.tables WHERE table_schema = %s AND table_name = 'admins'",
                (Config.MYSQL_DATABASE,),
            )
            has_tables = cur.fetchone()["cnt"] > 0
            if has_tables:
                cur.execute(f"SELECT COUNT(*) AS cnt FROM `{Config.MYSQL_DATABASE}`.admins")
                if cur.fetchone()["cnt"] > 0:
                    return False
        conn.commit()
    finally:
        conn.close()

    with open(backup_sql, "r", encoding="utf-8") as f:
        sql_blob = f.read()

    conn = get_connection(include_db=True)
    try:
        with conn.cursor() as cur:
            cur.execute("SET FOREIGN_KEY_CHECKS=0")
            buf = []
            for line in sql_blob.splitlines():
                s = line.strip()
                if not s or s.startswith("--") or s.startswith("/*"):
                    continue
                buf.append(line)
                if s.endswith(";"):
                    stmt = "\n".join(buf).strip().rstrip(";")
                    buf.clear()
                    if stmt:
                        cur.execute(stmt)
            cur.execute("SET FOREIGN_KEY_CHECKS=1")
        conn.commit()
        print("Restored shadowz_print database from shadowz_print_backup.sql")
        return True
    finally:
        conn.close()


def seed_mysql():
    if _try_restore_backup_if_fresh():
        os.makedirs(Config.INVOICES_DIR, exist_ok=True)
        _ensure_workbook()
        return
    ensure_database_and_schema()
    os.makedirs(Config.INVOICES_DIR, exist_ok=True)
    _ensure_workbook()

    with db_session() as conn:
        with conn.cursor() as cur:
            cur.execute(
                """
                CREATE TABLE IF NOT EXISTS product_slug_redirects (
                    old_slug VARCHAR(200) PRIMARY KEY,
                    product_id INT NOT NULL,
                    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                    CONSTRAINT fk_slug_redir_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
                ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
                """
            )

            # Safe slug migration for existing products
            cur.execute("SHOW COLUMNS FROM products LIKE 'slug'")
            if cur.fetchone() is None:
                cur.execute("ALTER TABLE products ADD COLUMN slug VARCHAR(200) NULL AFTER sku")
                cur.execute("SELECT id, name FROM products ORDER BY id ASC")
                for pr in cur.fetchall():
                    uniq = generate_unique_slug(cur, pr["name"], exclude_product_id=pr["id"])
                    cur.execute("UPDATE products SET slug = %s WHERE id = %s", (uniq, pr["id"]))
                cur.execute("ALTER TABLE products MODIFY COLUMN slug VARCHAR(200) NOT NULL")
                cur.execute("ALTER TABLE products ADD UNIQUE KEY uq_products_slug (slug)")
            cur.execute("SHOW COLUMNS FROM customers LIKE 'phone_verified'")
            if cur.fetchone() is None:
                cur.execute("ALTER TABLE customers ADD COLUMN phone_verified TINYINT(1) NOT NULL DEFAULT 0 AFTER email_verified")
            for col_name, col_def in [
                ("city", "VARCHAR(100) DEFAULT '' AFTER address"),
                ("state", "VARCHAR(100) DEFAULT '' AFTER city"),
                ("pincode", "VARCHAR(20) DEFAULT '' AFTER state"),
            ]:
                cur.execute(f"SHOW COLUMNS FROM customers LIKE '{col_name}'")
                if cur.fetchone() is None:
                    cur.execute(f"ALTER TABLE customers ADD COLUMN {col_name} {col_def}")
            # Allow NULL email for walk-in / manual-invoice customers without email (non-null emails stay UNIQUE)
            cur.execute("SHOW COLUMNS FROM customers LIKE 'email'")
            email_col = cur.fetchone()
            if email_col and str(email_col.get("Null") or "").upper() == "NO":
                cur.execute("ALTER TABLE customers MODIFY COLUMN email VARCHAR(160) NULL")
            cur.execute("UPDATE customers SET email = NULL WHERE email = ''")
            for idx_name, idx_cols in [
                ("idx_customers_phone", "phone"),
                ("idx_customers_name", "name"),
            ]:
                cur.execute("SHOW INDEX FROM customers WHERE Key_name = %s", (idx_name,))
                if cur.fetchone() is None:
                    cur.execute(f"CREATE INDEX {idx_name} ON customers ({idx_cols})")

            for col_name, col_def in [
                ("payment_expires_at", "DATETIME NULL AFTER payment_status"),
                ("payment_verification_status", "VARCHAR(32) NOT NULL DEFAULT 'Pending Verification' AFTER payment_expires_at"),
                ("payment_verified_at", "DATETIME NULL AFTER payment_verification_status"),
                ("payment_admin_note", "VARCHAR(255) DEFAULT '' AFTER payment_verified_at"),
                ("stock_deducted", "TINYINT(1) NOT NULL DEFAULT 1 AFTER order_status"),
                ("stock_restored", "TINYINT(1) NOT NULL DEFAULT 0 AFTER stock_deducted"),
                ("filament_restored", "TINYINT(1) NOT NULL DEFAULT 0 AFTER filament_recorded"),
            ]:
                cur.execute(f"SHOW COLUMNS FROM orders LIKE '{col_name}'")
                if cur.fetchone() is None:
                    cur.execute(f"ALTER TABLE orders ADD COLUMN {col_name} {col_def}")

            for col_name, col_def in [
                ("order_no", "VARCHAR(40) DEFAULT '' AFTER order_id"),
                ("discount_total", "DECIMAL(10, 2) NOT NULL DEFAULT 0.00 AFTER subtotal"),
            ]:
                cur.execute(f"SHOW COLUMNS FROM invoices LIKE '{col_name}'")
                if cur.fetchone() is None:
                    cur.execute(f"ALTER TABLE invoices ADD COLUMN {col_name} {col_def}")
            cur.execute(
                """
                UPDATE invoices i
                JOIN orders o ON o.id = i.order_id
                SET i.order_no = o.order_no
                WHERE i.order_id IS NOT NULL AND (i.order_no IS NULL OR i.order_no = '')
                """
            )

            cur.execute(
                """
                CREATE TABLE IF NOT EXISTS inventory_logs (
                    id INT AUTO_INCREMENT PRIMARY KEY,
                    product_id INT NOT NULL,
                    sku VARCHAR(40) NOT NULL,
                    product_name VARCHAR(180) NOT NULL,
                    order_id INT NULL,
                    order_no VARCHAR(40) DEFAULT '',
                    change_type VARCHAR(32) NOT NULL,
                    qty_change INT NOT NULL,
                    stock_after INT NOT NULL,
                    reason VARCHAR(255) DEFAULT '',
                    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                    CONSTRAINT fk_inv_log_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
                    CONSTRAINT fk_inv_log_order FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE SET NULL,
                    INDEX idx_inv_log_created (created_at)
                ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
                """
            )

            cur.execute(
                """
                CREATE TABLE IF NOT EXISTS inventory_alerts (
                    id INT AUTO_INCREMENT PRIMARY KEY,
                    product_id INT NOT NULL,
                    sku VARCHAR(40) NOT NULL,
                    product_name VARCHAR(180) NOT NULL,
                    stock_qty INT NOT NULL DEFAULT 0,
                    threshold INT NOT NULL DEFAULT 3,
                    status VARCHAR(20) NOT NULL DEFAULT 'active',
                    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                    resolved_at DATETIME NULL,
                    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                    CONSTRAINT fk_inv_alert_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
                    INDEX idx_inv_alert_prod_status (product_id, status),
                    INDEX idx_inv_alert_status_created (status, created_at)
                ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
                """
            )

            cur.execute(
                """
                CREATE TABLE IF NOT EXISTS custom_request_images (
                    id INT AUTO_INCREMENT PRIMARY KEY,
                    request_id INT NOT NULL,
                    image_url VARCHAR(500) NOT NULL,
                    original_filename VARCHAR(255) DEFAULT '',
                    file_size_bytes INT NOT NULL DEFAULT 0,
                    sort_order INT NOT NULL DEFAULT 1,
                    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                    CONSTRAINT fk_cri_request FOREIGN KEY (request_id) REFERENCES custom_size_requests(id) ON DELETE CASCADE,
                    INDEX idx_cri_request (request_id, sort_order)
                ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
                """
            )

            # Safe non-destructive migration for custom_size_requests (Other / new product ideas, optional dimensions, quantity)
            cur.execute("SHOW COLUMNS FROM custom_size_requests LIKE 'product_id'")
            csr_pid_col = cur.fetchone()
            if csr_pid_col and str(csr_pid_col.get("Null") or "").upper() == "NO":
                cur.execute("ALTER TABLE custom_size_requests MODIFY COLUMN product_id INT NULL")
            for dim_col in ("req_x_mm", "req_y_mm", "req_z_mm"):
                cur.execute(f"SHOW COLUMNS FROM custom_size_requests LIKE '{dim_col}'")
                dc = cur.fetchone()
                if dc and str(dc.get("Null") or "").upper() == "NO":
                    cur.execute(f"ALTER TABLE custom_size_requests MODIFY COLUMN {dim_col} DECIMAL(8, 2) NULL")
            for col_name, col_def in [
                ("is_custom_product", "TINYINT(1) NOT NULL DEFAULT 0 AFTER product_id"),
                ("requested_product_name", "VARCHAR(200) NOT NULL DEFAULT '' AFTER is_custom_product"),
                ("product_description", "TEXT DEFAULT NULL AFTER requested_product_name"),
                ("dimensions_assistance_required", "TINYINT(1) NOT NULL DEFAULT 0 AFTER req_z_mm"),
                ("quantity", "INT NOT NULL DEFAULT 1 AFTER dimensions_assistance_required"),
            ]:
                cur.execute(f"SHOW COLUMNS FROM custom_size_requests LIKE '{col_name}'")
                if cur.fetchone() is None:
                    cur.execute(f"ALTER TABLE custom_size_requests ADD COLUMN {col_name} {col_def}")
            # Backfill requested_product_name on any existing rows linked to a catalogue product if empty
            cur.execute(
                """
                UPDATE custom_size_requests r
                JOIN products p ON p.id = r.product_id
                SET r.requested_product_name = p.name
                WHERE r.product_id IS NOT NULL AND (r.requested_product_name IS NULL OR r.requested_product_name = '')
                """
            )

            cur.execute(
                """
                CREATE TABLE IF NOT EXISTS wishlists (
                    id INT AUTO_INCREMENT PRIMARY KEY,
                    customer_id INT NOT NULL,
                    product_id INT NOT NULL,
                    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                    UNIQUE KEY uq_wishlist_cust_prod (customer_id, product_id),
                    CONSTRAINT fk_wish_customer FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE,
                    CONSTRAINT fk_wish_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
                ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
                """
            )
            cur.execute(
                """
                CREATE TABLE IF NOT EXISTS invoice_deliveries (
                    id INT AUTO_INCREMENT PRIMARY KEY,
                    invoice_id INT NOT NULL,
                    channel VARCHAR(24) NOT NULL,
                    recipient VARCHAR(180) NOT NULL,
                    status VARCHAR(24) NOT NULL,
                    error_message TEXT DEFAULT NULL,
                    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                    CONSTRAINT fk_inv_deliv_invoice FOREIGN KEY (invoice_id) REFERENCES invoices(id) ON DELETE CASCADE
                ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
                """
            )

            cur.execute(
                """
                CREATE TABLE IF NOT EXISTS customer_sessions (
                    token VARCHAR(128) PRIMARY KEY,
                    customer_id INT NOT NULL,
                    expires_at DATETIME NOT NULL,
                    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                    CONSTRAINT fk_cust_sess_customer FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE
                ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
                """
            )
            cur.execute(
                """
                CREATE TABLE IF NOT EXISTS customer_carts (
                    customer_id INT PRIMARY KEY,
                    items_json LONGTEXT NOT NULL,
                    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                    CONSTRAINT fk_cust_cart_customer FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE
                ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
                """
            )
            cur.execute(
                """
                CREATE TABLE IF NOT EXISTS product_reviews (
                    id INT AUTO_INCREMENT PRIMARY KEY,
                    product_id INT NULL,
                    customer_id INT NOT NULL,
                    order_id INT NOT NULL,
                    customer_name VARCHAR(140) NOT NULL,
                    rating TINYINT NOT NULL,
                    review_text TEXT NOT NULL,
                    is_approved TINYINT(1) NOT NULL DEFAULT 0,
                    allow_duplicate TINYINT(1) NOT NULL DEFAULT 0,
                    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                    CONSTRAINT fk_rev_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE SET NULL,
                    CONSTRAINT fk_rev_customer FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE,
                    CONSTRAINT fk_rev_order FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
                    INDEX idx_rev_approved (is_approved, created_at)
                ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
                """
            )

            cur.execute("SHOW COLUMNS FROM email_otps LIKE 'attempts'")
            if cur.fetchone() is None:
                cur.execute("ALTER TABLE email_otps ADD COLUMN attempts INT NOT NULL DEFAULT 0 AFTER verified")

            # Link any legacy custom size requests to matching customer_id non-destructively
            cur.execute(
                """
                UPDATE custom_size_requests r
                JOIN customers c ON LOWER(c.email) = LOWER(r.customer_email)
                SET r.customer_id = c.id
                WHERE r.customer_id IS NULL
                """
            )

            # 1. Seed Admin with Google Authenticator TOTP secret + recovery codes
            cur.execute("SELECT id, totp_secret FROM admins WHERE username = %s", (Config.ADMIN_DEFAULT_USERNAME,))
            admin_row = cur.fetchone()
            if not admin_row:
                totp_secret = pyotp.random_base32()
                plain_codes, hashed_codes = generate_recovery_codes(8)
                cur.execute(
                    """
                    INSERT INTO admins (username, password_hash, totp_secret, totp_enabled, recovery_codes_json)
                    VALUES (%s, %s, %s, 1, %s)
                    """,
                    (
                        Config.ADMIN_DEFAULT_USERNAME,
                        hash_secret(Config.ADMIN_DEFAULT_PASSWORD),
                        totp_secret,
                        json.dumps(hashed_codes),
                    ),
                )
                # Store initial setup metadata for one-time onboarding display in admin_2fa_setup.txt
                setup_note = os.path.join(Config.BASE_DIR, "ADMIN_2FA_SETUP.txt")
                with open(setup_note, "w", encoding="utf-8") as sf:
                    sf.write(
                        "SHADOWZ PRINT - ADMIN LOGIN & GOOGLE AUTHENTICATOR SETUP\n"
                        "======================================================\n"
                        f"Username: {Config.ADMIN_DEFAULT_USERNAME}\n"
                        f"Password: {Config.ADMIN_DEFAULT_PASSWORD}\n"
                        f"Google Authenticator Setup Key (TOTP Secret): {totp_secret}\n"
                        f"Provisioning URI: {pyotp.TOTP(totp_secret).provisioning_uri(name=Config.ADMIN_DEFAULT_USERNAME, issuer_name='Shadowz Print Admin')}\n\n"
                        "Single-Use Recovery Codes (keep safe):\n"
                        + "\n".join(f"  - {c}" for c in plain_codes)
                        + "\n"
                    )

            # 2. Seed Website Settings (business details, 7 social links, invoice seq)
            defaults = {
                "brand_name": "Shadowz Print",
                "tagline": "AFFORDABLE. PRECISION. QUALITY.",
                "website": "https://shadowzprint.in",
                "phone": "+91 81080 92224",
                "whatsapp": "918108092224",
                "email": "contact@shadowzprint.in",
                "address_line1": "SHREE RENGA NIWAS, AZAD NAGAR,",
                "address_line2": "OPP ROYAL PALACE HALL, MIRZA MANZIL,",
                "address_line3": "PAILIPADA, Trombay,",
                "address_line4": "Mumbai, Maharashtra, 400088",
                "gstin": "27BTNPG1882K1Z7",
                "bank_name": "Central Bank of India",
                "bank_ac": "4113315471",
                "bank_ifsc": "CBIN0282523",
                "bank_branch": "MUMBAI - MANKHURD",
                "upi_id": "202607prtxdlulxcxinpstqrsbrp@cbin",
                "upi_name": "Shadowz Print",
                "next_invoice_seq": "101",
                "default_gst_percent": "18",
                "social_instagram": "https://instagram.com/shadowzprint",
                "social_reddit": "https://reddit.com/user/shadowzprint",
                "social_youtube": "https://youtube.com/@shadowzprint",
                "social_x": "https://x.com/shadowzprint",
                "social_facebook": "https://facebook.com/shadowzprint",
                "social_linkedin": "https://linkedin.com/company/shadowzprint",
                "social_google_maps": "https://maps.google.com/?q=Trombay+Mumbai+400088",
                "smtp_host": Config.SMTP_HOST,
                "smtp_port": str(Config.SMTP_PORT),
                "smtp_user": Config.SMTP_USER,
                "smtp_password": Config.SMTP_PASSWORD,
                "smtp_from_name": Config.SMTP_FROM_NAME,
                "smtp_from_email": Config.SMTP_FROM_EMAIL,
                "require_phone_otp": "0",
                "google_place_id": "",
                "google_places_api_key": "",
                "google_review_url": "https://www.google.com/maps/place/Shadowz+Print/@19.0343654,72.9508323,17z",
            }
            for k, v in defaults.items():
                cur.execute(
                    "INSERT IGNORE INTO website_settings (setting_key, setting_value) VALUES (%s, %s)",
                    (k, v),
                )

            # 3. Seed Starter Filament Spools (Admin Filament Manager)
            cur.execute("SELECT COUNT(*) AS cnt FROM filaments")
            if cur.fetchone()["cnt"] == 0:
                starter_filaments = [
                    ("PLA+", "Midnight Navy", "#0D253F", 2000.0, 1),
                    ("PLA+", "Matte Obsidian Black", "#1C1F26", 3000.0, 1),
                    ("PLA+", "Pearl Ivory White", "#F4F1EA", 2500.0, 1),
                    ("Silk PLA", "Champagne Gold", "#C5A059", 1500.0, 1),
                    ("PETG", "Titanium Silver", "#94A3B8", 1800.0, 1),
                    ("PLA+", "Sakura Blush", "#E8B4BC", 1000.0, 1),
                    ("PETG", "Carbon Charcoal", "#2D3748", 1200.0, 1),
                    ("Silk PLA", "Emerald Jade", "#0F766E", 0.0, 0),
                ]
                for ftype, cname, hex_c, grams, avail in starter_filaments:
                    cur.execute(
                        """
                        INSERT INTO filaments (filament_type, colour_name, hex_code, total_grams, used_grams, remaining_grams, is_available)
                        VALUES (%s, %s, %s, %s, 0.00, %s, %s)
                        """,
                        (ftype, cname, hex_c, grams, grams, avail),
                    )
                    fid = cur.lastrowid
                    if grams > 0:
                        cur.execute(
                            """
                            INSERT INTO filament_logs (filament_id, change_type, grams, balance_after, note)
                            VALUES (%s, 'ADD', %s, %s, 'Initial studio spool inventory')
                            """,
                            (fid, grams, grams),
                        )

            # 4. Seed 51 Products & Product Images
            cur.execute("SELECT COUNT(*) AS cnt FROM products")
            if cur.fetchone()["cnt"] == 0:
                extracted_json = os.path.join(Config.BASE_DIR, "scripts", "extracted_catalog.json")
                with open(extracted_json, "r", encoding="utf-8") as f:
                    raw_catalog = json.load(f)

                for item in raw_catalog:
                    sku = item["sku"]
                    cat = item["category"]
                    meta = PRODUCT_OVERRIDES.get(sku, {})
                    sell = float(meta.get("price", 499))
                    mrp = round(sell * 1.2, -1) if sell >= 300 else round(sell + 60)
                    if mrp <= sell:
                        mrp = sell + 100
                    disc = round(((mrp - sell) / mrp) * 100, 1)
                    dx, dy, dz, wt = DEFAULT_DIMENSIONS.get(cat, (100.0, 80.0, 40.0, 80.0))
                    features = DEFAULT_FEATURES.get(cat, DEFAULT_FEATURES["Miscellaneous & Custom Tools"])
                    allow_name = 1 if sku in NAME_CUSTOM_SKUS else 0

                    slug = generate_unique_slug(cur, item["name"])
                    cur.execute(
                        """
                        INSERT INTO products (
                            sku, slug, name, category, description, features_json,
                            mrp, selling_price, discount_percent,
                            dim_x_mm, dim_y_mm, dim_z_mm, weight_grams,
                            allow_colour_custom, allow_name_custom, customisation_options_json,
                            stock_qty, in_stock, is_new_arrival, is_featured, is_active
                        ) VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,1,%s,%s,%s,1,%s,%s,1)
                        """,
                        (
                            sku,
                            slug,
                            item["name"],
                            cat,
                            meta.get("description", f"Precision 3D printed {item['name']} crafted by Shadowz Print."),
                            json.dumps(features),
                            mrp,
                            sell,
                            disc,
                            dx, dy, dz, wt,
                            allow_name,
                            json.dumps({"colour": True, "name": bool(allow_name), "custom_size_request": True}),
                            meta.get("stock", 15),
                            1 if meta.get("new_arrival") else 0,
                            1 if meta.get("featured") else 0,
                        ),
                    )
                    prod_id = cur.lastrowid
                    imgs = discover_product_images(sku, item.get("images", []))
                    for idx, img_url in enumerate(imgs, start=1):
                        cur.execute(
                            "INSERT INTO product_images (product_id, image_url, sort_order) VALUES (%s, %s, %s)",
                            (prod_id, img_url, idx),
                        )

            # 5. Seed Hero Slides
            cur.execute("SELECT COUNT(*) AS cnt FROM hero_slides")
            if cur.fetchone()["cnt"] == 0:
                slides = [
                    (
                        "Winter & Festive Collection",
                        "NEW ARRIVALS",
                        "Clean & Custom 3D Printed Products",
                        "Explore photo lamps, desk organisers, keychains, and useful accessories printed in your choice of live filament colours.",
                        "Explore Products",
                        "HWD-SFD-001",
                        "/static/media/products/HWD-SFD-001/img_01.webp",
                        "navy-atelier",
                        1,
                        1,
                    ),
                    (
                        "Personalised Gifts",
                        "CUSTOM EDITION",
                        "Custom Photo Lamps & Name Gifts",
                        "Add your custom name or favourite photos to glowing lamps and nameplates made carefully in our Mumbai studio.",
                        "Customise Yours",
                        "HWD-PLP-001",
                        "/static/media/products/HWD-PLP-001/img_01.webp",
                        "festive-gold",
                        1,
                        2,
                    ),
                    (
                        "Tech & Desk Setup",
                        "POPULAR PICKS",
                        "Strong PC & Desk Accessories",
                        "GPU support stands, modular desk trays, and custom-sized 3D prints made to your exact millimetre requirements.",
                        "Browse Tech Items",
                        "TPC-GPU-002",
                        "/static/media/products/TPC-GPU-002/img_01.webp",
                        "winter-frost",
                        1,
                        3,
                    ),
                ]
                cur.executemany(
                    """
                    INSERT INTO hero_slides (
                        season_tag, badge_text, title, subtitle, cta_text, linked_sku, image_url, theme, active, sort_order
                    ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
                    """,
                    slides,
                )

            # 6. Reconcile low-stock product alerts (< 3 available units)
            sync_all_low_stock_alerts(cur)


if __name__ == "__main__":
    seed_mysql()
    print("MySQL database shadowz_print seeded successfully!")
