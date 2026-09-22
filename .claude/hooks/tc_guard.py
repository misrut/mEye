#!/usr/bin/env python3
"""
token-cruncher guard for Claude Code.  Stdlib-only.  Generic across repos.

One script, dispatched by event:
  pretooluse      -> block (enforce) or nudge (warn) reading/editing SOURCE under a
                     critical folder until that folder's AGENTS.md leaf is loaded this session.
  posttooluse     -> when a leaf (AGENTS.md / CLAUDE.md) is read, mark its folder "loaded".
  userpromptsubmit-> if the prompt matches a known /tc verb, advertise the recipe + leaf,
                     and require the model to route or explain-and-stop.
  sessionstart    -> reset per-session state.

Driven entirely by .claude/tc-enforce.json (generated per repo). If that file is
missing/disabled/malformed, every event is a SAFE NO-OP (never breaks the session).
"""
import sys, os, json, hashlib, shutil, fnmatch

def project_dir():
    return os.environ.get("CLAUDE_PROJECT_DIR") or os.getcwd()

def load_cfg(root):
    try:
        with open(os.path.join(root, ".claude", "tc-enforce.json")) as f:
            return json.load(f)
    except Exception:
        return None

def stdin_json():
    try:
        raw = sys.stdin.read()
        return json.loads(raw) if raw.strip() else {}
    except Exception:
        return {}

def to_rel(root, path):
    if not path:
        return None
    p = os.path.expanduser(path)
    if not os.path.isabs(p):
        p = os.path.join(root, p)
    try:
        r = os.path.relpath(os.path.realpath(p), os.path.realpath(root))
    except Exception:
        return None
    if r.startswith(".."):
        return None
    return r.replace(os.sep, "/")

def session_id(inp):
    return inp.get("session_id") or os.environ.get("CLAUDE_SESSION_ID") or "nosession"

def state_dir(root, sid):
    return os.path.join(root, ".claude", ".tc-state", sid)

def marker(root, sid, folder):
    enc = hashlib.sha1(folder.encode("utf-8")).hexdigest()[:16]
    return os.path.join(state_dir(root, sid), "leaf_" + enc)

def is_leaf(rel, leaf_name):
    base = rel.rsplit("/", 1)[-1]
    return base == leaf_name or base == "CLAUDE.md"

def nearest_critical(rel, folders):
    best = None
    for f in folders:
        f2 = f.strip("/")
        if rel == f2 or rel.startswith(f2 + "/"):
            if best is None or len(f2) > len(best):
                best = f2
    return best

def paths_of(tin):
    out = []
    for k in ("file_path", "path", "notebook_path"):
        v = tin.get(k)
        if isinstance(v, str):
            out.append(v)
    return out

GATED_WRITE = ("Read", "Edit", "Write", "MultiEdit", "NotebookEdit")

def pre_tool_use(root, cfg):
    inp = stdin_json()
    if inp.get("tool_name", "") not in GATED_WRITE:
        return 0
    tin = inp.get("tool_input", {}) or {}
    sid = session_id(inp)
    folders = cfg.get("critical_folders", [])
    leaf_name = cfg.get("leaf_filename", "AGENTS.md")
    mode = cfg.get("mode", "enforce")
    for p in paths_of(tin):
        rel = to_rel(root, p)
        if not rel or is_leaf(rel, leaf_name):
            continue  # always allow reading the leaf/shim itself
        folder = nearest_critical(rel, folders)
        if not folder:
            continue  # not a governed area
        if os.path.exists(marker(root, sid, folder)):
            continue  # leaf already loaded this session
        leaf = folder + "/" + leaf_name
        msg = ("[token-cruncher] Open %s before reading or editing source in %s/. "
               "It is the governing rules for this area; load it first, then retry. "
               "Reading source before its leaf re-derives rules already written."
               % (leaf, folder))
        if mode == "warn":
            print(json.dumps({"hookSpecificOutput": {
                "hookEventName": "PreToolUse", "additionalContext": msg}}))
            return 0
        sys.stderr.write(msg + "\n")
        return 2  # exit 2 = block; stderr is fed back to Claude
    return 0

def edited_log(root, sid):
    return os.path.join(state_dir(root, sid), "edited.txt")

