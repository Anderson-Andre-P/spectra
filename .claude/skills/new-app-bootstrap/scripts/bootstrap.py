#!/usr/bin/env python3
"""Rename the app template into a new app, and report what is left to do.

Usage (from the project root):
  python3 bootstrap.py rename --name "Agenda Pet" --app-id com.acme.agendapet \
      [--package agenda_pet] [--apply]
  python3 bootstrap.py check

`rename` without --apply only prints the planned changes; --apply refuses
(exit 3) when origin is the template's own repository. `check` exits 1 when
origin is the template or template identifiers remain in code/native files,
and 0 when only doc mentions and open to-dos for the human remain. Template values come from .claude/skill-config/new-app-bootstrap.json.
Standard library only; it never runs git or flutter.
"""
import argparse
import json
import os
import re
import subprocess
import sys

CONFIG_PATH = os.path.join(".claude", "skill-config", "new-app-bootstrap.json")
APP_ID_RE = re.compile(r"^[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)+$")
PACKAGE_RE = re.compile(r"^[a-z][a-z0-9_]*$")
NAME_FORBIDDEN = set("'\"<>&\\$")
DART_DIRS = ("lib", "test", "integration_test", "tool")
SKIP_DIRS = {".git", ".dart_tool", "build", "Pods", ".gradle", ".idea"}
DOC_FILES = ("README.md", "README-pt-BR.md", "CLAUDE.md", "AGENTS.md")

GRADLE = "android/app/build.gradle.kts"
MANIFEST = "android/app/src/main/AndroidManifest.xml"
KOTLIN_ROOT = "android/app/src/main/kotlin"
PBXPROJ = "ios/Runner.xcodeproj/project.pbxproj"
PLIST = "ios/Runner/Info.plist"
APP_DART = "lib/app/app.dart"
PUBSPEC = "pubspec.yaml"


def load_config(root):
    path = os.path.join(root, CONFIG_PATH)
    if not os.path.isfile(path):
        sys.exit(f"config not found: {CONFIG_PATH}")
    with open(path, encoding="utf-8") as f:
        cfg = json.load(f)
    tpl = cfg.get("template", {})
    for key in ("package", "appId", "displayName"):
        if not tpl.get(key):
            sys.exit(f"{CONFIG_PATH}: template.{key} missing")
    return cfg


def read(root, rel):
    with open(os.path.join(root, rel), encoding="utf-8") as f:
        return f.read()


def write(root, rel, text):
    with open(os.path.join(root, rel), "w", encoding="utf-8") as f:
        f.write(text)


def walk_files(root, dirs, exts):
    for d in dirs:
        base = os.path.join(root, d)
        for cur, subdirs, files in os.walk(base):
            subdirs[:] = [s for s in subdirs if s not in SKIP_DIRS]
            for name in files:
                if name.endswith(exts):
                    yield os.path.relpath(os.path.join(cur, name), root)


def derive_package(name):
    pkg = re.sub(r"[^a-z0-9]+", "_", name.lower()).strip("_")
    if pkg and pkg[0].isdigit():
        pkg = "app_" + pkg
    return pkg


class Plan:
    """Collects text edits and one file move; applies them only on demand."""

    def __init__(self, root):
        self.root = root
        self.edits = {}  # rel -> new text
        self.notes = []  # (rel, description)
        self.problems = []
        self.move = None

    def sub(self, rel, pattern, repl, desc, expect=None, flags=0):
        if not os.path.isfile(os.path.join(self.root, rel)):
            self.problems.append(f"{rel}: file not found")
            return
        text = self.edits.get(rel, read(self.root, rel))
        new, n = re.subn(pattern, repl, text, flags=flags)
        if n == 0:
            self.problems.append(f"{rel}: {desc}: template value not found (already renamed?)")
            return
        if expect is not None and n != expect:
            self.problems.append(f"{rel}: {desc}: expected {expect} matches, found {n}")
            return
        self.edits[rel] = new
        self.notes.append((rel, f"{desc} ({n}x)"))

    def apply(self):
        for rel, text in self.edits.items():
            write(self.root, rel, text)
        if self.move:
            src, dst, new_pkg_line = self.move
            text = read(self.root, src)
            os.makedirs(os.path.dirname(os.path.join(self.root, dst)), exist_ok=True)
            os.rename(os.path.join(self.root, src), os.path.join(self.root, dst))
            write(self.root, dst, re.sub(r"^package .*$", new_pkg_line, text, count=1, flags=re.M))
            prune_empty(os.path.join(self.root, KOTLIN_ROOT), os.path.dirname(os.path.join(self.root, src)))


