# FaceFacts

[![SwiftUI](https://img.shields.io/badge/SwiftUI-iOS%2017%2B-orange.svg)](https://developer.apple.com/swiftui/)
[![SwiftData](https://img.shields.io/badge/SwiftData-Local%20Persistence-blue.svg)](https://developer.apple.com/documentation/swiftdata)
[![Platform](https://img.shields.io/badge/Platform-iOS%20Simulator%20%2F%20Device-lightgrey.svg)](https://developer.apple.com/xcode/)

A personal contact and event memory application built with **SwiftUI** and **SwiftData** that helps users remember people they meet at events, meetups, workplaces, and schools. Designed around relational SwiftData models, dynamic `@Query` filtering and sorting, programmatic `NavigationPath` routing, and `PhotosPicker` image storage, the app demonstrates end-to-end local persistence and responsive SwiftUI form editing.

---

## 🎥 Demo

Check out **FaceFacts** in action:

[![FaceFacts Preview](https://img.youtube.com/vi/yPaLBYjSDhM/0.jpg)](https://youtu.be/yPaLBYjSDhM)

*(Click the image above to watch the Full Demo!)*

---

## 📋 Table of Contents
1. [Project Overview](#-project-overview)
2. [Architecture & UI Structure](#-architecture--ui-structure)
3. [Key Features & Data Flow](#-key-features--data-flow)
4. [SwiftData & Navigation Mechanics](#-swiftdata--navigation-mechanics)
5. [App Usage & Navigation](#-app-usage--navigation)
6. [Installation & Setup](#-installation--setup)

---

## 🌍 Project Overview

**FaceFacts** was built to showcase modern local persistence in SwiftUI using Apple's **SwiftData** framework. Users can add people they meet, record their email addresses and notes, link each person to a shared `Event` location, and attach photos from their photo library. The main directory supports live case-insensitive search across names, emails, and notes alongside dynamic A–Z / Z–A sorting and swipe-to-delete management.

---

## 🏗️ Architecture & UI Structure

The application is organized across modular Swift files separating SwiftData models, preview helpers, and SwiftUI views:

- **App Entry Point (`FaceFactsApp.swift`)**: Configures the root `WindowGroup` and attaches `.modelContainer(for: Person.self)` to initialize and manage underlying SwiftData storage.
- **Data Models (`Person.swift` & `Event.swift`)**: Defines `@Model` classes for `Person` (`name`, `emailAddress`, `details`, `metAt`, and `@Attribute(.externalStorage) var photo: Data?`) and `Event` (`name`, `location`, and inverse `people = [Person]()`).
- **Root Navigation (`ContentView.swift`)**: Hosts a `NavigationStack(path: $path)` wrapping `PeopleView`, providing toolbar controls for sorting (`SortDescriptor`), adding new records (`+`), and `.searchable` filtering.
- **Directory List (`PeopleView.swift`)**: Executes a dynamic `@Query` with a `#Predicate` filter and `SortDescriptor` array, rendering `NavigationLink` rows and `.onDelete` removal.
- **Detail Editors (`EditPersonView.swift` & `EditEventView.swift`)**: Uses `@Bindable` model references inside structured `Form` views to edit person details, select or create `Event` records, and import images via `PhotosPicker`.
- **Preview Support (`Previewer.swift`)**: Provides a `@MainActor` in-memory `ModelContainer` seeded with sample `Event` and `Person` data for `#Preview` canvases.

---

## ✨ Key Features & Data Flow

- **Relational SwiftData Modeling**: Automatically maintains a two-way relationship between `Person.metAt` and `Event.people` so assigning an event updates both sides of the graph.
- **Dynamic `@Query` Search & Sorting**: Recreates `PeopleView` when `searchText` or `sortOrder` changes, filtering records via `#Predicate` and `localizedStandardContains` while sorting ascending or descending by name.
- **External Photo Storage**: Integrates `PhotosUI` (`PhotosPicker`) to load selected image data asynchronously and stores binary image data using `@Attribute(.externalStorage)`.
- **Heterogeneous `NavigationPath` Routing**: Uses a type-erased `NavigationPath` bound across `ContentView` and `EditPersonView` so users can seamlessly push from the main list to `EditPersonView` and straight into `EditEventView` when creating a new event.
- **In-Memory `#Preview` Container**: Isolates Xcode canvas previews using `ModelConfiguration(isStoredInMemoryOnly: true)` so preview testing never pollutes persistent simulator data.

---

## 🎮 SwiftData & Navigation Mechanics

1. **Add Person (`+` Toolbar Button)**: Instantiates an empty `Person`, inserts it into `@Environment(\.modelContext)`, and appends it to `NavigationPath` to open `EditPersonView` immediately.
2. **Search & Sort (`ContentView` & `PeopleView`)**: Typing into `.searchable(text: $searchText)` filters matching `name`, `emailAddress`, and `details` fields in real time, while the toolbar `Menu` switches between `Name (A-Z)` and `Name (Z-A)`.
3. **Assign or Create Event (`EditPersonView`)**: Choose an existing `Event` from the `Picker` or tap **Add a new event** to insert a new `Event` into `modelContext` and push `EditEventView` onto the shared `NavigationPath`.
4. **Attach Photo (`PhotosPicker`)**: Selecting an image updates `selectedItem`, triggers `.onChange(of: selectedItem, loadPhoto)` via `loadTransferable(type: Data.self)`, and renders the saved image through `UIImage(data:)`.
5. **Swipe to Delete (`PeopleView`)**: Swiping left on any row calls `deletePeople(at:)`, removing the selected `Person` from `modelContext`.

---

## 📱 App Usage & Navigation

1. **Main Directory (`FaceFacts`)**: Tap **+** in the top-right toolbar to create and edit a new contact, tap an existing person to view or update their details, swipe left on a row to delete, or use the search bar and sort menu to locate contacts.
2. **Edit Person Screen**: Select a profile photo, enter the person's name and email address, pick or create the event where you met them, and add free-form notes.
3. **Edit Event Screen**: Enter the event's name and location; navigating back automatically keeps the event linked to the person's profile.

---

## ⚙️ Installation & Setup

1. **Clone the Repository**:
   ```bash
   git clone https://github.com/trunortheng/cis137-ios-swift.git
