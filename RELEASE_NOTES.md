# ShaDar AI Installer v0.2.16 Preview

## New features since v0.2.12

- Migrate legacy Forge Neo settings (`PY313` → `PRESET+TORCH215`) from installation maintenance. Preserve old keys, existing new overrides and interface settings. No automatic archive. Close Forge before migration.
- Forge → Arguments → Hide presets: checkbox selection, space-separated `--disable-preset` values, restore all presets, and prevent disabling all detected architectures.
- Detect old `PresetArch` and new `presets/builtin.json` formats, as well as arguments registered through built-in extension preloads. Unsupported versions display an inactive control.
- Preserve existing launcher flags when switching installations and allow explicit `--listen` in the Forge argument editor.

## Новое

- Миграция настроек Forge Neo из старой системы пресетов в новую без обязательного архивирования.
- Выбор скрываемых пресетов через галочки в редакторе аргументов Forge, поддержка старых и новых форматов списка.
- Корректное формирование `--disable-preset sd lumina wan` и сохранение аргументов запуска.

Download and run the BAT on Windows. The GUI is in Russian. This is an unsigned development preview; not every installation scenario has been tested. Legacy preset discovery has been tested in software and the final picker has been checked by the project owner. Full GPU/installation compatibility is not guaranteed.