def prune_empty(stop, start):
    cur = start
    while os.path.abspath(cur) != os.path.abspath(stop) and os.path.isdir(cur) and not os.listdir(cur):
        os.rmdir(cur)
        cur = os.path.dirname(cur)


def build_rename(root, tpl, name, app_id, package):
    p = Plan(root)
    old_pkg, old_id, old_name = tpl["package"], tpl["appId"], tpl["displayName"]
    q_id, q_name = re.escape(old_id), re.escape(old_name)

    # Dart package
    p.sub(PUBSPEC, rf"^name: {re.escape(old_pkg)}\s*$", f"name: {package}", "pubspec name", 1, re.M)
    for rel in walk_files(root, DART_DIRS, (".dart",)):
        if f"package:{old_pkg}/" in read(root, rel):
            p.sub(rel, rf"package:{re.escape(old_pkg)}/", f"package:{package}/", "package imports")

    # Android
    p.sub(GRADLE, rf'"{q_id}"', f'"{app_id}"', "namespace and applicationId", 2)
    p.sub(MANIFEST, rf'android:label="{q_name}"', f'android:label="{name}"', "launcher label", 1)
    src = os.path.join(KOTLIN_ROOT, *old_id.split("."), "MainActivity.kt")
    dst = os.path.join(KOTLIN_ROOT, *app_id.split("."), "MainActivity.kt")
    if os.path.isfile(os.path.join(root, src)):
        p.move = (src, dst, f"package {app_id}")
        p.notes.append((src, f"move to {dst} and set `package {app_id}`"))
    else:
        p.problems.append(f"{src}: file not found (already moved?)")

    # iOS
    p.sub(PBXPROJ, rf"PRODUCT_BUNDLE_IDENTIFIER = {q_id}(?=[.;])", f"PRODUCT_BUNDLE_IDENTIFIER = {app_id}", "bundle ids (app + RunnerTests)")
    p.sub(PLIST, rf"(<key>CFBundleDisplayName</key>\s*<string>){q_name}(</string>)", rf"\g<1>{name}\g<2>", "CFBundleDisplayName", 1)
    p.sub(PLIST, rf"(<key>CFBundleName</key>\s*<string>){re.escape(old_pkg)}(</string>)", rf"\g<1>{package[:15]}\g<2>", "CFBundleName", 1)

    # Title in code and PackageInfo mocks in tests
    p.sub(APP_DART, rf"(static const title = '){q_name}(';)", rf"\g<1>{name}\g<2>", "App.title", 1)
    for rel in walk_files(root, ("test", "integration_test"), (".dart",)):
        text = read(root, rel)
        if f"appName: '{old_name}'" in text:
            p.sub(rel, rf"appName: '{q_name}'", f"appName: '{name}'", "PackageInfo appName mock")
        if f"packageName: '{old_id}'" in text:
            p.sub(rel, rf"packageName: '{q_id}'", f"packageName: '{app_id}'", "PackageInfo packageName mock")
    return p


def template_remote(root, tpl):
    """Return the origin URL when it is the template's own repository."""
    remote = tpl.get("remote")
    if not remote:
        return None
    url = subprocess.run(["git", "remote", "get-url", "origin"], cwd=root,
                         capture_output=True, text=True).stdout.strip()
    return url if re.search(rf"[/:]{re.escape(remote)}(\.git)?/?$", url) else None


def cmd_rename(root, args):
    tpl = load_config(root)["template"]
    url = template_remote(root, tpl)
    if url and args.apply:
        print(f"origin is the template's own repository ({url}); rename only in the new app's clone.",
              file=sys.stderr)
        return 3
    package = args.package or derive_package(args.name)
    errors = []
    if not args.name.strip() or NAME_FORBIDDEN & set(args.name):
        errors.append(f"--name must be non-empty and avoid {''.join(sorted(NAME_FORBIDDEN))}")
    if not APP_ID_RE.match(args.app_id):
        errors.append("--app-id must look like com.company.app (lowercase, digits, _; no hyphens)")
    if not PACKAGE_RE.match(package):
        errors.append(f"package '{package}' must be lowercase letters, digits and _ (pass --package)")
    if errors:
        print("\n".join(errors), file=sys.stderr)
        return 2

    plan = build_rename(root, tpl, args.name, args.app_id, package)
    print(f"{'Applying' if args.apply else 'Dry run'}: name={args.name!r} app-id={args.app_id} package={package}")
    for rel, desc in plan.notes:
        print(f"  {rel}: {desc}")
    if plan.problems:
        print("Problems (nothing written):", file=sys.stderr)
        for msg in plan.problems:
            print(f"  {msg}", file=sys.stderr)
        return 1
    if args.apply:
        plan.apply()
        print("Done. Next: flutter pub get, then the checks in SKILL.md.")
    else:
        print("Nothing written. Re-run with --apply.")
    return 0


