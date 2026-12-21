# WP2 — Communication architecture findings

Status: **Initial owner-reported connectivity result recorded; exact protocol remains unknown.**

## Scope and guardrails

- Target: owner-identified CREATE WARM SLIM 2000W Wi-Fi; hardware revision and firmware remain TBD.
- App: `com.ikohs.home`, supplied version 4.38.0; installed phone/app version comparison remains TBD.
- The owner approved and performed the phone-internet-block test.
- No packet capture was made. The assistant did not interact with the phone, heater, or router and did not send device commands.
- Record results without SSIDs, passwords, public IPs, complete MAC/device IDs, account identifiers, or tokens. Keep raw traffic captures private and out of Git.

## Test A — Normal-network baseline

The owner reports the app worked during the normal-network baseline. Specific actions and timestamps for Test A were not separately recorded.

## Test B — Phone internet blocked, heater still online

The owner reports that the phone had no internet access while the heater remained internet-connected. The app refreshed current status and successfully controlled power, target temperature, and mode/schedule.

The exact router rule and confirmation that the phone retained LAN access were not independently recorded. This is an owner-reported result, not a packet capture or independent observation.

## Results

| Test | Reported condition/result | Evidence status |
|---|---|---|
| A — normal network | App worked; specific actions not separately reported. | Owner-reported, reported 2026-12-21 |
| B — phone internet blocked | Heater remained online; app refreshed status and controlled power, temperature, and mode/schedule. | Owner-reported, reported 2026-12-21; exact router rule/LAN details not recorded |

## Interpretation

- This supports that the app does not need the **phone's** internet connection for the reported operations. A local phone-to-device path or LAN-accessible intermediary is likely.
- Because the heater retained internet access, this does **not** establish that the heater itself works independently of cloud connectivity.
- No transport, endpoint, framing, encryption, or device-specific data-point semantics were established by this test.
- Owner-directed design assumption: proceed as if app control remains available with the heater's internet blocked. This is a planning assumption, not an observed result.

## Proposed follow-up (separate approval required)

To determine whether the heater itself requires internet, a separate test would block WAN access for the heater while retaining the phone's internet access and LAN connectivity. That changes network access for the heater and is **not authorized by the prior phone-only test approval**. Obtain the owner's explicit approval before attempting it. Start with a status refresh; get approval before further state-changing tests.

Do not reset/re-pair the heater or scan the LAN. Keep raw captures private and exclude them from Git.
