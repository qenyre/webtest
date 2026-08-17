# Сборка и публикация

## Что уже настроено

* Иконка и splash-экран — сгенерированы для Android и iOS.
  Исходная графика рисуется самим приложением: `tool/app_icon.dart` →
  `docs/branding/*.png` → `flutter_launcher_icons` / `flutter_native_splash`.
* Идентификатор приложения: `org.duba.kulubud_daria`
  (`android/app/build.gradle.kts`, для iOS — в Xcode).
* Название на устройстве: **Kulubud Daria**
  (`android/app/src/main/AndroidManifest.xml`, `ios/Runner/Info.plist`).
* Версия: `1.0.0+1` в `pubspec.yaml` — она же versionName / versionCode.
* Release-сборка ужимается R8 (`isMinifyEnabled`), правила — в
  `android/app/proguard-rules.pro`.
* CI: `.github/workflows/android.yml` на каждый push прогоняет
  `flutter analyze`, `flutter test` и собирает APK и AAB. Готовые файлы
  лежат в артефактах запуска (вкладка Actions → нужный запуск → Artifacts).

## APK для проверки на телефоне

```bash
flutter build apk --release
# build/app/outputs/flutter-apk/app-release.apk
```

Без `android/key.properties` такой APK подписан отладочным ключом: его можно
установить на телефон (разрешив «установку из неизвестных источников»), но
нельзя загрузить в Google Play.

Либо просто скачайте артефакт `kulubud-daria-apk` из последнего запуска CI.

## Ключ для Google Play

Создать один раз и хранить в надёжном месте — потерянный ключ означает, что
обновлять приложение в Play под тем же id больше нельзя:

```bash
keytool -genkey -v -keystore ~/kulubud-daria.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Затем `android/key.properties` (файл уже в `.gitignore`, в репозиторий не
попадёт):

```properties
storePassword=...
keyPassword=...
keyAlias=upload
storeFile=/абсолютный/путь/kulubud-daria.jks
```

После этого:

```bash
flutter build appbundle --release
# build/app/outputs/bundle/release/app-release.aab -> Google Play Console
```

## iOS

Нужен macOS с Xcode:

```bash
flutter build ipa
```

В Xcode задать Team, Bundle Identifier и профили подписи, дальше — Transporter
или `xcrun altool` в App Store Connect.

## Перед публикацией

* Заменить образец текстов настоящими (`assets/data/duas.json`,
  `isSample: false`) и вычитать переводы.
* Проверить название и идентификатор — сейчас `org.duba.kulubud_daria`
  выбран как рабочий, его стоит поменять на ваш домен.
* Подготовить для сторов: описание на кыргызском/арабском/русском, скриншоты
  (готовые — в `docs/screenshots/`), политику конфиденциальности. Приложение
  не собирает никаких данных: всё хранится на устройстве, сеть используется
  только если у записи задан `audioUrl`. В анкете Data Safety это «no data
  collected».
* Возрастной рейтинг — обычная категория «Books & Reference».
