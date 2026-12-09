# Nothing Phone (3) — 120Hz, Smooth UI & LTPO Optimizer (KernelSU / Magisk / APatch)

> [!WARNING]
> **COMPATIBILITY WARNING / ВАЖНОЕ ПРЕДУПРЕЖДЕНИЕ О СОВМЕСТИМОСТИ**
>
> 🇬🇧 **This module is designed EXCLUSIVELY FOR NOTHING PHONE (3) (model `A024`, codename `Metroid`).**  
> DO NOT INSTALL on Nothing Phone (1), Phone (2), Phone (2a), CMF Phone, or devices from other manufacturers (Xiaomi, Samsung, Pixel, etc.). The internal database payload is encrypted using hardware-specific AES-128-ECB keys and display timings calibrated strictly for Nothing Phone (3).
>
> 🇷🇺 **Этот модуль разработан ИСКЛЮЧИТЕЛЬНО ДЛЯ NOTHING PHONE (3) (модель `A024`, кодовое имя `Metroid`).**  
> НЕ УСТАНАВЛИВАЙТЕ его на Nothing Phone (1), Phone (2), Phone (2a), CMF Phone или устройства других брендов (Xiaomi, Samsung, Pixel и др.). Конфигурация базы данных зашифрована аппаратным ключом AES-128-ECB и использует профили дисплея, специфичные только для Nothing Phone (3).

---

## 🇬🇧 English Description

### What does this module do?
In **Nothing OS**, there is a built-in refresh rate restriction for various popular applications:
* **Twitch** is hardcoded to force the display into **60 Hz** whenever a video stream plays.
* **Telegram, Chrome, TikTok, Yandex Maps, and several browsers** are restricted to 60 or 90 Hz in the default dynamic profile.
* Newly installed and unlisted applications often fall back to 90 Hz instead of full 120 Hz.

This module lifts all artificial limits, allowing the entire system UI and all apps to run at a full **120 Hz**, while **completely preserving native LTPO variable refresh rate (1–120 Hz)**.

---

### Key Features:
1. **Uncapped 120 Hz Across All Apps:**
   * Twitch video player and chat run smoothly at 120 FPS without mode dropping.
   * Browsers (Chrome, Brave, Firefox, Opera), Telegram, TikTok, and navigation apps operate at full 120 Hz.
   * **Future Apps Support:** Any new application installed from Google Play or sideloaded APK automatically runs at 120 Hz out-of-the-box.
2. **Full Adaptive LTPO Preservation (1–120 Hz):**
   * Does **NOT** force static 120 Hz globally; panel power saving remains fully functional.
   * While interacting or scrolling: **120 Hz**.
   * While the screen is static/idle: panel refresh rate drops down to **1–2 Hz** (hardware verified via DRM CRTC driver `measured_fps: 1.8 FPS`), saving battery.
3. **Anti-Cheat Safe (Genshin Impact / Zenless Zone Zero):**
   * Sensitive titles with strict anti-cheat systems (*Genshin Impact*, *Zenless Zone Zero*) are **completely untouched** (zero entries, zero hooks), avoiding any ban risk.
4. **Cloud-Sync Override Protection (OnlineConfig Protection):**
   * Nothing OS includes a cloud daemon (`com.nothing.proxy`) that periodically overwrites local display configs with server defaults.
   * This module injects an SQLite trigger (`nt_lock_refresh_rate`) into the configuration database to prevent cloud updates from reverting your 120 Hz settings.
5. **Systemless & Non-Destructive:**
   * Does not modify `/system` or `/vendor` partitions physically (uses memory bind-mounts).
   * Fully compatible alongside blur modules (*NothingBlurIcons*, *NothingBlurShortcuts*).
