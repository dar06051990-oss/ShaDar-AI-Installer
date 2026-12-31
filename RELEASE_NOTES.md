# ShaDar AI Installer v0.2.31 Preview

- Optional Forge slider-bound migration reads static core slider declarations from the selected Forge version.
- Preview changes and select individual sliders; preserve user values, visibility and extension entries. Skip incompatible or ambiguous declarations.
- Bounds-only mode leaves `config.json` and presets untouched. The refresh can also be enabled during regular settings adaptation or transfer.

## Новое

- «Актуализировать только ограничения интерфейса» в разделе миграции Forge: обновляет только существующие `minimum`, `maximum`, `step` основных ползунков.
- Предварительный просмотр и выбор ползунков. Сохранённые значения, видимость и настройки расширений не сбрасываются. Ползунки с конфликтами пропускаются.
- При обычной миграции обновление ограничений включается по желанию.

The project owner confirmed the tested Windows BAT works. All 13 local migration tests passed. This remains a Preview; not every Forge version or hardware configuration has been tested.
