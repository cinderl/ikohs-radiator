---
name: Static APK Triage
description: Use for authorized, read-only inventory and static analysis of the supplied Android APK/XAPK before any device or network testing
---

## Workflow

1. Read `AGENTS.md`, `docs/inventory.md`, and `docs/apk-analysis.md`.
2. Preserve the original input. Record the filename, container type, SHA-256, source/provenance if known, and tool versions.
3. Treat XAPK as a bundle: inspect its manifest and split list; identify the base APK and relevant ABI/config splits. Do not assume the base APK alone represents the full installed app.
4. Use static inspection only. Do not install or execute the app, contact the radiator, alter settings, or capture traffic.
5. Verify package/version/permissions against decoded APK manifests where tools are available. Permissions and SDK names are clues, not proof of runtime behavior.
6. Trace only relevant device flows: pairing, status, power, setpoint, mode, schedules. Record class/method paths and evidence.
7. Separate confirmed findings, hypotheses, and unknowns; state confidence and limitations.
8. Keep raw APKs, decompilation output, and unredacted findings out of public Git. Write sanitized summaries to `docs/`.
9. End with the exact missing inputs/tools and request approval before moving to dynamic testing.

Never invent endpoints, ports, credentials, cryptographic parameters, command meanings, or temperature limits.
