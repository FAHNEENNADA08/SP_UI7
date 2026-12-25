import os
import json
import hashlib
import secrets
import sqlite3

ROOT = os.path.dirname(os.path.abspath(__file__))
DB_PATH = os.path.join(ROOT, "shadowz.db")
MEDIA_PRODUCTS_DIR = os.path.join(ROOT, "static", "media", "products")
EXTRACTED_JSON = os.path.join(ROOT, "scripts", "extracted_catalog.json")

# Curated pricing (INR, GST-inclusive retail price) and editorial metadata per SKU
PRODUCT_OVERRIDES = {
    # Home & Wall Decor
    "HWD-ALD-001": {
        "price": 699,
        "stock": 14,
        "customizable": True,
        "featured": False,
        "new_arrival": False,
        "material": "Matte Architectural PLA",
        "lead_time": "2–3 Days",
        "description": "Precision-extruded 3D geometric alphabet letters with modular internal organizer recesses. Ideal for luxury bookshelves, nursery monograms, and studio signage.",
    },
    "HWD-BWD-001": {
        "price": 849,
        "stock": 10,
        "customizable": False,
        "featured": True,
        "new_arrival": True,
        "material": "Satin Obsidian & Ivory PLA",
        "lead_time": "2–3 Days",
        "description": "Botanical silhouette wall sculpture depicting perched songbirds amidst delicate florals. Ultra-lightweight, gallery-ready matte finish with concealed mounting points.",
    },
    "HWD-DNP-001": {
        "price": 799,
        "stock": 18,
        "customizable": True,
        "featured": True,
        "new_arrival": True,
        "material": "Dual-Color Silk PLA",
        "lead_time": "2–4 Days",
        "description": "Optical illusion dual-perspective 3D nameplate revealing two distinct names depending on your viewing angle—an unforgettable luxury anniversary or desk centerpiece.",
    },
    "HWD-LBX-001": {
        "price": 1499,
        "stock": 8,
        "customizable": True,
        "featured": True,
        "new_arrival": True,
        "material": "Matte Black PLA + Warm LED Diffuser",
        "lead_time": "3–4 Days",
        "description": "Bespoke backlit LED nameplate light box engineered with seamless perimeter light diffusion and USB-C power. Custom crafted for studios, gaming setups, and executive desks.",
    },
    "HWD-LMP-001": {
        "price": 1699,
        "stock": 7,
        "customizable": False,
        "featured": True,
        "new_arrival": False,
        "material": "Pearl Translucent PETG & Matte Frame",
        "lead_time": "3–4 Days",
        "description": "Sculptural architectural table luminaire casting soft geometric warmth across your interior. Precision-printed lattice diffuser paired with a weighted minimalist base.",
    },
    "HWD-LTH-001": {
        "price": 1299,
        "stock": 12,
        "customizable": True,
        "featured": True,
        "new_arrival": True,
        "material": "Ivory Photopolymer-Grade PLA",
        "lead_time": "3–5 Days",
        "description": "High-resolution 0.12mm curved lithophane sculpture that transforms your cherished photograph into glowing porcelain-like depth when illuminated.",
    },
    "HWD-MFR-001": {
        "price": 549,
        "stock": 16,
        "customizable": False,
        "featured": False,
        "new_arrival": False,
        "material": "Baroque Champagne Gold / Ivory PLA",
        "lead_time": "2 Days",
        "description": "Ornate miniature baroque picture frame crafted with crisp relief detailing. Perfect for Polaroids, desk portraits, and heirloom curio displays.",
    },
    "HWD-NWD-001": {
        "price": 949,
        "stock": 15,
        "customizable": True,
        "featured": False,
        "new_arrival": True,
        "material": "Matte Navy / Brushed Gold PLA",
        "lead_time": "2–3 Days",
        "description": "Custom monogrammed initial & full-name wall relief sculpture with clean bevelled edges. Designed for luxury bedroom walls, studio backdrops, and gifting.",
    },
    "HWD-PLP-001": {
        "price": 2199,
        "stock": 6,
        "customizable": True,
        "featured": True,
        "new_arrival": True,
        "material": "Obsidian Frame + Ivory Lithophane Panels",
        "lead_time": "4–5 Days",
        "description": "Four-panel bespoke lithophane lantern personalized with up to four portraits. Hand-finished in our Mumbai atelier with warm LED core and seamless magnetic lid.",
    },
    "HWD-SFD-001": {
        "price": 499,
        "stock": 25,
        "customizable": False,
        "featured": True,
        "new_arrival": True,
        "material": "Frost Pearl & Silver Silk PLA",
        "lead_time": "1–2 Days",
        "description": "Curated winter collection of crystalline geometric snowflake ornaments. Razor-sharp symmetry in shimmering frost-pearl filament for festive trees and window displays.",
    },

    # Keychains & Tags
    "KCT-FLK-001": {
        "price": 249,
        "stock": 30,
        "customizable": True,
        "featured": False,
        "new_arrival": True,
        "material": "Multi-Color Matte & Silk PLA",
        "lead_time": "1–2 Days",
        "description": "Botanical embossed monogram keychain featuring delicate raised floral motifs across any letter A–Z, finished with premium gunmetal split-ring hardware.",
    },
    "KCT-HLM-001": {
        "price": 299,
        "stock": 20,
        "customizable": True,
        "featured": False,
        "new_arrival": False,
        "material": "Impact-Tough PETG",
        "lead_time": "1–2 Days",
        "description": "Miniature MX dirt bike helmet keyring with sculpted peak visor and aggressive vent geometry—crafted in durable PETG for riders and motorsport enthusiasts.",
    },
    "KCT-HLM-002": {
        "price": 299,
        "stock": 22,
        "customizable": True,
        "featured": False,
        "new_arrival": False,
        "material": "Glossy Dual-Tone PLA+",
        "lead_time": "1–2 Days",
        "description": "Precision-scaled classic full-face motorcycle helmet keychain with articulated visor styling and crisp racing contour lines.",
    },
    "KCT-HLM-003": {
        "price": 279,
        "stock": 18,
        "customizable": True,
        "featured": False,
        "new_arrival": False,
        "material": "Dual-Color Extruded PLA+",
        "lead_time": "1–2 Days",
        "description": "Sleek two-tone flat-profile helmet keyring engineered for pocket comfort and bold contrast detailing.",
    },
    "KCT-NFC-001": {
        "price": 449,
        "stock": 19,
        "customizable": True,
        "featured": True,
        "new_arrival": True,
        "material": "Matte Onyx PLA + Embedded NTAG215",
        "lead_time": "2 Days",
        "description": "Smart NFC-enabled luxury keychain housing an embedded contactless chip—tap any smartphone to share your portfolio, Instagram, Wi-Fi, or digital business card.",
    },
    "KCT-PRK-001": {
        "price": 299,
        "stock": 35,
        "customizable": True,
        "featured": False,
        "new_arrival": False,
        "material": "Heavy-Duty Multi-Color PLA+",
        "lead_time": "1–2 Days",
        "description": "Bold 3D sculptural block name keychain with raised typographic relief and custom dual-tone colorway.",
    },
    "KCT-PRK-002": {
        "price": 269,
        "stock": 32,
        "customizable": True,
        "featured": False,
        "new_arrival": False,
        "material": "Dual-Color Matte PLA",
        "lead_time": "1–2 Days",
        "description": "Refined two-layer personalized name tag in crisp contrasting tones, ideal for corporate gifting, luggage, and everyday carry.",
    },
    "KCT-PUF-001": {
        "price": 249,
        "stock": 28,
        "customizable": True,
        "featured": False,
        "new_arrival": True,
        "material": "Pastel Satin PLA",
        "lead_time": "1–2 Days",
        "description": "Sculpted soft-cushion 'puffer' style A–Z alphabet charm with smooth rounded surfaces and contemporary tactile aesthetic.",
    },
    "KCT-QRT-001": {
        "price": 349,
        "stock": 24,
        "customizable": True,
        "featured": True,
        "new_arrival": False,
        "material": "High-Contrast Matte PETG",
        "lead_time": "2 Days",
        "description": "Custom-encoded physical QR luggage & key tag printed in high-contrast weatherproof PETG—links instantly to contact details, lost-and-found info, or URLs.",
    },
    "KCT-WDK-001": {
        "price": 299,
        "stock": 25,
        "customizable": True,
        "featured": False,
        "new_arrival": False,
        "material": "Matte Slate & Accent PLA",
        "lead_time": "1–2 Days",
        "description": "Minimalist developer & engineer edition keychains featuring crisp tech badges and clean code-inspired iconography.",
    },

    # Miscellaneous & Custom Tools
    "MCT-MDL-001": {
        "price": 1499,
        "stock": 99,
        "customizable": True,
        "featured": True,
        "new_arrival": False,
        "material": "PLA / PETG / ABS / TPU (On Request)",
        "lead_time": "2–5 Days",
        "description": "Send us your STL/STEP/3MF CAD file or custom concept. Printed on calibrated CoreXY systems up to 0.08mm precision with full quality inspection and GST billing.",
    },
    "MCT-TOL-001": {
        "price": 449,
        "stock": 14,
        "customizable": False,
        "featured": False,
        "new_arrival": False,
        "material": "Carbon-Reinforced Matte PLA",
        "lead_time": "2 Days",
        "description": "Precision-graduated dual-scale sliding Vernier caliper tool printed with crisp embossed millimeter markings for workshops and makers.",
    },
    "MCT-TOL-002": {
        "price": 499,
        "stock": 11,
        "customizable": False,
        "featured": False,
        "new_arrival": False,
        "material": "Rigid Matte PETG",
        "lead_time": "2 Days",
        "description": "160mm × 230mm right-angle metric carpenter & maker square calibrated for true 90-degree alignment and layout marking.",
    },
    "MCT-TOL-003": {
        "price": 399,
        "stock": 16,
        "customizable": False,
        "featured": False,
        "new_arrival": False,
        "material": "Matte Navy & High-Vis PLA",
        "lead_time": "1–2 Days",
        "description": "Optical-alignment circle center finder gauge for woodturning, craft fabrication, and precision mechanical layout.",
    },
    "MCT-TOL-004": {
        "price": 429,
        "stock": 13,
        "customizable": False,
        "featured": False,
        "new_arrival": False,
        "material": "Rigid Engineering PETG",
        "lead_time": "1–2 Days",
        "description": "Medium-format circle center locator with integrated diameter indexing slots for rapid, repeatable workshop accuracy.",
    },
    "MCT-YRN-001": {
        "price": 899,
        "stock": 9,
        "customizable": False,
        "featured": False,
        "new_arrival": False,
        "material": "Smooth Low-Friction PETG",
        "lead_time": "2–3 Days",
        "description": "Silky geared mechanical yarn winder and dispenser engineered for effortless tension control without tangles.",
    },

    # Organizers & Trays
    "ORG-AOR-001": {
        "price": 999,
        "stock": 10,
        "customizable": True,
        "featured": True,
        "new_arrival": False,
        "material": "Matte Charcoal & Brass-Tone PLA",
        "lead_time": "2–3 Days",
        "description": "Architectural EDC valet & accessories tray featuring tailored recesses for timepieces, fountain pens, rings, and wireless earbuds.",
    },
    "ORG-DSK-001": {
        "price": 1199,
        "stock": 12,
        "customizable": False,
        "featured": True,
        "new_arrival": False,
        "material": "Matte Slate & Obsidian PETG",
        "lead_time": "2–3 Days",
        "description": "Precision Gridfinity-compatible project work tray with integrated fastener wells, driver slots, and magnetic-ready bases.",
    },
    "ORG-DSK-002": {
        "price": 799,
        "stock": 15,
        "customizable": False,
        "featured": False,
        "new_arrival": False,
        "material": "Warm Sand & Navy Matte PLA",
        "lead_time": "2 Days",
        "description": "Minimalist tiered desk organizer tailored for stationery, note pads, and daily studio essentials with clean architectural proportions.",
    },
    "ORG-GRD-001": {
        "price": 1399,
        "stock": 11,
        "customizable": True,
        "featured": True,
        "new_arrival": True,
        "material": "Modular Matte PETG",
        "lead_time": "2–4 Days",
        "description": "Custom-configured Gridfinity modular drawer & desktop organizer suite—built to your exact grid dimensions and tool layout.",
    },
    "ORG-TRB-001": {
        "price": 899,
        "stock": 14,
        "customizable": False,
        "featured": False,
        "new_arrival": False,
        "material": "Matte Textured PLA+",
        "lead_time": "2–3 Days",
        "description": "Precision-fit compartmentalized tray box with crisp interlocking walls for electronics components, jewelry, or stationery.",
    },
    "ORG-TRT-001": {
        "price": 599,
        "stock": 17,
        "customizable": False,
        "featured": False,
        "new_arrival": True,
        "material": "Pearl Ivory & Blush Matte PLA",
        "lead_time": "2 Days",
        "description": "Sculpted coquette ribbon-bow vanity trinket dish crafted with velvety matte walls for rings, bracelets, and heirloom keepsakes.",
    },
    "ORG-TRT-002": {
        "price": 649,
        "stock": 14,
        "customizable": False,
        "featured": True,
        "new_arrival": True,
        "material": "Sakura Blush & Cream PLA",
        "lead_time": "2 Days",
        "description": "Delicate cherry-blossom petal jewelry catchall tray with smooth organic contours and subtle layered depth.",
    },
    "ORG-TRT-003": {
        "price": 699,
        "stock": 13,
        "customizable": False,
        "featured": False,
        "new_arrival": False,
        "material": "Marble White & Sand PLA",
        "lead_time": "2 Days",
        "description": "Fluted coastal scallop & ammonite-inspired sculpted valet tray—doubles as a refined jewelry dish or artist palette.",
    },
    "ORG-TRT-004": {
        "price": 749,
        "stock": 12,
        "customizable": False,
        "featured": True,
        "new_arrival": False,
        "material": "Iridescent Pearl Silk PLA",
        "lead_time": "2–3 Days",
        "description": "Coastal clamshell vanity tray accented with a luminous pearl detail, elevating dresser styling and luxury gift hampers.",
    },
    "ORG-TRT-005": {
        "price": 599,
        "stock": 18,
        "customizable": False,
        "featured": False,
        "new_arrival": False,
        "material": "Ivory & Champagne PLA",
        "lead_time": "2 Days",
        "description": "Minimalist five-petal botanical jewelry tray with gently raised rim to keep keys, watches, and delicate rings secure.",
    },

    # Reading & Stationery
    "RDS-BMK-001": {
        "price": 249,
        "stock": 24,
        "customizable": False,
        "featured": False,
        "new_arrival": True,
        "material": "Silk Champagne Gold / Ivory PLA",
        "lead_time": "1–2 Days",
        "description": "Feather-thin botanical cutout bookmark printed with delicate floral filigree that glides cleanly between pages without creasing.",
    },
    "RDS-BMK-002": {
        "price": 279,
        "stock": 20,
        "customizable": False,
        "featured": False,
        "new_arrival": False,
        "material": "Two-Tone Crisp Matte PLA",
        "lead_time": "1–2 Days",
        "description": "Playful sculpted dangling-cat page marker that perches atop your hardcover or paperback spine.",
    },
    "RDS-BMS-001": {
        "price": 399,
        "stock": 18,
        "customizable": False,
        "featured": False,
        "new_arrival": False,
        "material": "Precision Flexible PETG",
        "lead_time": "1–2 Days",
        "description": "Set of 3 architectural bullet-journal stencil bookmarks—combines clean tracker templates, banners, and page marking in one slim profile.",
    },
    "RDS-BST-001": {
        "price": 799,
        "stock": 11,
        "customizable": False,
        "featured": True,
        "new_arrival": False,
        "material": "Reinforced Matte Navy PETG",
        "lead_time": "2–3 Days",
        "description": "Foldable ergonomic book & tablet reading easel engineered with multi-angle ratcheted support and flat-pack portability.",
    },

    # Tech & PC Accessories
    "TPC-CFC-001": {
        "price": 549,
        "stock": 16,
        "customizable": True,
        "featured": True,
        "new_arrival": True,
        "material": "High-Temp Matte PETG / ABS",
        "lead_time": "2 Days",
        "description": "120mm precision PC fan grille cover available in Lotus, Lightning, and Aorus-inspired geometric weaves—engineered for unobstructed airflow and custom rig aesthetics.",
    },
    "TPC-GPU-001": {
        "price": 599,
        "stock": 15,
        "customizable": True,
        "featured": False,
        "new_arrival": False,
        "material": "Heat-Resistant Carbon PETG",
        "lead_time": "2 Days",
        "description": "Telescopic anti-sag GPU support pillar with crisp embossed NVIDIA / Radeon badge accents for clean, level graphics card alignment.",
    },
    "TPC-GPU-002": {
        "price": 999,
        "stock": 9,
        "customizable": False,
        "featured": True,
        "new_arrival": True,
        "material": "Marble / Titanium Grey PLA+",
        "lead_time": "2–3 Days",
        "description": "Sculptural Atlas Titan statue GPU anti-sag bracket—museum-grade anatomical detail supporting flagship graphics cards with timeless classical drama.",
    },
    "TPC-GPU-003": {
        "price": 749,
        "stock": 12,
        "customizable": True,
        "featured": False,
        "new_arrival": False,
        "material": "Marble Ivory & Brass-Accent PETG",
        "lead_time": "2 Days",
        "description": "Adjustable fluted Greek Doric column GPU support stand with precision threaded height collar for minimalist white or gold PC builds.",
    },
    "TPC-IEM-001": {
        "price": 699,
        "stock": 14,
        "customizable": True,
        "featured": True,
        "new_arrival": False,
        "material": "Rugged Impact PETG + Latch",
        "lead_time": "2–3 Days",
        "description": "Armored pocket vault tailored for audiophile IEM earphones & DAC dongles—features rugged rib armor, custom monogram plate, and snap-lock hinge.",
    },
    "TPC-IOS-001": {
        "price": 449,
        "stock": 10,
        "customizable": True,
        "featured": False,
        "new_arrival": False,
        "material": "Heat-Stable Black PETG",
        "lead_time": "2–3 Days",
        "description": "Custom-measured motherboard rear I/O shield plate for legacy, workstation, or bespoke PC builds missing original factory shields.",
    },
    "TPC-KBR-001": {
        "price": 499,
        "stock": 13,
        "customizable": False,
        "featured": False,
        "new_arrival": False,
        "material": "Matte Navy / Charcoal PLA+",
        "lead_time": "2 Days",
        "description": "Ergonomic elevation riser sculpted specifically for Logitech Pebble Keys 2 / K380s—delivers optimal typing angle and zero wobble.",
    },
    "TPC-PHC-001": {
        "price": 599,
        "stock": 20,
        "customizable": True,
        "featured": False,
        "new_arrival": False,
        "material": "Flexible TPU / Textured Carbon Back",
        "lead_time": "2 Days",
        "description": "Precision-vented architectural iPhone case combining shock-absorbing geometry with open thermal airflow channels.",
    },
    "TPC-PHS-001": {
        "price": 449,
        "stock": 22,
        "customizable": True,
        "featured": False,
        "new_arrival": False,
        "material": "Weighted Matte Navy PLA",
        "lead_time": "1–2 Days",
        "description": "Sculpted geometric desktop smartphone cradle with concealed MagSafe/USB-C routing channel and dual portrait/landscape stability.",
    },
    "TPC-TBS-001": {
        "price": 1099,
        "stock": 8,
        "customizable": False,
        "featured": True,
        "new_arrival": True,
        "material": "Precision Geared PETG",
        "lead_time": "2–3 Days",
        "description": "Mechanical planetary-geared tablet & phone stand with integrated storage drawer—smooth precision tilt mechanism engineered right off the print bed.",
    },
    "TPC-TBS-002": {
        "price": 849,
        "stock": 12,
        "customizable": False,
        "featured": False,
        "new_arrival": False,
        "material": "High-Strength Matte PETG",
        "lead_time": "2 Days",
        "description": "Heavy-duty multi-notch adjustable iPad and tablet easel built for digital artists, desk setups, and kitchen counters.",
    },
}