def git_tracked(root):
    try:
        out = subprocess.run(["git", "ls-files", "--cached", "--others", "--exclude-standard"], cwd=root, capture_output=True, text=True, check=True).stdout
        return [l for l in out.splitlines() if l]
    except (OSError, subprocess.CalledProcessError):
        return list(walk_files(root, (".",), ("",)))


def cmd_check(root, _args):
    cfg = load_config(root)
    tpl = cfg["template"]
    needles = [tpl["package"], tpl["appId"], tpl["displayName"]]
    leftovers, docs, todos, import_only = [], [], [], []

    for rel in git_tracked(root):
        if rel.startswith(".claude/") or rel.split("/")[0] in SKIP_DIRS or "/build/" in rel:
            continue
        path = os.path.join(root, rel)
        try:
            with open(path, encoding="utf-8") as f:
                lines = f.read().splitlines()
        except (UnicodeDecodeError, OSError):
            continue
        hits = [(i, l.strip()[:100]) for i, l in enumerate(lines, 1) if any(n in l for n in needles)]
        if not hits:
            continue
        if rel.endswith(".dart") and all(t.startswith(f"import 'package:{tpl['package']}/") for _, t in hits):
            import_only.append(rel)
            continue
        bucket = docs if rel in DOC_FILES or rel.startswith("docs/") else leftovers
        if len(hits) <= 3:
            bucket.extend(f"{rel}:{i}: {text}" for i, text in hits)
        else:
            bucket.append(f"{rel}: {len(hits)} lines (first at {hits[0][0]}: {hits[0][1]})")

    url = template_remote(root, tpl)
    if url:
        print(f"BLOCKER: origin is the template's own repository ({url}). Bootstrap a clone of a new repository instead.")
    if import_only:
        leftovers.append(f"{len(import_only)} Dart files import package:{tpl['package']}/ (e.g. {import_only[0]})")

    team = tpl.get("developmentTeam")
    if team and os.path.isfile(os.path.join(root, PBXPROJ)) and team in read(root, PBXPROJ):
        todos.append(f"{PBXPROJ}: DEVELOPMENT_TEAM is the template author's ({team}); the human sets their own team in Xcode")
    if os.path.isfile(os.path.join(root, GRADLE)) and 'signingConfigs.getByName("debug")' in read(root, GRADLE):
        todos.append(f"{GRADLE}: release build is signed with the debug key; the human creates the upload keystore")
    if not os.path.isfile(os.path.join(root, ".env.json")):
        todos.append(".env.json missing: copy .env.example.json and fill API_BASE_URL / SENTRY_DSN (git-ignored)")
    hooks = subprocess.run(["git", "config", "core.hooksPath"], cwd=root, capture_output=True, text=True).stdout.strip()
    if hooks != ".githooks":
        todos.append("commit hook off: run `git config core.hooksPath .githooks`")
    # The dev dependency is indented; a config block is a top-level key.
    has_icon_config = re.search(r"^flutter_launcher_icons:", read(root, PUBSPEC), re.M) \
        or os.path.isfile(os.path.join(root, "flutter_launcher_icons.yaml"))
    if not has_icon_config:
        todos.append("launcher icon: default Flutter icon; needs a 1024x1024 PNG from the human and a flutter_launcher_icons config")
    for rel in cfg.get("examplesPaths", []):
        if os.path.isdir(os.path.join(root, rel)):
            todos.append(f"{rel} still present (fine if the human chose to keep the examples)")

    for title, items in (("Template leftovers in code/native files", leftovers),
                         ("Template mentions in docs (rewrite or accept)", docs),
                         ("Open to-dos (report to the human)", todos)):
        if items:
            print(f"{title}:")
            for item in items:
                print(f"  {item}")
    if not (leftovers or docs or todos):
        print("Nothing left from the template.")
    return 1 if leftovers or url else 0


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--root", default=".", help="project root (default: current directory)")
    sub = ap.add_subparsers(dest="cmd", required=True)
    r = sub.add_parser("rename", help="rename package, app id and display name")
    r.add_argument("--name", required=True, help='display name, e.g. "Agenda Pet"')
    r.add_argument("--app-id", required=True, help="Android applicationId / iOS bundle id")
    r.add_argument("--package", help="Dart package name (default: derived from --name)")
    r.add_argument("--apply", action="store_true", help="write the changes (default: dry run)")
    sub.add_parser("check", help="list template leftovers and open to-dos")
    args = ap.parse_args(argv)
    root = os.path.abspath(args.root)
    return cmd_rename(root, args) if args.cmd == "rename" else cmd_check(root, args)


if __name__ == "__main__":
    sys.exit(main())
