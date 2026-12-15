# ArcLoad

ArcLoad is an Android download manager based on the Android application and download engine from AB Download Manager.

## Project status

- Android source imported and branded as ArcLoad.
- Application ID: com.dx29.arcload
- Minimum Android version: Android 8.0 (API 26).
- Main implementation: Kotlin, Jetpack Compose and the upstream downloader modules.
- Android debug APK is built by GitHub Actions on pushes to main.

## Build locally

Use JDK 25 and Android SDK 37, then run:

    ./gradlew :android:app:assembleDebug

APK output:

    android/app/build/outputs/apk/debug/app-debug.apk

## Upstream and license

ArcLoad is a derivative work of AB Download Manager. The original Apache-2.0 license is retained in LICENSE, and upstream attribution and the pinned source revision are recorded in UPSTREAM.md.

ArcLoad branding and application identifiers are changed; upstream copyright and license notices in source files are preserved.
