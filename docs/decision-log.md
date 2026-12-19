# Decision log

Record decisions that affect scope, safety, tooling, or architecture. Add newest entries at the top.

## 2026-12-19 — Identify target heater as WARM SLIM 2000W Wi-Fi

- **Decision:** Record the owner-identified CREATE WARM SLIM 2000W Wi-Fi model and cite the manufacturer's product page.
- **Reason:** This matches the app's `WarmSlim` model family and the manufacturer's listing confirms Wi-Fi connectivity.
- **Status:** Included in WP0/WP1 documentation. Hardware revision and firmware remain unknown.

## 2026-12-19 — Keep raw APK artifacts out of public Git

- **Decision:** Ignore APK/XAPK bundles, extracted analysis inputs, decompilation output, captures, and local secrets.
- **Reason:** The repository is intended to be public; raw app artifacts and traffic may contain proprietary or sensitive data.
- **Status:** Applied in `.gitignore`; verify with `scripts/git-preflight.sh` before staging.

## 2026-12-19 — No protocol assumptions

- **Decision:** Treat local Wi-Fi, cloud, hybrid, Bluetooth provisioning, Tuya, and other platforms as hypotheses until evidence supports them.
- **Reason:** The exact device model and protocol have not yet been established.
- **Status:** Active.
