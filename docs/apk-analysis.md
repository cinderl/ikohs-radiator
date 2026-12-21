# WP1 — Static APK analysis

Status: **Partially complete**. The XAPK, base manifest, SDK indicators, and generic device data path have been reviewed. The owner identified the heater as CREATE WARM SLIM 2000W Wi-Fi. The full JADX run did not finish; targeted classes were decompiled for relevant code paths. The hardware revision, wire protocol, and heater command semantics remain unknown.

## Confirmed app and bundle identity

- Package: `com.ikohs.home`
- Display name: `Create Home`
- Version: `4.38.0` (version code `3636578`)
- Base APK matches the XAPK identity.
- The XAPK is a split-app bundle with language/density configuration and an ARMv7 ABI split.

See [`inventory.md`](inventory.md) for hashes and provenance.

## Manifest findings

The decoded base manifest confirms these permission groups:

| Group | Relevant declarations | Interpretation |
|---|---|---|
| Network/Wi-Fi | `INTERNET`, `ACCESS_NETWORK_STATE`, `ACCESS_WIFI_STATE`, `CHANGE_WIFI_STATE`, `CHANGE_NETWORK_STATE`, `CHANGE_WIFI_MULTICAST_STATE` | Consistent with network access and Wi-Fi discovery/provisioning capabilities; not proof of actual transport. |
| Bluetooth | `BLUETOOTH`, `BLUETOOTH_ADMIN` (legacy, capped at API 30), `BLUETOOTH_SCAN`, `BLUETOOTH_CONNECT`, `BLUETOOTH_ADVERTISE` | Consistent with BLE features/provisioning; does not establish that the radiator uses BLE for normal control. |
| Location | Fine, coarse, and background location | May support platform-era Wi-Fi/BLE discovery or other app features; usage not established from permissions alone. |
| Other app features | Camera, audio, notifications, wake lock, boot receiver, scheduling, and media/storage-related permissions | Likely shared app/SDK functionality; not radiator-protocol evidence. |

Other relevant manifest observations:

- The application declares `usesCleartextTraffic=true`, and no `networkSecurityConfig` attribute is present. This is an app policy allowing cleartext-capable connections; it does **not** prove that any specific request is sent unencrypted.
- `apkanalyzer` reports `debuggable=false`.
- The manifest contains SDK configuration entries whose values are credentials/tokens. Values are intentionally omitted from this report and must not be copied to public files.

## SDK and native-library evidence

**Confirmed:** The app embeds the ThingClips/Tuya smart-home SDK stack. Evidence includes `ThingHomeSdk` calls, `com.thingclips.*` classes/services, and SDK configuration metadata in the manifest. This confirms the app's device-management framework, but does not by itself prove the exact protocol or transport used by this radiator.

The manifest and ABI split also contain SDK components associated with MQTT, BLE, UDP gateway monitoring, Matter/NSD discovery, and SmartLink. The ABI split includes native libraries with Thing/BLE/CHIP naming. These indicate bundled capabilities only; they do not show which features this product or device actually uses.

Firebase/Google components and a third-party reporting SDK are also present. Embedded reporting/configuration values are not reproduced here.

## App control and pairing paths

| Operation | Static evidence | Finding and limitation |
|---|---|---|
| Device state subscription | `DeviceRepositoryImpl.a()` creates a `ThingHomeSdk` device instance, registers an `IDevListener`, and handles `onDpUpdate` JSON by updating an in-app state flow. | Confirms an SDK-mediated status callback path in the app. It does not expose the wire protocol. |
| Generic data-point write | `DeviceRepositoryImpl.d(Command)` delegates a generic command; `TuyaDeviceServiceImpl.d(...)` serializes a data-point key/value map and calls the SDK device instance's `publishDps(...)`, handling success/error callbacks. A generic power-toggle fallback uses a power-DP identifier from the model object. | Confirms the app-layer command abstraction. No radiator-specific data-point IDs, values, or semantics have been established. The SDK handles lower-level transport. |
| Post-write refresh | The repository waits briefly after a write and then requests home/device details through the SDK. | Indicates an app-side refresh/read-back path; not evidence of physical effect or command safety. |
| Pairing/provisioning | `TuyaPairingServiceImpl` uses the SDK activator APIs for EZ/AP Wi-Fi provisioning, QR-code activation, and BLE configuration. | Confirms available setup paths in the app. No pairing or reset was performed. These setup methods do not prove the normal control path. |
| Panel routing | `CreateApplication` initializes the ThingClips business bundle and routes a panel event into the app's device settings screen. A remote-config interface also checks whether a product ID has a native panel. | Consistent with SDK-provided/dynamic device panels. The specific panel selected for the owner's radiator is not known. |

