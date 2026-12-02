# PulseMenu

[![SwiftUI](https://img.shields.io/badge/SwiftUI-iOS%2016%2B-orange.svg)](https://developer.apple.com/swiftui/)
[![Context Menus](https://img.shields.io/badge/Context%20Menus-Long--Press%20Actions-blue.svg)](https://developer.apple.com/documentation/swiftui/view/contextmenu(menuitems:))
[![Platform](https://img.shields.io/badge/Platform-iOS%20Simulator%20%2F%20Device-lightgrey.svg)](https://developer.apple.com/xcode/)

An interactive iOS music browsing application built with **SwiftUI** that combines a `TabView` interface with long-press `.contextMenu` interactions. Designed around music genres and a ranked list of top songs, the app demonstrates type-safe state modeling, long-press context menu selection, favorite toggling, and dynamic gradient backgrounds.

---

## 🎥 Demo

Check out **PulseMenu** in action:

[![PulseMenu Demo](https://img.youtube.com/vi/r6C7fiowZ58/0.jpg)](https://youtube.com/shorts/r6C7fiowZ58)

*(Click the image above to watch the context menu and tab navigation walkthrough!)*

---

## 📋 Table of Contents
1. [Project Overview](#-project-overview)
2. [Architecture & UI Structure](#-architecture--ui-structure)
3. [Key Features & Animations](#-key-features--animations)
4. [Context Menu Mechanics & Controls](#-context-menu-mechanics--controls)
5. [App Usage & Navigation](#-app-usage--navigation)
6. [Installation & Setup](#-installation--setup)

---

## 🌍 Project Overview

**PulseMenu** was developed to explore clean `.contextMenu` interactions and multi-tab navigation in SwiftUI while keeping the view structure straightforward and maintainable. Users can long-press to switch across six music genres and browse a ranked list of top tracks where long-pressing any row lets them toggle favorites. Layered over a reusable gradient backdrop, the app keeps touch targets clear and UI state predictable across both tabs.

---

## 🏗️ Architecture & UI Structure

The application is organized into modular views, models, and a reusable background component within `ContentView.swift`:

- **Root Navigation (`ContentView`)**: Implements a two-tab `TabView` (`Genres` and `Songs`) using SF Symbols (`music.note` and `music.note.list`).
- **Genre Picker (`GenresView` & `Genre`)**: Uses a `CaseIterable` `Genre` enum (`rock`, `jazz`, `pop`, `reggae`, `hipHop`, `indie`) to manage active selection state and expose display titles, SF Symbols, and accent colors (`Color`).
- **Top Songs List (`SongsView` & `Song`)**: Stores an array of `Song` models (`title`, `artist`, `isFavorite`) inside a `List` with ranked indices (`#1` through `#10`), long-press `.contextMenu` toggles, and a favorite heart button (`heart.fill`).
- **Dynamic Backdrop (`MusicBackgroundView`)**: Layers a `LinearGradient` and `RadialGradient` over system background colors using `.ignoresSafeArea()` and `.allowsHitTesting(false)`.

---

## ✨ Key Features & Animations

- **Type-Safe Genre State**: Replaces raw strings and `if/else` chains with a `Genre` enum so titles, SF Symbols, and accent colors stay synchronized.
- **Dynamic Genre Accent Wash**: Passes `genre.accentColor` directly as a `Color` value to `MusicBackgroundView` on the `Genres` tab so the backdrop subtly reflects the selected genre.
- **Instant Favorite Indicators**: Displays a red `heart.fill` icon on favorited tracks in `SongsView` and updates state immediately when toggled via context menu or button tap.
- **Non-Blocking Gradient Layer**: Sets `.ignoresSafeArea()` and `.allowsHitTesting(false)` on `MusicBackgroundView`, paired with `.scrollContentBackground(.hidden)` on the song `List`, keeping controls responsive and text legible.
- **Frosted Prompt Surface**: Styles the long-press trigger card with `.ultraThinMaterial` and rounded corners so the interaction target stands out clearly.

---

## 🎮 Context Menu Mechanics & Controls

1. **Long Press on Genre Card (`GenresView`) — Switch Genre**: Touch and hold `"Long press to pick a genre"` to open the `.contextMenu` listing all `Genre` cases with SF Symbol labels; selecting an item updates the active genre, icon, and accent color.
2. **Long Press on Song Row (`SongsView`) — Toggle Favorite**: Touch and hold any song row to open its `.contextMenu` and choose **Favorite** (`heart.fill`) or **Unfavorite** (`heart.slash`), flipping `isFavorite` on that track.
3. **Tap Heart Icon (`SongsView`) — Quick Unfavorite**: Tap the red heart button (`heart.fill`) displayed on favorited rows to toggle `isFavorite` directly.

---

## 📱 App Usage & Navigation

1. **Genres Tab**: Touch and hold the genre prompt card to select a genre and see the displayed label, SF Symbol, and background accent color update.
2. **Songs Tab**: Browse your ranked top songs (`#1`–`#10`), long-press any row to favorite or unfavorite a track, and tap the red heart icon on favorited songs to toggle directly.

---

## ⚙️ Installation & Setup

1. **Clone the Repository**:
   ```bash
   git clone https://github.com/trunortheng/cis137-ios-swift.git
