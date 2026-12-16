import functools
import inspect
import os
import sys
import tempfile
import threading
import urllib.error
import urllib.parse
import urllib.request
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

import webview

APP_VERSION = "1.0.0"
APP_TITLE = "YeşilAdım - Deneyap Topraksız Tarım Asistanı"


def get_resource_dir() -> Path:
    if getattr(sys, "frozen", False) and hasattr(sys, "_MEIPASS"):
        return Path(sys._MEIPASS)
    return Path(__file__).resolve().parent


def get_default_state_file() -> Path:
    appdata = os.environ.get("APPDATA")
    base = Path(appdata) if appdata else Path.home()
    return base / "YesilAdim" / "state.json"


class NoCacheStaticHandler(SimpleHTTPRequestHandler):
    def end_headers(self) -> None:
        self.send_header("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0")
        self.send_header("Pragma", "no-cache")
        super().end_headers()

    def log_message(self, format: str, *args) -> None:
        return


class DesktopApi:
    def __init__(self, state_file: Path | None = None) -> None:
        self._state_file = state_file or get_default_state_file()
        self._lock = threading.Lock()

    def load_state(self) -> str:
        with self._lock:
            if self._state_file.exists():
                return self._state_file.read_text(encoding="utf-8")
            return ""

    def save_state(self, state_json: str) -> bool:
        with self._lock:
            self._state_file.parent.mkdir(parents=True, exist_ok=True)
            self._state_file.write_text(str(state_json), encoding="utf-8")
            return True

    def reset_state(self) -> bool:
        with self._lock:
            if self._state_file.exists():
                self._state_file.unlink()
            return True

    def http_get(self, url: str) -> dict:
        parsed = urllib.parse.urlparse(str(url).strip())
        if parsed.scheme not in ("http", "https") or not parsed.netloc:
            return {"ok": False, "error": "Geçersiz URL şeması"}
        req = urllib.request.Request(
            url,
            headers={"Accept": "application/json, text/plain, */*", "User-Agent": f"YesilAdim/{APP_VERSION}"},
            method="GET",
        )
        try:
            with urllib.request.urlopen(req, timeout=5) as resp:
                body = resp.read().decode("utf-8", errors="replace")
                return {"ok": True, "status": resp.status, "body": body}
        except urllib.error.HTTPError as exc:
            return {"ok": False, "error": f"HTTP {exc.code}"}
        except Exception as exc:
            return {"ok": False, "error": str(exc)}

    def get_app_info(self) -> dict:
        return {
            "version": APP_VERSION,
            "state_file": str(self._state_file),
        }


def start_local_server(resource_dir: Path) -> tuple[ThreadingHTTPServer, int]:
    handler = functools.partial(NoCacheStaticHandler, directory=str(resource_dir))
    server = ThreadingHTTPServer(("127.0.0.1", 0), handler)
    port = server.server_address[1]
    thread = threading.Thread(target=server.serve_forever, daemon=True)
    thread.start()
    return server, port


def run_smoke_test(output_file: str | None = None) -> int:
    resource_dir = get_resource_dir()
    required_files = [
        resource_dir / "4_mobil_uygulama.html",
        resource_dir / "1_sistem_semasi.png",
        resource_dir / "assets" / "icon.ico",
    ]
    for path in required_files:
        if not path.is_file():
            raise FileNotFoundError(f"Eksik dosya: {path}")

    with tempfile.TemporaryDirectory() as tmpdir:
        api = DesktopApi(state_file=Path(tmpdir) / "state.json")
        assert api.save_state('{"plant":"marul","day":5}') is True
        loaded = api.load_state()
        assert '"day":5' in loaded
        assert api.reset_state() is True
        assert api.load_state() == ""

        server, port = start_local_server(resource_dir)
        try:
            res = api.http_get(f"http://127.0.0.1:{port}/4_mobil_uygulama.html")
            assert res["ok"] is True and res["status"] == 200
            assert "YeşilAdım" in res["body"]
        finally:
            server.shutdown()
            server.server_close()

    if output_file:
        Path(output_file).write_text("SMOKE_TEST_OK", encoding="utf-8")
    print("SMOKE_TEST_OK")
    return 0


def main() -> int:
    if len(sys.argv) >= 2 and sys.argv[1] == "--smoke-test":
        out_path = sys.argv[2] if len(sys.argv) >= 3 else None
        return run_smoke_test(out_path)

    resource_dir = get_resource_dir()
    icon_path = resource_dir / "assets" / "icon.ico"
    api = DesktopApi()
    server, port = start_local_server(resource_dir)
    app_url = f"http://127.0.0.1:{port}/4_mobil_uygulama.html"

    try:
        webview.create_window(
            APP_TITLE,
            app_url,
            width=480,
            height=820,
            min_size=(390, 640),
            js_api=api,
        )
        start_kwargs = {"gui": "edgechromium"}
        if icon_path.is_file() and "icon" in inspect.signature(webview.start).parameters:
            start_kwargs["icon"] = str(icon_path)
        webview.start(**start_kwargs)
    finally:
        server.shutdown()
        server.server_close()

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
