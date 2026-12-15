#!/usr/bin/env bash
set -euo pipefail

UPSTREAM_REPO="https://github.com/amir1376/ab-download-manager.git"
UPSTREAM_SHA="7d7c936248930637f304193ccf2af14e39d4ee31"
MARKER=".arcload-imported"

if [ -f "$MARKER" ]; then
  echo "ArcLoad source import already completed."
  exit 0
fi

WORK_DIR="$(mktemp -d)"
trap 'rm -rf "$WORK_DIR"' EXIT

git clone --no-checkout "$UPSTREAM_REPO" "$WORK_DIR/upstream"
git -C "$WORK_DIR/upstream" fetch --depth 1 origin "$UPSTREAM_SHA"
git -C "$WORK_DIR/upstream" checkout --detach FETCH_HEAD
rsync -a --exclude='.git/' --exclude='.github/workflows/' "$WORK_DIR/upstream/" ./

python3 - <<'PY'
from pathlib import Path

def replace_once(path: str, old: str, new: str) -> None:
    file_path = Path(path)
    contents = file_path.read_text()
    found = contents.count(old)
    if found != 1:
        raise SystemExit(f"{path}: expected one occurrence of {old!r}, found {found}")
    file_path.write_text(contents.replace(old, new, 1))

replace_once(
    "settings.gradle.kts",
    'rootProject.name = "ABDownloadManager"',
    'rootProject.name = "ArcLoad"',
)

version_file = "buildSrc/src/main/kotlin/buildlogic/versioning/VersionUtil.kt"
replace_once(version_file, 'return "AB Download Manager"', 'return "ArcLoad"')
replace_once(version_file, 'return ".abdm"', 'return ".arcload"')
replace_once(version_file, 'return "com.abdownloadmanager"', 'return "com.dx29.arcload"')
replace_once(version_file, 'return "abdm"', 'return "arcload"')

replace_once(
    "android/app/build.gradle.kts",
    'resValue("string", "app_short_name", "AB DM - Debug")',
    'resValue("string", "app_short_name", "ArcLoad - Debug")',
)
replace_once(
    "android/app/src/main/AndroidManifest.xml",
    'android:scheme="abdm"',
    'android:scheme="arcload"',
)
PY

cat > android/app/src/main/res/values/strings.xml <<'EOF'
<resources>
    <string name="app_name">ArcLoad</string>
    <string name="app_short_name">ArcLoad</string>
    <string name="app_browser">ArcLoad Browser</string>
</resources>
EOF

cat > android/app/src/main/res/drawable/ic_launcher_foreground.xml <<'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="512"
    android:viewportHeight="512">
    <path
        android:fillColor="#FFFFFFFF"
        android:pathData="M224,104 L288,104 L288,252 L360,252 L256,356 L152,252 L224,252 Z"/>
    <path
        android:fillColor="#FF58C8F2"
        android:pathData="M112,392 L400,392 L400,440 L112,440 Z"/>
</vector>
EOF

cat > android/app/src/main/res/drawable/ic_launcher_monochrome.xml <<'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="512"
    android:viewportHeight="512">
    <path
        android:fillColor="#FFFFFFFF"
        android:pathData="M224,104 L288,104 L288,252 L360,252 L256,356 L152,252 L224,252 Z"/>
    <path
        android:fillColor="#FFFFFFFF"
        android:pathData="M112,392 L400,392 L400,440 L112,440 Z"/>
</vector>
EOF

cat > android/app/src/main/res/values/ic_launcher_background.xml <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">#14263F</color>
</resources>
EOF

cat > README.md <<'EOF'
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
EOF

cat > UPSTREAM.md <<'EOF'
# Upstream source

ArcLoad is based on the Android application and shared download engine from:

- Project: https://github.com/amir1376/ab-download-manager
- Upstream author: Amir
- License: Apache License 2.0
- Imported revision: 7d7c936248930637f304193ccf2af14e39d4ee31

The source is retained with its original copyright and license headers. ArcLoad-specific changes include the Android application ID, app labels, deep-link scheme, app data directory, and launcher icon.
EOF

printf '%s\n' "Imported from amir1376/ab-download-manager at $UPSTREAM_SHA" > "$MARKER"

git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
git add -A
git commit -m "Import AB Download Manager source and brand ArcLoad"
git push origin HEAD:main