def post_tool_use(root, cfg):
    inp = stdin_json()
    tool = inp.get("tool_name", "")
    tin = inp.get("tool_input", {}) or {}
    sid = session_id(inp)
    leaf_name = cfg.get("leaf_filename", "AGENTS.md")
    for p in paths_of(tin):
        rel = to_rel(root, p)
        if not rel:
            continue
        base = rel.rsplit("/", 1)[-1]
        if tool == "Read" and (base == leaf_name or base == "CLAUDE.md"):
            folder = rel.rsplit("/", 1)[0] if "/" in rel else ""
            os.makedirs(state_dir(root, sid), exist_ok=True)
            open(marker(root, sid, folder), "w").close()
        if tool in ("Edit", "Write", "MultiEdit", "NotebookEdit"):
            os.makedirs(state_dir(root, sid), exist_ok=True)
            with open(edited_log(root, sid), "a") as f:
                f.write(rel + "\n")
    return 0

def stop(root, cfg):
    # Claude-only runtime sync check: if a unit was added/changed but its declared
    # sync targets were NOT also edited this session, block the turn ONCE with the gap.
    rules = cfg.get("sync_rules", [])
    if not rules or cfg.get("mode", "enforce") == "warn":
        return 0
    inp = stdin_json()
    sid = session_id(inp)
    try:
        with open(edited_log(root, sid)) as f:
            edited = [ln.strip() for ln in f if ln.strip()]
    except Exception:
        return 0
    if not edited:
        return 0
    def any_match(glob):
        return any(fnmatch.fnmatch(e, glob) for e in edited)
    gaps = []
    for r in rules:
        when = r.get("when", "")
        if not when or not any_match(when):
            continue
        missing = [g for g in r.get("also_update", []) if not any_match(g)]
        if missing:
            gaps.append((r.get("label", when), missing))
    if not gaps:
        return 0
    enc = hashlib.sha1(json.dumps(gaps, sort_keys=True).encode()).hexdigest()[:16]
    warned = os.path.join(state_dir(root, sid), "stopwarn_" + enc)
    if os.path.exists(warned):
        return 0  # already flagged this exact gap once -> don't loop
    os.makedirs(state_dir(root, sid), exist_ok=True)
    open(warned, "w").close()
    lines = ["[token-cruncher] Sync-set gap: you changed a unit but did not update all its "
             "co-varying targets this session. Update these (or confirm they truly don't apply), "
             "then finish:"]
    for label, missing in gaps:
        lines.append("  - %s -> still missing: %s" % (label, ", ".join(missing)))
    sys.stderr.write("\n".join(lines) + "\n")
    return 2  # block the turn end once, feeding the gap back to Claude

def user_prompt_submit(root, cfg):
    inp = stdin_json()
    prompt = (inp.get("prompt") or "").lower()
    hits = []
    for v in cfg.get("verbs", []):
        if any(str(kw).lower() in prompt for kw in v.get("keywords", [])):
            hits.append(v)
    if not hits:
        return 0
    lines = ["[token-cruncher] This request matches a known task recipe. Before exploring, "
             "load the governing leaf and follow the recipe; if you cannot, say so and STOP:"]
    for v in hits:
        guide = (" · guide: " + v["guide"]) if v.get("guide") else ""
        lines.append("  - /tc %s  ->  rules: %s%s" % (v.get("verb", "?"), v.get("leaf", "?"), guide))
    print("\n".join(lines))
    return 0

def session_start(root, cfg):
    base = os.path.join(root, ".claude", ".tc-state")
    inp = stdin_json()
    sid = session_id(inp)
    try:
        os.makedirs(base, exist_ok=True)
        for name in os.listdir(base):          # gc stale sessions
            if name != sid:
                shutil.rmtree(os.path.join(base, name), ignore_errors=True)
    except Exception:
        pass
    return 0

def main():
    event = sys.argv[1] if len(sys.argv) > 1 else ""
    root = project_dir()
    cfg = load_cfg(root)
    if not cfg or cfg.get("enabled", True) is False:
        return 0  # no config / disabled -> no-op
    try:
        return {
            "pretooluse": pre_tool_use,
            "posttooluse": post_tool_use,
            "userpromptsubmit": user_prompt_submit,
            "sessionstart": session_start,
            "stop": stop,
        }.get(event, lambda *_: 0)(root, cfg)
    except Exception as e:
        # fail OPEN: never brick the session on a guard bug
        sys.stderr.write("[token-cruncher] guard error (ignored): %s\n" % e)
        return 0

if __name__ == "__main__":
    sys.exit(main())
