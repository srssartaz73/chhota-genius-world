# Chhota Genius World 🐘

Offline learning adventure for Indian kids aged 3–6 (Nursery · LKG · UKG).
**Powered by srs.darkspace · A Sartaz Sir Initiative**

Flutter + Flame 2D · Android package `com.srsdarkspace.chhotagenius` · targetSdk 34

## Build the APK
```
flutter pub get
flutter build apk --release
```
APK: `build/app/outputs/flutter-apk/app-release.apk`

No PC? Push this repo to GitHub — `.github/workflows/build-apk.yml` builds the APK in the cloud and publishes it under **Releases**.

## What's inside
| Path | What |
|---|---|
| `lib/main.dart` | App entry, immersive mode, daily screen-time guardrail |
| `lib/data/syllabus/*.json` | Full syllabus packs: A–Z + phonics + words, अ–अः, क–ज्ञ, matras, numbers 0–100 (EN + HI names), EVS (13 categories), 12 rhymes, `curriculum.json` (246 levels) |
| `lib/data/question_factory.dart` | Turns each curriculum entry into playable rounds (40+ generators) |
| `lib/games/pop_game.dart` | Mechanic 1 – Pop/Catch/Feed bubbles (Flame engine) |
| `lib/games/tracing_game.dart` | Mechanic 2 – Rainbow tracing with ink-mask stroke validation (any glyph) |
| `lib/games/build_games.dart`, `choice_games.dart` | Mechanic 3 – Drag & drop: basket counting, word train, missing/before/after/between, + / −, matra joining. Mechanic 4 – Listen & match |
| `lib/games/rhyme_game.dart` | Tap-to-animate rhymes every 5th stage |
| `lib/services/audio_tts_service.dart` | Chiku's offline en-IN / hi-IN voice + bundled SFX |
| `lib/services/progress_service.dart` | Hive storage: progress, stars, topic report, limits |
| `lib/screens/` | Splash, Adventure Map, Level, Parent Corner, Sleepy Time |
| `tool/` | Python generators for syllabus JSON, sound effects and app icon |

## Parent Corner
Long-press the faint ⚙ in the top-right corner for 3 seconds, then solve the sum.
Jump to Nursery/LKG/UKG · Bilingual/Hindi/English voice · daily limit (default 20 min) · strong/weak topic report.

## Voice tips (100% offline)
Chiku uses the phone's built-in Google text-to-speech. If silent: raise media volume, then Settings → System → Languages → Text-to-speech → Speech Services by Google → Install voice data → **Hindi (India)** and **English (India)**.

Powered by srs.darkspace | Created by Sartaz Sir
