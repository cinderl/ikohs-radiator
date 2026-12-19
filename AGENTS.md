# Project instructions

## Mission and boundaries

- Investigate owner-authorized interoperability for the IKOHS/Create Wi-Fi radiator.
- Establish behavior from evidence. Do not assume a vendor platform, transport, endpoint, key, command, or temperature range.
- Start with static APK inspection and passive, controlled observations. Do not run or modify the APK, contact the radiator, alter network settings, pair/reset the device, or send device commands without the user's explicit approval.
- Do not brute-force credentials, scan networks outside the user's LAN, bypass certificate validation, or weaken production security.
- Keep manual operation available. Do not make automation the sole temperature safety mechanism.

## Evidence and reporting

- Separate **confirmed**, **inferred**, and **unknown** findings; include evidence references and confidence.
- Record tool versions and reproducible steps. Never present a hypothesis as a protocol fact.
- Sanitize reports and fixtures. Do not log or publish passwords, tokens, account data, serial numbers, full MAC/IP addresses, private keys, or raw personal traffic.
- Keep the original XAPK/APKs, decompilation output, captures, and device-specific configuration local and ignored by Git. Publish only reviewed, sanitized summaries.
- At each phase boundary, report findings, confidence, remaining unknowns, created files, and the next proposed step. Obtain review before moving to a higher-risk phase.

## Git and public repository safety

- Inspect `git status`, the staged file list, and staged diff before each commit. Run `scripts/git-preflight.sh`.
- Never stage ignored analysis inputs or raw evidence. Never amend, force-push, or rewrite history without explicit approval.
- Before a commit or push to a public remote, show the exact staged files and a diff summary and obtain user approval.
- Do not publish until the GitHub remote and account identity are verified and the commit author email is configured to the user's preferred public-safe address.
- Do not commit generated analysis output or secrets, even if a tool produces them in the project directory.
