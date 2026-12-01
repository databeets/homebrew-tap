#!/usr/bin/env python3
"""Release helper for the databeets Homebrew tap.

Updates version and SHA-256 checksums in:
  - Formula/kaban.rb (including optional web-dist SHA-256 and uv.lock wheel resources)
  - Formula/kaban-dispatcher.rb
  - Casks/kaban-mac.rb

Stdlib-only (Python 3.11+).
"""

from __future__ import annotations

import argparse
import difflib
import hashlib
import re
import sys
import tomllib
from pathlib import Path
from typing import Any

REPO_ROOT = Path(__file__).resolve().parent.parent
KABAN_FORMULA = REPO_ROOT / "Formula" / "kaban.rb"
DISPATCHER_FORMULA = REPO_ROOT / "Formula" / "kaban-dispatcher.rb"
MAC_CASK = REPO_ROOT / "Casks" / "kaban-mac.rb"

RESOURCES_BEGIN = "  # BEGIN PYTHON RESOURCES"
RESOURCES_END = "  # END PYTHON RESOURCES"

_SHA256_RE = re.compile(r"^[0-9a-f]{64}$")
_VERSION_RE = re.compile(r"^\d+\.\d+\.\d+(?:[-+][0-9A-Za-z.-]+)?$")

_PLATFORM_WHEELS: tuple[tuple[str, str, tuple[str, ...]], ...] = (
    ("on_macos", "on_arm", ("cp314-cp314-macosx_", "_arm64.whl")),
    ("on_macos", "on_intel", ("cp314-cp314-macosx_", "_x86_64.whl")),
    ("on_linux", "on_arm", ("cp314-cp314-manylinux", "_aarch64.whl")),
    ("on_linux", "on_intel", ("cp314-cp314-manylinux", "_x86_64.whl")),
)


def compute_sha256(path: Path) -> str:
    """Compute the lowercase hex SHA-256 digest of a local file."""
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def validate_sha256(value: str, label: str) -> str:
    normalized = value.strip().lower().removeprefix("sha256:")
    if not _SHA256_RE.match(normalized):
        raise ValueError(f"{label} must be a 64-character hex SHA-256 digest, got: {value!r}")
    return normalized


def validate_version(value: str) -> str:
    normalized = value.strip().removeprefix("v")
    if not _VERSION_RE.match(normalized):
        raise ValueError(f"version must look like X.Y.Z, got: {value!r}")
    return normalized


def resolve_sha256(sha256_arg: str | None, file_arg: Path | None, label: str) -> str | None:
    if sha256_arg and file_arg:
        raise ValueError(f"pass either {label} SHA-256 or file path, not both")
    if file_arg is not None:
        if not file_arg.is_file():
            raise FileNotFoundError(f"file not found: {file_arg}")
        return compute_sha256(file_arg)
    if sha256_arg is not None:
        return validate_sha256(sha256_arg, label)
    return None


def _replace_once(text: str, pattern: str, replacement: str, label: str) -> str:
    updated, count = re.subn(pattern, replacement, text, count=1, flags=re.MULTILINE)
    if count != 1:
        raise ValueError(f"failed to locate {label} pattern in target file")
    return updated


def bump_kaban_formula(
    text: str,
    *,
    version: str | None = None,
    sha256: str | None = None,
    web_sha256: str | None = None,
    uv_lock: Path | None = None,
) -> str:
    updated = text

    if version is not None:
        updated = _replace_once(
            updated,
            r'(url "https://github\.com/databeets/kaban/archive/refs/tags/v)[^"]+(\.tar\.gz")',
            rf"\g<1>{version}\g<2>",
            "kaban source URL",
        )
        updated = _replace_once(
            updated,
            r'(url "https://github\.com/databeets/kaban/releases/download/v)[^/]+(/kaban-web-v)[^"]+(\.tar\.gz")',
            rf"\g<1>{version}\g<2>{version}\g<3>",
            "kaban web-dist URL",
        )

    if sha256 is not None:
        updated = _replace_once(
            updated,
            r'(url "https://github\.com/databeets/kaban/archive/refs/tags/v[^"]+\.tar\.gz"\n\s+sha256 ")[0-9a-f]{64}(")',
            rf"\g<1>{sha256}\g<2>",
            "kaban source sha256",
        )

    if web_sha256 is not None:
        updated = _replace_once(
            updated,
            r'(url "https://github\.com/databeets/kaban/releases/download/v[^"]+\.tar\.gz"\n\s+sha256 ")[0-9a-f]{64}(")',
            rf"\g<1>{web_sha256}\g<2>",
            "kaban web-dist sha256",
        )

    if uv_lock is not None:
        resources_block = render_python_resources(uv_lock)
        start = updated.find(RESOURCES_BEGIN)
        end = updated.find(RESOURCES_END)
        if start == -1 or end == -1 or end < start:
            raise ValueError(
                f"could not find {RESOURCES_BEGIN!r} .. {RESOURCES_END!r} markers in {KABAN_FORMULA.name}"
            )
        updated = updated[:start] + resources_block + updated[end + len(RESOURCES_END) :]

    return updated


