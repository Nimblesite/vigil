#!/usr/bin/env python3
"""[UI-EFFECTS-HTTP-BOUNDS] Exercise unchanged native code on loopback TLS.

Generate and pin a disposable certificate without touching any keychain. Keep
oversized responses open and trickle within the inactivity timeout. Every
temporary key, build output and server is removed on completion or failure.
"""
import os
from pathlib import Path
import shutil
import ssl
import subprocess
import sys
import tempfile
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

from tool_support import copy_sources

ROOT = Path(__file__).resolve().parent.parent


class Handler(BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'

    def log_message(self, *args):
        pass

    def do_GET(self):
        self.send_response(302 if self.path == '/redirect' else 200)
        self.send_header('Content-Type', 'application/json')
        if self.path in ('/exact', '/invalid-utf8', '/unicode'):
            self.complete()
        elif self.path == '/trickle':
            self.trickle()
        elif self.path == '/redirect':
            self.redirect()
        else:
            self.oversized()

    def complete(self):
        body = {'/exact': b'AAAA', '/invalid-utf8': b'"\xff"', '/unicode': '"é"'.encode()}[self.path]
        self.send_header('Content-Length', str(len(body)))
        self.end_headers()
        self.wfile.write(body)
        self.wfile.flush()

    def redirect(self):
        self.send_header('Content-Length', '0')
        self.send_header('Location', '/exact')
        self.end_headers()

    def oversized(self):
        self.send_header('Transfer-Encoding', 'chunked')
        self.end_headers()
        self.wfile.write(b'5\r\nAAAAA\r\n')
        self.wfile.flush()
        self.server.fixture_stop.wait(30)

    def trickle(self):
        self.send_header('Transfer-Encoding', 'chunked')
        self.end_headers()
        try:
            for _ in range(20):
                self.wfile.write(b'1\r\nA\r\n')
                self.wfile.flush()
                if self.server.fixture_stop.wait(.025):
                    return
            self.wfile.write(b'0\r\n\r\n')
            self.wfile.flush()
        except OSError:
            pass  # The bounded client deliberately closes the connection.


class FixtureServer(ThreadingHTTPServer):
    daemon_threads = True

    def handle_error(self, request, address):
        if not isinstance(sys.exc_info()[1], (BrokenPipeError, ConnectionResetError, ssl.SSLError)):
            super().handle_error(request, address)


def certificate(path):
    (path / 'cert.cnf').write_text('[req]\nprompt=no\ndistinguished_name=dn\nx509_extensions=ext\n'
        '[dn]\nCN=Vigil HTTP fixture\n[ext]\nsubjectAltName=IP:127.0.0.1\n'
        'basicConstraints=critical,CA:TRUE\nkeyUsage=critical,digitalSignature,keyEncipherment,keyCertSign\n'
        'extendedKeyUsage=serverAuth\n')
    subprocess.run(['/usr/bin/openssl', 'req', '-x509', '-newkey', 'rsa:2048', '-nodes', '-days', '1',
        '-keyout', str(path / 'key.pem'), '-out', str(path / 'cert.pem'), '-config', str(path / 'cert.cnf')],
        check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    subprocess.run(['/usr/bin/openssl', 'x509', '-in', str(path / 'cert.pem'), '-outform', 'DER',
        '-out', str(path / 'cert.der')], check=True)


def prepare(path):
    shutil.copytree(ROOT / 'src/swift/Sources/OspreyNative', path / 'src/swift/Sources/OspreyNative')
    tests = path / 'src/swift/Tests/OspreyNativeTests'
    tests.mkdir(parents=True)
    copy_sources([ROOT / 'scripts/http-stream-fixture/HttpStreamBoundsTests.swift',
                  ROOT / 'src/swift/Tests/OspreyNativeTests/HttpTestAssertions.swift'], tests)
    (path / 'src/swift/Package.swift').write_text('// swift-tools-version: 5.9\nimport PackageDescription\n'
        'let package = Package(name: "HttpStreamProof", platforms: [.macOS(.v14)], targets: ['
        '.target(name: "OspreyNative"), .testTarget(name: "OspreyNativeTests", dependencies: ["OspreyNative"])])\n')


def start_server(path):
    server = FixtureServer(('127.0.0.1', 0), Handler)
    server.fixture_stop = threading.Event()
    context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    context.load_cert_chain(path / 'cert.pem', path / 'key.pem')
    server.socket = context.wrap_socket(server.socket, server_side=True)
    thread = threading.Thread(target=server.serve_forever, daemon=True)
    thread.start()
    return server, thread


def run(path):
    certificate(path)
    prepare(path)
    server, thread = start_server(path)
    try:
        environment = dict(os.environ, VIGIL_FIXTURE_URL=f'https://127.0.0.1:{server.server_port}',
            VIGIL_FIXTURE_CERT=str(path / 'cert.der'))
        return subprocess.run(['swift', 'test', '--package-path', str(path / 'src/swift'), '--filter', 'HttpStreamBoundsTests'],
            env=environment, check=False, timeout=180).returncode
    finally:
        server.fixture_stop.set()
        server.shutdown()
        server.server_close()
        thread.join(timeout=2)


def main():
    with tempfile.TemporaryDirectory(prefix='VigilHttpStream.') as temporary:
        return run(Path(temporary))


if __name__ == '__main__':
    raise SystemExit(main())
