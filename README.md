# IKOHS Radiator Interoperability

An evidence-led investigation into controlling an owner-authorized IKOHS/Create Wi-Fi radiator without depending on the official app. The communication architecture and protocol are **not yet established**.

## Current status

- WP0: XAPK identified and SHA-256 recorded in [`docs/inventory.md`](docs/inventory.md).
- WP1: The owner identified the heater as CREATE WARM SLIM 2000W Wi-Fi. Static inspection confirms the app embeds the ThingClips/Tuya device SDK and uses a generic data-point command abstraction. The heater's transport and command semantics remain unknown.
- WP2: The owner reports fresh status and power/temperature/mode controls with phone internet blocked; the heater itself remained online. This supports a local control path, but not heater operation without its own internet.
- No packet capture has been made; the assistant has sent no device commands.

Tool installation sources and verification hashes are recorded in [`docs/tooling.md`](docs/tooling.md).

## Project workflow

1. Read [`AGENTS.md`](AGENTS.md) and [`docs/safety-and-testing.md`](docs/safety-and-testing.md).
2. Record inventory and APK findings in `docs/`; distinguish evidence from hypotheses.
3. Review findings with the owner before any dynamic/network phase.
4. Implement only behavior demonstrated by evidence and validate safely before integration.

See [`ikohs_radiator_reverse_engineering_plan.md`](ikohs_radiator_reverse_engineering_plan.md) for the detailed investigation plan.

## Private inputs

The supplied XAPK and any extracted APKs, decompilation output, captures, credentials, and device-specific details must remain local. `.gitignore` and `scripts/git-preflight.sh` help prevent accidental publication; they do not replace manual review.

## Local checks

```sh
scripts/apk-input-report.sh Create_4.38.0_APKPure.xapk
scripts/git-preflight.sh
```

The APK report is read-only. The Git preflight reviews staged changes; it does not commit or push.