The app's model registry includes multiple heating-product entries, including `WarmSlim`; its model entry lists the EZ pairing option. The owner has identified the physical unit as WARM SLIM 2000W Wi-Fi, and the [official CREATE product page](https://www.create-store.com/uk/buy-electric-convectors/78882-warm-slim-2000-electric-convector-heater.html?id_c=155494) confirms Wi-Fi/app connectivity and the 2000W variant. The app's pairing-mode declaration is setup metadata, not evidence that normal operation uses a particular transport.

The app maps the SDK-provided device `productId` to a built-in `DeviceModel` and stores the SDK-provided `DeviceBean.dps` as generic `rawValues`. The `WarmSlim` model entry contains no heater-specific data-point schema; shared code has a generic power-DP fallback, but no Warm Slim temperature/mode mapping was found. This suggests product details may come from the SDK/device model or remote configuration; that remains an inference.

No radiator-specific native status/command mapping was identified in the app-specific status classes examined. This suggests the heater panel may be SDK- or remotely-configured, but that remains an inference, especially because the full JADX pass did not finish.

## Architecture and protocol status

| Question | Finding | Confidence |
|---|---|---|
| Does the app use ThingClips/Tuya for home/device management? | Yes; SDK classes and device-instance calls are present. | High |
| Is the Warm Slim controlled through that SDK in this app version? | Likely, given the user's app/device context, the generic device pipeline, and the `WarmSlim` model entry; the exact product-panel path has not yet been traced. | Medium |
| Does control require internet access from the phone? | Owner reports fresh status and power, temperature, and mode/schedule control with phone internet blocked while the heater remained internet-connected. This supports a local phone-to-device/LAN path or LAN intermediary. | Medium; owner-reported, no capture |
| Does the heater itself work with its internet blocked? | Unknown; the heater retained internet access in the reported test. | None |
| Owner's design assumption | Proceed as if app control remains available when the heater itself has no internet. | Working assumption only; not verified by Test B |
| Is the full architecture local-only, cloud-mediated, or hybrid? | Unresolved. The phone-WAN-block result supports a local path but does not establish whether the heater still relies on cloud services. | Low |
| Is MQTT the radiator's normal control transport? | Unknown. MQTT code/service is bundled, but this alone is not evidence it handles radiator commands. | None |
| Are specific device endpoints, ports, API paths, or wire messages established? | Owner reports TCP 6668 open on the heater's LAN host. The service identity and wire protocol were not identified; no API path or message format is confirmed. | Medium for the reported open port; none for protocol identity |
| Are heater data-point IDs, temperature units/limits, or command semantics established? | No. Do not send commands or infer these values. | None |

## Evidence references

- **APK-001:** XAPK `manifest.json` and archive listing; identity, split inventory, declared permissions.
- **APK-002:** `apktool-output/AndroidManifest.xml`; decoded base manifest, SDK metadata, permission groups, app network policy, and declared components.
- **APK-003:** `com.nomasystems.create.domain.devices.tuya.TuyaDeviceServiceImpl`; generic data-point serialization and SDK `publishDps` callback path.
- **APK-004:** `com.nomasystems.create.data.repository.device.DeviceRepositoryImpl`; listener/status handling, generic write delegation, and refresh flow.
- **APK-005:** `com.nomasystems.create.domain.devices.tuya.TuyaPairingServiceImpl`; SDK Wi-Fi/QR/BLE provisioning methods.
- **APK-006:** `com.nomasystems.create.domain.devices.DeviceModel`; supported product-family registry, including heating categories.
- **APK-007:** `CreateApplication.setupTuya`; ThingClips bundle initialization and panel route handling.
- **APK-008:** `config.armeabi_v7a.apk`; native-library names in the ABI split.
- **DEV-001:** Owner-identified model and the official CREATE WARM SLIM 2000W product page; model family, wattage, and Wi-Fi capability.
- **NET-002:** Owner-confirmed heater host and targeted Nmap 7.94SVN result; private IP and MAC intentionally omitted.

Tool versions and hashes are in [`tooling.md`](tooling.md). Raw APKs, decoded manifests, source output, and extracted splits remain local and ignored by Git.

## Limitations and next steps

- Apktool completed the base APK decode but emitted unresolved resource-reference warnings, consistent with analyzing the base separately from configuration splits.
- Full JADX processing exceeded the execution limit at approximately 14%. It was not repeated; targeted decompilation was used for the classes above. Continue with targeted static inspection of relevant app/SDK entry points if needed.
- No APK was installed or executed, and no traffic was captured. The owner reports a controlled phone-WAN-block test and app-based state changes; the assistant did not access the device, account, router, or change settings.
- The next step is to record the exact hardware/firmware revision. Isolating the heater itself from the internet is a separate network change and requires separate owner approval before testing.
