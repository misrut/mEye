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
