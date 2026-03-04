# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

A Flutter application ("Memory Palace") that transforms pasted text into spatial memory scenes using a 12-sector grid system (3x3 spatial + 3 depth layers). Users paste text content, the app extracts key concepts via Gemini AI, maps them to symbolic objects on the grid, and generates immersive scene images for spatial recall. Dark theme, cross-platform (Android, iOS, Web, Windows, Linux, macOS).

## Build & Development Commands

On this Windows machine, use full executable paths to avoid sandbox/path issues:

```bash
# Dart executable
DART="C:\Users\Marius\dev\flutter\bin\cache\dart-sdk\bin\dart.exe"

# Flutter via dart snapshot (preferred over .bat wrappers)
FLUTTER="$DART C:\Users\Marius\dev\flutter\bin\cache\flutter_tools.snapshot"
```

Common tasks:
```bash
# Run tests
flutter test

# Run a single test file
flutter test test/widget_test.dart

# Static analysis
flutter analyze

# Format code
dart format lib/

# Get dependencies
flutter pub get

# Run the app
flutter run
```

If `flutter`/`dart` are not on PATH, substitute the full paths shown above.

## Debugging

Always debug in **web mode** using Chrome with Playwright-compatible settings:
```bash
flutter run -d chrome --web-port=8080
```
This serves the app at `http://localhost:8080/` for easy Playwright testing.

## Architecture

Feature-based clean architecture under `lib/features/palace/`:

### Domain (`domain/`)
- `PalaceSession` — A complete user session: raw text + generated sections + status
- `PalaceSection` — A chunk of text mapped to one scene image (up to 12 symbols)
- `PalaceSymbol` — A concept mapped to a symbolic visual object on the grid
- `GridSector` — 12-position enum: 9 spatial (3x3) + 3 depth layers (foreground/midground/background)
- `SymbolSize` — Visual hierarchy: dominant, primary, secondary
- `AnalysisPerspective` — Analytical lens for symbol weighting

### Data (`data/`)
- `AiService` / `GeminiService` — Interchangeable AI interface for symbol extraction and image generation
- `TextSplitter` — Heuristic text splitting based on concept density (max 12 symbols per chunk)
- `PalaceGenerator` — Builds image prompts and symbol legends from grid-placed symbols
- `SymbolGrammar` — Universal symbolic language (~60 entries) reusable across subjects
- `SessionStore` — JSON-based session persistence (platform-aware: file I/O native, localStorage web)
- `SettingsStore` — API key persistence (platform-aware)
- `OverlayStorage` — Hero overlay dimensions persistence (platform-aware)

### Presentation (`presentation/`)
- `HomeScreen` — Chat-like interface: paste text, view session cards, open palaces
- `PalaceViewerScreen` — Scroll-driven palace view with pinned hero image overlay
- `SettingsScreen` — Gemini API key configuration
- `SessionDrawer` — Left sidebar listing saved sessions
- `PinnedHeroImage` — Resizable, maximisable image overlay (supports both asset and memory images)

### Pipeline
1. User pastes text → saved as `PalaceSession`
2. `TextSplitter` divides text into chunks (≤12 concepts each)
3. `GeminiService.extractSymbols()` → concepts + symbols + grid sectors
4. `PalaceGenerator.buildImagePrompt()` → structured prompt
5. `GeminiService.generateImage()` → scene image bytes
6. Palace viewer displays sections with scroll-tracked hero images

### 12-Sector Grid System
```
 NW  |  N  |  NE
-----+-----+-----
  W  |  C  |  E
-----+-----+-----
 SW  |  S  |  SE
+ FOREGROUND / MIDGROUND / BACKGROUND
```
- CENTER = core concept (dominant monument)
- Directional sectors carry semantic meaning (N=diplomacy, E=economy, etc.)
- Depth layers add foreground/midground/background placement
- Grid is internal scaffold — NOT drawn in final images

`main.dart` bootstraps `MemoryPalaceApp` → `HomeScreen`.

### Key Patterns

- **Scroll-driven hero updates**: `_updateHeroForViewportPosition()` uses GlobalKeys to measure section render positions and switches the hero image/title based on which section is at viewport center.
- **Stack layout**: hero image pinned on top via `Positioned`, `CustomScrollView` with `SliverList` underneath.
- **Platform-aware storage**: conditional imports (`_stub.dart` / `_web.dart`) for cross-platform persistence without external packages.
- **Interchangeable AI**: `AiService` abstract class allows swapping Gemini for other providers.

## Testing

Widget tests in `test/widget_test.dart` covering: home screen render, empty state, drawer, settings navigation, orientation handling.

Unit tests in `test/memory_palace_test.dart` covering: 12-sector grid, symbol serialisation, session serialisation, text splitter, palace generator, symbol grammar.

Key test keys: `paste_text_input`, `submit_text_button`, `palace_scroll`, `hero_handle_collapse`, `hero_handle_restore`.

## Code Conventions

- Always use explicit type annotations (per AGENTS.md).
- Lint rules: `package:flutter_lints/flutter.yaml` (see `analysis_options.yaml`).
- Assets are in `assets/images/` and registered in `pubspec.yaml`.
- Dependencies: `http` for Gemini API calls. Minimal third-party packages.

## Legacy Code

The original timeline feature (`lib/features/timeline/`) and memory palace prototype (`lib/features/memory_palace/`) are retained for reference but are no longer used by `main.dart`. The active feature is `lib/features/palace/`.
