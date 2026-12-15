# ArcLoad

ArcLoad is an Android download manager project based on the open-source [AB Download Manager](https://github.com/amir1376/ab-download-manager).

## Project direction

- Android application (Kotlin / Jetpack Compose).
- Preserve the upstream download engine and core functionality.
- Replace the application identity, package ID, icons, and user-facing branding with ArcLoad.
- Add ArcLoad-specific download features only after the upstream Android build is reproducible.

## Upstream and licensing

This project uses AB Download Manager as its upstream codebase. The upstream repository is licensed under Apache License 2.0.

- Upstream: https://github.com/amir1376/ab-download-manager
- License: Apache-2.0

Copyright and license notices from upstream components must be preserved. See the upstream LICENSE and source-file notices for applicable terms.

## Build status

The repository is being initialized. No APK has been published yet.

The upstream project currently contains an Android module under `android/app` and uses Gradle. ArcLoad's Android build workflow and branding changes will be added after the source baseline is imported and verified.
