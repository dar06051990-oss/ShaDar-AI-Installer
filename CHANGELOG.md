# Changelog

## v0.2.31 — Preview

- Add optional core Forge slider metadata migration from the selected version's static source declarations, without importing Forge or extensions.
- Preview and select individual sliders. Update only existing `minimum`, `maximum` and `step` entries; skip ambiguous declarations and conflicts with saved values.
- Add a bounds-only mode that leaves `config.json`, presets, saved values, visibility and extension entries unchanged. The refresh is also opt-in during normal settings migration.

## v0.2.30 — Preview

- Include native Forge BAT arguments and user/override presets in settings ZIPs; preserve built-in presets.

## v0.2.29 — Preview

- Restore PyTorch version resolution without forcing an exact torchaudio match to torch; extend NO_PROXY editing to the native Forge BAT.

## v0.2.27 — Preview

- Add a uv/pip choice for new ComfyUI and Forge installations and Forge setup continuation; uv still provisions environments and resolves wheel versions.
- Original Forge offers optional OpenAI CLIP installation before choosing the package manager. Detect an existing working CLIP, defer native setup when skipped, and retry via Continue installation. Fall back to official sources pinned to the original CLIP commit.
- Fix pip constraint paths containing spaces, native BAT argument parsing (ignore commented examples), and PyTorch wheel selection and dependency checks.
- Preserve PyTorch protection during routine dependency maintenance. Native launchers remain unchanged.

## v0.2.26 — Preview

- Recreate local venvs in place without saving the old environment. The existing confirmation, path/process safety checks and PyTorch selection remain. No automatic rollback.
- Replacing extensions/custom nodes no longer retains the previous component folder. The source is staged before the confirmed replacement. Export package lists and settings archives manually; PyTorch changes record previous versions only in the normal log.


## v0.2.25 — Preview

- Add independent per-installation Forge launcher choices for editing arguments and running Forge: native `webui-user.bat` by default, or `Start-ShaDar-Forge.bat`. Preserve the native BAT's other commands and encoding; reject unsupported argument formats. ComfyUI launch behavior is unchanged.
- Support two-way settings migration between `PY313` and `PRESET+TORCH215`, including migration of core settings from another Forge installation. Preserve extension settings and new preset files on rollback; report unknown transitions rather than claiming success.
- Separate extension and custom-node transfer from core settings migration. Select components and copy the existing version or clone a fresh version from Git where available; optionally transfer recognized Forge extension settings.
- Refresh the installation list, remove missing installations on accessible drives and retain records on offline drives; exclude Unsloth's internal copies.
- Add selective uv, pip, Triton, PyTorch, CUDA and shader cache cleanup, show sizes and disk-space changes, and count locked files separately. Display familiar KB/MB/GB/TB units (base 1024). Model caches are excluded.
- Offer standard Forge core dependency maintenance with PyTorch protection or full maintenance including explicit PyTorch selection. Simplify the maintenance buttons and remove the standalone environment-check buttons.

## v0.2.16 — Preview

- Read legacy `PresetArch` enum members and new `presets/builtin.json` architecture lists; retain literal argparse choices where available.
- Scan built-in Forge extension `preload.py` declarations and show diagnostics when preset choices are unavailable.
- Add a checkbox picker for hidden architectures, validate selections, generate space-separated `--disable-preset` values and preserve existing launcher choices, including explicit `--listen`.
- Add Forge settings migration from `PY313` to `PRESET+TORCH215` without automatic archives. Preserve existing overrides, legacy keys and `ui-config.json`; extension-specific presets may require separate adaptation.

## v0.2.12 — Preview

- Change PyTorch in an existing selected virtual environment without recreating it; confirm changes, dry-run dependency resolution and record previous package versions. No automatic rollback.
- Protect only torch, torchvision and torchaudio during routine requirements maintenance.

## v0.2.11

- Share official PyTorch Stable/Nightly wheel version lookup across ComfyUI, Forge and virtual environment preparation.
- Allow manual version selection subject to compatible wheels and dependency resolution.

## v0.2.10 — Preview

- Add a selectable localhost proxy bypass (`NO_PROXY`) to Forge launcher settings and the argument editor. Preserve existing proxy exclusions, import the choice from existing BAT files, and respect it at launch.

## v0.2.9

- Recognize the experimental Forge `torch` branch for installation and maintenance.
- Validate uv flags against the installed Forge argument definitions and preserve uv choices when switching environments.

## v0.2.8

- Expose `--uv` in the Forge argument editor and preserve the selected state when saving launchers.

## v0.2.7 — Preview

- Added direct ComfyUI launch from its maintenance tab and a prompt to generate a missing launcher.
- Retains the installer and environment management improvements from earlier previews.

## v0.2.6

- Allow `venv`, `.venv` and `venv-*` for new local environments.
- Recreate a selected local environment in place with a backup and attempted rollback on errors, or create a separate environment alongside it.
- Support empty environments and stock Forge PyTorch selection during environment preparation.

## v0.2.5

- Install stock Forge PyTorch using the project's declared requirements instead of deferring the entire operation to Forge.
- Separate Stable and Nightly CUDA indexes and resolve compatible package versions before environment creation.
- Leave initial `config.json` creation to Forge.

## Earlier previews

- Added installation and maintenance for ComfyUI and Forge, system prerequisite checks, installation discovery, shared model folders, launchers, version management and settings transfer/archives.

The initial public release is a preview; earlier versions were development builds.
