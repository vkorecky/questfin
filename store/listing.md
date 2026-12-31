# Questfin — Meta Horizon Store listing (draft)

Copy these into the Developer Dashboard → app → Submission. Fields marked **TODO** need a value from the owner
or a check in the Dashboard; nothing here is submitted yet.

## Basics

| Field | Value |
|---|---|
| App name | Questfin |
| Platform | Meta Horizon Store, Quest 2 / Pro / 3 / 3S (2D panel app) |
| Price | Free |
| Package | `org.korecky.questfin` |
| Category | TODO: pick in the Dashboard (closest: Entertainment / Video) |
| Languages | English (the UI language follows the Jellyfin server and app localisation) |
| Support URL | https://github.com/vkorecky/questfin/issues |
| Support e-mail | none published (owner's decision) — support is GitHub Issues only; TODO: if the Dashboard insists on an address, ask the owner before entering one |
| Privacy policy URL | https://github.com/vkorecky/questfin/blob/main/store/privacy-policy.md (once committed; or a GitHub Pages URL) |
| Website / source | https://github.com/vkorecky/questfin |

## Short description (≤ 100 characters is a safe limit)

Unofficial Jellyfin player for Meta Quest 3 and 3S: watch your own media library.

## Long description

Questfin is an unofficial Jellyfin player for Meta Quest 3 and Quest 3S. It is an independent build of the
open-source Jellyfin Android app, made for the headset. Connect to your own Jellyfin server and watch your
movies, series and music in a window you can resize and place wherever you like in your room.

- Works with any Jellyfin server you run or have an account on — nothing is included, and no content is provided.
- Resizable window with a sensible default size for Quest.
- No ads, no tracking, no Google services: the app talks only to the server you enter.
- Free and open source (GPL-2.0). The source of every release is public:
  https://github.com/vkorecky/questfin

You need a Jellyfin server (https://jellyfin.org). Questfin is not made, endorsed or supported by the Jellyfin
project; Jellyfin and its logo are trademarks of their owners and are used here only to say what the app works with.

## What's new (release notes template)

Updated to Jellyfin Android {VERSION}. See https://github.com/jellyfin/jellyfin-android/releases for the full list of changes.

## Age rating questionnaire — suggested answers (check each against the Dashboard wording)

- The app contains no content of its own. It plays media from a server chosen by the user; it has no user-to-user
  chat, no purchases, no ads, no location use.
- TODO: Meta's questionnaire has a question about user-generated or externally sourced content — answer it as
  "content comes from the user's own server, not from the developer".
- Age group for the upload (`AGE_GROUP` repository variable): `TEENS_AND_ADULTS` is set; change it if the questionnaire result differs.

## Data Use Checkup

The app uses no Meta Platform SDK features (no user ID, profile, friends, invites, matchmaking, purchases), so no
feature access should be requested. TODO: confirm in the Dashboard that a checkup is not required for this app.

## Permissions the app declares (for the reviewer's questions)

`INTERNET` and `ACCESS_WIFI_STATE` (reach the server), `WAKE_LOCK`, `FOREGROUND_SERVICE` (+ media playback and data sync
types) and `POST_NOTIFICATIONS` (background playback and downloads), `BLUETOOTH*` (audio routing), `RECEIVE_BOOT_COMPLETED`
(resume download work). No camera, microphone, contacts, storage or location permission.
