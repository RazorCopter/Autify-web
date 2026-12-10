"""Same-origin demo requests. Keep SMTP and CAPTCHA secrets on the server."""

import json
import logging
import os
import re
import smtplib
import ssl
from email.message import EmailMessage
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.request import Request, urlopen

ACTION = "request_demo"
MAX_BODY = 12_288
ENV = {
    key: os.environ.get(key, "").strip()
    for key in (
        "TURNSTILE_SITE_KEY", "TURNSTILE_SECRET_KEY", "TURNSTILE_HOSTNAMES",
        "SMTP_HOST", "SMTP_PORT", "SMTP_MODE", "SMTP_USER", "SMTP_PASSWORD",
        "SMTP_FROM", "CONTACT_TO",
    )
}
HOSTNAMES = {
    host.strip().lower()
    for host in ENV["TURNSTILE_HOSTNAMES"].split(",")
    if host.strip()
}


def configured():
    return (
        all(ENV.values())
        and HOSTNAMES
        and ENV["SMTP_MODE"] in {"ssl", "starttls"}
        and ENV["SMTP_PORT"].isdigit()
        and 0 < int(ENV["SMTP_PORT"]) < 65536
    )


def verify_captcha(token):
    payload = json.dumps({
        "secret": ENV["TURNSTILE_SECRET_KEY"],
        "response": token,
    }).encode()
    request = Request(
        "https://challenges.cloudflare.com/turnstile/v0/siteverify",
        data=payload,
        headers={"Content-Type": "application/json"},
    )
    with urlopen(request, timeout=8) as response:
        result = json.load(response)
    return (
        result.get("success") is True
        and result.get("hostname", "").lower() in HOSTNAMES
        and result.get("action") == ACTION
    )


def send_email(fields):
    message = EmailMessage()
    message["From"] = ENV["SMTP_FROM"]
    message["To"] = ENV["CONTACT_TO"]
    message["Reply-To"] = fields["email"]
    message["Subject"] = "Autify | Richiesta demo"
    message.set_content(
        f"Nome: {fields['name']}\nEmail: {fields['email']}\n"
        f"Centro / ente: {fields['organization']}\n\n{fields['message']}"
    )

    host, port = ENV["SMTP_HOST"], int(ENV["SMTP_PORT"])
    tls = ssl.create_default_context()
    if ENV["SMTP_MODE"] == "ssl":
        client = smtplib.SMTP_SSL(host, port, timeout=10, context=tls)
    else:
        client = smtplib.SMTP(host, port, timeout=10)
    with client:
        if ENV["SMTP_MODE"] == "starttls":
            client.starttls(context=tls)
        client.login(ENV["SMTP_USER"], ENV["SMTP_PASSWORD"])
        client.send_message(message)


class ContactHandler(BaseHTTPRequestHandler):
    def setup(self):
        super().setup()
        self.connection.settimeout(15)

    def log_message(self, _format, *args):
        # Do not log request content or paths.
        pass

    def reply(self, status, payload):
        encoded = json.dumps(payload).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Cache-Control", "no-store")
        self.send_header("Content-Length", str(len(encoded)))
        self.end_headers()
        self.wfile.write(encoded)

    def do_GET(self):
        if self.path != "/api/contact-config":
            self.reply(404, {"error": "not_found"})
            return
        if not configured():
            self.reply(503, {"error": "unavailable"})
            return
        self.reply(200, {"siteKey": ENV["TURNSTILE_SITE_KEY"], "action": ACTION})

    def do_POST(self):
        if self.path != "/api/contact":
            self.reply(404, {"error": "not_found"})
            return
        if not configured():
            self.reply(503, {"error": "unavailable"})
            return
        if self.headers.get_content_type() != "application/json":
            self.reply(415, {"error": "invalid_request"})
            return
        try:
            length = int(self.headers.get("Content-Length", "0"))
            if not 0 < length <= MAX_BODY:
                self.reply(413, {"error": "invalid_request"})
                return
            data = json.loads(self.rfile.read(length))
            fields = {}
            for key, limit in (
                ("name", 100), ("email", 254), ("organization", 150),
                ("message", 2000), ("token", 2048),
            ):
                value = data[key].strip()
                if not 0 < len(value) <= limit:
                    raise ValueError
                fields[key] = value
            if not re.fullmatch(r"[^\s<>,;@]+@[^\s<>,;@]+\.[^\s<>,;@]+", fields["email"]):
                raise ValueError
        except (ValueError, KeyError, TypeError, AttributeError):
            self.reply(400, {"error": "invalid_request"})
            return

        try:
            if not verify_captcha(fields["token"]):
                self.reply(403, {"error": "captcha"})
                return
            send_email(fields)
        except (OSError, ValueError, smtplib.SMTPException) as error:
            logging.warning("Demo email failed: %s", type(error).__name__)
            self.reply(502, {"error": "delivery"})
            return

        self.reply(200, {"ok": True})


if __name__ == "__main__":
    ThreadingHTTPServer(("0.0.0.0", 8080), ContactHandler).serve_forever()
