"""Serves the local install site ([PLATFORM-IOS-INSTALL]): every file over HTTP
on 8080, so a phone that does not yet trust the local authority can fetch the
page and certificate, and over HTTPS on 8443, which iOS requires for the
manifest and the IPA. Only the named site directory is served, without listings."""
import functools
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
import ssl
import sys
import threading

TYPES = {
    "": "application/octet-stream",
    ".html": "text/html; charset=utf-8",
    ".plist": "text/xml",
    ".mobileconfig": "application/x-apple-aspen-config",
    ".png": "image/png",
    ".ipa": "application/octet-stream",
}


class Site(SimpleHTTPRequestHandler):
    extensions_map = TYPES
    timeout = 30

    def list_directory(self, path):
        self.send_error(404)

    def log_message(self, format, *args):
        sys.stderr.write("%s :%d %s\n" % (self.address_string(), self.server.server_port, format % args))


class Secure(Site):
    def setup(self):
        self.request.settimeout(self.timeout)
        self.request.do_handshake()
        super().setup()


class TLSServer(ThreadingHTTPServer):
    """Wraps each connection; the handshake runs on its own thread."""

    def __init__(self, address, handler, context):
        super().__init__(address, handler)
        self.context = context

    def handle_error(self, request, address):
        error = sys.exc_info()[1]
        if not isinstance(error, (ssl.SSLError, ConnectionError)):
            return super().handle_error(request, address)
        hint = "; the phone does not fully trust the local authority yet" if isinstance(error, ssl.SSLError) else ""
        sys.stderr.write("%s :%d refused: %s%s\n" % (address[0], self.server_port, error, hint))

    def get_request(self):
        connection, address = self.socket.accept()
        return self.context.wrap_socket(connection, server_side=True, do_handshake_on_connect=False), address


def main(site, cert, key):
    context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    context.load_cert_chain(cert, key)
    plain = ThreadingHTTPServer(("", 8080), functools.partial(Site, directory=site))
    secure = TLSServer(("", 8443), functools.partial(Secure, directory=site), context)
    threading.Thread(target=plain.serve_forever, daemon=True).start()
    secure.serve_forever()


if __name__ == "__main__":
    if len(sys.argv) != 4:
        raise SystemExit("usage: serve.py <site> <cert> <key>")
    main(sys.argv[1], sys.argv[2], sys.argv[3])
