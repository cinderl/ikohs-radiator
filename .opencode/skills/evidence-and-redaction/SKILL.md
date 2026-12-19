---
name: Evidence and Redaction
description: Use when recording APK, network, protocol, or physical-device observations for project documentation
---

## Evidence record

For each observation, record a unique evidence ID, date/time, source, versions, controlled conditions, exact observation, confidence, limitations, and whether it is confirmed or inferred. Keep original raw evidence in a private location and reference it without copying sensitive contents.

## Redaction

Before any report, fixture, log, or diff is made public, remove credentials, tokens, account identifiers, serial numbers, full MAC/IP addresses, Wi-Fi names/passwords, private keys/certificates, and unrelated personal traffic. Use consistent placeholders such as `[REDACTED_DEVICE_ID]`.

Do not claim redaction is complete solely because a script passed. Review staged content manually and with a second reviewer. If a sensitive artifact was committed or pushed, stop publication and notify the owner; do not rewrite shared history without approval.

Use the work-log template at `docs/work-log-template.md`. Distinguish:

- **Confirmed:** directly supported by reproducible evidence.
- **Inferred:** best explanation, but not directly established.
- **Unknown:** not yet tested or insufficient evidence.
