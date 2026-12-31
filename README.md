# Jantaku Mahjong (雀卓)

Japanese riichi mahjong for iOS, Android, macOS, Windows, Linux and web, from one Flutter codebase.
Play solo against bots, or with friends over the local network. Includes a guided mode, an academy, a campaign and puzzles.

## Download

Every release ships an Android APK, a macOS DMG, Windows and Linux builds, an unsigned iOS build and a web bundle:
[latest release](https://github.com/Sotoru/jantaku-mahjong/releases/latest).
The web version runs at [sotoru.github.io/jantaku-mahjong](https://sotoru.github.io/jantaku-mahjong/).

To play together on the same Wi-Fi, one native app creates the room. Others join from the app, or from a browser by scanning the QR code.

Inspired by the mahjong in the Yakuza games. Not affiliated with SEGA.

## Layout

| Path | What | Flutter? |
|---|---|---|
| `packages/engine` | rules, scoring, seeded wall, JSON commands/events (the protocol) | no |
| `packages/ai` | bots (levels 1–4) and tutor | no |
| `packages/netplay` | LAN host/client, host migration | no |
| `app` | Flutter UI | yes |

The packages are pure Dart, so the engine can be swapped for a Rust core later without touching the UI.

## Develop

```sh
flutter pub get          # resolves the whole workspace
dart analyze
(cd packages/engine && dart test)
(cd app && flutter test && flutter run)
```

See [docs/PLAN.md](docs/PLAN.md) for the full design and roadmap.

## License

Code: MIT OR Apache-2.0. Third-party assets: see [NOTICE](NOTICE). The VOICEVOX call voices are under their own terms, not the code license.

Audio sources are regenerated with `tools/audio/synth.py` (effects and music, CC0) and `tools/audio/voices.py` (needs a local VOICEVOX engine).
