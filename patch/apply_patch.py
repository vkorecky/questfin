#!/usr/bin/env python3
"""Apply the Quest patch to a checkout of jellyfin/jellyfin-android.

Every edit is anchored on an exact string that must occur exactly once;
if upstream moves an anchor the patch FAILS LOUDLY instead of building an
unpatched app.  Usage: apply_patch.py <upstream-checkout>
"""
import pathlib
import sys

APPLICATION_ID = "org.korecky.questfin"
APP_NAME = "Questfin"

MANIFEST = "app/src/main/AndroidManifest.xml"
STRINGS = "app/src/main/res/values/strings_donottranslate.xml"
GRADLE = "app/build.gradle.kts"

EDITS = {
    MANIFEST: [
        # 1. let Quest resize the window instead of a fixed phone-shaped one
        (
            '        android:allowBackup="true"\n',
            '        android:allowBackup="true"\n        android:resizeableActivity="true"\n',
        ),
        # 2. tell the Meta Store which headsets this runs on
        (
            '        <activity\n            android:name=".MainActivity"\n',
            '        <meta-data\n'
            '            android:name="com.oculus.supportedDevices"\n'
            '            android:value="quest2|questpro|quest3|quest3s" />\n\n'
            '        <activity\n            android:name=".MainActivity"\n',
        ),
        # 3. sensible window size on Quest
        (
            '            android:supportsPictureInPicture="true">\n',
            '            android:supportsPictureInPicture="true">\n'
            '            <layout\n'
            '                android:defaultHeight="640dp"\n'
            '                android:defaultWidth="1024dp"\n'
            '                android:minHeight="450dp"\n'
            '                android:minWidth="800dp" />\n',
        ),
    ],
    STRINGS: [
        ('<string name="app_name" translatable="false">Jellyfin</string>',
         f'<string name="app_name" translatable="false">{APP_NAME}</string>'),
    ],
    GRADLE: [
        # own application id, arm64 only (override with -Pquestfin.abis=...), build revision
        (
            '        minSdk = libs.versions.android.minSdk.get().toInt()\n',
            '        minSdk = libs.versions.android.minSdk.get().toInt()\n'
            f'        applicationId = "{APPLICATION_ID}"\n'
            '        ndk {\n'
            '            abiFilters += (findProperty("questfin.abis")?.toString() ?: "arm64-v8a").split(",")\n'
            '        }\n',
        ),
        (
            '        versionCode = getVersionCode(versionName!!)\n',
            '        versionCode = getVersionCode(versionName!!) + (findProperty("questfin.rev")?.toString()?.toInt() ?: 0)\n',
        ),
    ],
}


def main(root: str) -> None:
    base = pathlib.Path(root)
    for rel, edits in EDITS.items():
        path = base / rel
        text = path.read_text(encoding="utf-8")
        for old, new in edits:
            n = text.count(old)
            if n != 1:
                sys.exit(f"PATCH FAILED: anchor found {n}x (need exactly 1) in {rel}:\n{old}")
            text = text.replace(old, new)
        path.write_text(text, encoding="utf-8")
        print(f"patched {rel} ({len(edits)} edits)")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(sys.argv[1])
