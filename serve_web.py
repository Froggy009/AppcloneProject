# Static server for the Flutter web build: always serves the latest files
# and tells the browser not to cache them.
import http.server
import functools
import sys

class NoCacheHandler(http.server.SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0")
        self.send_header("Pragma", "no-cache")
        self.send_header("Expires", "0")
        super().end_headers()

port = int(sys.argv[1]) if len(sys.argv) > 1 else 8080
handler = functools.partial(NoCacheHandler, directory="/home/user/mobile_app/build/web")
http.server.ThreadingHTTPServer(("0.0.0.0", port), handler).serve_forever()
