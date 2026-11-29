#!/usr/bin/env python3
"""Export Project TOWER release builds and package delivery archives + SHA256SUMS."""

from __future__ import annotations

import argparse
import hashlib
import os
import re
import shutil
import subprocess
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BUILDS_DIR = ROOT / "builds"
WIN_STAGE_DIR = BUILDS_DIR / "windows"
NOTICE_FILES = {
    "LICENSE": ROOT / "LICENSE",
    "OFL.txt": ROOT / "assets" / "fonts" / "OFL.txt",
    "GODOT-COPYRIGHT.txt": ROOT / "third-party" / "godot" / "GODOT-COPYRIGHT.txt",
}

WIN_README_TEXT = """Project TOWER {version} — Windows (x86_64)
========================================

启动方式 / Quick Start
----------------------
1. 将整个压缩包解压到任意文件夹（请勿在压缩包预览窗口中直接双击运行）。
2. 确保 ProjectTOWER.exe 与 ProjectTOWER.pck 位于同一目录。
3. 双击 ProjectTOWER.exe 即可开始游戏。

1. Extract the entire archive to any folder before launching.
2. Keep ProjectTOWER.exe and ProjectTOWER.pck in the same folder.
3. Double-click ProjectTOWER.exe to play.

渲染驱动与兼容性说明 / Rendering Driver Compatibility
-----------------------------------------------------
本游戏使用 Godot 4.7 Forward Plus 渲染器，Windows 默认使用 Direct3D 12 (d3d12)。
需要 Windows 10 / 11（64 位）及支持 Direct3D 12 的显卡与驱动。

若遇到无法启动、黑屏或闪退：
1. 请先更新显卡驱动程序。
2. 如仍异常，可尝试使用 Vulkan 后端启动：
   ProjectTOWER.exe --rendering-driver vulkan
   （也可为 ProjectTOWER.exe 创建快捷方式，在“目标”末尾追加 --rendering-driver vulkan）

This game uses the Godot 4.7 Forward Plus renderer with Direct3D 12 (d3d12) by default.
Windows 10/11 (64-bit) and a Direct3D 12-capable GPU/driver are required.
If you encounter startup crashes or rendering issues, update your GPU driver or launch with:
  ProjectTOWER.exe --rendering-driver vulkan
"""


def read_project_version() -> str:
    text = (ROOT / "project.godot").read_text(encoding="utf-8")
    match = re.search(r'^config/version="([^"]+)"', text, re.MULTILINE)
    if not match:
        raise RuntimeError("Could not find config/version in project.godot")
    return match.group(1).strip()


def find_godot(explicit: str | None) -> str:
    if explicit:
        return explicit
    for candidate in ("godot", "/Applications/Godot.app/Contents/MacOS/Godot"):
        found = shutil.which(candidate) if os.sep not in candidate else (candidate if Path(candidate).exists() else None)
        if found:
            return found
    raise RuntimeError("Godot executable not found. Pass --godot /path/to/Godot.")


def run(cmd: list[str]) -> subprocess.CompletedProcess[str]:
    print("+", " ".join(cmd), flush=True)
    return subprocess.run(cmd, cwd=ROOT, text=True)


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as fh:
        for chunk in iter(lambda: fh.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def add_notices(archive: zipfile.ZipFile, folder: str = "") -> None:
    for name, source in NOTICE_FILES.items():
        archive.write(source, f"{folder}/{name}" if folder else name)


def package_windows(godot: str, version: str) -> Path:
    if WIN_STAGE_DIR.exists():
        shutil.rmtree(WIN_STAGE_DIR)
    WIN_STAGE_DIR.mkdir(parents=True, exist_ok=True)
    exe_path = WIN_STAGE_DIR / "ProjectTOWER.exe"
    pck_path = WIN_STAGE_DIR / "ProjectTOWER.pck"

    res = run([godot, "--headless", "--path", str(ROOT), "--export-release", "Windows Desktop", str(exe_path)])
    if res.returncode != 0 or not exe_path.exists() or not pck_path.exists():
        raise RuntimeError("Windows release export failed or missed ProjectTOWER.exe / ProjectTOWER.pck")

    folder_name = f"ProjectTOWER-{version}-win-x86_64"
    zip_path = BUILDS_DIR / f"{folder_name}.zip"
    if zip_path.exists():
        zip_path.unlink()

    readme_content = WIN_README_TEXT.format(version=version).replace("\n", "\r\n")
    with zipfile.ZipFile(zip_path, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
        zf.write(exe_path, f"{folder_name}/ProjectTOWER.exe")
        zf.write(pck_path, f"{folder_name}/ProjectTOWER.pck")
        add_notices(zf, folder_name)
        zf.writestr(f"{folder_name}/README-WIN.txt", readme_content.encode("utf-8"))

    print(f"Packaged Windows archive: {zip_path} ({zip_path.stat().st_size:,} bytes)")
    return zip_path


def package_macos(godot: str, version: str) -> Path | None:
    zip_path = BUILDS_DIR / f"ProjectTOWER-{version}-macOS-universal.zip"
    if zip_path.exists():
        zip_path.unlink()
    res = run([godot, "--headless", "--path", str(ROOT), "--export-release", "macOS", str(zip_path)])
    if res.returncode != 0 or not zip_path.exists():
        print("Warning: macOS release export did not complete cleanly; skipping macOS artifact.", file=sys.stderr)
        return None
    with zipfile.ZipFile(zip_path, "a", compression=zipfile.ZIP_DEFLATED) as archive:
        add_notices(archive)
    print(f"Packaged macOS archive: {zip_path} ({zip_path.stat().st_size:,} bytes)")
    return zip_path


def main() -> int:
    parser = argparse.ArgumentParser(description="Export and package Project TOWER release artifacts.")
    parser.add_argument("--godot", default=None, help="Path to Godot executable")
    parser.add_argument("--skip-macos", action="store_true", help="Only export Windows release")
    parser.add_argument("--skip-windows", action="store_true", help="Only export macOS release")
    args = parser.parse_args()

    version = read_project_version()
    godot = find_godot(args.godot)
    BUILDS_DIR.mkdir(parents=True, exist_ok=True)

    artifacts: list[Path] = []
    if not args.skip_windows:
        artifacts.append(package_windows(godot, version))
    if not args.skip_macos:
        mac_zip = package_macos(godot, version)
        if mac_zip is not None:
            artifacts.append(mac_zip)

    if not artifacts:
        print("No release artifacts were produced.", file=sys.stderr)
        return 1

    sums_path = BUILDS_DIR / "SHA256SUMS.txt"
    lines = [f"{sha256_file(path)}  {path.name}\n" for path in artifacts]
    sums_path.write_text("".join(lines), encoding="utf-8")
    print(f"Wrote checksums: {sums_path}")
    for line in lines:
        print(" ", line.strip())
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
