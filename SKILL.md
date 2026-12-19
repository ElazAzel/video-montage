---
name: video-montage
description: Set up and use Video Montage for local editing, cutting, captions and MP4 previews on Windows or macOS. Use when asked to install Video Montage or edit video with it.
---

## Подключение

При просьбе установить Video Montage открой [инструкцию](https://raw.githubusercontent.com/ElazAzel/video-montage/main/README.md). Выполни команду для своей ОС и своего клиента. Подключай только выбранного агента. Без локального терминала покажи пользователю соответствующую команду. Не запрашивай ключи API или доступ к GitHub.

## Монтаж

1. Вызови `start` в MCP `video-montage`. Проверь `ready`, `modules.local` и `modules.api`. Для локальной сборки ожидаются true, true и false.
2. Вызови `skill_get` с `id="skill"`. Используй только локальные инструменты. Сохраняй исходники пользователя. Не отправляй видео, звук и расшифровки в сторонние сервисы.
3. Проверь исходники через `media_probe`. Для субтитров используй локальный Whisper или SRT.
4. Согласуй обрезку, проверь спецификацию в `validate_spec`, затем вызови `compose` с `preview=true`. Дождись результата через `job_status`.
5. После согласования сделай финальный рендер с `preview=false`, проверь `quality_check` и покажи путь к готовому файлу.
