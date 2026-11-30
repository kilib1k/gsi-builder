# gsi-builder

Автоматизация сборки crDroid GSI для устройств с 32-битным userspace.

## Цель первой сборки

- ROM: crDroid 9.x
- Android: 13
- Архитектура: **A64 (ARM32 userspace / Binder64)**
- Target-кандидат: `a64_bvN4` (не подтверждён для Android 13)
- Сборка: vanilla, ext4, `systemimage`

> Redmi A1+ сообщает `armeabi-v7a` и `zygote32`, то есть установленная система 32-битная. Это ещё не доказывает Binder64. A64 выбран как целевая архитектура по запросу; совместимость образа нужно подтвердить отдельно.

## Текущий статус: build scaffold

Ветка crDroid `13.0` существует, но её README описывает обычную device-ROM сборку, а не GSI. Ветка GSI helper-репозитория, где документированы `a64_bvN4` и A64-патч, относится к Android 16. Поэтому нельзя честно утверждать, что одной команды `repo init` на crDroid 13 достаточно для A64 GSI.

Workflow уже подготовлен, но для реальной сборки Android 13 нужны **две проверенные вещи**:
1. GSI local-manifest repository и branch, добавляющие Treble/GSI build targets в Android 13 tree.
2. A64 conversion patch, который применяется к этому Android 13 tree.

Обе зависимости передаются вручную в workflow inputs, чтобы не зашивать неподтверждённые ссылки. Скрипт проверяет patch через `git apply --check` до применения.

## Запуск

1. Нужен Linux x86_64 self-hosted GitHub Actions runner с labels `self-hosted`, `linux`, `x64`, `android-builder`.
2. Рекомендуется 8+ CPU threads, 32 GB RAM и минимум 250 GB свободного SSD.
3. При необходимости добавьте Actions secret `RCLONE_CONFIG`: полный rclone INI config с remote `gdrive`.
4. Откройте Actions → **Build crDroid 13 A64 GSI** и передайте:
   - `gsi_manifest_url`
   - `gsi_manifest_branch`
   - `patch_url`
5. Результат появится в workflow artifacts; если настроен rclone, копия попадёт в Google Drive.

Обычный GitHub-hosted runner не подходит для полной Android-сборки из-за ограниченных ресурсов. Google Drive — хранилище кэша и результатов, не замена локальному SSD runner'а.

## Secrets

- `RCLONE_CONFIG` — необязательный полный конфиг rclone. Не коммитьте credentials, OAuth tokens или service-account JSON.

## Структура

- `.github/workflows/build-gsi.yml` — ручной workflow.
- `config/build.env` — базовые параметры crDroid.
- `scripts/build.sh` — sync, manifest, patch, build и экспорт.
- `scripts/runner-check.sh` — проверка ресурсов runner.
- `scripts/drive.sh` — необязательная интеграция Google Drive.

## Безопасность

Не передавайте секреты через workflow inputs и не печатайте их в логах.