6. **120Hz Smooth UI & Blur Pipeline Optimization (New in v1.1):**
   * **SurfaceFlinger Phase Tuning:** Tightens 120 Hz `early`/`earlyGl`/`late` phase durations (`10.0 ms` app / `7.5 ms` SF) and enables client composition caching (`debug.sf.disable_client_composition_cache=0`) to cut touch-to-display latency.
   * **HWUI / Skia Vulkan Caches:** Expands `layer_cache_size` (64 MB), `texture_cache_size` (96 MB), `path_cache_size` (48 MB), and `drop_shadow_cache_size` (8 MB) for stutter-free real-time blur.
   * **Scheduler Headroom & Snappy Animations:** Sets `cpu.uclamp.min` (`top-app=15%`, `foreground_window=10%`) and `0.85x` animation scales (preserving `ValueAnimator` physics).
   * **Auto-AOT `speed` Maintenance:** Automatically ensures `speed` compilation for `com.nothing.launcher`, `com.android.systemui`, `com.nothing.bluricons`, and `com.nothing.blurshortcuts` after OTA or app updates.
7. **Memory, ZRAM & UFS I/O Tuning (v1.2):**
   * **ZRAM `lz4` Compression:** Switches ZRAM from `lzo-rle` to faster `lz4` (safely skipping `swapoff` if ZRAM is already heavily populated) to reduce CPU overhead and micro-stutters.
   * **Balanced Swapping (`vm.swappiness=60`):** Keeps apps, Launcher, and SystemUI caches in fast RAM longer instead of aggressively swapping at `100`.
   * **UFS Storage (`read_ahead_kb=256`):** Applied at boot and re-enforced post-boot so vendor init scripts cannot reset it to `512`.
8. **KernelSU WebUI, Clean Uninstall & LTPO Polish (New in v1.3):**
   * **Built-in KernelSU WebUI:** Live DRM FPS / ZRAM / UFS status, 1-tap refresh mode switch (`120Hz + LTPO` / `Auto`), animation scale picker (`0.75x / 0.85x / 1.0x`), UFS read-ahead selector, and 1-tap AOT `speed` recompilation after updating *NothingBlurIcons* / *NothingBlurShortcuts*.
   * **Clean Uninstall (`uninstall.sh`):** Restores the original `NtOnlineConfig` backup and resets display/animation settings when removing the module.
   * **Refined LTPO & Render Pipeline:** Removes `min_refresh_rate=120.0` vote conflicts, drops `chattr +i` from installers (relying solely on the SQLite trigger), and enables `debug.sf.auto_latch_unsignaled=1`.

---

