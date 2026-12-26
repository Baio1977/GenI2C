<br>

<a href="https://github.com/Baio1977">
  <img src="https://img.shields.io/badge/Repositories-Baio1977-informational?style=for-the-badge&logo=apple&logoColor=white&color=2ea44f" alt="Repositories" />
</a>
<a href="https://t.me/Baio1977">
  <img src="https://img.shields.io/badge/Telegram-Baio1977-informational?style=for-the-badge&logo=telegram&logoColor=white&color=26A5E4" alt="Telegram" />
</a>
<a href="https://paypal.me/Baio1977">
  <img src="https://img.shields.io/badge/PayPal-Supportami-informational?style=for-the-badge&logo=paypal&logoColor=white&color=00457C" alt="PayPal" />
</a>

## Download

👉 [![Release](https://img.shields.io/github/release/Baio1977/GenI2C.svg)](https://github.com/Baio1977/GenI2C/releases)

👉 [![CI](https://github.com/Baio1977/GenI2C/actions/workflows/main.yml/badge.svg)](https://github.com/Baio1977/GenI2C/actions/workflows/main.yml)

# GenI2C

Generate SSDT hotpatches for your Touchable Device and get ready for VoodooI2C! 😜

## Terms of Use

THIS SOFTWARE IS *NOT* SUPPORTED BY THE VoodooI2C DEVELOPER TEAM

DO NOT REQUEST ANY SUPPORT FROM GITHUB ISSUES IN VoodooI2C OR THE VoodooI2C GITTER CHAT ROOM WITH ANY INFORMATION GENERATED FROM THIS APPLICATION. INFORMATION INCLUDED BUT NOT LIMITED TO SCREENSHOTS, GENERATED PATCHES, SYSTEM LOGS.

Automated patches are not granted to always correct, please open an issue if you descovered a bug, pull requests will be highly appreciated.

This software is released under the [MIT License](/LICENSE)

## Features

- VoodooI2C Information
  - Loaded Status
  - Attatched Submodules
  - Log Extracting
  - Working Mode (APIC, GPIO, Polling)
  - APIC/GPIO Pin showing

- SSDT Generation
  - Using **External** references to maintain APIC/GPIO Pin Bios injection
  - Generate I2C Bus Speed Patch
  - Generate GPIO Pin when manually pinning is required
  - Polling mode patch supported (VoodooI2CHID only)

- Tools
  - ACPI Disassembler

- VoodooI2C Diagnosis
  - Ckeck CPU Generation Support
  - AppleIntelLpssI2C.kext/AppleIntelLpssI2CController.kext blocking detection
  - Check VoodooI2C Status
  - Check Magic Trackpad 2 Simulator Engine Status
  - Analyze VoodooI2C Logs

## GenI2C Credits

- Bat.bat [(@williambj1)](https://github.com/williambj1) for the idea and the **Visual Basic .Net** part of the project
- DogAndPot [(@DogAndPot)](https://github.com/DogAndPot) for the **Swift** part of the project
- **宪武** for sample SSDTs and theoretical support
- [Alexandred](https://github.com/alexandred) for VoodooI2C [(Full Credits)](https://voodooi2c.github.io/#Credits%20and%20Acknowledgments/Credits%20and%20Acknowledgments)
- Startpenghubingzhou [(@penghubingzhou)](https://github.com/penghubingzhou) for providing theoretical support and his fancy DSDT
- Steve Zheng [(@stevezhengshiqi)](https://github.com/stevezhengshiqi) for testing and bug reporting
- http://patorjk.com for the amazing ASCII Art font `Impossible`

- [corpnewt](https://github.com/corpnewt/ACPIRename) for the **ACPIRename** unique ACPI patch generation logic

### GenI2C Credits Evolution (2024–2026)
- Massimiliano [(@mbarbierato)](https://github.com/mbarbierato) — All this was possible.
- Baio1977 [(@Baio1977)](https://github.com/Baio1977) — Resuming development, OpenCore Bootloader compatibility, `SSDT-TPAD`- `SSDT-TPNL` compilation bug fix, Italian localization, documentation updates, and much more.
- Lorys89 [(@Lorys89)](https://github.com/Lorys89) — Development, support, and immense developer qualities.

---

## App Interface & Features

> **Tip:** Place your PNG screenshots inside the `screenshots/` folder using the filenames below so they render automatically on GitHub.

### 1. Generate SSDT — Step 1: ACPI Source & Live Mode (`screenshots/01_source_live.png`)
![Step 1 - ACPI Source](screenshots/01_source_live.png)
- **External DSDT / AML / Folder Input:** Load a decompiled `.dsl`, a binary `.aml`, or an entire ACPI dump folder (`DSDT` + `SSDTs`).
- **Generate patch for this computer (Live Mode):** Extracts live ACPI tables directly from macOS, scans `IOACPIPlane` (`I2C0`–`I2C7`) for active I2C HID devices (skipping BIOS-disabled devices), auto-detects the Intel CPU generation, and jumps straight to the final generation step.

### 2. Generate SSDT — Step 2: Device Selection (`screenshots/02_device_selection.png`)
![Step 2 - Device Selection](screenshots/02_device_selection.png)
- **Smart Device Auto-Detection:** Automatically scans the DSDT or `IOACPIPlane` for I2C HID devices (`PNP0C50` / I2C HID UUID) and places detected devices (`★ TPD0`, `★ TPL0`, etc.) at the top of the dropdown menu.
- **Manual Presets & Custom Input:** Includes 23 built-in device presets plus a custom 4-character ACPI device field for manual testing.

### 3. Generate SSDT — Step 3: CPU Generation (`screenshots/03_cpu_selection.png`)
![Step 3 - CPU Selection](screenshots/03_cpu_selection.png)
- **Automatic CPU Profiling:** Pre-selects the matching Intel platform profile based on live CPU info or DSDT signatures (`PC00` / PCH device IDs), while allowing manual override.

### 4. Generate SSDT — Step 4: Interrupt / Polling & Output (`screenshots/04_generate_mode.png`)
![Step 4 - Patch Mode](screenshots/04_generate_mode.png)
- **Auto-Detected Configuration Summary:** Displays the detected target device, I2C bus, PCI root bridge (`PCI0` or `PC00`), and CPU profile before generating.
- **Interrupt vs. Polling Mode:** Generates compiled `.aml` + `.dsl` SSDTs (`SSDT-TPDx`, `SSDT-GPI0`) and exact OpenCore (Hex & Base64) / Clover binary renames via `ACPIRename` with strict `MethodOp` (`0x14`) and `NameOp` (`0x08`) validation.

### 5. I2C Information, Disassembler & Diagnosis (`screenshots/05_tools_diagnosis.png`)
![I2C Info and Tools](screenshots/05_tools_diagnosis.png)
- **I2C Information:** Displays live CPU model, active I2C controllers, attached HID devices, and loaded VoodooI2C kexts.
- **AML Disassembler:** Decompiles `.aml` tables into clean `.dsl` source files using bundled `iasl`.
- **Problem Diagnosis:** Inspects macOS IORegistry and kernel logs to troubleshoot VoodooI2C loading, interrupt pinning, or polling issues.

---

## CPU & ACPI Platform Compatibility

| Intel Generation | Codename Examples | PCI Root | ACPI / GPIO Architecture | GenI2C V2.0 Handling |
| :--- | :--- | :--- | :--- | :--- |
| **6th Gen** | Skylake (`i5-6200U`, `i7-6700HQ`) | `\_SB.PCI0` | Sunrise Point PCH; often uses APIC pins (`> 0x2F`) requiring APIC-to-GPIO conversion and `GPEN`/`GPHD` variables. | Converts APIC pin to 4-digit GPIO hex (`APIC - 0x18`), injects `USTP`/`SSCN`/`FMCN` when needed, and generates variable-based `SSDT-GPI0`. |
| **7th & 8th Gen (KBL / KBL-R / CFL)** | Kaby Lake, Kaby Lake-R (`i7-8550U`), Coffee Lake (`8xxxH`/`9xxxH`) | `\_SB.PCI0` | Sunrise / Cannon Point PCH; uses `SBFG` GPIO pinning or OEM variables (`GPEN`, `GPHD`, `SBRG` on ThinkPads). | Automatically maps Kaby Lake-R (`8130U`–`8650U`) to KBL timing profiles, detects OEM `GPI0` variables without `_STA -> XSTA` renames. |
| **8th & 10th Gen (WHL / CML)** | Whiskey Lake (`8265U`/`8565U`), Comet Lake (`10210U`/`10710U`) | `\_SB.PCI0` | Cannon / Comet Point-LP PCH; frequently uses `OSYS < 0x07DC` checks and `ConcatenateResTemplate (SBFB, SBFG)`. | Overrides `_CRS` with `OSYS = 0x07DC`, unlocks `GPI0` via `GPHD = Zero`, and builds exact `_CRS -> XCRS` binary patches. |
| **11th – 14th Gen** | Tiger Lake, Alder Lake, Raptor Lake (`11xx`–`14xxx`) | `\_SB.PC00` | Modern `PC00` root bridge; often uses `I2CM(...)` helper methods or dynamic `GNUM()` GPIO pin calculation in `_INI`. | Detects `Device (PC00)`, preserves `I2CM(...)` arguments, skips redundant `_CRS` renames when `GNUM()` is present, and supports clean `Return (SBFB)` in Polling mode. |
