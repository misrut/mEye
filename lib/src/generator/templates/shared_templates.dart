class SharedTemplates {
  static const String themeTemplate = r"""
import 'package:{{corePackageName}}/{{corePackageName}}.dart';

class MyTheme extends ITheme {
  @override
  Map get themeData => {
        "textField": {
          "fontSize": 14,
          "labelBehaviour": "inline",
          "borderRadius": 8,
        },
        "header": {
          "titleColor": "secondary",
          "titleStyle": "headlineMedium",
        },
        "button": {
          "borderRadius": 8,
        },
        "textStyles": {
          "displayLarge": {"size": 57, "weight": 400, "letterSpacing": -0.25},
          "displayMedium": {"size": 45, "weight": 400, "letterSpacing": 0},
          "displaySmall": {"size": 36, "weight": 400, "letterSpacing": 0},
          "headlineLarge": {"size": 32, "weight": 400, "letterSpacing": 0},
          "headlineMedium": {"size": 28, "weight": 400, "letterSpacing": 0},
          "headlineSmall": {"size": 24, "weight": 400, "letterSpacing": 0},
          "titleLarge": {"size": 22, "weight": 500, "letterSpacing": 0},
          "titleMedium": {"size": 16, "weight": 500, "letterSpacing": 0.15},
          "titleSmall": {"size": 14, "weight": 500, "letterSpacing": 0.1},
          "labelLarge": {"size": 14, "weight": 500, "letterSpacing": 0.1},
          "labelMedium": {"size": 12, "weight": 500, "letterSpacing": 0.5},
          "labelSmall": {"size": 11, "weight": 500, "letterSpacing": 0.5},
          "bodyLarge": {"size": 16, "weight": 400, "letterSpacing": 0.5},
          "bodyMedium": {"size": 14, "weight": 400, "letterSpacing": 0.25},
          "bodySmall": {"size": 12, "weight": 400, "letterSpacing": 0.4},
        },
        "colors": {
          "corePrimary": "#1565C0",
          "primary": "#1565C0",
          "onPrimary": "#FFFFFF",
          "secondary": "#455A64",
          "onSecondary": "#FFFFFF",
          "background": "#FFFFFF",
          "onBackground": "#0B0F14",
          "surface": "#FFFFFF",
          "onSurface": "#0B0F14",
          "outline": "#90A4AE",
          "transparent": "transparent",
          "black": "#000000",
          "white": "#FFFFFF"
        },
      };
}
""";

  static const String homePageJsonTemplate = r"""
{
  "page": {
    "component": "defaultPageLayout",
    "actions": { "init": [] },
    "header": {
      "component": "header",
      "leading": { "component": "drawerMenuButton" }
    },
    "layoutConfig": "1",
    "body": [
      {
        "component": "text",
        "text": "Welcome to {{projectPackageName}}",
        "style": "headlineMedium",
        "color": "primary"
      }
    ]
  }
}
""";

  static const String appConfigJsonTemplate = r"""
{
  "service": "{{projectPackageName}}",
  "feature": "baseApp",
  "platform": "android",
  "data": {
    "routesOrder": ["/home"],
    "drawer": {
      "highlightColor": "primaryContainer",
      "buttonTextColor": "primary",
      "title": "{{projectPackageName}}",
      "tiles": [
        { "label": "Home", "icon": "home", "route": "/home" }
      ]
    }
  }
}
""";

  static const String appConfigPyScript = r'''
"""
App config split/merge tool.

Single app config location: lib/app_config/
  - source_app_config.json  - source for split (unified config)
  - app_config.json + routes/ - split layout (merge reads these)
  - generated/app_config.json - merge output

  merge  - Merge app_config.json + routes/ -> generated/app_config.json
  split  - Split source_app_config.json -> app_config.json + routes/

Usage (from repo root, or from customer-app):

  python scripts/app_config.py merge
  python scripts/app_config.py split

"""

import argparse
import json
import os
import sys


def _config_dir() -> str:
    """lib/app_config/ relative to repo root (parent of scripts/)."""
    script_dir = os.path.dirname(os.path.abspath(__file__))
    repo_root = os.path.dirname(script_dir)
    return os.path.join(repo_root, "lib", "app_config")


SOURCE_CONFIG_PATH = "source_app_config.json"
GENERATED_APP_CONFIG_PATH = "generated/app_config.json"

# --- Route path <-> filesystem path (routes/.../page.json) ---
# /home -> home/, /:id -> [id]/, /orders/:id -> orders/[id]/, / -> (empty)


def route_path_to_fs_path(route_path: str) -> str:
    """Route path to relative dir under routes/ (caller adds page.json)."""
    path = route_path.strip()
    if path == "/" or path == "":
        return ""
    segments = [s for s in path.split("/") if s]
    if not segments:
        return ""
    fs_segments = []
    for seg in segments:
        if seg.startswith(":"):
            fs_segments.append("[" + seg[1:] + "]")
        else:
            fs_segments.append(seg)
    return os.path.join(*fs_segments)


def fs_path_to_route_path(relative_dir_from_routes: str) -> str:
    """Relative dir under routes/ back to route path (e.g. /home, /:id)."""
    if not relative_dir_from_routes or not relative_dir_from_routes.strip():
        return "/"
    normalized = relative_dir_from_routes.replace("\\", "/").strip("/")
    segments = [s for s in normalized.split("/") if s]
    if not segments:
        return "/"
    route_segments = []
    for seg in segments:
        if seg.startswith("[") and seg.endswith("]") and len(seg) > 2:
            route_segments.append(":" + seg[1:-1])
        else:
            route_segments.append(seg)
    return "/" + "/".join(route_segments)


def is_wildcard_route(route_path: str) -> bool:
    """True if route_path contains a dynamic segment (e.g. /:id)."""
    return "/:" in route_path or route_path.startswith(":")


def load_json(path: str) -> dict:
    with open(path, "r", encoding="utf-8") as f:
        return json.load(f)


# --- Merge ---


def discover_routes(routes_dir: str) -> dict:
    """Find all page.json under routes_dir; return map route_path -> page_json.

    Split `routes/**/page.json` supports page-level keys, e.g.:
      { "privileges": [...], "page": { ... } }

    Unified config routes cannot be wrapped as { "page": { ... } }, so when
    merging we embed those page-level keys under a reserved `metadata` key
    inside the page JSON:
      { "metadata": { "privileges": [...] }, ...pageJson }
    """
    result = {}
    if not os.path.isdir(routes_dir):
        return result
    for root, _dirs, files in os.walk(routes_dir):
        if "page.json" not in files:
            continue
        page_path = os.path.join(root, "page.json")
        try:
            data = load_json(page_path)
        except (json.JSONDecodeError, OSError):
            continue
        page_json = data.get("page")
        if page_json is None:
            continue

        # Collect any page-level keys (everything except "page") into metadata.
        page_level = {k: v for k, v in data.items() if k != "page"}
        if page_level and isinstance(page_json, dict):
            existing_meta = page_json.get("metadata")
            if existing_meta is not None and not isinstance(existing_meta, dict):
                # If metadata exists but isn't a dict, don't try to merge; just overwrite.
                existing_meta = None
            merged_meta = {}
            if isinstance(existing_meta, dict):
                merged_meta.update(existing_meta)
            # Page-level keys win over any existing metadata keys of the same name.
            merged_meta.update(page_level)
            # Ensure `metadata` is the first key in the unified page JSON.
            # Remove existing metadata from the original object (if present) and re-add first.
            without_meta = dict(page_json)
            without_meta.pop("metadata", None)
            page_json = {"metadata": merged_meta, **without_meta}
        rel_dir = os.path.relpath(root, routes_dir)
        if rel_dir == ".":
            rel_dir = ""
        route_path = fs_path_to_route_path(rel_dir)
        result[route_path] = page_json
    return result


def build_ordered_routes(routes_order: list, discovered: dict) -> list:
    ordered_set = set(routes_order)
    present_in_order = [r for r in routes_order if r in discovered]
    missing = [r for r in discovered if r not in ordered_set]
    non_wildcard = sorted([r for r in missing if not is_wildcard_route(r)])
    wildcard = sorted([r for r in missing if is_wildcard_route(r)])
    return present_in_order + non_wildcard + wildcard


def run_merge(config_dir: str) -> None:
    config_dir = os.path.abspath(config_dir)
    app_config_path = os.path.join(config_dir, "app_config.json")
    routes_dir = os.path.join(config_dir, "routes")

    if not os.path.isfile(app_config_path):
        raise FileNotFoundError(f"app_config.json not found: {app_config_path}")

    app_config = load_json(app_config_path)
    data = app_config.get("data") or {}
    routes_order = data.get("routesOrder") or []

    # Pass through all data keys except routesOrder; routes come from filesystem
    data_without_routes_order = {k: v for k, v in data.items() if k != "routesOrder"}

    discovered = discover_routes(routes_dir)
    ordered_paths = build_ordered_routes(routes_order, discovered)
    routes = {path: discovered[path] for path in ordered_paths}

    unified = {
        "service": app_config.get("service"),
        "feature": app_config.get("feature"),
        "platform": app_config.get("platform"),
        "data": {"routes": routes, **data_without_routes_order},
    }

    generated_dir = os.path.join(config_dir, "generated")
    os.makedirs(generated_dir, exist_ok=True)
    out_path = os.path.join(generated_dir, "app_config.json")
    with open(out_path, "w", encoding="utf-8") as f:
        json.dump(unified, f, indent=4, ensure_ascii=False)

    print(f"Merge complete. Output: {out_path}")
    print(f"  {len(routes)} route(s)")


# --- Split ---


def validate_unified(config: dict) -> None:
    if "service" not in config or "feature" not in config or "platform" not in config:
        raise ValueError("Unified config must have service, feature, platform")
    data = config.get("data")
    if not data:
        raise ValueError("Unified config must have data")
    if "routes" not in data:
        raise ValueError("Unified config data must have routes")


def run_split(config_dir: str, source_path: str) -> None:
    config_dir = os.path.abspath(config_dir)
    source_path = os.path.abspath(source_path)

    config = load_json(source_path)
    validate_unified(config)

    data = config["data"]
    routes = data["routes"]
    routes_order = list(routes.keys())

    # Pass through all data keys except routes; routesOrder comes from routes keys
    data_without_routes = {k: v for k, v in data.items() if k != "routes"}

    split_app_config = {
        "service": config["service"],
        "feature": config["feature"],
        "platform": config["platform"],
        "data": {"routesOrder": routes_order, **data_without_routes},
    }
    out_app_config_path = os.path.join(config_dir, "app_config.json")
    os.makedirs(config_dir, exist_ok=True)
    with open(out_app_config_path, "w", encoding="utf-8") as f:
        json.dump(split_app_config, f, indent=4, ensure_ascii=False)

    routes_dir = os.path.join(config_dir, "routes")
    for route_path, page_json in routes.items():
        rel_dir = route_path_to_fs_path(route_path)
        route_dir = os.path.join(routes_dir, rel_dir) if rel_dir else routes_dir
        os.makedirs(route_dir, exist_ok=True)
        page_path = os.path.join(route_dir, "page.json")
        with open(page_path, "w", encoding="utf-8") as f:
            # Reverse merge behavior: lift `metadata` back to page-level keys
            # alongside "page" in split page.json.
            out_obj = {"page": page_json}
            if isinstance(page_json, dict) and isinstance(page_json.get("metadata"), dict):
                meta = page_json.get("metadata") or {}
                cleaned_page = dict(page_json)
                cleaned_page.pop("metadata", None)
                # Ensure `page` is the last key in split page.json.
                out_obj = {**meta, "page": cleaned_page}
            json.dump(out_obj, f, indent=4, ensure_ascii=False)

    print(f"Split complete. Config dir: {config_dir}")
    print(f"  app_config.json (routesOrder + other data keys)")
    print(f"  routes/ with {len(routes)} route(s)")


# --- CLI ---


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Split or merge app config (source_app_config.json <-> app_config.json + routes/)",
    )
    subparsers = parser.add_subparsers(dest="mode", required=True, help="Mode: merge or split")

    subparsers.add_parser("merge", help="Merge app_config.json + routes/ -> generated/app_config.json")
    subparsers.add_parser("split", help="Split source_app_config.json -> app_config.json + routes/")

    args = parser.parse_args()
    config_dir = _config_dir()

    try:
        if not os.path.isdir(config_dir):
            print(f"Error: config dir is not a directory: {config_dir}", file=sys.stderr)
            sys.exit(1)

        if args.mode == "merge":
            run_merge(config_dir)
        else:  # split
            source_path = os.path.join(config_dir, SOURCE_CONFIG_PATH)
            if not os.path.isfile(source_path):
                print(f"Error: {SOURCE_CONFIG_PATH} not found: {source_path}", file=sys.stderr)
                sys.exit(1)
            run_split(config_dir, source_path)
    except (ValueError, FileNotFoundError, OSError, json.JSONDecodeError) as e:
        print(f"Error: {e}", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
''';

  static const String watchAppConfigPyScript = r'''
"""
Watch lib/app_config for JSON changes: run merge, then generate app_config.g.dart.

On any .json change under lib/app_config/ (including route page.json files):
  1. Run app_config.py merge  -> updates generated/app_config.json
  2. Generate app_config.g.dart from generated/app_config.json (same style as json_generator.py)

Run once on startup (merge + generate), then watch for changes.

Usage (from repo root / customer-app):

  python scripts/watch_app_config.py

Requires: watchdog (pip install watchdog)
"""

import json
import os
import subprocess
import sys
import threading
import time
from pathlib import Path

from watchdog.observers import Observer
from watchdog.events import FileSystemEventHandler


def _repo_root() -> str:
    """Repo root = parent of scripts/."""
    script_dir = os.path.dirname(os.path.abspath(__file__))
    return os.path.dirname(script_dir)


def _config_dir() -> str:
    return os.path.join(_repo_root(), "lib", "app_config")


def _generated_json_path() -> str:
    return os.path.join(_config_dir(), "generated", "app_config.json")


def _generated_dart_path() -> str:
    return os.path.join(_config_dir(), "generated", "app_config.g.dart")


def run_merge() -> bool:
    """Run app_config.py merge. Returns True on success."""
    repo = _repo_root()
    script = os.path.join(repo, "scripts", "app_config.py")
    try:
        subprocess.run(
            [sys.executable, script, "merge"],
            cwd=repo,
            check=True,
            capture_output=True,
            text=True,
        )
        return True
    except subprocess.CalledProcessError as e:
        print(f"Merge failed: {e.stderr or e}", file=sys.stderr)
        return False


def generate_g_dart() -> bool:
    """Write app_config.g.dart from generated/app_config.json. Returns True on success."""
    json_path = _generated_json_path()
    dart_path = _generated_dart_path()
    if not os.path.isfile(json_path):
        print(f"Generated JSON not found: {json_path}", file=sys.stderr)
        return False
    try:
        with open(json_path, "r", encoding="utf-8") as f:
            json_data = json.load(f)
    except (OSError, json.JSONDecodeError) as e:
        print(f"Failed to read JSON: {e}", file=sys.stderr)
        return False

    # Same format as json_generator.py: String app_configPageJson = r"""...""";\n
    stem = "app_config"
    var_name = f"{stem}PageJson"
    content = f"String {var_name} = r\"\"\"\n{json.dumps(json_data, ensure_ascii=False)}\n\"\"\";\n"

    os.makedirs(os.path.dirname(dart_path), exist_ok=True)
    with open(dart_path, "w", encoding="utf-8") as f:
        f.write(content)
    print(f"Generated {dart_path}")
    return True


def run_merge_then_generate(merge_needed: bool) -> None:
    """Run merge (if merge_needed) then generate app_config.g.dart."""
    if merge_needed:
        if not run_merge():
            return
    generate_g_dart()


class DebouncedRunner:
    """Run merge+generate with debounce; skip merge if only generated/app_config.json changed."""

    def __init__(self, config_dir: str, debounce_seconds: float = 0.5):
        self.config_dir = os.path.abspath(config_dir)
        self.generated_json = os.path.join(self.config_dir, "generated", "app_config.json")
        self.debounce_seconds = debounce_seconds
        self._lock = threading.Lock()
        self._timer = None
        self._pending_merge = False

    def _path_under_config(self, path: str) -> bool:
        path = os.path.abspath(path)
        return path == self.config_dir or path.startswith(self.config_dir + os.sep)

    def _is_generated_json_only(self, path: str) -> bool:
        path = os.path.abspath(path)
        return path == self.generated_json

    def _run(self) -> None:
        with self._lock:
            merge_needed = self._pending_merge
            self._pending_merge = False
        run_merge_then_generate(merge_needed)

    def _schedule(self, merge_needed: bool) -> None:
        with self._lock:
            self._pending_merge = self._pending_merge or merge_needed
            if self._timer is not None:
                self._timer.cancel()
            self._timer = threading.Timer(self.debounce_seconds, self._run)
            self._timer.start()

    def on_json_changed(self, path: str) -> None:
        if not self._path_under_config(path) or not path.endswith(".json"):
            return
        # If only generated/app_config.json changed, we only need to regenerate .g.dart
        merge_needed = not self._is_generated_json_only(path)
        self._schedule(merge_needed)


class AppConfigHandler(FileSystemEventHandler):
    def __init__(self, runner: DebouncedRunner):
        super().__init__()
        self.runner = runner

    def on_modified(self, event):
        if event.is_directory:
            return
        if event.src_path.endswith(".json"):
            self.runner.on_json_changed(event.src_path)

    def on_created(self, event):
        if event.is_directory:
            return
        if event.src_path.endswith(".json"):
            self.runner.on_json_changed(event.src_path)


def main() -> None:
    repo = _repo_root()
    config_dir = _config_dir()

    if not os.path.isdir(config_dir):
        print(f"Error: config dir not found: {config_dir}", file=sys.stderr)
        sys.exit(1)

    # Run once on startup: merge then generate
    print("Initial run: merge + generate app_config.g.dart")
    run_merge_then_generate(merge_needed=True)

    runner = DebouncedRunner(config_dir, debounce_seconds=0.5)
    handler = AppConfigHandler(runner)
    observer = Observer()
    observer.schedule(handler, path=config_dir, recursive=True)
    observer.start()
    print(f"Watching {config_dir} for .json changes (Ctrl+C to stop)")
    try:
        while True:
            time.sleep(1)
    except KeyboardInterrupt:
        observer.stop()
    observer.join()


if __name__ == "__main__":
    main()
''';
}

