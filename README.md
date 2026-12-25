# Shadowz Print — All-in-One E-Commerce & Admin Package

Everything is self-contained — **your PC only needs Python 3 installed**. Portable MySQL (`mysql_portable/`), your live database (`shadowz_print_backup.sql`), SMTP config, product photos, and invoice templates are all bundled inside.

## How to Run (Just 2 Steps!)

1. Make sure **Python 3** is installed (`python --version`).
2. Extract this ZIP to a folder and **double-click `Start_Shadowz_Print.bat`**.
   - On first run, it automatically:
     - Installs the Python packages from `requirements.txt`
     - Initializes and starts the bundled portable MySQL server (`mysql_portable/`)
     - Restores `shadowz_print_backup.sql` (products, filaments, slides, SMTP settings, and invoices)
     - Opens **http://127.0.0.1:8000** in your browser!

## URLs & Admin Access
- **Customer Storefront:** http://127.0.0.1:8000
- **Admin Dashboard:** http://127.0.0.1:8000/admin
- **Admin Login & Google Authenticator Key:** See `ADMIN_2FA_SETUP.txt`
- **Generated Invoices & Excel Register:** Saved in `invoices/`
