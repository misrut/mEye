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
