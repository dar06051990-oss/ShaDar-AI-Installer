# ShaDar AI Installer v0.2.25 Preview

## Changes since v0.2.16

- Add independent per-installation Forge launcher choices for editing arguments and running Forge: native `webui-user.bat` by default, or `Start-ShaDar-Forge.bat`. Preserve the native BAT's other commands and encoding; reject unsupported argument formats. ComfyUI launch behavior is unchanged.
- Support two-way settings migration between `PY313` and `PRESET+TORCH215`, including migration of core settings from another Forge installation. Preserve extension settings and new preset files on rollback; report unknown transitions rather than claiming success.
- Separate extension and custom-node transfer from core settings migration. Select components and copy the existing version or clone a fresh version from Git where available; optionally transfer recognized Forge extension settings.
- Refresh the installation list, remove missing installations on accessible drives and retain records on offline drives; exclude Unsloth's internal copies.
- Add selective uv, pip, Triton, PyTorch, CUDA and shader cache cleanup, show sizes and disk-space changes, and count locked files separately. Display familiar KB/MB/GB/TB units (base 1024). Model caches are excluded.
- Offer standard Forge core dependency maintenance with PyTorch protection or full maintenance including explicit PyTorch selection. Simplify the maintenance buttons and remove the standalone environment-check buttons.

## Новое

- Независимый выбор BAT запуска и редактора аргументов Forge; родной BAT по умолчанию.
- Миграция настроек ядра в обе стороны и перенос из другой сборки.
- Перенос расширений и кастомных нод: копирование или Git.
- Очистка кэшей с выбором, размерами и итогом освобождения места.
- Стандартное или полное обновление зависимостей Forge, упрощённые кнопки, актуализация списка сборок.

This is an unsigned development preview. The exact BAT is the version approved for repository publication by the project owner. Not every Windows installation or GPU configuration has been tested. Close target applications before maintenance and back up important settings.
