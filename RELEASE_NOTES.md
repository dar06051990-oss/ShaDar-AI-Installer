# ShaDar AI Installer v0.2.27 Preview

- Add a uv/pip choice for new ComfyUI and Forge installations and Forge setup continuation; uv still provisions environments and resolves wheel versions.
- Original Forge offers optional OpenAI CLIP installation before choosing the package manager. Detect an existing working CLIP, defer native setup when skipped, and retry via Continue installation. Fall back to official sources pinned to the original CLIP commit.
- Fix pip constraint paths containing spaces, native BAT argument parsing (ignore commented examples), and PyTorch wheel selection and dependency checks.
- Preserve PyTorch protection during routine dependency maintenance. Native launchers remain unchanged.

## Новое

- Выбор UV или PIP при установке.
- Отдельный вопрос об OpenAI CLIP для оригинального Forge; пропущенный CLIP можно доустановить через «Продолжить установку».
- Резервные официальные источники CLIP, исправление путей с пробелами и чтения аргументов родного BAT.
- Сохранена защита PyTorch.

The project owner confirmed the BAT works in their tests. This is the exact unsigned BAT approved for publication; not every installation scenario or hardware configuration has been tested.
