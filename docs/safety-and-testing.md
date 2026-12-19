# Safety and testing rules

## Scope

- Analyze only the supplied app and devices/accounts the owner is authorized to test.
- Keep raw APKs, captures, decompilation output, and secrets private.
- Do not brute-force credentials, scan beyond the owner's LAN, weaken production security, or modify firmware.
- Do not send undocumented commands to the radiator.
- Do not reset, re-pair, change network security, or alter radiator settings without the owner's explicit approval.
- Keep physical/manual control available; automation must not be the only over-temperature protection.

## Evidence quality

For each claim, record:

- Evidence ID, date/time and source
- Exact observation or reproducible command
- Whether it is confirmed, inferred, or unknown
- Confidence and limitations
- Sanitization performed before sharing

Do not record tokens, passwords, private keys, unredacted serial/MAC/IP addresses, or unrelated personal traffic.

## Phase gates

1. **WP0/WP1:** Static inspection only. No device connection or network capture.
2. **WP2:** Owner reviews WP1 findings and explicitly approves controlled connectivity experiments.
3. **WP3/WP4:** Do not implement or send a command until transport, authentication, and command semantics have evidence.
4. **WP5:** Obtain approval before each state-changing physical test; use conservative manufacturer-supported settings and independently verify results.
5. **Public release:** Review staged files and diff for artifacts/secrets before any commit or push.

## Test records

Document expected and observed behavior, timestamps, app/device versions, network conditions, recovery behavior, and whether the physical display independently confirmed state. Use sanitized fixtures only.
