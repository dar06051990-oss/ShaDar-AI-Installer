# ShaDar AI Installer

**Standard installations. Easier management. No installer lock-in.**

[Русский README](README_RU.md) · [Download v0.2.27 BAT](ShaDar_AI_Installer_v0.2.27.bat) · [Previous releases](https://github.com/dar06051990-oss/ShaDar-AI-Installer/releases)

ShaDar AI Installer is a portable Windows GUI for installing and maintaining ComfyUI, Forge Neo, Forge Classic and the original Forge. It automates ordinary Git and Python environment operations instead of distributing a custom fork or a proprietary runtime. Your installations remain usable independently of the manager.

**Current version: 0.2.27 Preview.** In-place venv recreation and component replacement delete the previous directory after confirmation, without automatic backups. Package lists and settings ZIPs are exported manually. The current GUI is in Russian. Not every installation, upgrade or recovery combination has been tested on real hardware.

## Features

- **Package manager choice:** select uv or pip for new installations and Forge setup continuation. uv remains required for environment creation and wheel version discovery. Original Forge asks whether to install OpenAI CLIP first; if skipped, continue setup later to install it before the native launcher runs. Already working CLIP is detected automatically.

- **Install:** clone the original project repositories into a new, empty folder; choose the core revision and Python version; prepare PyTorch using the official wheel indexes. Stable, Nightly, CUDA and CPU options are available subject to compatible wheels and drivers. Compatible Windows x64 torch versions can be fetched from the official PyTorch indexes for ComfyUI, Forge and environment maintenance. Forge can use its own declared PyTorch requirements.
- **Maintain:** find existing installations, update Git code, install or update custom nodes and extensions, install requirements with protection limited to torch, torchvision and torchaudio, or explicitly select full Forge dependency maintenance including PyTorch.
- **Manage Python environments:** create `venv`, `.venv` or `venv-*`; prepare packages or create an empty environment; switch the active environment; change PyTorch in an existing environment without recreating it (confirmation, dry-run and no automatic backup or rollback); recreate a local environment under its original name without an automatic backup or rollback.
- **Versions and settings:** select tags or commits, save rollback points, export package lists, archive, merge or restore supported settings. These are not full installation or model backups.
- **Forge settings migration:** in installation maintenance, adapt current settings or transfer recognized core settings from another Forge installation. Supports migration in both directions between `PY313` and `PRESET+TORCH215`, retaining newer preset files on rollback. No automatic archive is created. Close Forge first; unknown version transitions are not treated as successful. Extension settings are not migrated.
- **Transfer extensions and custom nodes:** choose individual components; copy the installed version or clone a fresh Git version when available. Recognized Forge extension settings can optionally be transferred; core settings remain separate.
- **Hide Forge presets:** open Forge → Arguments → Hide presets; select architectures using checkboxes. Supported older versions use `PresetArch` and newer versions use `presets/builtin.json`. The launcher uses space-separated values (for example `--disable-preset sd lumina wan`). Models and settings are not deleted.
- **Models:** share model directories using filesystem links or import existing links. Models are not bundled.
- **Forge experimental:** supports the `torch` branch; use upstream-compatible PyTorch/CUDA wheels and drivers.
- **Launch:** configure ports, extra arguments and browser behavior; configure `--uv` and localhost proxy bypass for Forge; generate separate launchers. For Forge, independent checkboxes choose the native `webui-user.bat` or `Start-ShaDar-Forge.bat` for launching and argument editing, with the native file selected by default. ComfyUI launch behavior is unchanged.
- **System:** check Git, uv, VC++ Runtime, compiler tools and CUDA Toolkit; offer installation of missing basics through WinGet, with optional system components installed separately.
- **Cache cleanup:** select uv, pip, Triton, PyTorch compilation and GPU shader caches; preview sizes and report disk-space changes and locked files. Model caches are excluded. Close applications before cleanup; recompilation or downloads may be needed later.
- **Optional ComfyUI add-ons:** ComfyUI-Manager (Git-based custom node) and Crystools.

## Getting started

1. Download `ShaDar_AI_Installer_v0.2.27.bat` [directly from this repository](ShaDar_AI_Installer_v0.2.27.bat).
2. Save it to a local folder and double-click it. The BAT contains the PowerShell/WinForms GUI; no separate EXE wrapper is needed.
3. Select ComfyUI or Forge. For a new installation, choose a new empty directory. For an existing installation, select or scan for its folder.
4. Review the selected versions and the confirmation dialog. Close the target application before maintenance.

## Requirements

- Windows 10/11 x64 with Windows PowerShell 5.1 and Windows Forms.
- Internet access and sufficient disk space for installation and downloads.
- Git, uv and the required VC++ runtime; the installer can offer to install missing components through WinGet. WinGet must be available for that automatic path.
- A compatible GPU/driver and supported PyTorch wheels for GPU generation. CPU installation is available in supported configurations but is not a guarantee of CPU generation compatibility or performance.

## How it works

The installer uses standard Git working trees and ordinary Python environments. It writes its own launchers and maintenance records, and makes changes only for the selected operations. It does not replace Forge or ComfyUI with a custom distribution. You can continue to use Git, uv, and the project's normal launch procedures independently. Optional packages, settings changes, environment recreation and filesystem links can change the selected installation; review prompts and keep backups.

Upstream projects: [ComfyUI](https://github.com/Comfy-Org/ComfyUI), [Forge Neo / Classic](https://github.com/Haoming02/sd-webui-forge-classic) (neo/classic/experimental torch branches), [original Forge](https://github.com/lllyasviel/stable-diffusion-webui-forge).

## Safety and troubleshooting

- Use trusted extension repositories only: their code and dependency installers may execute locally.
- Keep a separate backup of important settings, models and working environments before maintenance. Package protection reduces accidental upgrades but is not a guarantee of compatibility. Stopping an operation does not roll back changes already made by Git or uv.
- Logs and the local installation list are stored under `%LOCALAPPDATA%\ShaDar\AI Installer`. Review logs for private paths or credentials before sharing.
- The current BAT is unsigned. Review the source and verify the checksum in `SHA256SUMS.txt` before running it.
- Report problems in Issues with the installer version, selected project/version, Python/PyTorch/CUDA versions, steps to reproduce and a redacted log.

## Development and license

The BAT is the complete source. Run `ShaDar_AI_Installer_v0.2.27.bat --check` from a Windows command prompt for a PowerShell syntax check (not a functional installation test).

Released under the MIT license. Third-party projects, models and dependencies retain their own licenses. This is an independent community project, not an official installer for any upstream project.
