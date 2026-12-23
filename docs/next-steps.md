# Next steps

State on 2026-12-09, at `2ca6b9e`: everything is committed on `main`. Nothing has been pushed.

## Device tests (plan `docs/superpowers/plans/2026-12-09-device-tests.md`)

Plan and work files are local only (git-ignored): `docs/superpowers/` and `.superpowers/sdd/2026-12-09-device-tests/` hold the ledger (`progress.md`), `global-constraints.md`, and the briefs, reports and reviews for each task. Read the ledger first. The owner's later changes are listed at the top of the "Decisions" section in `global-constraints.md`.

Done and reviewed: Tasks 1–11, 18, 20–23. Tasks 12–17 (display, touchscreen, multitouch, flashlight, loudspeaker, call speaker, vibration, light sensor, proximity, accelerometer, charging, Bluetooth, microphone, fingerprint, volume keys) are built on the redesign's stage card (`TestStageCard` + `TestScaffold`), each with its own visual in `presentation/widgets/visuals/` and its own bloc; they still need a review and a run on a real phone.

Still to do:

- **Task 19**: privacy copy, docs, and the final check.
- After that, the final whole-branch review of the device-tests plan, then of the home-dashboard plan.

Rules for every test page:

- Every test can be failed: automatic tests show **Falhou** next to **Repetir**.
- Counts include only the tests available on the phone.
- The streamed usecases send `UnavailableException` through `onError`, so the blocs must handle it.

## Open items for the owner

- Light-theme secondary text grey `#5E6A7D` is still undecided.
- Colour phase:
  - align the dark palette with the frames;
  - fix the light muted text;
  - fix the items in `.superpowers/sdd/2026-12-09-home-dashboard/design-audit.md`.
- Settings plan, Task 18: the final review.
- Check on a real phone (the Kotlin was only compile-checked):
  - CPU load from core frequencies;
  - SD card size;
  - the torch, tone and vibration stop when you leave a test;
  - the call-speaker routing;
  - the volume bar stays hidden during the volume test;
  - the fingerprint result on a phone with face unlock only;
  - plugging and unplugging headphones.

## How to check

- `bash scripts/analyze.sh` and `bash scripts/test.sh` (always `fvm flutter`).
- Kotlin: `cd android && JAVA_HOME="/Applications/Android Studio.app/Contents/jbr/Contents/Home" ./gradlew :app:compileDebugKotlin`. The shell's default JDK 11 is too old for AGP. `compileSdk` is 37, so APIs removed from its stubs will not compile.
- Commits stay atomic, in English, with no co-author trailer, and use a pathspec (`git commit -- <paths>`).
