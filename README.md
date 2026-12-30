# Jantaku Mahjong (雀卓)

Japanese riichi mahjong for iOS, Android, macOS, Windows, Linux and web, from one Flutter codebase.
Play solo against bots, or with friends over the local network. Includes a guided mode, an academy, a campaign and puzzles.

Inspired by the mahjong in the Yakuza games. Not affiliated with SEGA.

## Layout

| Path | What | Flutter? |
|---|---|---|
| `packages/engine` | rules, scoring, seeded wall, JSON commands/events (the protocol) | no |
| `packages/ai` | bots (levels 1–4) and tutor | no |
| `packages/netplay` | LAN host/client, mDNS, host migration, profile sync | no |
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

Code: MIT OR Apache-2.0. Third-party assets: see [NOTICE](NOTICE).
