# gsi-builder

Автоматическая сборка crDroid GSI для устройств с 32-битным userspace.

## Цель первой сборки

- ROM: crDroid 9.x
- Android: 13
- Архитектура: **A64 (ARM32 userspace / Binder64)**
- Target-кандидат: `a64_bvN4` (нужно подтвердить для ветки Android 13)
- Формат: system image, vanilla, ext4

> Важно: A64 — это не ARM64 userspace. Вывод Redmi A1+ подтверждает 32-битный userspace (`armeabi-v7a`, `zygote32`), но сам по себе не доказывает Binder64. A64 выбран как целевая конфигурация по запросу; до проверки Binder и успешной загрузки образ не считается совместимым.

## Статус

Инфраструктура проекта подготавливается. Ветка crDroid `13.0` существует, но найденная публичная инструкция с `a64_bvN4` и A64-патчем относится к более новой ветке Android 16. Этот патч нельзя автоматически применять к Android 13. Поэтому workflow требует явно передать совместимый Android 13 A64 patch URL и завершится с понятной ошибкой, если он не указан. Никаких неподтверждённых патчей в исходники не вшито.

## Запуск

1. Подготовить Linux x86_64 self-hosted GitHub Actions runner с метками:
   `self-hosted`, `linux`, `x64`, `android-builder`.
2. Рекомендуемый минимум для полноценной сборки: 8+ CPU threads, 32 GB RAM и 250 GB свободного SSD; больше — лучше.
3. В Settings → Secrets and variables → Actions добавить секрет `RCLONE_CONFIG` (необязательно). Это полный конфиг rclone в формате INI, с remote с именем `gdrive`.
4. В Actions запустить **Build crDroid 13 A64 GSI** и передать URL проверенного A64 patch для Android 13.
5. Результат появится в workflow artifacts; при настроенном Drive также будет скопирован в Google Drive.

Стандартные GitHub-hosted runners не подходят: у них слишком мало диска и RAM. Google Drive используется как внешнее хранилище/кэш, а не как рабочая файловая система сборки.

## Secrets

- `RCLONE_CONFIG` — необязательный полный конфиг rclone (INI). Не коммитьте credentials или токены в репозиторий.

## Структура

- `.github/workflows/build-gsi.yml` — ручной workflow.
- `config/build.env` — параметры первой сборки.
- `scripts/build.sh` — repo sync, подготовка target, сборка и экспорт.
- `scripts/runner-check.sh` — проверка ресурсов runner.
- `scripts/drive.sh` — необязательная синхронизация кэша и результатов с Google Drive.

## Безопасность

Не вставляйте OAuth tokens, service-account JSON или пароли в workflow inputs, логи или коммиты. Используйте GitHub Secrets.
