# Alcyone 1.0.0 (1): build and test report, 20 December 2026

## Result

| Check | Command | Result |
| --- | --- | --- |
| iPhone, iPad and Watch build, warnings as errors | `bash scripts/build.sh` | both schemes succeeded |
| Logic tests on the Mac | `bash scripts/core-tests.sh` | 28 of 28 |
| iPhone 18 Pro simulator, iOS 27.2 | `bash scripts/test.sh` | 52 of 52 (34 unit, 18 UI) |
| iPad Pro 13" simulator, iOS 27.2 | `bash scripts/test.sh` | 52 of 52 (34 unit, 18 UI) |
| Apple Watch Series 12 simulator, watchOS 27.2 | `bash scripts/watch-test.sh` | 4 pages in 2 languages open and keep running |
| Privacy, licence and texts | `bash scripts/audit.sh` | 9 of 9 |
| Release archive, unsigned | `bash scripts/archive-check.sh` | `build/Alcyone.xcarchive`, checks passed |

## Test cycles

1. iPhone: 47 of 48. One test expected the wrong headline; corrected.
2. iPhone 48 of 48, iPad 48 of 48. Screenshots showed a switch without a label and poor contrast in the iPad sidebar; both fixed.
3. Widget and Live Activity tests added: 1 of 2. The Live Activity started but did not appear outside the app.
4. The same Live Activity test then passed once and failed twice without a code change in between.
5. Full run: iPhone 50 of 50, iPad 50 of 50.
6. Live Activity alone, three more times: 3 of 3.
7. Alarm crash on tap found in a sibling app and fixed here too. New test: a real alarm rings with the app closed and open, and a tap opens the app.
8. Full run with the fix: iPhone 52 of 52, iPad 52 of 52.

## Open points

- **Live Activity.** All three failures came shortly after the simulator had booted. One run straight after a boot passed, so the cause is not proven. Check it on a real iPhone.
- **Not tested:** real devices, alarm sounds on a device, the iPhone to watch sync, systems older than 27.2 (the look without Liquid Glass compiles but was not seen), the Watch complications on a watch face.
- **Translations** have matching placeholders and no gaps in any language, but no native speaker has read them.
- **TestFlight.** Not uploaded. `ASC_KEY_ID`, `ASC_ISSUER_ID` and `ASC_KEY_PATH` are not set, and the archive is not signed.

## Languages

English, Greek, Belarusian, Bulgarian, Bosnian, Catalan, Czech, Danish, German, Spanish, Estonian, Finnish, French, Irish, Croatian, Hungarian, Icelandic, Italian, Lithuanian, Latvian, Macedonian, Maltese, Norwegian, Dutch, Polish, Portuguese, Romanian, Russian, Slovak, Slovenian, Albanian, Serbian, Swedish, Turkish, Ukrainian.

The app uses the first of the device's languages that it has. If it has none, it uses English, or Greek if chosen in Settings. The UI tests opened the app in ten of them, and in Japanese to check the fallback.

## Upload to TestFlight

Create the app in App Store Connect with the bundle ID `uk.co.meltemiapps.alcyone`, then run one of these. The upload script has not been run yet.

```
TEAM_ID=ABCDE12345 bash scripts/ship-testflight.sh
TEAM_ID=ABCDE12345 ASC_KEY_ID=… ASC_ISSUER_ID=… ASC_KEY_PATH=/path/AuthKey.p8 bash scripts/ship-testflight.sh
```

Signing needs the certificates and provisioning profiles that macOS keeps on the internal drive.
