# ChoiceBoard

*In memory of Emmett — may every voice matter.*

An iPad app for augmentative and alternative communication (AAC), built by
[Emmett's Workshop](https://github.com/michaelrconnors/ChoiceBoard) for the
children and families it supports.

ChoiceBoard gives non-speaking communicators a large-target communication board
on the iPad: big, high-contrast tiles with symbols and words, spoken output for
every selection, and layouts tuned for eye gaze, dwell selection, touch, and
switch access. It works fully offline — no account, no server, no data leaving
the device.

## Features

- **Communication boards** — organize vocabulary into pages (My Words, Feelings,
  Food, Activities, and custom pages)
- **Tile editor** — add, edit, and delete tiles with a searchable SF Symbols
  icon picker
- **Speech output** — choose any voice installed on the device, with an
  adjustable speaking rate (slower by default for better comprehension)
- **Gaze-friendly by design** — large, well-spaced targets; tile size and
  spacing are tunable per user (Manage → Gaze & Layout)
- **Board export/import** — move configured boards between iPads as a JSON
  file, no backend required
- **Local-first** — everything is stored on the device

## Requirements

- iPad running iPadOS 18 or later
- Xcode 16+ on macOS Sonoma or later, to build and install

## Building

See [MAC_SETUP_GUIDE.md](MAC_SETUP_GUIDE.md) for step-by-step instructions, and
[REQUIREMENTS.md](REQUIREMENTS.md) for the project vision and design decisions.

In short:

```bash
brew install xcodegen
xcodegen generate
open ChoiceBoardApp.xcodeproj
```

Then select the connected iPad as the run destination and press ⌘R.

## Eye tracking

ChoiceBoard uses the iPad's built-in eye tracking (iPadOS 18+):
**Settings → Accessibility → Eye Tracking**. System dwell-to-click feeds the
standard interaction model, so the app supports gaze largely by design — big
targets, high contrast, generous spacing.

## License

Code is released under the [MIT License](LICENSE) — free for any family,
school, or organization to use, modify, and share.