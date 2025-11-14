# Aurora Beats - Music Streaming App 🎵

A full-featured music streaming application built with Flutter, inspired by Spotify's design and functionality. Experience seamless music listening with authentication, premium features, dynamic playlists, and a sophisticated audio player.

![Flutter](https://img.shields.io/badge/Flutter-3.3+-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.3+-0175C2?logo=dart&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green)

## ✨ Features

### 🔐 Authentication & Authorization
- Secure email/password authentication with form validation
- User profiles with display names, avatars, and subscription tiers
- Premium subscription system (Free and Premium tiers)
- Session management with persistent authentication state
- Social login UI placeholders (Google & Apple Sign-In ready)

### 🎵 Advanced Music Player
- Full-featured audio playback with `just_audio`
- Dynamic queue management for playlists, albums, and tracks
- Playback controls: play, pause, seek, skip next/previous
- Shuffle & repeat modes (off, all, one)
- Persistent mini player with expandable full-screen controls
- Real-time progress tracking with position, duration, and buffering states
- Auto-play next track with configurable loop behavior

### 🏠 Home Screen
- Personalized time-based greetings
- Trending tracks with one-tap playback
- New releases with horizontal scrolling album cards
- Curated playlists with descriptions and follower counts

### 🔍 Search & Discovery
- Real-time search across tracks, artists, and genres
- Quick-select genre chips for mood-based discovery
- Comprehensive search results with artwork and metadata
- Curated collections grid view

### 📚 Library Management
- Liked songs collection
- Followed playlists
- Recently played history
- Premium upgrade prompts

### 🎼 Playlist & Album Views
- Dynamic playlist pages with artwork and metadata
- Album detail screens with track listings
- Play all functionality for entire playlists/albums
- Premium download options

### ⚙️ Settings
- User profile display with subscription tier badges
- Playback settings (gapless playback, offline download)
- Audio quality controls
- Account management and security settings

## 🛠️ Technology Stack

- **Framework**: Flutter 3.3+
- **Language**: Dart 3.3+
- **State Management**: Riverpod (StateNotifier, FutureProvider)
- **Navigation**: GoRouter with authentication guards
- **Audio**: just_audio, audio_session
- **Architecture**: Clean Architecture (Presentation/Application/Data layers)

## 📦 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  go_router: ^13.2.0
  hooks_riverpod: ^2.5.1
  flutter_riverpod: ^2.5.1
  flutter_hooks: ^0.20.5
  just_audio: ^0.9.37
  audio_session: ^0.1.20
  collection: ^1.18.0
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.3 or higher
- Dart 3.3 or higher
- Android Studio / VS Code with Flutter extensions

### Installation

1. Clone the repository:
```bash
git clone https://github.com/radhey2003/music-player.git
cd music-player
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

### Demo Accounts

**Free Tier:**
- Email: `listener@example.com`
- Password: `password123`

**Premium Tier:**
- Email: `audiophile@example.com`
- Password: `supersecure`

## 📁 Project Structure

```
lib/
├── main.dart
├── src/
│   ├── app/              # App configuration
│   ├── config/           # Routing configuration
│   ├── theme/            # App theming
│   ├── common/           # Shared widgets
│   └── features/         # Feature modules
│       ├── auth/         # Authentication
│       ├── home/         # Home screen
│       ├── search/       # Search & discovery
│       ├── library/      # Library management
│       ├── player/       # Audio player
│       ├── browse/       # Playlist/Album views
│       └── settings/     # Settings screen
assets/
└── mock/                 # Mock music catalog
```

## 🏗️ Architecture

The project follows **Clean Architecture** principles with:
- **Presentation Layer**: UI widgets and screens
- **Application Layer**: Business logic and state management
- **Data Layer**: Models and repositories

State management is handled using **Riverpod** with:
- StateNotifier for complex state
- FutureProvider for async data
- Provider for dependency injection

## 📸 Screenshots

*Screenshots coming soon*

## 🎯 Key Features Implementation

- **Reactive State Management**: Real-time UI updates using Riverpod streams
- **Audio Engine**: Sophisticated playback system with queue management
- **Navigation**: Complex routing with authentication guards
- **UI/UX**: Modern dark theme with smooth animations
- **Modular Architecture**: Feature-based organization for scalability

## 📝 License

This project is licensed under the MIT License.

## 👨‍💻 Author

**Shivam Verma**
- GitHub: [@radhey2003](https://github.com/radhey2003)

## 🤝 Contributing

Contributions, issues, and feature requests are welcome! Feel free to check the [issues page](https://github.com/radhey2003/music-player/issues).

## ⭐ Show Your Support

Give a ⭐ if you like this project!

---

Made with ❤️ using Flutter

