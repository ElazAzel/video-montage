# Video Montage

Монтаж на компьютере пользователя через Codex, Claude Code, Cursor или Claude Desktop. Поддерживаются Windows x64, Mac с Apple Silicon и Mac с Intel.

Скопируйте в чат агента с доступом к локальному терминалу одну фразу

> Установи https://github.com/ElazAzel/video-montage для текущего агента, проверь локальный монтаж и покажи, куда положить видео.

После подключения перезапустите агент или откройте новую сессию. Пример первого задания

> Запусти Video Montage. Из записи в папке input сделай вертикальное превью на 20 секунд со звуком. Оригинал сохрани.

## Инструкция для агента

Когда пользователь попросил установить Video Montage, определи ОС и текущий клиент. Параметр `codex` в командах ниже замени на имя нужного клиента. Не устанавливай в удалённой песочнице вместо компьютера пользователя. Если нет локального терминала, покажи одну команду для его системы.

| Клиент | Аргумент |
| --- | --- |
| Codex | `codex` |
| Claude Code | `claude` |
| Cursor | `cursor` |
| Claude Desktop | `claude-desktop` |
| Проверка без регистрации клиента | `setup` |

Если уже есть npm и Git, выполни одну команду

```sh
npx --yes github:ElazAzel/video-montage codex
```

В Windows PowerShell при блокировке `npx.ps1` используй `npx.cmd` вместо `npx`.

Без npm и Git используй один из следующих вариантов. Они скачивают установщик конкретного выпуска и проверяют SHA-256 перед запуском.

### macOS

```sh
f="$(mktemp)" &&
curl -fsSL https://raw.githubusercontent.com/ElazAzel/video-montage/734089c11d05d59c1830c86d7f7eccaae6c8a3c7/install.sh -o "$f" &&
echo "18f6c70bd1e25d351ebab148bd6f363b3b0b60bd6020e80b491e9fbb990a154c  $f" | shasum -a 256 -c - &&
/bin/bash "$f" codex
```

### Windows PowerShell

```powershell
$f = Join-Path $env:TEMP ("video-montage-" + [guid]::NewGuid() + ".cmd")
curl.exe -fsSL https://raw.githubusercontent.com/ElazAzel/video-montage/734089c11d05d59c1830c86d7f7eccaae6c8a3c7/install.cmd -o $f
if ($LASTEXITCODE -ne 0 -or (Get-FileHash -LiteralPath $f).Hash -ne 'a5c09a46b92e99e38237c0faea6f10147cd5f5fa928be014536cd444af649aea') { throw "Installer checksum failed" }
& $f codex
```

## Проверка

- Установщик подбирает архитектуру, сверяет контрольную сумму архива и запускает встроенный Node.js. Для монтажа используется совместимый FFmpeg с FFprobe. Если их нет, установщик скачивает [переносимые версии](https://github.com/eugeneware/ffmpeg-static/releases/tag/b6.1.1) и проверяет обе контрольные суммы.
- Убедись, что в отчёте есть `"ready": true`. Codex и Claude Code подключаются через свои CLI. Для Cursor и Claude Desktop установщик сохраняет резервную копию существующего файла настроек и добавляет запись `video-montage`. Другие серверы сохраняются.
- Если CLI отсутствует, используй режим `setup` и скопируй из раздела `connect` отчёта абсолютные пути встроенного `node` и `run.cjs` в настройки MCP текущего клиента. Для stdio укажи первый путь в `command`, второй как единственный элемент `args`. Если запись с этим именем уже есть, проверь её перед заменой.
- После перезапуска вызови `start` в `video-montage`. Проверь `ready=true`, `modules.local=true` и `modules.api=false`. Следуй [руководству для агента](SKILL.md). Не сообщай об успешном подключении, пока клиент не увидит инструменты.

## Файлы и приватность

| Папка | Назначение |
| --- | --- |
| `~/.video-montage/` | Программа, зависимости и лицензии |
| `~/VideoMCP/input/` | Исходные записи |
| `~/VideoMCP/output/` | Готовые ролики |

Монтаж и рендер выполняются локально. Программа общается с агентом через stdio, не открывает HTTP-сервер и не требует API-ключей. Во время установки нужен интернет. Для распознавания речи можно отдельно установить локальный Whisper и скачать модель или предоставить готовый SRT. Облачный ИИ-клиент может передавать своему провайдеру текст чата и ответы инструментов. Не загружайте в чат конфиденциальные материалы.

Для удаления отключите `video-montage` в клиенте и удалите каталог программы. Папка `~/VideoMCP` содержит пользовательские видео, её сохраните.

[Сборки и контрольные суммы](https://github.com/ElazAzel/video-montage/releases/latest) · [Версия инструкции для чтения агентом](https://raw.githubusercontent.com/ElazAzel/video-montage/main/README.md)