def bump_dispatcher_formula(
    text: str,
    *,
    version: str | None = None,
    sha256: str | None = None,
) -> str:
    updated = text
    if version is not None:
        updated = _replace_once(
            updated,
            r'(url "https://github\.com/databeets/kaban-dispatcher/archive/refs/tags/v)[^"]+(\.tar\.gz")',
            rf"\g<1>{version}\g<2>",
            "kaban-dispatcher source URL",
        )
    if sha256 is not None:
        updated = _replace_once(
            updated,
            r'(sha256 ")[0-9a-f]{64}(")',
            rf"\g<1>{sha256}\g<2>",
            "kaban-dispatcher sha256",
        )
    return updated


def bump_mac_cask(
    text: str,
    *,
    version: str | None = None,
    sha256: str | None = None,
    no_check: bool = False,
) -> str:
    updated = text
    if version is not None:
        updated = _replace_once(
            updated,
            r'^(\s+version ")[^"]+(")$',
            rf"\g<1>{version}\g<2>",
            "kaban-mac version",
        )
    if no_check:
        updated = _replace_once(
            updated,
            r'^(\s+sha256 )(?::no_check|"[0-9a-f]{64}")$',
            r"\g<1>:no_check",
            "kaban-mac sha256",
        )
    elif sha256 is not None:
        updated = _replace_once(
            updated,
            r'^(\s+sha256 )(?::no_check|"[0-9a-f]{64}")$',
            rf'\g<1>"{sha256}"',
            "kaban-mac sha256",
        )
    return updated


def _pick_platform_wheel(wheels: list[dict[str, Any]], substrings: tuple[str, ...]) -> dict[str, Any]:
    matches = [w for w in wheels if all(part in w["url"] for part in substrings)]
    if not matches:
        raise ValueError(f"no matching wheel found for {substrings!r}")
    # Prefer the newest wheel URL deterministically if multiple manylinux tags match.
    matches.sort(key=lambda w: w["url"])
    return matches[0]


def _format_resource(name: str, wheel: dict[str, Any], indent: str) -> list[str]:
    sha = validate_sha256(str(wheel["hash"]), f"{name} wheel hash")
    return [
        f'{indent}resource "{name}" do',
        f'{indent}  url "{wheel["url"]}",',
        f"{indent}      using: :nounzip",
        f'{indent}  sha256 "{sha}"',
        f"{indent}end",
    ]


def render_python_resources(uv_lock: Path, root_package: str = "kaban-server") -> str:
    """Generate Homebrew wheel resource blocks from a uv.lock file."""
    data = tomllib.loads(uv_lock.read_text(encoding="utf-8"))
    packages: dict[str, dict[str, Any]] = {p["name"]: p for p in data.get("package", [])}
    if root_package not in packages:
        raise ValueError(f"package {root_package!r} not found in {uv_lock}")

    seen: set[str] = set()
    queue = [root_package]
    while queue:
        current = queue.pop(0)
        if current in seen:
            continue
        seen.add(current)
        for dep in packages.get(current, {}).get("dependencies", []):
            queue.append(dep["name"])
    seen.discard(root_package)

    pure_names: list[str] = []
    platform_names: list[str] = []
    for name in sorted(seen):
        wheels = packages[name].get("wheels", [])
        if any("py3-none-any.whl" in w["url"] for w in wheels):
            pure_names.append(name)
        else:
            platform_names.append(name)

    lines: list[str] = [
        RESOURCES_BEGIN,
        f"  # Runtime Python wheels locked from kaban/server/uv.lock ({len(seen)} packages).",
        "  # Regenerate via `scripts/bump.py kaban --sync-resources /path/to/kaban/server/uv.lock`.",
    ]

    for name in pure_names:
        wheel = next(w for w in packages[name]["wheels"] if "py3-none-any.whl" in w["url"])
        lines.extend(_format_resource(name, wheel, "  "))
        lines.append("")

    if platform_names:
        for os_block in ("on_macos", "on_linux"):
            lines.append(f"  {os_block} do")
            for idx, arch_block in enumerate(("on_arm", "on_intel")):
                substrings = next(
                    parts for os_k, arch_k, parts in _PLATFORM_WHEELS
                    if os_k == os_block and arch_k == arch_block
                )
                lines.append(f"    {arch_block} do")
                for pkg_idx, name in enumerate(platform_names):
                    wheel = _pick_platform_wheel(packages[name]["wheels"], substrings)
                    lines.extend(_format_resource(name, wheel, "      "))
                    if pkg_idx + 1 < len(platform_names):
                        lines.append("")
                lines.append("    end")
                if idx == 0:
                    lines.append("")
            lines.append("  end")
            lines.append("")

    while lines and lines[-1] == "":
        lines.pop()
    lines.append(RESOURCES_END)
    return "\n".join(lines)


