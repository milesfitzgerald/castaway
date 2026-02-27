# Castaway

A native iOS podcast app with an AI chat companion, built with SwiftUI and SwiftData.

![iOS 17+](https://img.shields.io/badge/iOS-17%2B-blue) ![Swift 5.9](https://img.shields.io/badge/Swift-5.9-orange) ![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-blue)

## Features

| Feature | Details |
|---|---|
| Podcast Library | 2-column grid of subscribed podcasts, pull-to-refresh |
| Episode Browser | List view with play buttons, duration, and publish date |
| RSS Feeds | `XMLParser`-based parser — handles any standard RSS/iTunes feed |
| Podcast Search | iTunes Search API — search by keyword, subscribe with one tap |
| Manual RSS | Paste any RSS URL directly in the "Add Feed" sheet |
| Audio Player | `AVPlayer` with scrubber, skip ±15s, play/pause, background audio |
| Mini Player | Persistent bar at the bottom of all tabs with progress indicator |
| AI Chat | Claude Haiku — knows the episode you're listening to (title + description injected into system prompt) |
| Auto-pause | Audio pauses automatically when you open AI chat |
| Chat Memory | Full conversation history persisted per episode via SwiftData |
| API Key | Entered once in Settings, stored locally in `UserDefaults` |

## Screenshots

| Library | Episode Browser | Player | AI Chat |
|---|---|---|---|
| Podcast grid with artwork | Episodes sorted newest-first | Scrubber, skip, artwork | Streaming responses from Claude |

## Requirements

- Xcode 15+
- iOS 17+ deployment target
- An [Anthropic API key](https://console.anthropic.com) for the AI chat feature

## Getting Started

### 1. Clone and generate the Xcode project

```bash
git clone https://github.com/milesfitzgerald/castaway.git
cd castaway
brew install xcodegen
xcodegen generate
open Castaway.xcodeproj
```

### 2. Build and run

Select any iPhone simulator running iOS 17+ and press **Run** (⌘R).

### 3. Add your API key

Open the **Settings** tab in the app and paste your Anthropic API key. The key is stored locally on your device and never leaves it.

## Architecture

```
Castaway/
├── Models/              SwiftData models (Podcast, Episode, ChatMessage)
├── Services/
│   ├── RSSParser        XMLParserDelegate state machine for RSS/iTunes feeds
│   ├── RSSService       URLSession fetch → parser → plain structs
│   ├── LibraryService   Concurrent feed refresh with TaskGroup
│   ├── iTunesSearch     iTunes Search API client
│   ├── AudioPlayer      AVPlayer + AVAudioSession + MPRemoteCommandCenter
│   └── ClaudeService    SSE streaming client for the Anthropic API
├── ViewModels/          @Observable view models, all @MainActor
├── Views/
│   ├── Library/         Podcast grid + empty state
│   ├── Episodes/        Episode list rows
│   ├── Search/          iTunes search + manual RSS sheet
│   ├── Player/          Full-screen player + persistent mini player
│   ├── Chat/            Streaming chat bubbles + input bar
│   └── Settings/        API key entry
└── Utilities/           Extensions for TimeInterval and Date formatting
```

**State management:** `@Observable` macro throughout (iOS 17). No `ObservableObject` or `@Published`.
**Persistence:** SwiftData with a single `modelContainer` for `Podcast`, `Episode`, and `ChatMessage`.
**Audio:** `AVAudioSession` category `.playback` for background audio. Lock screen / Control Center controls via `MPRemoteCommandCenter` and `MPNowPlayingInfoCenter`.
**AI:** Direct HTTPS calls to `api.anthropic.com/v1/messages` with server-sent events (SSE) streaming. No SDK dependency.

## No Dependencies

Castaway uses only system frameworks — no Swift Package Manager dependencies required.

- `SwiftUI` — UI
- `SwiftData` — persistence
- `AVFoundation` — audio playback
- `MediaPlayer` — lock screen controls
- `Foundation` — networking, XML parsing
