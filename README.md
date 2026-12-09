<!---
Titulo: Spectra
Nome do repositório: spectra
Data do upload: 08.12.26
Cor do badge: 004AC6
-->

<h1 align="center" id="top">Spectra</h1>

<p align="center">
  <a href="https://github.com/Anderson-Andre-P/spectra">
    <img alt="Made by Anderson André" src="https://img.shields.io/badge/-Github-004AC6?style=for-the-badge&logo=Github&logoColor=white&link=https://github.com/Anderson-Andre-P" />
  </a>
  <a href="https://www.linkedin.com/in/anderson-andre-pereira/">
    <img alt="Anderson André" src="https://img.shields.io/badge/-Anderson%20André-004AC6?style=for-the-badge&logo=Linkedin&logoColor=white" />
  </a>
  <img alt="Repository size" src="https://img.shields.io/github/repo-size/Anderson-Andre-P/spectra?style=for-the-badge&label=Repo%20Size:&labelColor=004AC6&color=004AC6">
</p>

<p align="center">
  <img alt="Upload date" src="https://img.shields.io/badge/spectra-08.12.26-004AC6?style=for-the-badge&labelColor=004AC6">
  <img alt="GitHub last commit" src="https://img.shields.io/github/last-commit/Anderson-Andre-P/spectra?style=for-the-badge&label=last%20commit:&labelColor=004AC6&color=004AC6">
  <img alt="License" src="https://img.shields.io/badge/license-MIT-004AC6?style=for-the-badge&labelColor=004AC6&color=004AC6">
</p>

<p align="center">
  <a href="#about">About</a> &#xa0; | &#xa0;
  <a href="#technologies">Technologies</a> &#xa0; | &#xa0;
  <a href="#how-to-contribute">How to Contribute</a> &#xa0; | &#xa0;
  <a href="#executing-project">Executing Project</a> &#xa0; | &#xa0;
  <a href="#license">License</a> &#xa0; | &#xa0;
  <a href="https://github.com/Anderson-Andre-P" target="_blank">Author</a>
</p>

<p align="center"><b>English</b> &#xa0; | &#xa0; <a href="README-pt-BR.md">Português (Brasil)</a></p>

## Demo

Screenshots are coming. The design is being recoloured right now, so the
images will be added once it is final.

## About

Spectra shows what is inside your phone. It reads the hardware and the system
straight from Android, in detail, and draws the live values as charts: CPU and
its cores, GPU, memory, storage, battery, display, cameras, thermal state,
sensors, network, wireless and the installed apps.

The readings are real. A Kotlin collector behind a platform channel asks
Android for each value; when the phone does not give one, the app shows "—"
instead of inventing a number.

- **Live dashboard.** The home tab charts the device over a 1 min, 5 min,
  30 min or 1 h period.
- **History in the background.** An Android foreground service keeps the
  history while the app is closed. It is turned on and off in
  **Settings › Dados**, and its notification has a **Parar** button.
- **No account and no backend.** Nothing leaves the phone.

The app is in Portuguese (Brazil), English (US) and Spanish, and has light and
dark themes.

#### How it works

```mermaid
flowchart LR
  A[Bloc in the app] --> B[Usecase<br/>returns a Result]
  B --> C[DeviceRepository]
  C --> D[DeviceChannel<br/>MethodChannel]
  D --> E[Kotlin collectors<br/>app.spectra.device]
  E --> F[Android APIs]
  G[HistoryService<br/>foreground service] --> H[HistoryStore]
  H --> D
```

The Dart side never calls Android directly: `core/platform/device_channel.dart`
is the only door, and its contract with the Kotlin side is written in
[docs/native-contract.md](docs/native-contract.md). Each area of the phone has
its own collector (`CpuCollector`, `BatteryCollector`, `CameraCollector` and
so on) and a live stream for the sensors (`SensorStream`). Usecases never
throw: they return a `Result`, and the repository turns exceptions into typed
failures that the Bloc shows.

The app opens on a branded splash, then four tabs:

| Tab | What it shows |
| --- | --- |
| **Início** | The dashboard with live charts |
| **Hardware** | The components of the phone |
| **Sensores** | The sensors, live |
| **Sistema** | The software, network and checks |

#### Functionalities Implemented

| Section | What it does |
| --- | --- |
| **Início** | Dashboard with live charts and a 1 min / 5 min / 30 min / 1 h period; notice to turn on the notifications of the history |
| **Hardware** | CPU and its cores, GPU, memory, storage, battery, display, cameras and thermal |
| **Sensores** | The phone's sensors, updated live |
| **Sistema** | Software, device, network, wireless, installed apps and capability checks |
| **History** | Kept by an Android foreground service, with a notification that has a "Parar" button |
| **Settings** | Theme (Claro, Escuro or Sistema), language (pt-BR, en-US or es), background history, Terms, Privacy, Help center (FAQ with search, and contact) and About |

#### Limits

- A reading the phone does not give is shown as "—".
- iOS has no native side yet: the app shows the unavailable state and has no
  background history.
- The background history pauses in the gaps when Android puts the phone in
  Doze or the screen is off.
- The history service uses a `specialUse` foreground service, which needs a
  declaration in Google Play before a release.
