# Project Emmett — Requirements

_Last updated: 2026-12-22_

## Vision

An iPad app for **Emmett** that provides an augmentative and alternative communication (AAC) experience similar to **Tobii Dynavox**, taking advantage of the iPad's built-in **eye gaze / eye tracking** capabilities (introduced in iPadOS 18 for iPad Air M2 / M3 and other supported devices).

## Target Platform

- **Device:** iPad Air 5th generation (M1) — **eye tracking confirmed available** (Settings → Accessibility → Eye Tracking)
- **OS:** iPadOS 18 or later
- **Input:** Touch, eye gaze tracking (system-level, via Apple accessibility APIs), and any supported assistive input (switch access, voice control)
- **Key insight:** System Eye Tracking feeds gaze into the standard interaction model (dwell-to-click, eye typing). The app gets gaze support largely "for free" by designing large, gaze-friendly targets — no custom gaze-tracking code required for v1.

## Core Functionality (draft — to be refined)

- [ ] Communication board / vocabulary pages (similar to Tobii Dynavox boards)
- [ ] Eye gaze scanning: dwell-to-select, row/column scanning, or gaze cursor interaction
- [ ] Customizable vocabulary and page organization for the user's needs
- [ ] Speech output (text-to-speech) for selected messages
- [ ] Accessibility-first UI: large targets, high contrast, gaze-friendly spacing

## Distribution & Licensing

- Goal: **open-source**, available for families supported by the non-profit
- License: **MIT** (resolved 2027-01-01) — free for any family, school, or organization to use, modify, and share
- Repository: https://github.com/michaelrconnors/ChoiceBoard (connected, main branch)

## Decisions

- **2026-12-22 — v1 is backend-free (Option 1):** pure local app, no server. The Spring Boot `ChoiceBoard` repo is parked for a future sync/board-pack service if the prototype proves useful. Priority: get the prototype into family testing.
- **2026-12-25 — Dev machine upgrade:** the 2015 MacBook Pro (maxes out at Monterey/Xcode 14.2, too old for the iPadOS 18 SDK) is being replaced with an M5 MacBook Air running current macOS + Xcode. Eye tracking requires iPadOS 18+, which requires Xcode 16+ on macOS Sonoma/Sequoia+.

## Open Questions

1. ~~Which iPad model / iPadOS version exactly is the target?~~ **Resolved: iPad Air 5th gen (M1), Eye Tracking confirmed in Settings.**
2. ~~Native vs. cross-platform~~ **Resolved: native Swift/SwiftUI. Developer has a Mac available for builds/deploys; day-to-day code editing happens on Windows, swapping to the Mac when needed to build and run on the iPad.**
3. ~~Backend needed for v1?~~ **Resolved: no backend for v1; pure local app. Backend deferred until after family testing validates the prototype.**
4. What vocabulary/communication approach does Emmett currently use with Tobii Dynavox that we should mirror?
5. Single-user personalization vs. multi-profile support for multiple families?
6. How will prototype builds reach testing families? — **Plan: small test group, developer installs devices directly for now (free Apple ID + Xcode); revisit TestFlight/Developer program if the group grows.**
7. ~~Minimum viable editing experience for v1?~~ **Resolved: v1 includes tile add/edit/delete, page management, and JSON board export/import.**

## Existing Code

- Repo cloned to `ChoiceBoard/` — **Spring Boot 3 (Java 17, Maven) backend API** with MySQL:
  - `Choice` JPA entity, `ChoiceRepo`, `ChoiceService`, `ChoiceResource` (REST controller)
  - Intended role: backend for storing choices/vocabulary; the iPad app will be the frontend client.

## Architecture (v1)

- **Single native iPad app** in Swift/SwiftUI — no backend. Vocabulary stored on-device (UserDefaults/JSON).
- **Eye gaze:** system-level Eye Tracking (Settings → Accessibility) provides dwell-to-click and eye typing; app supports it by design (large targets, high contrast).
- **Future (post-validation):** backend for sync or curated board-pack distribution — revisit after family testing.

## Progress

- 2026-12-22: Scaffolded SwiftUI app in `ChoiceBoardApp/` — models (`ChoiceItem`, `BoardPage`), local-first store, TTS speech service, gaze-friendly grid UI with large targets. See `ChoiceBoardApp/SETUP_ON_MAC.md` for build instructions.
- 2026-12-22: Added v1 editing features — tile editor (add/edit/delete via long-press context menu), page manager (add/rename/delete pages), board export/import as a JSON file (share sheet / document picker) for moving configured boards between test iPads without a backend.
- 2026-12-31: Connected local project to GitHub repo `michaelrconnors/ChoiceBoard` (main branch, pushed).
- 2027-01-01: **Eye tracking confirmed working on the iPad Air 5th gen (M1).** First real gaze session with Emmett still pending.
- 2027-01-01: Added gaze-friendly layout tuning (Manage → Gaze & Layout: per-user tile size and spacing sliders, persisted on-device).
- 2027-01-01: **License resolved: MIT** (see `LICENSE`). Added `README.md` with a dedication to Emmett. Open question #4 (Tobii Dynavox mirroring) remains open pending a real session.
- 2027-01-01: Added unit test target (`ChoiceBoardAppTests`, 14 tests covering models, export/import round-trip, and BoardStore editing) — all passing on the iPad simulator. Added a built-in gaze **Practice page** (4 huge targets) via Manage → Add Practice Page for first eye-tracking sessions.

## Notes

- Starting from scratch; existing online repo cloned locally as `ChoiceBoard/`.