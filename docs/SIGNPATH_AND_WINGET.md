# Windows Distribution Trust, Direct MSI Signing & Winget Guide

## 1. Recommended Free Path (Zero SmartScreen): Microsoft Store MSIX

For individual open-source developers worldwide, the **Microsoft Store (MSIX)** is the fastest and completely free (**$0**) way to deliver Windows 11 builds signed by Microsoft's trusted certificate with zero SmartScreen prompts and automatic updates.

See [docs/MICROSOFT_STORE_PUBLISHING.md](MICROSOFT_STORE_PUBLISHING.md) for the complete Partner Center submission checklist (Store ID **`9PKL2KH38VWF`**).

---

## 2. Cryptographic Build Provenance & Microsoft Defender WDSI (Free for GitHub `.msi`)

Every release artifact built by `.github/workflows/release.yml` is accompanied by:
1. Consolidated **`SHA256SUMS.txt`** checksums;
2. **GitHub SLSA Build Provenance Attestations** (`actions/attest-build-provenance@v2`), verifiable by any user via:
   ```powershell
   gh attestation verify WellControlFreeSimulator-1.0.3-windows-x64.msi -R mosquitobr/well-control-free-simulator
   ```
3. **Optional Microsoft Security Intelligence (WDSI) submission:** After publishing a GitHub Release, maintainers can submit the direct `.msi` (as a *Software Developer*) at <https://www.microsoft.com/en-us/wdsi/filesubmission> to reduce Microsoft Defender false-positive heuristics on direct downloads.

---

## 3. Optional Direct `.msi` Code Signing Providers

If you also wish to Authenticode-sign the standalone `.msi` distributed outside the Microsoft Store:

### Option A — Certum Open Source Code Signing (SimplySign Cloud HSM)
- Eligible for individual open-source developers worldwide (annual fee).
- Issues an OV code signing certificate under `Open Source Developer, <Name>` stored in SimplySign Cloud HSM.
- Signs `.msi` via `signtool.exe` with RFC 3161 timestamping (`http://time.certum.pl`), immediately removing "Unknown Publisher" warnings.

### Option B — SignPath Foundation (Free OSS Program for Established Projects)
- The [SignPath Foundation](https://signpath.org/open-source) offers free HSM-backed OSS code signing once a repository achieves sufficient public visibility and adoption signals.
- `.github/workflows/release.yml` keeps a clean conditional hook (`signpath/github-action-submit-signing-request@v3`) that activates automatically only when `SIGNPATH_API_TOKEN` and `SIGNPATH_ORG_ID` are set in GitHub Actions Secrets:

| Kind | Name | Value |
| :--- | :--- | :--- |
| **Secret** | `SIGNPATH_API_TOKEN` | API token issued by SignPath |
| **Secret** | `SIGNPATH_ORG_ID` | Your SignPath Organization UUID |
| **Variable** *(optional)* | `SIGNPATH_PROJECT_SLUG` | `well-control-free-simulator` *(default)* |
| **Variable** *(optional)* | `SIGNPATH_SIGNING_POLICY_SLUG` | `release-signing` *(default)* |
| **Variable** *(optional)* | `SIGNPATH_ARTIFACT_CONFIG_SLUG` | `msi-installer` *(default)* |

---

## 4. Submitting & Updating Winget (`microsoft/winget-pkgs`)

Each GitHub Release automatically builds a ready-to-submit Winget manifest bundle (`WellControlFreeSimulator-<version>-winget-manifest.zip`, Schema **v1.9.0**) matching the template in `packaging/winget/manifests/m/mosquitobr/WellControlFreeSimulator/`.

- **Community PR:** [`microsoft/winget-pkgs#491373`](https://github.com/microsoft/winget-pkgs/pull/491373) (backed by fork `mosquitobr/winget-pkgs` — keep the fork active while the PR is open).
- **Local regeneration script:**
  ```powershell
  python scripts/generate-winget-manifest.py `
    --version 1.0.3 `
    --sha256 <64-CHAR-SHA256-OF-MSI> `
    --product-code "{MSI-PRODUCT-CODE-GUID}"
  ```
- **Microsoft Store Winget source (automatic after Store approval):**
  ```powershell
  winget install 9PKL2KH38VWF --source msstore
  ```
