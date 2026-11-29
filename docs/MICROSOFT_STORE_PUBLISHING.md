# Microsoft Store Publishing Guide (MSIX — Zero SmartScreen)

This guide provides the exact checklist and ready-to-paste fields to publish **Well Control Free Simulator** to the **Microsoft Store** under your reserved Partner Center product, enabling **free Microsoft Store code signing** (zero SmartScreen warnings from download #1), automatic Windows 11 updates, and automatic Winget indexing (`winget install 9PKL2KH38VWF --source msstore`).

---

## 1. Registered Partner Center Product Identity

The CI release pipeline (`.github/workflows/release.yml` + `scripts/build-msix.ps1`) automatically builds **`WellControlFreeSimulator-<version>-windows-x64.msix`** with the exact Partner Center identity below:

| Partner Center Field | Configured Value |
| :--- | :--- |
| **Store ID** | `9PKL2KH38VWF` |
| **`Package/Identity/Name`** | `Mosquitobr.WellControlFreeSimulator` |
| **`Package/Identity/Publisher`** | `CN=964E21A5-0565-46E7-953F-FAAAC14BE811` |
| **`Package/Properties/DisplayName`** | `WellControlFreeSimulator` *(matches reserved Store name)* |
| **`Package/Properties/PublisherDisplayName`** | `Mosquitobr` |
| **Package Family Name (PFN)** | `Mosquitobr.WellControlFreeSimulator_5qy7q4br8pr5m` |
| **Package Version Format** | `X.Y.Z.0` (e.g., `1.0.3.0`) |
| **Target Architecture** | `x64` (`Windows.Desktop`, `10.0.19041.0` – `10.0.26100.0`) |

> **Important:** The `.msix` published in GitHub Releases is intentionally **unsigned** — Microsoft Partner Center validates and **re-signs it with Microsoft's trusted root certificate** during Store ingestion.

---

## 2. Step-by-Step Submission in Partner Center

Open your product overview:
`https://partner.microsoft.com/dashboard/products/9PKL2KH38VWF/overview`

Click **Start your submission** (or **Iniciar envio**) and complete each section:

### A. Pricing and Availability (Preços e disponibilidade)
- **Price:** Free (`Gratuito`)
- **Markets:** All markets (`Todos os mercados`)
- **Visibility:** Publicly discoverable in the Microsoft Store
- **Schedule:** Publish immediately after certification

### B. Properties (Propriedades)
- **Category:** `Education` → `Instructional tools` *(Educação → Ferramentas instrutivas)*
- **Privacy Policy URL:**
  `https://github.com/mosquitobr/well-control-free-simulator/blob/main/PRIVACY.md`
- **Website / Support URL:**
  `https://github.com/mosquitobr/well-control-free-simulator`
- **System Requirements:** Windows 10 version 2004 (19041) or Windows 11 (x64)

### C. Age Ratings (Classificações etárias — IARC)
- Complete the quick IARC questionnaire (no violence, no user-generated sharing, no location, no purchases, no ads, 100% offline educational simulator) → **Everyone / Livre**.

### D. Packages (Pacotes)
1. Download **`WellControlFreeSimulator-1.0.3-windows-x64.msix`** from [GitHub Releases](https://github.com/mosquitobr/well-control-free-simulator/releases/latest).
2. Drag and drop the `.msix` file onto the **Packages** upload box in Partner Center.
3. Confirm Partner Center accepts the package (`x64`, `1.0.3.0`, `Mosquitobr.WellControlFreeSimulator`).
   - *Tip:* If Partner Center ever requests an `.msixupload` wrapper, simply place the `.msix` inside an empty ZIP archive and rename `.zip` → `.msixupload`.

### E. Store Listings (Listagens da Store — PT-BR and EN-US)
Upload the 4 clean screenshots already prepared in `docs/screenshots/`:
- `docs/screenshots/01-scenarios-home.png`
- `docs/screenshots/02-simulation-kick-shutin.png`
- `docs/screenshots/03-trends-metrics.png`
- `docs/screenshots/04-kill-sheet.png`

**Suggested Description (English — `en-US`):**
> Well Control Free Simulator is a free, open-source (Apache-2.0), 100% offline educational simulator for oil and gas well control engineering. Practice hydrostatic pressure management, kick detection, shut-in, annular gas migration, choke and manifold hydraulics, and interactive Kill Sheet calculations (KMW, ICP, FCP, MAASP) across 19 land and subsea scenarios (Driller's Method, Wait & Weight, Volumetric, Lubricate & Bleed, Stripping/Trip Tank, and EDS), plus a Custom Well Editor. Instant switching between English and Portuguese (PT-BR), and Petrobras, US Field, and SI unit systems.
>
> Educational disclaimer: Independent educational software. Not affiliated with or certified by IADC, IWCF, API, or ANP. Do not use for real-world well operations.

**Descrição sugerida (Português — `pt-BR`):**
> Well Control Free Simulator (Controle de Poço 2) é um simulador educacional gratuito, de código aberto (Apache-2.0) e 100% offline para engenharia de controle de poço em petróleo e gás. Pratique controle de pressão hidrostática, detecção de kick, fechamento de poço (shut-in), migração de gás no anular, hidráulica de choke/manifold e cálculos interativos de Kill Sheet (KMW, ICP, FCP, MAASP) em 19 cenários terrestres e submarinos (Método do Sondador, Aguardar e Pesar, Volumétrico, Lubrificar e Sangrar, Manobras/Trip Tank e EDS), além de um Editor de Poço Personalizado. Troca instantânea entre Português (PT-BR) e Inglês (EN), e sistemas de unidades Petrobras, US Field e SI.
>
> Aviso educacional: Software educacional independente. Não possui afiliação ou certificação IADC, IWCF, API ou ANP. Não utilize em operações reais de poço.

### F. Submission Options → Notes for Certification (REQUIRED for `runFullTrust`)
Because Compose Desktop packages an embedded JVM (`packagedClassicApp` / `mediumIL`), the manifest declares `<rescap:Capability Name="runFullTrust" />`. Paste this clear justification into **Notes for certification**:

```text
Justification for runFullTrust restricted capability:
Well Control Free Simulator is a Desktop Bridge (packaged Win32) educational application built with Kotlin and Jetpack Compose for Desktop, bundling an unmodified Eclipse Temurin OpenJDK 21 runtime (ControleDePoco2.exe). The runFullTrust capability is required solely to launch the bundled JVM desktop executable in standard user (mediumIL) context.

Security & Privacy guarantees:
- 100% offline: makes zero network connections and collects zero telemetry or personal data.
- Zero elevation: runs strictly at mediumIL without administrator privileges (no UAC prompts, no background services, no drivers).
- Local storage only: writes user settings, custom well profiles, and exported Kill Sheet JSON files exclusively inside the standard per-user %APPDATA%\ControleDePoco2 folder (virtualized by MSIX) or a file explicitly chosen via the OS save dialog.
- Open source (Apache-2.0): full source code and reproducible GitHub Actions build pipeline are public at https://github.com/mosquitobr/well-control-free-simulator.
```

---

## 3. After Certification (1–3 Business Days)

Once Microsoft approves the submission:
- **Microsoft Store Web URL:** `https://apps.microsoft.com/detail/9PKL2KH38VWF`
- **Deep Link:** `ms-windows-store://pdp/?productid=9PKL2KH38VWF`
- **Winget (Microsoft Store source — signed by Microsoft, zero SmartScreen):**
  ```powershell
  winget install 9PKL2KH38VWF --source msstore
  ```

### Optional: Display Name with Spaces
If you later want `"Well Control Free Simulator"` (with spaces) as the Store product name:
1. In Partner Center → **Product management → Manage product names**, reserve **`Well Control Free Simulator`**.
2. In GitHub → **Settings → Secrets and variables → Actions → Variables**, set `MSSTORE_DISPLAY_NAME` = `Well Control Free Simulator`.
3. Tag the next release — CI will automatically build the `.msix` with the new reserved display name.
