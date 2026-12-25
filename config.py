import os
from dotenv import load_dotenv

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
load_dotenv(os.path.join(BASE_DIR, ".env"))


class Config:
    BASE_DIR = BASE_DIR
    SECRET_KEY = os.getenv("SECRET_KEY", "shadowz-print-dev-secret-change-me")

    MYSQL_HOST = os.getenv("MYSQL_HOST", "127.0.0.1")
    MYSQL_PORT = int(os.getenv("MYSQL_PORT", "3306"))
    MYSQL_USER = os.getenv("MYSQL_USER", "root")
    MYSQL_PASSWORD = os.getenv("MYSQL_PASSWORD", "")
    MYSQL_DATABASE = os.getenv("MYSQL_DATABASE", "shadowz_print")

    ADMIN_DEFAULT_USERNAME = os.getenv("ADMIN_DEFAULT_USERNAME", "admin")
    ADMIN_DEFAULT_PASSWORD = os.getenv("ADMIN_DEFAULT_PASSWORD", "Shadowz@2026")

    SMTP_HOST = os.getenv("SMTP_HOST", "smtp.gmail.com")
    SMTP_PORT = int(os.getenv("SMTP_PORT", "587"))
    SMTP_USER = os.getenv("SMTP_USER", "")
    SMTP_PASSWORD = os.getenv("SMTP_PASSWORD", "")
    SMTP_FROM_NAME = os.getenv("SMTP_FROM_NAME", "Shadowz Print")
    SMTP_FROM_EMAIL = os.getenv("SMTP_FROM_EMAIL", "noreply@shadowzprint.in")

    WHATSAPP_NUMBER = os.getenv("WHATSAPP_NUMBER", "918108092224")

    STATIC_DIR = os.path.join(BASE_DIR, "static")
    PRODUCT_MEDIA_DIR = os.path.join(STATIC_DIR, "media", "products")
    UPLOAD_DIR = os.path.join(STATIC_DIR, "uploads")
    INVOICES_DIR = os.path.join(BASE_DIR, "invoices")
    EXCEL_REGISTER_PATH = os.path.join(INVOICES_DIR, "invoice_register.xlsx")
