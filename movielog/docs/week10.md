# Week 10 — MovieLog release preparation

MovieLog uses Android/iOS display name `MovieLog`, version `1.0.0+1`, and identifier `dev.sw0512.movielog`.

## Native assets and attribution

`flutter_launcher_icons` generates platform icons from the existing MovieLog logo. The adaptive foreground is transparent and centered inside the circular safe area; the background is `#FAF9F5`. `flutter_native_splash` generates the native launch screen, including Android 12 resources. Native launch runs before Flutter; the existing `/start` screen then validates the stored session.

My Page's info button opens `/my/about`. `AboutViewModel` reads the installed version through `package_info_plus`, handles failures/retry and disposal, and displays the official TMDB logo and required attribution. The SVG gradient uses a direct `fill` attribute supported by Flutter. About typography uses `AppTextStyles`.

## Release flow prerequisites

Search uses TMDB `/search/movie`, trims blank queries, discards stale responses, deduplicates page results and preserves loaded results on pagination failure. Movie cards pass `movie.id` to the detail route.

Favorites use workbook `/v8/favorites` APIs with authenticated requests, mutation guards, conflict rechecks and session isolation. Detail and My Favorites share the session state; removal refreshes the list. Metadata failures preserve the favorite with a placeholder. Logout clears private state. Existing workbook member/auth/rating endpoints use v8 consistently.

## Local release signing

Create and retain a private upload keystore **outside this repository**. Configure the ignored `android/key.properties` with the following property names:

```properties
storePassword=YOUR_LOCAL_STORE_PASSWORD
keyPassword=YOUR_LOCAL_KEY_PASSWORD
keyAlias=YOUR_LOCAL_KEY_ALIAS
storeFile=ABSOLUTE_PATH_TO_YOUR_PRIVATE_KEYSTORE
```

Neither this file nor the keystore belongs in Git. Release tasks fail if the local signing configuration is missing; they never fall back to the debug key.

From `movielog/`:

```sh
flutter pub get
dart run flutter_launcher_icons
dart run flutter_native_splash:create
flutter analyze
flutter test
flutter build apk --release
```

APK output: `build/app/outputs/flutter-apk/app-release.apk`. Verify it using Android SDK `apksigner verify --verbose --print-certs`, then compare the certificate SHA-256 digest with `keytool -list -v` for your own upload keystore. With JDK 25 in a Korean locale, use `-J-Duser.language=en -J-Duser.country=US` if verbose keytool output throws a formatting exception.

Do not add `--no-pub` to the Android release command after integration tests: Flutter must regenerate release plugin registration without test-only plugins.

The workbook uses a bundled `.env` for TMDB read access. It stays ignored and absent from Git history; compiled clients can expose bundled configuration. The APK is a local deliverable and is not attached to the public PR. Authentication JWTs use secure storage.

## Verification

- `flutter analyze`: no issues.
- `flutter test`: 70 passing tests, including About lifecycle/failure, search response ordering/pagination and favorite session/error behavior.
- Android signed release APK: installed and exercised on Pixel 9 emulator / Android 16 / API 36; upload certificate fingerprint matches.
- Actual release flow: login, popular movies, search, detail, add/remove favorites, My Favorites, About/version/TMDB attribution, session restore, logout and return to login.
- Unsigned iOS release build and iOS simulator debug build succeed. Simulator reaches login on iPhone 17 Pro / iOS 26.4.
- Signed IPA, TestFlight/store distribution, iOS full smoke flow and additional launcher mask shapes remain unverified.

Screenshots, recordings, APKs, private signing configuration and test account data are excluded from this PR.
