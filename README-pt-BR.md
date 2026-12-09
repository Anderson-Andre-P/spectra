<h1 align="center" id="top">Spectra</h1>

<p align="center">Hardware, sistema e sensores do seu celular, em detalhe.</p>

<p align="center">
  <a href="https://github.com/Anderson-Andre-P/spectra">
    <img alt="Made by Anderson André" src="https://img.shields.io/badge/-Github-004AC6?style=for-the-badge&logo=Github&logoColor=white" />
  </a>
  <img alt="License" src="https://img.shields.io/badge/license-MIT-004AC6?style=for-the-badge&labelColor=004AC6&color=004AC6">
</p>

## Funcionalidades

- **Início:** visão geral: aparelho, CPU, RAM, bateria, temperatura, armazenamento e GPU.
- **Hardware:** CPU e seus núcleos, GPU, memória, armazenamento, bateria, tela, câmeras e térmico, com gráficos ao vivo.
- **Sensores:** acelerômetro, giroscópio, magnetômetro, luz, proximidade, barômetro e mais, ao vivo.
- **Sistema:** Android, aparelho, rede, sem fio, apps instalados e verificações de recursos.

## Como funciona

Os dados são reais: um canal nativo em Kotlin (`android/`) lê o aparelho e o Dart só formata. O contrato está em [`docs/native-contract.md`](docs/native-contract.md). Um valor que o aparelho não fornece aparece como “—”. No iOS ainda não há lado nativo, e as telas mostram o estado de indisponível.

## Arquitetura

Clean Architecture por feature (`domain`, `data`, `application`, `presentation`), Bloc como único gerenciador de estado, `get_it` para DI, `go_router` e um design system claro/escuro em `lib/core`. As regras completas estão em [`CLAUDE.md`](CLAUDE.md).

## Rodando

```bash
flutter pub get
bash scripts/run.sh      # flutter run
bash scripts/analyze.sh  # format check + analyze
bash scripts/test.sh     # tests + per-feature summary
```

[English](README.md) · MIT