def apply_update(path: Path, new_content: str, *, dry_run: bool) -> bool:
    old_content = path.read_text(encoding="utf-8")
    if old_content == new_content:
        print(f"No changes in {path.relative_to(REPO_ROOT)}")
        return False

    if dry_run:
        diff = difflib.unified_diff(
            old_content.splitlines(keepends=True),
            new_content.splitlines(keepends=True),
            fromfile=str(path.relative_to(REPO_ROOT)),
            tofile=str(path.relative_to(REPO_ROOT)),
        )
        sys.stdout.writelines(diff)
        return True

    path.write_text(new_content, encoding="utf-8")
    print(f"Updated {path.relative_to(REPO_ROOT)}")
    return True


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        description="Bump version, SHA-256 checksums, or Python wheel resources in databeets/homebrew-tap."
    )
    sub = parser.add_subparsers(dest="target", required=True)

    p_kaban = sub.add_parser("kaban", help="Update Formula/kaban.rb")
    p_kaban.add_argument("--version", help="Release version (e.g. 0.1.0 or v0.1.0)")
    p_kaban.add_argument("--sha256", help="Source tarball SHA-256")
    p_kaban.add_argument("--file", type=Path, help="Compute source tarball SHA-256 from local file")
    p_kaban.add_argument("--web-sha256", help="Pre-built web-dist tarball SHA-256")
    p_kaban.add_argument("--web-file", type=Path, help="Compute web-dist SHA-256 from local file")
    p_kaban.add_argument(
        "--sync-resources",
        type=Path,
        metavar="UV_LOCK",
        help="Regenerate Python wheel resources from kaban/server/uv.lock",
    )
    p_kaban.add_argument("--dry-run", action="store_true", help="Print unified diff without writing")

    p_disp = sub.add_parser("kaban-dispatcher", help="Update Formula/kaban-dispatcher.rb")
    p_disp.add_argument("--version", help="Release version (e.g. 0.1.0 or v0.1.0)")
    p_disp.add_argument("--sha256", help="Source tarball SHA-256")
    p_disp.add_argument("--file", type=Path, help="Compute source tarball SHA-256 from local file")
    p_disp.add_argument("--dry-run", action="store_true", help="Print unified diff without writing")

    p_mac = sub.add_parser("kaban-mac", help="Update Casks/kaban-mac.rb")
    p_mac.add_argument("--version", help="Release version (e.g. 0.1.0 or v0.1.0)")
    p_mac.add_argument("--sha256", help="Kaban-vX.Y.Z.zip SHA-256")
    p_mac.add_argument("--file", type=Path, help="Compute zip SHA-256 from local file")
    p_mac.add_argument("--no-check", action="store_true", help="Set sha256 :no_check")
    p_mac.add_argument("--dry-run", action="store_true", help="Print unified diff without writing")

    return parser


def main(argv: list[str] | None = None) -> int:
    parser = build_parser()
    args = parser.parse_args(argv)

    try:
        version = validate_version(args.version) if args.version else None

        if args.target == "kaban":
            sha = resolve_sha256(args.sha256, args.file, "source")
            web_sha = resolve_sha256(args.web_sha256, args.web_file, "web-dist")
            if not any((version, sha, web_sha, args.sync_resources)):
                parser.error("kaban: pass at least one of --version, --sha256/--file, --web-sha256/--web-file, or --sync-resources")
            updated = bump_kaban_formula(
                KABAN_FORMULA.read_text(encoding="utf-8"),
                version=version,
                sha256=sha,
                web_sha256=web_sha,
                uv_lock=args.sync_resources,
            )
            apply_update(KABAN_FORMULA, updated, dry_run=args.dry_run)

        elif args.target == "kaban-dispatcher":
            sha = resolve_sha256(args.sha256, args.file, "source")
            if not any((version, sha)):
                parser.error("kaban-dispatcher: pass at least one of --version or --sha256/--file")
            updated = bump_dispatcher_formula(
                DISPATCHER_FORMULA.read_text(encoding="utf-8"),
                version=version,
                sha256=sha,
            )
            apply_update(DISPATCHER_FORMULA, updated, dry_run=args.dry_run)

        elif args.target == "kaban-mac":
            if args.no_check and (args.sha256 or args.file):
                parser.error("kaban-mac: --no-check cannot be combined with --sha256 or --file")
            sha = resolve_sha256(args.sha256, args.file, "cask")
            if not any((version, sha, args.no_check)):
                parser.error("kaban-mac: pass at least one of --version, --sha256/--file, or --no-check")
            updated = bump_mac_cask(
                MAC_CASK.read_text(encoding="utf-8"),
                version=version,
                sha256=sha,
                no_check=args.no_check,
            )
            apply_update(MAC_CASK, updated, dry_run=args.dry_run)

    except (OSError, ValueError) as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 1

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
