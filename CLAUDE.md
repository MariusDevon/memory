# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

A Flutter application ("Technology Timeline") that displays curated historical technology events in an interactive, scroll-driven interface with a collapsible hero image header. Dark theme, cross-platform (Android, iOS, Web, Windows, Linux, macOS). No third-party packages beyond Flutter SDK.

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

Feature-based clean architecture under `lib/features/timeline/`:

- **data/** — `timeline_seed_data.dart`: static const list of `TimelinePageData` (the timeline content)
- **domain/** — `TimelinePageData`: data model with `id`, `title`, `imageAssetPath`, `body`
- **presentation/** — `TimelineScreen` (StatefulWidget): main screen managing scroll state, hero image tracking, and collapse state. Widgets: `PinnedHeroImage` (collapsible header with animated transitions), `TimelineTextPage` (selectable text content)

`main.dart` bootstraps `TimelineApp` → `TimelineScreen`.

### Key Patterns

- **Scroll-driven hero updates**: `_updateHeroForViewportPosition()` uses GlobalKeys to measure section render positions and switches the hero image/title based on which section is at viewport center.
- **Collapse/expand**: `_collapsedByPage` map tracks per-page collapse state; `AnimatedContainer` (220ms easeOut) handles transitions.
- **Responsive layout**: hero height varies by orientation (portrait: `max(220, screenHeight * 0.32)`, landscape: `max(140, screenHeight * 0.42)`).
- **Stack layout**: hero image pinned on top via `Positioned`, `CustomScrollView` with `SliverList` underneath.

## Testing

5 widget tests in `test/widget_test.dart` covering: initial render, collapse/restore, pinned position stability during scroll, hero image switching on scroll, and orientation change handling.

Key test keys: `hero_handle_collapse`, `hero_handle_restore`, `timeline_scroll`.

## Code Conventions

- Always use explicit type annotations (per AGENTS.md).
- Lint rules: `package:flutter_lints/flutter.yaml` (see `analysis_options.yaml`).
- Assets are in `assets/images/` and registered in `pubspec.yaml`.
