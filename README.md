<div align="center">

<img src="assets/sprites/ui/ui_logo.png" alt="Caravan of the Stars (Yıldızların Kervanı) logo" width="420">

# Caravan of the Stars

**Yıldızların Kervanı** · an open-source, calm side-scrolling mobile game made with Godot 4

*“Look to the stars, find your way.”*

[**▶ Play in your browser**](https://emrahatalay.github.io/yildizlarin-kervani/) · [itch.io](https://emrahatalay.itch.io/yildizlarin-kervani) · [Project page](https://eatalay.dev/en/projects/yildizlarin-kervani) · [Türkçe](README.tr.md)

![Godot 4.8](https://img.shields.io/badge/Godot-4.8-478cbf?logo=godotengine&logoColor=white)
![GDScript](https://img.shields.io/badge/GDScript-only-355570)
![Platforms](https://img.shields.io/badge/platforms-Android%20%C2%B7%20Web-3ddc84)
![License: MIT](https://img.shields.io/badge/code-MIT-blue)
![Assets: CC BY 4.0](https://img.shields.io/badge/assets-CC%20BY%204.0-lightgrey)
![Status](https://img.shields.io/badge/status-in%20development-f2c94c)

<img src="docs/media/title.webp" alt="Title screen: the logo over a starry desert, a distant city and the caravan" width="820">

</div>

## About the game

Caravan of the Stars is a free, open-source, short-session, side-scrolling caravan game for phones. You guide a caravan across the desert on the old road from **Damascus to Mecca**: steer the lead camel with your finger, and the pack camels follow in its footsteps. Collect water, dates and stars; dodge sandstorms, snakes and bandits. The first two cities are crossed under the sun, the last three under the crescent moon and the caravan's lanterns.

It is designed to be gentle and warm: short 90-second journeys, no ads, no in-app purchases, playable by children and families alike. In keeping with Islamic tradition, **no prophets, angels or holy figures are depicted**.

> The game's interface is Turkish only for now. An English translation is on the roadmap.

## Screenshots

| | |
|:-:|:-:|
| <img src="docs/media/map.webp" alt="Journey map with five city cards" width="400"><br>Journey map: cities unlock with stars | <img src="docs/media/day.webp" alt="Daytime level in the desert near Damascus" width="400"><br>Damascus by day |
| <img src="docs/media/night.webp" alt="Night level lit by lanterns and the moon" width="400"><br>Bukhara at night | <img src="docs/media/mecca.webp" alt="The last stretch of the road to Mecca at night" width="400"><br>The road to Mecca |

## How to play

- **Steer:** drag your finger (or the mouse) up and down; the lead camel moves toward it and the rest of the caravan follows its trail.
- **Collect:** water and dates are worth 10 points, stars 25.
- **Avoid:** sandstorms, snakes and bandits each put out one of your **three lanterns**. Lose all three and the caravan stops on the road.
- **Earn stars:** every city has three score thresholds. Each one you pass earns a star, and stars unlock the next city.

| City | Time | Caravan speed | Obstacle share |
|---|---|---|---|
| Damascus (Şam) | Day | 450 px/s | 25% |
| Baghdad (Bağdat) | Day | 520 px/s | 30% |
| Bukhara (Buhara) | Night | 590 px/s | 35% |
| Samarkand (Semerkant) | Night | 660 px/s | 40% |
| Road to Mecca (Mekke yolu) | Night | 740 px/s | 45% |

Each journey lasts 90 seconds. Five cities, fifteen stars in total.

## Features

- Trail-following caravan: each camel replays the lead camel's recent path, so the caravan bends like a real one.
- Day and night atmospheres with parallax desert layers, a sun or moon that moves with your progress, and twinkling stars.
- Juicy feedback: score pop-ups, particles, camera shake, animated buttons.
- Original calm soundtrack in the Hijaz maqam (flute and drone), plus ambient desert sounds.
- Progress and best stars are saved on the device (in the browser, in local storage).
- Runs on Android (arm64, signed APK) and in any modern browser.

## Built with

| | |
|---|---|
| Engine | [Godot 4.8](https://godotengine.org/), Mobile renderer, 1920×1080 landscape |
| Language | GDScript only (about 1,200 lines in `scripts/`) |
| Scenes | 21 `.tscn` scenes, all built and editable in the Godot editor, none generated in code |
| Art | Generated with Nano Banana 3 through `tools/generate_sprites.py`, then cleaned up and sliced in Python |
| Music | Composed in code: `tools/compose_music.py` writes seamless loops |
| Sound effects | Generated with ElevenLabs, converted to WAV |
| Web build | Godot web export (single-threaded), hosted on GitHub Pages |

The game was developed with AI agents working inside the Godot editor (through the `godot_ai` MCP plugin), with every scene, rule and asset reviewed and tested by a person on the emulator and on a real phone.

## Project structure

```text
scenes/        Editor-visible scenes: game/, ui/, audio/
scripts/
  core/        Pure rules with no scene dependencies: levels, scoring, spawning, steering, health, saves
  game/        Caravan, background, spawner, camera, HUD
  ui/          Main menu, journey map cards, settings, level end
  autoload/    GameState and scene transitions
assets/        Sprites, parallax layers, effects, audio, app icon
tools/         Asset generators and build/publish scripts
tests/         Rule and save tests (run with the godot_ai test runner)
```

Game balance lives in one table: [`scripts/core/levels.gd`](scripts/core/levels.gd).

## Run it locally

1. Install [Godot 4.8](https://godotengine.org/download) (the standard build is enough).
2. Clone the repository and open `project.godot` in Godot.
3. Press **F5**. The main scene is `scenes/ui/main_menu.tscn`.

### Build

- **Web:** `tools/publish_web.sh --no-push` exports to `build/web/`. Without the flag it also publishes to GitHub Pages.
- **Android:** install the Android export templates, then use the `Android` export preset. `tools/export_release.sh` builds a signed release APK with your own keystore (it asks for the password; nothing is stored in the repository).

## Roadmap

- English interface
- More cities and night events
- Google Play release
- iOS build

## Contributing

This is an open-source project and contributions are welcome:

- **Found a bug or have an idea?** Open an [issue](https://github.com/emrahatalay/yildizlarin-kervani/issues).
- **Want to translate the game?** English and other languages are very welcome; texts live in [`scripts/core/menu_text.gd`](scripts/core/menu_text.gd), [`scripts/core/levels.gd`](scripts/core/levels.gd) and the UI scenes under `scenes/ui/`.
- **Pull requests:** keep scenes editable in the Godot editor (no scenes built in code), keep rules in `scripts/core/`, and test on a phone-sized landscape screen.

If you like the game, a ⭐ on the repository helps others find it.

## License

Open source:

- **Code:** [MIT](LICENSE)
- **Art, music and sound effects:** [CC BY 4.0](LICENSE-ASSETS.md), free to reuse with credit
- **Editor plugins in `addons/`:** their own MIT licenses

## Author

Made by **Emrah Atalay** · [eatalay.dev](https://eatalay.dev/en)
