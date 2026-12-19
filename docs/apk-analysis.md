# WP1 — Static APK analysis

Status: **Not started**. Only the XAPK container and its metadata have been inspected so far.

## Confirmed from container metadata

- Package: `com.ikohs.home`
- Display name: `Create Home`
- Version: `4.38.0` (version code `3636578`)
- XAPK contains a base APK and configuration splits, including an ARMv7 ABI split.
- The XAPK manifest declares network/Wi-Fi, Bluetooth, location, and other app permissions. These are leads, not proof of actual behavior.

See [`inventory.md`](inventory.md) for provenance and the input hash.

## Not yet inspected

- Decoded Android manifest, exported components, cleartext/network security settings
- Java/Kotlin code and app control flow
- Networking, IoT, Bluetooth, cloud, and cryptographic libraries
- Native libraries, embedded configuration, and candidate endpoints
- Power, status, setpoint, and mode call paths

JADX, Apktool, `apkanalyzer`, and `aapt2` are not installed in the current environment. No decompilation has been run. No APK has been installed or executed.

## Evidence table

| Topic | Finding | Evidence | Confidence |
|---|---|---|---|
| App identity | `com.ikohs.home`, Create Home 4.38.0 | XAPK `manifest.json` | High for bundle metadata |
| Package layout | Base plus configuration splits | XAPK `manifest.json`, archive listing | High |
| Communication architecture | Unknown | No code/runtime/network evidence yet | None |
| Tuya or other platform | Unknown; do not assume | Not analyzed | None |
| Device command semantics | Unknown | Not analyzed | None |

## Next static-analysis steps

1. Install/use pinned or recorded versions of JADX and Apktool in a controlled local environment.
2. Extract/decompile to ignored local directories; preserve the original bundle.
3. Verify package/version/permissions against the actual base and relevant split manifests.
4. Search only for candidate network/IoT/Bluetooth/crypto components, endpoints, and command paths.
5. Record redacted findings and tool versions here; do not include raw decompilation output in the public repository.
