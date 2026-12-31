# Store assets checklist (what the Dashboard asks for)

Sizes from Meta's asset guidelines ([open](https://developers.meta.com/vr/resources/asset-guidelines/)) and a
Meta tooling skill ([open](https://github.com/meta-quest/agentic-tools/blob/main/skills/hz-store-submit/SKILL.md));
the Dashboard's cropping tool and error messages are authoritative — TODO: confirm sizes for a 2D app there.

| Asset | Spec | Status |
|---|---|---|
| App icon | 512×512 PNG, square corners, no transparency; keep art inside the 392×392 centre | `store/assets/icon.png` — the upstream Jellyfin icon (512×512 RGB, no alpha), used on the owner's decision; TODO: check the 392×392 safe area in the Dashboard preview |
| Cover art (square, landscape, portrait, hero) | exact app title on each branded asset, no other larger text | TODO — Dashboard crops from one master image |
| Screenshots | 5 unique, 16:9, 2560×1440 PNG taken inside the app, no overlaid text | TODO — capture on the headset (Quest button + trigger, or Meta Horizon app) |
| Trailer | optional-looking but may be required: 16:9 MP4, H.264/AAC, 30 s – 2 min | TODO — a short screen recording of browsing and playback |
| Logo | optional, transparent 32-bit PNG | skip |
| Privacy policy URL | mandatory even for a free app | `privacy-policy.md` once published |

The listing says explicitly that the app is an unofficial Jellyfin player and not affiliated with the Jellyfin project. Do not mention non-Meta platforms in any asset.
