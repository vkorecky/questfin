# Questfin

Unofficial build of the [Jellyfin Android app](https://github.com/jellyfin/jellyfin-android) for Meta Quest.
This repository holds **only** a small patch and the pipeline that applies it — never a copy of the
upstream source. Jellyfin is a trademark of its project; Questfin is not affiliated with or endorsed by it.

## What it does

Every day at 04:17 UTC (`.github/workflows/release.yml`):

1. read the latest **stable** `jellyfin-android` release (pre-releases are ignored);
2. if no GitHub release `vX.Y.Z-rN` exists for it (N = `PATCH_REV`), build it, otherwise stop;
3. check out the upstream tag and apply `patch/apply_patch.py` — it fails if an anchor moved upstream;
4. build the `libre` flavor (no Google services), arm64 only, signed with this project's key;
5. verify the APK (`patch/verify_apk.py`): package, version code, label, arm64 only, Quest manifest entries, signature and pinned certificate;
6. start a debug build of the same patched source on an Android 14 emulator and fail on a crash (`scripts/smoke.sh`);
7. upload to Meta with `ovr-platform-util upload-quest-build` — to the `beta` channel, or to the production
   `store` channel once the repository variable `PROMOTE_TO_STORE` is `true`;
8. only then create the GitHub release (`vX.Y.Z-rN`) that marks the version as done and archives the APK.

A failed run sends the usual GitHub failure e-mail and retries the next day. Run it by hand from the
*Actions* tab (`workflow_dispatch`): a given upstream tag, `force`, or `publish=false` for build and test only.

## The patch

| Change | Why |
|---|---|
| `android:resizeableActivity="true"` | Quest otherwise opens a fixed phone-shaped window |
| `com.oculus.supportedDevices` meta-data | Meta Store targeting |
| `<layout>` on `MainActivity` (800×450 dp min, 1024×640 dp default) | usable window size |
| `applicationId` `org.korecky.questfin`, app name `Questfin` | own identity, the Jellyfin name and id are not ours |
| `abiFilters` arm64-v8a | the only ABI Quest needs |
| `versionCode` + `PATCH_REV` | allows re-releasing the same upstream version after a patch fix (bump `PATCH_REV`) |

## Configuration

GitHub *Actions* secrets: `KEYSTORE_B64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD` (signing),
`META_APP_ID`, `META_APP_SECRET` (Meta Developer Dashboard → the app → Development → API).
Repository variables: `EXPECTED_CERT_SHA256` (pin of the signing certificate), `PROMOTE_TO_STORE`
(`true` after the first store approval), `AGE_GROUP` (default `TEENS_AND_ADULTS`).

The signing key cannot be replaced once the app is published — keep a backup of the keystore outside GitHub.

## Licence

The patch and pipeline are released under the GPL-2.0, like the upstream app they modify; the corresponding
source of every released build is upstream at the tag named in the release plus this repository at the same commit.
