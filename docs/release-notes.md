## FairCopy 1.1.0 для macOS

**Apple Intelligence теперь выбирается по умолчанию**, если системная модель доступна на Mac. Для неё не нужны LM Studio, отдельная загрузка модели или API-токен. В меню «Модель» можно переключиться на LM Studio или настроенный домашний ПК. FairCopy запомнит выбор.

Поддержка русского языка у системной модели ограничена. Она может менять разговорные выражения. Если важен авторский стиль, проверьте результат перед вставкой.

### Что изменилось

- **Быстрая замена** проверяет исходное поле, текст и выделение. Если они изменились или приложение не поддерживает прямую замену, FairCopy показывает результат в редакторе. После вставки редактор сохраняет то, что вы успели скопировать.
- **Редактор** открывается по центру экрана. Окно можно перетащить, а длинный текст прокручивается отдельно от кнопок. Кнопка «Стоп» возвращает предыдущий готовый результат, если он есть.
- **Правки** можно скрыть. Для пояснения нажмите на выделенное изменение или наведите на него курсор.
- **Стили** можно искать по названию. В настройках можно вернуть последний удалённый стиль или пример, отменить создание «Моего стиля» и выбрать стиль перевода для каждого приложения.
- **Доступность.** Добавлены подписи для VoiceOver и поддержка уменьшения движения при выборе стиля.

### Установка

На Mac с Apple Silicon и macOS 26 или новее откройте **FairCopy-1.1.0.dmg** и перетащите FairCopy в «Программы». Приложение подписано локальным сертификатом и не прошло нотариальную проверку Apple. Если macOS блокирует первый запуск, в «Системных настройках» откройте «Конфиденциальность и безопасность» и нажмите «Всё равно открыть».

Разрешите FairCopy доступ в разделе «Универсальный доступ». Выделите текст и нажмите **⌃⌥R**. Если Apple Intelligence недоступна, настройте [LM Studio](https://lmstudio.ai) с локальной моделью.

---

## FairCopy 1.1.0 for macOS

**Apple Intelligence is now the default when available.** The on-device model works without LM Studio or an API token. The Model menu remembers your choice of Apple Intelligence, LM Studio or a configured home PC. Russian support is limited and the system model may rephrase slang.

- Quick Fix checks the original field, text and selection before replacing text. If direct replacement is unavailable or the selection changed, the result opens in the editor. Pasting preserves newer clipboard content.
- The editor opens centered, supports dragging and keeps actions visible while scrolling. Stop restores the previous completed result when available.
- Toggle edit highlights, then click or hover over a change for an explanation.
- Search styles, restore the last deleted style or example, cancel My Voice creation and set a translation style per app.
- New VoiceOver labels and Reduce Motion support in the style picker.

**Installation** requires Apple Silicon and macOS 26 or later. Open **FairCopy-1.1.0.dmg** and drag FairCopy to Applications. This build is locally signed and has not been notarized by Apple. If macOS blocks launch, choose **Open Anyway** in System Settings → Privacy & Security. Enable FairCopy under Accessibility, select text and press **⌃⌥R**. If Apple Intelligence is unavailable, configure [LM Studio](https://lmstudio.ai) with a local model.
