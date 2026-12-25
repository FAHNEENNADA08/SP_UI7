import os
from urllib.parse import urlparse
from flask import Flask, send_from_directory, abort, request, jsonify
from config import Config
from seed_mysql import seed_mysql
from routes.storefront_routes import storefront_bp
from routes.admin_routes import admin_bp


def create_app() -> Flask:
    template_dir = os.path.join(Config.BASE_DIR, "templates")
    app = Flask(__name__, static_folder=None, template_folder=template_dir)
    app.config["SECRET_KEY"] = Config.SECRET_KEY
    app.config["MAX_CONTENT_LENGTH"] = 26 * 1024 * 1024  # 26 MB request body cap (up to 5x 5MB reference images)

    app.register_blueprint(storefront_bp)
    app.register_blueprint(admin_bp)

    @app.before_request
    def csrf_origin_check():
        # Defense-in-depth alongside SameSite=Lax cookies: reject cross-origin mutating requests
        if request.method in ("POST", "PUT", "PATCH", "DELETE"):
            origin = (request.headers.get("Origin") or "").strip()
            if origin and origin != "null":
                parsed = urlparse(origin)
                req_host = (request.host or "").lower()
                orig_host = (parsed.netloc or "").lower()
                if orig_host and req_host and orig_host != req_host:
                    return jsonify({"error": "Cross-origin request blocked."}), 403

    @app.after_request
    def add_security_headers(resp):
        resp.headers.setdefault("X-Content-Type-Options", "nosniff")
        resp.headers.setdefault("X-Frame-Options", "SAMEORIGIN")
        resp.headers.setdefault("Referrer-Policy", "strict-origin-when-cross-origin")
        return resp

    @app.errorhandler(413)
    def handle_too_large(_e):
        return jsonify({"error": "Uploaded file or request is too large (max 26 MB total, 5 MB per image)."}), 413

    @app.get("/")
    def index():
        return send_from_directory(Config.STATIC_DIR, "index.html")

    @app.get("/admin")
    @app.get("/admin/")
    def admin_page():
        return send_from_directory(Config.STATIC_DIR, "admin.html")

    @app.get("/favicon.ico")
    def favicon():
        return send_from_directory(os.path.join(Config.STATIC_DIR, "images"), "logo.png")

    @app.get("/static/<path:filename>")
    def serve_static(filename):
        static_root = os.path.abspath(Config.STATIC_DIR)
        full = os.path.abspath(os.path.join(static_root, filename))
        try:
            in_root = os.path.commonpath([full, static_root]) == static_root
        except ValueError:
            in_root = False
        if not in_root or not os.path.isfile(full):
            abort(404)
        return send_from_directory(Config.STATIC_DIR, filename)

    return app


if __name__ == "__main__":
    seed_mysql()
    application = create_app()
    port = int(os.environ.get("PORT", "8000"))
    print(f"Shadowz Print running on http://127.0.0.1:{port}")
    application.run(host="127.0.0.1", port=port, debug=False, threaded=True)