def hash_password(password: str, salt: str | None = None) -> str:
    if salt is None:
        salt = secrets.token_hex(16)
    dk = hashlib.pbkdf2_hmac("sha256", password.encode("utf-8"), salt.encode("utf-8"), 120_000)
    return f"{salt}${dk.hex()}"


def verify_password(password: str, stored_hash: str) -> bool:
    try:
        salt, hex_dk = stored_hash.split("$", 1)
    except ValueError:
        return False
    return secrets.compare_digest(hash_password(password, salt), stored_hash)


def discover_product_images(sku: str, fallback_list: list[str]) -> list[str]:
    folder = os.path.join(MEDIA_PRODUCTS_DIR, sku)
    if os.path.isdir(folder):
        files = sorted(
            f for f in os.listdir(folder)
            if f.lower().endswith((".webp", ".png", ".jpg", ".jpeg", ".svg"))
        )
        if files:
            return [f"/static/media/products/{sku}/{f}" for f in files]
    return fallback_list


def init_db(db_path: str = DB_PATH):
    conn = sqlite3.connect(db_path)
    conn.row_factory = sqlite3.Row
    cur = conn.cursor()

    cur.executescript(
        """
        CREATE TABLE IF NOT EXISTS settings (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
        );

        CREATE TABLE IF NOT EXISTS admin_sessions (
            token TEXT PRIMARY KEY,
            created_at TEXT NOT NULL,
            expires_at TEXT NOT NULL
        );

        CREATE TABLE IF NOT EXISTS products (
            sku TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            category TEXT NOT NULL,
            description TEXT NOT NULL,
            price REAL NOT NULL,
            stock_qty INTEGER NOT NULL DEFAULT 10,
            in_stock INTEGER NOT NULL DEFAULT 1,
            is_new_arrival INTEGER NOT NULL DEFAULT 0,
            is_featured INTEGER NOT NULL DEFAULT 0,
            customizable INTEGER NOT NULL DEFAULT 0,
            material TEXT NOT NULL DEFAULT 'Precision Matte PLA+',
            lead_time TEXT NOT NULL DEFAULT '2-3 Days',
            images_json TEXT NOT NULL DEFAULT '[]',
            updated_at TEXT NOT NULL
        );

        CREATE TABLE IF NOT EXISTS hero_slides (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            season_tag TEXT NOT NULL,
            badge_text TEXT NOT NULL,
            title TEXT NOT NULL,
            subtitle TEXT NOT NULL,
            cta_text TEXT NOT NULL DEFAULT 'Explore Collection',
            linked_sku TEXT DEFAULT '',
            image_url TEXT NOT NULL,
            theme TEXT NOT NULL DEFAULT 'festive-gold',
            active INTEGER NOT NULL DEFAULT 1,
            sort_order INTEGER NOT NULL DEFAULT 1,
            updated_at TEXT NOT NULL
        );

        CREATE TABLE IF NOT EXISTS orders (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            order_no TEXT UNIQUE NOT NULL,
            customer_name TEXT NOT NULL,
            customer_address TEXT NOT NULL,
            customer_phone TEXT NOT NULL,
            customer_email TEXT DEFAULT '',
            payment_method TEXT NOT NULL DEFAULT 'UPI',
            items_json TEXT NOT NULL,
            taxable_total REAL NOT NULL,
            cgst_total REAL NOT NULL,
            sgst_total REAL NOT NULL,
            grand_total REAL NOT NULL,
            status TEXT NOT NULL DEFAULT 'Pending',
            invoice_no TEXT NOT NULL,
            created_at TEXT NOT NULL
        );

        CREATE TABLE IF NOT EXISTS invoices (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            invoice_no TEXT UNIQUE NOT NULL,
            invoice_date TEXT NOT NULL,
            customer_name TEXT NOT NULL,
            customer_address TEXT NOT NULL,
            customer_phone TEXT NOT NULL,
            gst_label TEXT NOT NULL DEFAULT 'GST: CGST + SGST @ 18%',
            gst_rate REAL NOT NULL DEFAULT 18.0,
            items_json TEXT NOT NULL,
            taxable_total REAL NOT NULL,
            cgst_total REAL NOT NULL,
            sgst_total REAL NOT NULL,
            grand_total REAL NOT NULL,
            payable_words TEXT NOT NULL,
            status TEXT NOT NULL DEFAULT 'Issued',
            created_at TEXT NOT NULL
        );
        """
    )

    # Seed admin password if missing (default: Shadowz@2026)
    cur.execute("SELECT value FROM settings WHERE key = 'admin_password_hash'")
    if cur.fetchone() is None:
        cur.execute(
            "INSERT INTO settings (key, value) VALUES ('admin_password_hash', ?)",
            (hash_password("Shadowz@2026"),),
        )

    # Seed studio identity settings from reference invoice
    studio_defaults = {
        "brand_name": "SHADOWZ PRINT",
        "tagline": "AFFORDABLE. PRECISION. QUALITY.",
        "phone": "+91 8108092224",
        "address_line1": "SHREE RENGA NIWAS, AZAD NAGAR,",
        "address_line2": "OPP ROYAL PALACE HALL,MIRZA MANZIL,",
        "address_line3": "PAILIPADA, Trombay,",
        "address_line4": "Mumbai, Maharashtra, 400088",
        "gstin": "27BTNPG1882K1Z7",
        "bank_name": "Central Bank of India",
        "bank_ac": "4113315471",
        "bank_ifsc": "CBIN0282523",
        "bank_branch": "MUMBAI - MANKHURD",
        "upi_id": "202607prtxdlulxcxinpstqrsbrp@cbin",
        "upi_name": "Shadowz Print",
        "next_invoice_seq": "26",
    }
    for k, v in studio_defaults.items():
        cur.execute("INSERT OR IGNORE INTO settings (key, value) VALUES (?, ?)", (k, v))

    # Seed products if empty
    cur.execute("SELECT COUNT(*) FROM products")
    if cur.fetchone()[0] == 0 and os.path.exists(EXTRACTED_JSON):
        with open(EXTRACTED_JSON, "r", encoding="utf-8") as f:
            raw_catalog = json.load(f)
        for item in raw_catalog:
            sku = item["sku"]
            meta = PRODUCT_OVERRIDES.get(sku, {})
            images = discover_product_images(sku, item.get("images", []))
            cur.execute(
                """
                INSERT INTO products (
                    sku, name, category, description, price, stock_qty, in_stock,
                    is_new_arrival, is_featured, customizable, material, lead_time,
                    images_json, updated_at
                ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, datetime('now'))
                """,
                (
                    sku,
                    item["name"],
                    item["category"],
                    meta.get("description", f"Precision 3D printed {item['name']} crafted at Shadowz Print Atelier."),
                    meta.get("price", 499),
                    meta.get("stock", 12),
                    1,
                    1 if meta.get("new_arrival") else 0,
                    1 if meta.get("featured") else 0,
                    1 if meta.get("customizable") else 0,
                    meta.get("material", "Precision Matte PLA+"),
                    meta.get("lead_time", "2–3 Days"),
                    json.dumps(images),
                ),
            )

    # Seed hero slides if empty
    cur.execute("SELECT COUNT(*) FROM hero_slides")
    if cur.fetchone()[0] == 0:
        slides = [
            (
                "Winter & Christmas 2026",
                "FESTIVAL NEW ARRIVALS",
                "Sculpted Winter Elegance",
                "Limited-edition crystalline snowflake ornaments, frosted luminaires, and bespoke holiday gifts printed to 0.12mm precision.",
                "Shop Winter Edit",
                "HWD-SFD-001",
                "/static/media/products/HWD-SFD-001/img_01.webp",
                "winter-frost",
                1,
                1,
            ),
            (
                "Diwali & Festive Atelier",
                "SEASONAL COLLECTION",
                "Radiance, Layer by Layer",
                "Bespoke illuminated lithophane lanterns and warm LED nameplates crafted in Mumbai for festive gifting and sacred interiors.",
                "Explore Luminaires",
                "HWD-PLP-001",
                "/static/media/products/HWD-PLP-001/img_01.webp",
                "festive-gold",
                1,
                2,
            ),
            (
                "Signature Studio & PC Edit",
                "ATELIER CURATED",
                "Precision Hardware & Desk Architecture",
                "From sculpted Atlas GPU supports to modular Gridfinity trays—engineered for collectors who demand museum-grade form.",
                "Discover Tech & Desk",
                "TPC-GPU-002",
                "/static/media/products/TPC-GPU-002/img_01.webp",
                "atelier-navy",
                1,
                3,
            ),
        ]
        cur.executemany(
            """
            INSERT INTO hero_slides (
                season_tag, badge_text, title, subtitle, cta_text, linked_sku,
                image_url, theme, active, sort_order, updated_at
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, datetime('now'))
            """,
            slides,
        )

    # Seed reference invoice No: 0025 so invoice maker has authentic sample history
    cur.execute("SELECT COUNT(*) FROM invoices")
    if cur.fetchone()[0] == 0:
        sample_items = [
            {
                "description": "[SCK-001] scooty keychain",
                "unit_cost": 423.73,
                "qty": 1,
                "amount": 423.73,
            }
        ]
        cur.execute(
            """
            INSERT INTO invoices (
                invoice_no, invoice_date, customer_name, customer_address, customer_phone,
                gst_label, gst_rate, items_json, taxable_total, cgst_total, sgst_total,
                grand_total, payable_words, status, created_at
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, datetime('now'))
            """,
            (
                "0025",
                "07/11/2026",
                "Sahil valki",
                "Cheetacamp",
                "+91-9686921250",
                "GST: CGST + SGST @ 18%",
                18.0,
                json.dumps(sample_items),
                423.73,
                38.135,
                38.135,
                500.0,
                "Five Hundred",
                "Paid",
            ),
        )

    conn.commit()
    conn.close()


if __name__ == "__main__":
    init_db()
    print("Database initialized at", DB_PATH)
