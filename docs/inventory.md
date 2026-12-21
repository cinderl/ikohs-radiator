# WP0 — Inventory

Last updated: 2026-12-19

## APK/XAPK provenance

| Field | Finding | Status |
|---|---|---|
| Local input | `Create_4.38.0_APKPure.xapk` | Confirmed |
| Container type | ZIP-based XAPK bundle | Confirmed (`file`, `unzip -l`) |
| SHA-256 | `a6337b2414e2b5304ba18d4c3a900167816860b978839730b8db3deb8484e652` | Confirmed |
| Package | `com.ikohs.home` | XAPK manifest metadata |
| App name | `Create Home` | XAPK manifest metadata |
| Version name / code | `4.38.0` / `3636578` | XAPK manifest metadata |
| Minimum / target SDK | `29` / `36` | Verified by `apkanalyzer` against the base APK manifest |
| Bundle contents | Base APK, ABI/density/configuration APK splits, icon, and XAPK manifest | Confirmed from archive listing |
| Claimed source | Filename suggests APKPure | Not independently verified |

The XAPK manifest lists the base as `com.ikohs.home.apk` and configuration splits including `config.armeabi_v7a.apk`, density, and language splits. Preserve the original bundle unchanged. The bundle contains split APKs; treat it as a set rather than assuming the base APK alone is the complete installed app.

The XAPK manifest lists Android permissions including network, Wi-Fi, Bluetooth, location, camera, audio, notifications, and background/boot-related permissions. This is metadata to verify against the decoded Android manifest; permissions alone do not prove which communication path the radiator uses.

## Hardware

| Field | Finding |
|---|---|
| Exact radiator model | CREATE WARM SLIM 2000W Wi-Fi convector; owner-identified |
| Manufacturer product reference | [Official CREATE product page](https://www.create-store.com/uk/buy-electric-convectors/78882-warm-slim-2000-electric-convector-heater.html?id_c=155494); lists 2000W and Wi-Fi/app connectivity |
| Hardware revision / external identifiers | TBD; redact serial/MAC in shared notes |
| Physical controls and pairing indicators | TBD |
| Model-specific manual | Linked from the official product page above |

Manufacturer-listed WARM SLIM 2000W details: Wi-Fi/app connectivity, 1000W/2000W power modes, and a 5–40 °C temperature regulator. Verify the unit's own label/manual before treating these specifications as applicable to its hardware revision.

## Phone and network

| Field | Finding |
|---|---|
| Android version / phone model | TBD |
| Installed app version compared with supplied bundle | TBD |
| Router/AP model and firmware | TBD |
| Radiator and phone LAN details | TBD; keep identifying values private |
| VLAN/client-isolation conditions | TBD |
| Offline behavior | Owner reports fresh status and app control while phone internet was blocked; heater retained internet, so heater cloud independence is untested |

## Static-analysis status

The decoded base manifest and targeted app control/pairing classes have been reviewed. The owner reports app control and fresh status with phone internet blocked, while the heater remained online. This supports—but does not prove—a local control path. See [`apk-analysis.md`](apk-analysis.md) and [`network-findings.md`](network-findings.md).

## Tooling available at initial inventory

| Tool | Status |
|---|---|
| `sha256sum`, `file`, `unzip` | Available |
| JADX | 1.5.7, installed user-local |
| Apktool | 3.0.3, installed user-local |
| Android APK Analyzer (`apkanalyzer`) | SDK Command-Line Tools 24.0 with Build Tools 37.0.0; installed user-local |
| Java | OpenJDK 25.0.5.1 |

See [`tooling.md`](tooling.md) for official sources and verified installer hashes.

## Base APK verification

The base APK was extracted to a temporary directory for a read-only metadata smoke test (not added to the repository):

| Field | Finding | Evidence |
|---|---|---|
| Base APK SHA-256 | `73aa3e643c949e87e21131f815a940f9c0c902719f78b588114103f8768c7140` | `sha256sum` |
| Package | `com.ikohs.home` | `apkanalyzer apk summary` and manifest |
| Version name / code | `4.38.0` / `3636578` | `apkanalyzer apk summary` and manifest |

The base APK identity matches the XAPK container metadata. Targeted Java/Kotlin code paths are documented in [`apk-analysis.md`](apk-analysis.md); full-app JADX processing remains incomplete.

## Open questions before WP2

1. What hardware revision/product code and firmware version are printed on the heater label/device screen?
2. Is the supplied app version the same as the installed version on the test phone?
3. What router/test setup is available for authorized WP2 experiments?
4. Which Android phone/version is used with CREATE HOME?

Do not include account credentials, Wi-Fi passwords, public IP addresses, complete device identifiers, or unredacted serial numbers here.
