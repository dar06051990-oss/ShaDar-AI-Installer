# ShaDar AI Installer

**Standard installations. Easier management. No installer lock-in.**

[Краткая инструкция на русском](#краткая-инструкция-на-русском) · [Русский README](README_RU.md) · [Download v0.2.31 BAT](ShaDar_AI_Installer_v0.2.31.bat) · [Previous releases](https://github.com/dar06051990-oss/ShaDar-AI-Installer/releases)

ShaDar AI Installer is a portable Windows GUI for installing and maintaining ComfyUI, Forge Neo, Forge Classic and the original Forge. It automates ordinary Git and Python environment operations instead of distributing a custom fork or a proprietary runtime. Your installations remain usable independently of the manager.

**Current version: 0.2.31 Preview.** In-place venv recreation and component replacement delete the previous directory after confirmation, without automatic backups. Package lists and settings ZIPs are exported manually. The current GUI is in Russian. Not every installation, upgrade or recovery combination has been tested on real hardware.

**Changes in v0.2.31:** Optional Forge slider-bound migration reads static core slider declarations from the selected installation. Review and select changes to `minimum`, `maximum` and `step`; saved values and visibility are preserved. The bounds-only mode does not modify `config.json`, presets or extension entries.

**Changes in v0.2.30:** Settings ZIP archives now include native Forge BAT arguments separately from the ShaDar launcher, and `presets/overrides.json` and `presets/user.json`. The built-in `presets/builtin.json` is not overwritten.

**Changes in v0.2.29:** Fixed PyTorch version resolution by restoring the v0.2.26 behavior (no forced exact torchaudio version derived from torch). The NO_PROXY checkbox now edits the native Forge `webui-user.bat` as well as the ShaDar launcher. Native BAT edits preserve other arguments and ordinary proxy exceptions; complex custom proxy commands are left for manual editing.

## Features

- **Package manager choice:** select uv or pip for new installations and Forge setup continuation. uv remains required for environment creation and wheel version discovery. Original Forge asks whether to install OpenAI CLIP first; if skipped, continue setup later to install it before the native launcher runs. Already working CLIP is detected automatically.

- **Install:** clone the original project repositories into a new, empty folder; choose the core revision and Python version; prepare PyTorch using the official wheel indexes. Stable, Nightly, CUDA and CPU options are available subject to compatible wheels and drivers. Compatible Windows x64 torch versions can be fetched from the official PyTorch indexes for ComfyUI, Forge and environment maintenance. Forge can use its own declared PyTorch requirements.
- **Maintain:** find existing installations, update Git code, install or update custom nodes and extensions, install requirements with protection limited to torch, torchvision and torchaudio, or explicitly select full Forge dependency maintenance including PyTorch.
- **Manage Python environments:** create `venv`, `.venv` or `venv-*`; prepare packages or create an empty environment; switch the active environment; change PyTorch in an existing environment without recreating it (confirmation, dry-run and no automatic backup or rollback); recreate a local environment under its original name without an automatic backup or rollback.
- **Versions and settings:** select tags or commits, save rollback points, export package lists, archive, merge or restore supported settings. These are not full installation or model backups.
- **Forge settings migration:** in installation maintenance, adapt current settings or transfer recognized core settings from another Forge installation. Supports migration in both directions between `PY313` and `PRESET+TORCH215`, retaining newer preset files on rollback. No automatic archive is created. Close Forge first; unknown version transitions are not treated as successful. Extension settings are not migrated.
- **Forge slider bounds:** optional refresh of statically identifiable core sliders with per-slider selection, preview and conflict checks. Dynamic/ambiguous declarations and incompatible saved values are skipped.
- **Transfer extensions and custom nodes:** choose individual components; copy the installed version or clone a fresh Git version when available. Recognized Forge extension settings can optionally be transferred; core settings remain separate.
- **Hide Forge presets:** open Forge → Arguments → Hide presets; select architectures using checkboxes. Supported older versions use `PresetArch` and newer versions use `presets/builtin.json`. The launcher uses space-separated values (for example `--disable-preset sd lumina wan`). Models and settings are not deleted.
- **Models:** share model directories using filesystem links or import existing links. Models are not bundled.
- **Forge experimental:** supports the `torch` branch; use upstream-compatible PyTorch/CUDA wheels and drivers.
- **Launch:** configure ports, extra arguments and browser behavior; configure `--uv` and localhost proxy bypass for Forge; generate separate launchers. For Forge, independent checkboxes choose the native `webui-user.bat` or `Start-ShaDar-Forge.bat` for launching and argument editing, with the native file selected by default. ComfyUI launch behavior is unchanged.
- **System:** check Git, uv, VC++ Runtime, compiler tools and CUDA Toolkit; offer installation of missing basics through WinGet, with optional system components installed separately.
- **Cache cleanup:** select uv, pip, Triton, PyTorch compilation and GPU shader caches; preview sizes and report disk-space changes and locked files. Model caches are excluded. Close applications before cleanup; recompilation or downloads may be needed later.
- **Optional ComfyUI add-ons:** ComfyUI-Manager (Git-based custom node) and Crystools.

## Getting started

1. Download `ShaDar_AI_Installer_v0.2.31.bat` [directly from this repository](ShaDar_AI_Installer_v0.2.31.bat).
2. Save it to a local folder and double-click it. The BAT contains the PowerShell/WinForms GUI; no separate EXE wrapper is needed.
3. Select ComfyUI or Forge. For a new installation, choose a new empty directory. For an existing installation, select or scan for its folder.
4. Review the selected versions and the confirmation dialog. Close the target application before maintenance.

## Краткая инструкция на русском

### 1. Установка и обслуживание

1. Скачайте актуальный BAT из репозитория и запустите его. Отдельная EXE не нужна.
2. Выберите страницу **Forge** или **ComfyUI**, версию сборки, новую пустую папку, Python и подходящий PyTorch. При новой установке выберите uv или pip.
3. Для существующей сборки откройте **Сборки** → **Поиск на всех дисках** или **Добавить вручную**. В разделе **Управление сборкой** доступны версии ядра, venv, PyTorch и настройки.
4. Для обновления ядра используйте **Обновить Forge** или **Обновить ComfyUI**. При обновлении зависимостей Forge доступны **Стандартное (без PyTorch)** и **Полное (включая PyTorch)**. Если нужно завершить установку Forge, нажмите **Продолжить установку**.

### 2. Перенос расширений и нод в другую сборку

1. Подготовьте целевую сборку с Python и PyTorch. Полностью закройте обе сборки.
2. Откройте **Управление сборкой** и в верхнем списке выберите сборку, **в которую** переносите данные.
3. В разделе **Настройки и резервные копии** нажмите **Перенос расширений и нод**.
4. Выберите режим:
   - **Только расширения Forge** — без распознаваемых локальных настроек расширений.
   - **Расширения Forge + их настройки** — перенос расширений и поддерживаемых файлов их настроек.
   - **Кастомные ноды ComfyUI** — перенос выбранных кастомных нод.
5. Укажите исходную сборку, отметьте нужные компоненты и для каждого выберите **Копировать из исходной сборки**, **Скачать свежую версию с Git** (если доступно) или **Пропустить**.
6. Проверьте источник и назначение, затем подтвердите операцию. Зависимости устанавливаются в окружение назначения с защитой PyTorch.

При согласии на замену уже установленного компонента его прежняя папка удаляется без автоматической резервной копии. Настройки ядра, модели, BAT и venv эта операция не переносит.

### 3. Перенос и адаптация настроек ядра Forge

В разделе **Управление сборкой** выберите целевую сборку Forge и нажмите **Миграция настроек Forge**:

- **Перенести настройки из другого Forge** — выберите исходную сборку и подтвердите предложенные изменения. Переносятся распознанные совместимые настройки ядра, интерфейса и пресетов; расширения не переустанавливаются.
- **Адаптировать текущие настройки** — после обновления Forge закройте его, выберите обновлённую сборку в «Управление сборкой», нажмите «Миграция настроек Forge» → «Адаптировать текущие настройки» и подтвердите предложенные изменения. Поддерживаются переходы между форматами `PY313` и `PRESET+TORCH215`. Создавать или восстанавливать ZIP не требуется.
- **Актуализировать только ограничения интерфейса** — обновляются только существующие `minimum`, `maximum` и `step` однозначно распознанных основных ползунков в `ui-config.json`. Снимите отметки с ползунков, диапазоны которых меняли вручную. Сохранённые значения и видимость, `config.json`, пресеты и настройки расширений остаются без изменений. Если новый диапазон конфликтует с сохранённым значением, ползунок пропускается. Эту функцию также можно включить при адаптации или переносе настроек.

Миграция работает со стандартным расположением настроек. Неподдерживаемые параметры могут быть пропущены. Перед операцией закройте Forge и проверьте журнал изменений.

### 4. Резервное копирование и восстановление настроек (ZIP)

ZIP предназначен для резервного копирования и восстановления поддерживаемых файлов настроек. Он не обновляет формат настроек Forge. Для адаптации после обновления Forge используйте «Миграция настроек Forge» → «Адаптировать текущие настройки» (пункт 3), без создания ZIP.

1. В **Управление сборкой** выберите исходную сборку и нажмите **Создать ZIP настроек**.
2. Отметьте только нужные категории, например **Основные настройки интерфейса и пресеты**, **Настройки расширений / нод (известные JSON)** или **Стили, последний промт, история / избранное**. Для ComfyUI можно также выбрать рабочие процессы.
3. Сохраните ZIP. В верхнем списке выберите целевую сборку и нажмите **Восстановить ZIP**.
4. Откройте сохранённый ZIP, отметьте категории для восстановления и выберите один из режимов:
   - **Заменить файлы настроек** — обновить выбранные файлы значениями из архива, включая уже существующие файлы.
   - **Объединить (сохранить существующее)** — оставить существующие значения JSON и добавить недостающие. Уже существующие рабочие процессы и прочие не-JSON файлы сохраняются.
5. Подтвердите восстановление и запустите целевую сборку после завершения.

Архив не содержит моделей, кода расширений или venv. Настройки отсутствующих расширений/нод пропускаются. Для переноса между разными форматами настроек ядра Forge используйте миграцию из пункта 3, а ZIP — для совместимых файлов.

**Важно:** полностью закрывайте исходную и целевую сборки перед переносом/восстановлением. Автоматический резервный ZIP не создаётся; перед заменой сохраните отдельный архив настроек назначения. ZIP может содержать личные данные и токены — не публикуйте его.

### 5. Запуск сборки

Forge можно запускать через родной `webui-user.bat` или созданный установщиком `Start-ShaDar-Forge.bat`. Для запуска и редактирования аргументов предусмотрены отдельные галочки; по умолчанию используется родной BAT. Для ComfyUI используется BAT установщика.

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

The BAT is the complete source. Run `ShaDar_AI_Installer_v0.2.31.bat --check` from a Windows command prompt for a PowerShell syntax check (not a functional installation test).

Released under the MIT license. Third-party projects, models and dependencies retain their own licenses. This is an independent community project, not an official installer for any upstream project.