- On recent Android versions SELinux blocks some sysfs files, so some values
  are unavailable.
- There is no backend: nothing leaves the phone.

#### Main Achievements

- [x] Real readings through a Kotlin channel, with "—" when the phone gives nothing
- [x] Live dashboard with charts and four periods
- [x] History kept in the background by a foreground service
- [x] Feature-first Clean Architecture with Bloc as the only state manager
- [x] Light and dark themes, in three languages
- [x] Help center with a searchable FAQ
- [ ] Tests on real devices
- [ ] iOS native side
- [ ] First release on a store

## Technologies

The project was developed using the following technologies and tools:

### Mobile

- [Flutter](https://flutter.dev/) (3.47.2, pinned with [FVM](https://fvm.app/))
- [Dart](https://dart.dev/)
- [Kotlin](https://kotlinlang.org/) (the collectors and the history service)

### Architecture

Feature-first Clean Architecture: the domain is pure Dart, Bloc is the only
state manager, and Kotlin is used only for what Dart cannot do.

- [flutter_bloc](https://pub.dev/packages/flutter_bloc)
- [GetIt](https://pub.dev/packages/get_it)
- [go_router](https://pub.dev/packages/go_router)
- [Equatable](https://pub.dev/packages/equatable)

### Platform and UI

- [fl_chart](https://pub.dev/packages/fl_chart)
- [shared_preferences](https://pub.dev/packages/shared_preferences)
- [permission_handler](https://pub.dev/packages/permission_handler)
- [url_launcher](https://pub.dev/packages/url_launcher)
- [flutter_screenutil_plus](https://pub.dev/packages/flutter_screenutil_plus)
- [flutter_svg](https://pub.dev/packages/flutter_svg)
- [intl](https://pub.dev/packages/intl)
- [material_ui](https://pub.dev/packages/material_ui)
- [flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons) and [flutter_native_splash](https://pub.dev/packages/flutter_native_splash)
- [Inter](https://rsms.me/inter/) font

### Test

- [flutter_test](https://docs.flutter.dev/testing)
- [bloc_test](https://pub.dev/packages/bloc_test)
- [mocktail](https://pub.dev/packages/mocktail)

## How to Contribute

If you want to contribute to the project, you can follow these steps:

#### Step 1

Clone the repository to your local machine using the code below.

```bash
git clone https://github.com/Anderson-Andre-P/spectra.git
```

#### Step 2

Create a new branch with a descriptive name for your contribution.

```bash
git checkout -b my-feature
```

#### Step 3

Implement your modifications or additions. The rules of the code are in
[CLAUDE.md](CLAUDE.md); the contract with the Kotlin side is in
[docs/native-contract.md](docs/native-contract.md). A new user-facing string
goes to the feature's `*_strings.dart`, never straight into a widget.

#### Step 4

Perform the necessary tests to ensure that your changes work properly.

```bash
bash scripts/analyze.sh
bash scripts/test.sh
python3 .claude/skills/check-layers/scripts/check_layers.py
python3 .claude/skills/audit-golden-rules/scripts/audit_rules.py
```

#### Step 5

Commit your changes and push them to the repository. Messages are in
English, in the format `type(scope): message`. The `commit-msg` hook checks
them.

```bash
git config core.hooksPath .githooks
git commit -m "feat(device): add my feature"
```

#### Step 6

Open a pull request against this repository, describing your changes and providing additional information if needed.

After your pull request is merged, you can delete your feature branch.

## Executing Project

### Developing

The Flutter version is pinned in `.fvmrc` (3.47.2), so use [FVM](https://fvm.app/).
You also need the Android SDK and an Android device or emulator.

```bash
# Cloning the repository
$ git clone https://github.com/Anderson-Andre-P/spectra.git

# Accessing the project directory
$ cd spectra

# Installing the pinned Flutter version
$ fvm install

# Installing the dependencies
$ fvm flutter pub get

# Enabling the commit hook
$ git config core.hooksPath .githooks

# Running the project (extra arguments go to flutter run, e.g. -d <device>)
$ bash scripts/run.sh
```

The scripts call `flutter`; if it is not on your path, run them with the FVM
one, for example `fvm flutter run`.

### Generating builds

```bash
# Release APK or App Bundle
$ bash scripts/build.sh apk
$ bash scripts/build.sh appbundle
```

`bash scripts/build.sh ipa` exists for iOS, but the app has no iOS native
side yet.

### Launcher icon and splash

The sources are in `assets/images/`; the settings are in
`flutter_launcher_icons.yaml` and `pubspec.yaml`. To regenerate:

```bash
$ fvm dart run flutter_launcher_icons
$ fvm dart run flutter_native_splash:create
```

## Contact

If you have any questions or suggestions about the project, open an
[issue](https://github.com/Anderson-Andre-P/spectra/issues) or get in touch. Thank you for your
interest and support for the project!

- [LinkedIn](https://www.linkedin.com/in/anderson-andre-pereira/)

## License

This project is under the MIT license. See the [LICENSE.md](LICENSE.md) file
for details. The Inter font is distributed under its own license.

<a href="#top">Back to top</a>