### Installation:
1. Download `NothingDisplayOptimizer-v1.3.zip` from the [Releases](https://github.com/Ak1o-T/NothingPhone3-120Hz-SmoothUI/releases) section.
2. Open **KernelSU**, **APatch**, or **Magisk**.
3. Navigate to **Modules** -> **Install from storage** and select the `.zip`.
4. Reboot your device.
5. Unlock your device with your PIN/fingerprint after boot — the module activates automatically.

---

## 🇷🇺 Описание на русском

### Что делает этот модуль?
В фирменной оболочке **Nothing OS** существует скрытое искусственное ограничение частоты обновления экрана для ряда популярных приложений:
* **Twitch** заблокирован на **60 Гц** (при воспроизведении любого стрима экран принудительно переключается в режим 60 Гц).
* **Telegram, Chrome, TikTok, Яндекс.Карты и сторонние браузеры** искусственно ограничены до 60 или 90 Гц в профиле по умолчанию.
* Приложения, установленные в будущем, по умолчанию могут ограничиваться профилем «Динамическая» (90 Гц).

Этот модуль полностью снимает эти ограничения, заставляя весь интерфейс и все приложения работать на **120 Гц**, при этом **полностью сохраняя работу динамического LTPO (1–120 Гц)**.

---

### Ключевые возможности:
1. **Принудительные 120 Гц во всех приложениях:**
   * Twitch воспроизводит стримы и скроллит чат в плавных 120 FPS.
   * Браузеры (Chrome, Brave, Firefox, Opera), Telegram, TikTok и навигаторы работают в 120 Гц.
   * **Будущие приложения:** Любые новые приложения, которые вы установите из Google Play или APK, автоматически работают на максимальных 120 Гц.
2. **Полное сохранение работы LTPO (1–120 Гц):**
   * Модуль **НЕ отключает** энергосбережение панели.
   * Когда вы листаете ленту или касаетесь экрана — частота мгновенно поднимается до **120 Гц**.
   * Как только экран статичен (палец убран) — частота панели на аппаратном уровне падает до **1–2 Гц** (проверено аппаратно через DRM-контроллер: `1.8 FPS`), сберегая заряд батареи.
3. **Безопасность в играх (Genshin Impact / Zenless Zone Zero):**
   * Тяжёлые игры с античитами (*Genshin Impact*, *Zenless Zone Zero*) **вообще не затронуты** (0 хуков, 0 изменений в конфигах), исключая любой риск бана аккаунтов.
4. **Защита от сброса облаком (OnlineConfig Protection):**
   * В Nothing OS встроен облачный демон `com.nothing.proxy`, регулярно перезаписывающий локальные настройки герцовки своими файлами.
   * Модуль содержит SQLite-триггер `nt_lock_refresh_rate`, блокирующий любые попытки перезаписи конфигурации частоты обновления.
5. **Полная совместимость:**
   * Полностью совместимо с модулями блюра (*NothingBlurIcons*, *NothingBlurShortcuts*).
6. **Оптимизация плавности 120 Гц и живого блюра (Новое в v1.1):**
   * **Тюнинг фаз `SurfaceFlinger`:** Сжаты фазы под 120 Гц (`10.0 мс` app / `7.5 мс` SF) и включён кэш клиентской композиции (`debug.sf.disable_client_composition_cache=0`) для снижения задержки отклика.
   * **Увеличенные кэши `HWUI` / Skia Vulkan:** Расширены кэши слоёв (`64`), текстур (`96`), путей (`48`) и теней (`8`) для плавного рендеринга живого блюра без выгрузок из видеопамяти.
   * **Запас планировщика и отзывчивость:** Выставлены `cpu.uclamp.min` (`top-app=15%`, `foreground_window=10%`) и масштаб анимаций `0.85` (без отключения `ValueAnimator`).
   * **Авто-поддержка AOT `speed`:** Автоматически проверяет и поддерживает полную компиляцию `speed` для `com.nothing.launcher`, `com.android.systemui`, `com.nothing.bluricons` и `com.nothing.blurshortcuts` после обновлений.
7. **Оптимизация памяти, ZRAM и UFS I/O (v1.2):**
   * **ZRAM `lz4`:** Переключает сжатие ZRAM с `lzo-rle` на более быстрый `lz4` (безопасно, без фризов при заполненном swap).
   * **Умеренный своппинг (`vm.swappiness=60`):** Дольше удерживает приложения и кэш лаунчера/SystemUI в быстрой ОЗУ вместо агрессивного сброса в ZRAM (`100`).
   * **Накопитель UFS (`read_ahead_kb=256`):** Применяется при старте и повторно закрепляется после загрузки, чтобы системные скрипты не сбрасывали значение обратно на `512`.
8. **WebUI в KernelSU, чистое удаление и полировка LTPO (Новое в v1.3):**
   * **Встроенный WebUI в KernelSU:** Живой статус DRM FPS / ZRAM / UFS, переключение режима герцовки (`120 Гц + LTPO` / `Авто`), выбор масштаба анимаций (`0.75 / 0.85 / 1.0`), выбор `read_ahead_kb` и перекомпиляция AOT `speed` в 1 тап после обновлений *NothingBlurIcons* / *NothingBlurShortcuts*.
   * **Чистое удаление (`uninstall.sh`):** При удалении модуля автоматически восстанавливает бэкап `NtOnlineConfig` и возвращает стоковые настройки экрана и анимаций.
   * **Улучшенный LTPO и рендер:** Убран конфликтный `min_refresh_rate=120.0`, удалён `chattr +i` из установщиков (защита полностью на SQLite-триггере), добавлен `debug.sf.auto_latch_unsignaled=1`.

---

### Установка:
1. Скачайте архив `NothingDisplayOptimizer-v1.3.zip` из раздела [Releases](https://github.com/Ak1o-T/NothingPhone3-120Hz-SmoothUI/releases).
2. Откройте **KernelSU**, **APatch** или **Magisk**.
3. Перейдите во вкладку **Модули** -> **Установить из хранилища** и выберите скачанный `.zip`.
4. Перезагрузите устройство.
5. После перезагрузки разблокируйте экран (введите PIN) — модуль активируется автоматически.

---

### Author & Credits
* Developed for **Nothing Phone (3)** (`Metroid` / `A024`).
* Architecture: KernelSU systemless overlay & SQLite OnlineConfig payload injection.
