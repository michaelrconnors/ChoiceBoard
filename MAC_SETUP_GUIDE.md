# Setting Up on the New MacBook Air

Follow these steps in order. Everything assumes a fresh Mac with current macOS.

## 1. Install Xcode

- Install **Xcode** from the App Store (current version — 16 or 26).
- Open it once, then install the **iPadOS simulator** if prompted (Xcode → Settings → Platforms).
- Agree to the license: `sudo xcodebuild -license accept` (Terminal).

## 2. Get the code onto the Mac

Either clone the repo (recommended — keeps history and makes future pushes easy):

```bash
git clone https://github.com/michaelrconnors/ChoiceBoard.git
```

(You'll be prompted to sign in to GitHub; the CLI or Xcode can handle auth.)

Or copy the `ChoiceBoardApp/` folder over however you like (AirDrop, USB, etc.).

## 3. Create the Xcode project

1. Xcode → **File → New → Project → iOS → App**
   - Product name: `ChoiceBoardApp`
   - Interface: **SwiftUI**, Language: **Swift**
   - Storage: **None**
   - Save it somewhere (the cloned repo folder works — put the project at the repo root or a subfolder).
2. In the project navigator, **delete** the template files Xcode created:
   - `ChoiceBoardAppApp.swift` (or similarly named `@main` file)
   - `ContentView.swift`
3. **Drag the source files in**: in Finder, drag the contents of the repo's
   `ChoiceBoardApp/ChoiceBoardApp/` folder (App, Models, Services, Views) into
   the Xcode project navigator, next to the project name.
   - When the dialog appears: check **"Copy items if needed"**, select the
     `ChoiceBoardApp` target, click **Finish**.
4. Click the project (blue icon) → target **ChoiceBoardApp** → **General** tab:
   - **Minimum Deployment:** iOS 18.0
   - **Supported Destinations:** uncheck iPhone if you want iPad-only (optional)

## 4. Run it

- Connect Emmett's iPad by USB → trust the computer on the iPad.
- In Xcode's scheme/run-destination picker, select the iPad.
- Press **⌘R**. First run on a free Apple ID may require:
  - Xcode → Settings → Accounts → add your Apple ID
  - Target → Signing & Capabilities → Team: select your personal team
  - Xcode will prompt to enable the device for development — allow it on the iPad.
- Free Apple ID apps expire after 7 days and must be re-installed from Xcode;
  that's fine for the prototype phase.

## 5. Test eye tracking

On the iPad: **Settings → Accessibility → Eye Tracking** → set up and calibrate.
Then open ChoiceBoardApp and test dwell-to-select on the tiles.

## Known things to watch for on first build

- If the compiler flags `.onChange(of:)` or `Color(.secondarySystemBackground)`,
  note the exact errors and send them back — they're likely one-line SDK tweaks.
- If signing fails with a free account, check that the bundle identifier is
  unique (e.g., `com.michaelrconnors.choiceboard`) — Xcode usually appends
  your team automatically.

## After it runs

- Tune tile size / spacing to what works for Emmett's gaze.
- Try the export/import: configure boards on one iPad, export JSON, import on another.
- Collect feedback from the test families.