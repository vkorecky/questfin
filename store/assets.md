# Store assets checklist (what the Dashboard asks for)

Sizes from Meta's asset guidelines ([open](https://developers.meta.com/vr/resources/asset-guidelines/)) and a
Meta tooling skill ([open](https://github.com/meta-quest/agentic-tools/blob/main/skills/hz-store-submit/SKILL.md));
the Dashboard's cropping tool and error messages are authoritative — TODO: confirm sizes for a 2D app there.

| Asset | Spec | Status |
|---|---|---|
| App icon | 512×512 PNG, square corners, no transparency; keep art inside the 392×392 centre | `store/assets/icon.png` — the upstream Jellyfin icon (512×512 RGB, no alpha), used on the owner's decision; TODO: check the 392×392 safe area in the Dashboard preview |
| Cover art (square, landscape, portrait, hero) | exact app title on each branded asset, no other larger text | done 2027-01-01 — `cover-2560x1440.png` (the Dashboard crops square 1440×1440 and portrait 1008×1440 from it) and `hero-3000x900.png`; both sit inside the Dashboard's safe zones |
| Screenshots | 5 unique, 16:9, 2560×1440 PNG taken inside the app, no overlaid text | done — five headset captures on the demo server, in `store/assets/screenshots/` (`screenshot-01..05.png`, 2560×1440, no alpha); they are public on the Store page anyway |
| Trailer | optional: 16:9 MP4, H.264/AAC, 1080p–2k, 30 s – 2 min; **a trailer also needs a cover image** (24-bit PNG 2560×1440) or the *Assets* step stays incomplete and *Submit for Review* is blocked | done — 84.8 s recording, `trailer-1920x1080.mp4` (70 MB, H.264/AAC; the original MOV was re-wrapped to MP4 without re-encoding); the required cover image is `screenshots/screenshot-02.png`. Do not commit new versions casually: every version stays in the git history at ~70 MB |
| Spatialized tile (optional) | 512×512 and 180×180; background flat and opaque, foreground transparent with the logo inside the safe area (392 px and 138 px) | done — `tile-background-*.png`, `tile-foreground-*.png` |
| Logo | optional, transparent 32-bit PNG | skip |
| Privacy policy URL | mandatory even for a free app | `privacy-policy.md` once published |

The listing says explicitly that the app is an unofficial Jellyfin player and not affiliated with the Jellyfin project. Do not mention non-Meta platforms in any asset.

## Regenerating the images

The cover, hero and tile images are drawn by two Swift scripts (macOS, no dependencies) from the upstream icon and the upstream vector logo. Run them from the repository root; the output is byte-identical to what was uploaded on 2027-01-01.

```
swiftc -O store/assets/src/make-cover.swift -o /tmp/make-cover && /tmp/make-cover
swiftc -O store/assets/src/make-tile.swift  -o /tmp/make-tile  && /tmp/make-tile
```

The Dashboard shows a safe zone for every crop ("Show Safe Zone" in the crop review); the title sizes in `make-cover.swift` were chosen to fit it — a larger title sticks out in the landscape and portrait crops.
