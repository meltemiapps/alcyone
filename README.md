# Αλκυόνη • Alcyone

<a href="https://apps.apple.com/app/id6849876372"><img src="https://tools.applemarketingtools.com/api/badges/download-on-the-app-store/black/en-us" alt="Download on the App Store" height="40"></a>

Website: [meltemiapps.co.uk/alcyone](https://meltemiapps.co.uk/alcyone/)

[![Licence: GPL v3+](https://img.shields.io/badge/licence-GPLv3%2B-0A3D66.svg)](LICENSE)

The halcyon days for iPhone, iPad and Apple Watch: the legend of Alcyone, the kingfisher, and alarms for the calm days around the winter solstice. It collects nothing ([PRIVACY.md](PRIVACY.md)).

- The fifteen Alcyone days for 88 places in 47 countries, or for your own position, in the local time zone
- A calm score from wind, sky, temperature and pressure, entered by hand or from an optional forecast
- Alarms with lead days, quiet hours, and a kingfisher or wave sound
- Stories about the myth, its history, the bird, the star, places to go and safe habits
- Widgets, a Live Activity, Shortcuts and Apple Watch complications
- 35 European languages. The device's language is used when the app has it, otherwise English, or Greek if chosen in Settings

Needs iOS 18, iPadOS 18 or watchOS 11. Liquid Glass appears from version 26; older systems get a material look. No third-party code.

## Where the numbers come from

- Solstice: Jean Meeus, *Astronomical Algorithms*, chapter 27. The tradition counts seven days before it and seven after.
- What counts as an Alcyone day: [Prezerakos & Katsanos 2025](https://www.mdpi.com/3042-5743/35/1/60), a study of Athens from 1970 to 2024.
- The easing of temperatures north of Athens, and the weights of pressure and of wind by the sea, are this app's own estimates.
- Forecast: MET Norway, CC BY 4.0.

## The Pleiades and the story in pictures

Stories opens two illustrated sections. **The Pleiades** has tonight's planner (dark sky, highest point, rise and set, the best hours for photos with the Moon down), a star chart of 131 real stars from Hipparcos and Tycho-2 with Alcyone at the centre and a camera frame for any lens, a finder chart from Orion's Belt, the nine named stars, an astrophotography guide, the Moon's passes over the cluster, the myth and the history. **Alcyone and Ceyx** tells the story in eight paintings. Today shows a short "Pleiades tonight" card.

The sky is worked out on the device from Meeus (`AlcyoneCore/Sky.swift`, `Pleiades.swift`), tested against his worked examples. The texts are in `AlcyoneCore/Sources/AlcyoneCore/Resources/Pleiades/<language>.json`: the guide is in English, Greek and Spanish, other languages show it in English. Picture credits are in [CREDITS.md](CREDITS.md).

## Layout

| Folder | What it holds |
| --- | --- |
| `AlcyoneCore` | Swift package: solstice, days, places, conditions, forecast, alarms, storage, languages, stories, privacy audit |
| `Shared`, `SharedApp` | Texts and the Liquid Glass theme; data model, notifications and watch sync |
| `App`, `Widgets` | iPhone and iPad app, its widgets and the Live Activity |
| `Watch`, `WatchWidgets`, `WidgetsShared` | Apple Watch app, complications, and widgets that both platforms use |
| `Tests`, `UITests` | Checks of the finished app bundle, and UI tests |
| `tools` | Sources and checks for the texts, and the sounds |

## Build and test

You need Xcode 26 or later and [XcodeGen](https://github.com/yonaskolb/XcodeGen). Builds write into `build/`, simulators included. Outside the author's disk, put `ALLOW_ANY_DISK=1` in front.

```
bash scripts/build.sh            # iPhone, iPad and Apple Watch, with all widgets
bash scripts/core-tests.sh       # logic tests on the Mac
bash scripts/test.sh             # unit and UI tests on simulators named "Alcyone iPhone" and "Alcyone iPad"
bash scripts/watch-test.sh       # opens every Apple Watch page on "Alcyone Watch"
bash scripts/audit.sh            # privacy, licence and translation checks
bash scripts/archive-check.sh    # unsigned Release archive and checks
```

To change a text, edit it in the code and in `tools/strings/*.txt`, then run `python3 tools/strings.py`.

## TestFlight

Create the app in App Store Connect with the bundle ID `uk.co.meltemiapps.alcyone`, then run:

```
TEAM_ID=ABCDE12345 bash scripts/ship-testflight.sh
```

Add `BUMP=1` for each later upload. The script never submits to App Review.

## Good to know

- Alarms are local notifications, so silent mode, a Focus or low volume can keep them quiet.
- The translations have not been reviewed by native speakers yet. Corrections are welcome.

## Licence

Copyright © 2026 Meltemi Apps Ltd. GNU General Public License, version 3 or later, with an additional permission for app stores ([COPYING.APPSTORE.md](COPYING.APPSTORE.md)).
