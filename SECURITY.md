# Security Policy

## Scope

**Well Control Free Simulator** is a 100% offline educational application. It does not collect personal data, does not send telemetry, and does not request network permissions.

## Reporting a Vulnerability

Please **do not** open a public issue with sensitive details. Instead, use GitHub's private vulnerability reporting feature:

- **Security → Advisories → Report a vulnerability** on this repository.

Please include:
- App version and target platform (Windows 11, Linux/WSL, or Android);
- Steps to reproduce;
- Potential security impact;
- Relevant logs or proof of concept, if applicable.

## Build & Release Security

- Official release binaries are built exclusively via GitHub Actions and published with **SHA-256 checksums** (`SHA256SUMS.txt`) and cryptographic **SLSA Build Provenance Attestations** (`actions/attest-build-provenance`), verifiable via `gh attestation verify`.
- Official Windows 11 Microsoft Store releases (Store ID `9PKL2KH38VWF`, package `Mosquitobr.WellControlFreeSimulator`) are packaged as **MSIX** in CI and signed by Microsoft during Store ingestion.
- Optional conditional hooks for direct `.msi` code signing (Certum SimplySign / SignPath Foundation) remain available in `.github/workflows/release.yml` without storing any signing secrets in the repository.
- Signing secrets and Android release keystores are stored exclusively outside the repository in GitHub Actions Secrets.
