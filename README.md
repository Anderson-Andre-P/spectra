<h1 align="center" id="top">Spectra</h1>

<p align="center">Hardware, system and sensors of your phone, in detail.</p>

<p align="center">
  <a href="https://github.com/Anderson-Andre-P/spectra">
    <img alt="Made by Anderson André" src="https://img.shields.io/badge/-Github-004AC6?style=for-the-badge&logo=Github&logoColor=white" />
  </a>
  <img alt="License" src="https://img.shields.io/badge/license-MIT-004AC6?style=for-the-badge&labelColor=004AC6&color=004AC6">
</p>

## Features

- **Início:** overview: device, CPU, RAM, battery, temperature, storage and GPU.
- **Hardware:** CPU and its cores, GPU, memory, storage, battery, display, cameras and thermal, with live charts.
- **Sensores:** accelerometer, gyroscope, magnetometer, light, proximity, barometer and more, live.
- **System:** Android, device, network, wireless, installed apps and capability checks.

## How it works

The data is real: a native Kotlin channel (`android/`) reads the phone and Dart only formats it. The contract is in [`docs/native-contract.md`](docs/native-contract.md). A value the phone does not give shows as “—”. iOS has no native side yet, and the screens show the unavailable state.

## Architecture

Feature-first Clean Architecture (`domain`, `data`, `application`, `presentation`), Bloc as the only state manager, `get_it` for DI, `go_router` and a light/dark design system in `lib/core`. The full rules are in [`CLAUDE.md`](CLAUDE.md).

## Running

```bash
flutter pub get
bash scripts/run.sh      # flutter run
bash scripts/analyze.sh  # format check + analyze
bash scripts/test.sh     # tests + per-feature summary
```

[Português](README-pt-BR.md) · MIT
