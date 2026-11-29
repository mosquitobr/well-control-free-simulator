# Privacy Policy — Well Control Free Simulator

*Last updated: 2026-11-29*

**Well Control Free Simulator** (*Controle de Poço 2*, Microsoft Store ID `9PKL2KH38VWF`) is a **100% offline** open-source educational simulator distributed under the **Apache License, Version 2.0**.

## Data Collection

- **No personal data collected:** The application does not collect, store on remote servers, sell, or share any personal information, usage telemetry, analytics, crash dumps, or advertising identifiers.
- **No network communication:** The application makes **zero network requests** at runtime. The Android release does not declare the `INTERNET` permission, and the Windows/Linux desktop releases never open outbound or inbound network connections.

## Local Storage

All user preferences (selected language, unit system), custom well profiles, and exported **Kill Sheet** / simulation results are stored **exclusively locally** on the user's device:

- **Windows 11:** Inside the user's local application data folder (`%APPDATA%\ControleDePoco2` — automatically virtualized per package when installed via Microsoft Store MSIX).
- **Linux / WSL2:** Inside `~/.config/controle-de-poco-2` (or `$XDG_CONFIG_HOME/controle-de-poco-2`).
- **Android:** Inside the app's private sandboxed internal storage.

The application never reads or modifies files outside its local configuration folder unless explicitly chosen by the user in a standard OS file dialog.

## Third-Party Services

None. The application embeds zero third-party SDKs for analytics, advertising, authentication, or cloud storage.

## Contact

For privacy or security questions, open a public issue or private security advisory at:
<https://github.com/mosquitobr/well-control-free-simulator>
