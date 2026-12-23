#!/usr/bin/env python3
"""
Build academic report PDF and submission ZIP archive from group_config.json.
"""
from __future__ import annotations

import json
import re
import shutil
import subprocess
import sys
import zipfile
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
CONFIG_PATH = REPO_ROOT / "group_config.json"
TYP_PATH = REPO_ROOT / "report" / "bao_cao.typ"
README_PATH = REPO_ROOT / "README.md"
DIST_DIR = REPO_ROOT / "dist"

FORBIDDEN_PDF_RE = re.compile(
    r"TODO|FIXME|Điền|Thành Danh",
    re.IGNORECASE,
)


def run_step(cmd: list[str], label: str, quiet: bool = False) -> str:
    print(f"[BUILD] {label}...")
    proc = subprocess.run(cmd, cwd=str(REPO_ROOT), text=True, capture_output=True)
    if proc.stdout and not quiet:
        print(proc.stdout.strip())
    if proc.stderr:
        print(proc.stderr.strip(), file=sys.stderr)
    if proc.returncode != 0:
        raise RuntimeError(f"{label} failed with exit code {proc.returncode}")
    return proc.stdout


def build_zip(ten_nhom: str, zip_path: Path) -> None:
    prefix = f"CK_{ten_nhom}"
    include_files = [
        REPO_ROOT / "AppPhuongPhapTinh.m",
        REPO_ROOT / "AppPhuongPhapTinh_Designer.mlapp",
        REPO_ROOT / "KhoiChay_App.m",
        REPO_ROOT / "group_config.json",
        REPO_ROOT / "README.md",
        REPO_ROOT / "assets" / "logo_hcmus.png",
    ]
    include_dirs = [
        ("algorithms", "*.m"),
        ("sample_data", "*.csv"),
        ("tests", "*.m"),
    ]

    with zipfile.ZipFile(zip_path, "w", compression=zipfile.ZIP_DEFLATED) as zf:
        for file_path in include_files:
            if not file_path.is_file():
                raise FileNotFoundError(f"Missing required archive file: {file_path}")
            rel = file_path.relative_to(REPO_ROOT)
            zf.write(file_path, arcname=f"{prefix}/{rel.as_posix()}")

        for dir_name, pattern in include_dirs:
            dir_path = REPO_ROOT / dir_name
            files = sorted(dir_path.glob(pattern))
            if not files:
                raise FileNotFoundError(f"No matching {pattern} files in {dir_path}")
            for file_path in files:
                rel = file_path.relative_to(REPO_ROOT)
                zf.write(file_path, arcname=f"{prefix}/{rel.as_posix()}")


def main() -> int:
    if not CONFIG_PATH.is_file():
        raise FileNotFoundError(f"Missing {CONFIG_PATH}")

    cfg = json.loads(CONFIG_PATH.read_text(encoding="utf-8"))
    ten_nhom = str(cfg["group_name"]).strip()
    if not ten_nhom:
        raise ValueError("group_name in group_config.json must be non-empty")

    # 1. Clean old dist artifacts and compile Typst report -> dist/CK_<TenNhom>.pdf
    DIST_DIR.mkdir(parents=True, exist_ok=True)
    for old in list(DIST_DIR.glob("CK_*.pdf")) + list(DIST_DIR.glob("CK_*.zip")):
        old.unlink()
    pdf_path = DIST_DIR / f"CK_{ten_nhom}.pdf"
    zip_path = DIST_DIR / f"CK_{ten_nhom}.zip"

    typst_bin = shutil.which("typst") or "/opt/homebrew/bin/typst"
    run_step(
        [typst_bin, "compile", "--root", str(REPO_ROOT), str(TYP_PATH), str(pdf_path)],
        f"Compile {pdf_path.name} with Typst",
    )

    # 2. Searchable PDF text sanity check
    pdftotext_bin = shutil.which("pdftotext")
    if pdftotext_bin:
        txt = run_step([pdftotext_bin, str(pdf_path), "-"], "Extract PDF text for check", quiet=True)
        match = FORBIDDEN_PDF_RE.search(txt)
        if match:
            raise RuntimeError(f"Unexpected token found in compiled PDF: {match.group(0)!r}")
        for m in cfg["members"]:
            if m["name"] not in txt or m["mssv"] not in txt:
                raise RuntimeError(f"Expected member missing from PDF text: {m['name']} ({m['mssv']})")
        print(f"[CHECK] PDF text is searchable and clean (verified {len(cfg['members'])} members).")

    # 3. Package submission ZIP -> dist/CK_<TenNhom>.zip
    build_zip(ten_nhom, zip_path)
    print(f"[DONE] Built {pdf_path} ({pdf_path.stat().st_size} bytes)")
    print(f"[DONE] Built {zip_path} ({zip_path.stat().st_size} bytes)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
