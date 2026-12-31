# Notes for the Meta reviewer (draft — paste into the submission's "notes for reviewers" field)

Questfin is a 2D panel app: an unofficial build of the open-source Jellyfin Android app (GPL-2.0, source:
https://github.com/vkorecky/questfin plus the upstream tag named in each GitHub release). It plays media from a
Jellyfin server the user types in; it contains no content of its own.

How to test:

1. Launch the app. On the first screen enter the server address of Jellyfin's public demo server:
   `https://demo.jellyfin.org/stable` (TODO: verify the demo server still accepts the user `demo` with an empty
   password; if not, use the credentials shown on https://demo.jellyfin.org).
2. Sign in, open a library, start playback. Use the window handles to resize the panel (minimum 800×450 dp).
3. The app needs a network connection; there is no account, purchase, ad or social feature.

The app declares `com.oculus.supportedDevices` for Quest 2, Pro, 3 and 3S, targets arm64-v8a only and uses no Meta
Platform SDK features.
