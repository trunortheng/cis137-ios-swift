# Break It! — QA and Test Engineer Companion App

**Author:** Erick Ramos  
**Course:** CIS 137 — iOS App Development with Swift & SwiftUI (Fall 2026)  
**Repository:** [github.com/trunortheng/cis137-ios-swift](https://github.com/trunortheng/cis137-ios-swift)

---

## Overview

**Break It!** is a native SwiftUI iOS utility built for software engineers and QA testers to stress-test mobile and web applications against high-risk edge cases, security flaws, and boundary conditions prior to release. Structured around industry-standard **ISTQB** test-design techniques and **OWASP** security verification heuristics, the app enables rapid browsing, targeted Release Run planning, persistent progress tracking, and shareable QA verification reports.

---

## Demo Walkthrough

[![Break It! Demo Walkthrough](https://img.youtube.com/vi/yiKYcU4-W7c/0.jpg)](https://www.youtube.com/watch?v=YyiKYcU4-W7c)

*Click the thumbnail above to watch the full app walkthrough and MVVM code explanation on YouTube.*

---

## Key Features

- **Home Hub & Real-Time Search:** Instant search across test IDs, titles, domains, tiers, and break heuristics, paired with quick filter chips (*All*, *Critical & High*, *Edge Cases*, *Completed*, *Release Run*).
- **Platform & Category Browsing:** Dedicated **Mobile** and **Web** browsers with horizontal category filter chips, collapsible domain sections, and a **Browse All** overview sheet showing per-category pass counts.
- **Bulk Release Run Management:** Add or remove individual test cases, entire categories, or an entire platform (*Mobile* or *Web*) to the **Run** checklist in one tap.
- **One-Page Test Case Detail View:** Fits cleanly on a single screen without scrolling—displaying severity badges, release-blocker alerts, risk scores, numbered **How to Break It** execution steps, **Expected Behavior**, **Save** / **Pass** toggles, and `<` / `>` sibling navigation.
- **Local State Persistence:** Saves bookmarked Release Run items and passed test statuses automatically via `UserDefaults` so progress persists across app launches.
- **App Info, FAQ & Report Export:** Accessible from the floating bottom navigation bar (`i`), displaying live app version and build numbers from `Bundle.main`, an interactive `DisclosureGroup` FAQ, launch splash replay, workspace reset confirmations, and native `ShareLink` report export.
- **Custom Visual Assets:** Includes custom-designed `AppIcon`, timed launch `splashscreen`, `homelogo`, and layered `background` artwork.

---

## MVVM Architecture & Project Structure

The project separates concerns strictly across **Model**, **ViewModel**, and **View** layers:

| Layer | File | Responsibility |
| :--- | :--- | :--- |
| **Model** | `TestHeuristic.swift` | Defines `SeverityLevel` and `TestHeuristic` (`Codable`, `Identifiable`, `Hashable`) along with domain logic: `breakSteps` instruction parsing, `isReleaseBlocker` detection, `calculateRiskScore()`, and `scaleReadinessImpact()`. |
| **ViewModel** | `BreakItViewModel.swift` | `ObservableObject` managing `@Published` test library state, JSON loading (`test_library.json`), live search/chip filtering, single and bulk bookmark/completion toggles, `UserDefaults` persistence, and `generateReleaseRunReport()`. |
| **View (Root)** | `ContentView.swift` | Manages `NavigationStack`, timed `splashscreen` overlay, tab switching (*Home*, *Mobile*, *Web*, *Run*), floating pill navigation bar, and the `AppInfoSheetView` sheet. |
| **View (Home)** | `CategoryHubView.swift` | Renders the home screen with custom `background` and `homelogo` assets, live search bar, quick filter chips, and **Mobile** / **Web** platform cards. |
| **View (Browser)** | `CategoryBrowserView.swift` | Powers the **Mobile**, **Web**, and **Run** views with category chips, collapsible domain groups, bulk platform/category actions, and the **Browse All** categories sheet. |
| **View (Components)** | `CategoryComponents.swift` | Contains reusable UI views: `TestHeuristicRowView`, the one-page `TestHeuristicDetailView`, and `AppInfoSheetView` (version info, FAQ, report export, and reset dialogs). |
| **Data** | `test_library.json` | Structured JSON dataset of Mobile and Web QA/security test heuristics. |

---

## Tech Stack

- **Language:** Swift 5
- **UI Framework:** SwiftUI (`NavigationStack`, `DisclosureGroup`, `ShareLink`, `ContentUnavailableView`)
- **Architecture:** MVVM (Model-View-ViewModel)
- **Persistence:** `UserDefaults` & JSON decoding via `Bundle.main`
- **Minimum Target:** iOS 17.0+ (Xcode 15 / 16+)

---

## Getting Started

1. Clone the repository:
   ```bash
   git clone https://github.com/trunortheng/cis137-ios-swift.git
