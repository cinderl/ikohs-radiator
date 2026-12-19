# Reverse-Engineering Plan: Controlling an Ikohs Wi-Fi Radiator Without the Official App

## 1. Objective

Develop a reliable, locally controlled interface for the Wi-Fi radiator currently managed by the Android application:

- **App package:** `com.ikohs.home`
- **Google Play listing:** https://play.google.com/store/apps/details?id=com.ikohs.home
- **Input available:** an APK file supplied by the user
- **Desired outcome:** control the radiator from scripts or a small service, without depending on the official mobile app or Tuya.

The investigation must establish how the app communicates with the radiator, identify the device protocol and implement a safe, testable replacement client.

Do not assume the product uses Tuya, MQTT, HTTP, or any particular chipset/protocol. Treat these as hypotheses to verify.

## 2. Definition of done

The project is complete when all of the following are true:

1. The APK and its relevant components have been inspected and documented.
2. The radiator's communication path is understood: local Wi-Fi, cloud API, Bluetooth-assisted provisioning, or a combination.
3. The protocol's authentication, message format, encryption and command semantics are documented sufficiently to implement a client.
4. A proof of concept can read device status and perform at least one harmless control operation.
5. A standalone script or service can reliably:
   - discover or connect to the radiator;
   - read its current state;
   - turn it on and off;
   - set temperature and, if supported, operating mode;
   - report errors and connection state.
6. The solution can operate without the official app running. Prefer local-only operation if the device supports it.
7. Commands are tested against the physical radiator and their effects are verified independently.
8. The implementation includes safety limits, timeouts, logging and a documented recovery procedure.

## 3. Important safety and scope constraints

This is an interoperability and owner-authorised device investigation. Only analyse the APK and devices/accounts that the user owns or is authorised to test.

- Do not publish account credentials, tokens, Wi-Fi passwords, device identifiers, private certificates or captured personal data.
- Keep packet captures and decompiled output private; redact secrets before sharing logs.
- Do not brute-force credentials, attack third-party infrastructure, or scan networks outside the user's own LAN.
- Avoid firmware modification or flashing during the initial investigation.
- Do not send undocumented commands to a heater until their meaning and safety implications are understood.
- Use conservative temperature limits and short tests. Never use automation as the sole over-temperature protection.
- Preserve the original APK and record its SHA-256 hash before analysis.
- Check applicable app terms and local law. The goal is protocol interoperability, not redistribution of proprietary app code.

## 4. Phase 0 — Collect device and environment information

Before reverse engineering, create an inventory. Record unknown values as `TBD`; do not guess.

### 4.1 Hardware details

Collect:

- Exact radiator brand and model printed on the label.
- Product SKU, hardware revision and serial number (redact serial in shared reports).
- Any FCC ID, CE model identifier, MAC address prefix or chipset marking visible externally.
- Whether the radiator has physical buttons, display, reset/pairing button, LED indicators or a local control mode.
- Whether it continues to work when the internet connection is disconnected.
- Whether the official app can control it while the phone is on the same Wi-Fi but mobile data/internet is disabled.

Photograph the label and controls for private project notes.

### 4.2 Network environment

Record:

- Router/AP model and firmware.
- Radiator IP address, MAC address and DHCP lease.
- Phone IP address and Wi-Fi network.
- Whether the phone and radiator are on the same subnet/VLAN.
- Whether client isolation, guest Wi-Fi or firewall rules are enabled.
- DNS servers and whether the network uses IPv6.
- Whether the radiator remains reachable after a router restart.

Do not expose the public IP address or Wi-Fi credentials in project artefacts.

### 4.3 App and APK provenance

Record:

- APK filename, version name and version code.
- Package name: `com.ikohs.home`.
- APK source and download date.
- SHA-256 checksum.
- Android version and phone model used for testing.
- Whether the APK is a single APK or an app bundle/split APK set.

If the app is installed from Google Play, compare its installed version with the supplied APK. Do not assume the downloaded APK matches the installed build.

## 5. Phase 1 — Static APK analysis

The first objective is to learn what the application contains without running it.

### 5.1 Preserve and inspect the APK

Use a dedicated analysis directory and keep the original immutable.

Suggested tools:

- `sha256sum` — integrity hash.
- `file` and `unzip -l` — APK format and contents.
- `apkanalyzer` — Android manifest and package information.
- `aapt2` — package/resource metadata.
- `jadx` — Java/Kotlin decompilation.
- `apktool` — manifest, resources and smali disassembly.
- `MobSF` — automated mobile application static analysis.

Suggested initial commands:

```bash
sha256sum ikohs-home.apk
file ikohs-home.apk
unzip -l ikohs-home.apk
apkanalyzer manifest application-id ikohs-home.apk
apkanalyzer manifest version-name ikohs-home.apk
apkanalyzer manifest version-code ikohs-home.apk

jadx -d jadx-output ikohs-home.apk
apktool d -f ikohs-home.apk -o apktool-output
```

Tool versions and command syntax may vary. Record the versions used.

### 5.2 Inspect the manifest

Review `AndroidManifest.xml` for:

- Internet and network-state permissions.
- Wi-Fi, Bluetooth and location permissions.
- Nearby-device permissions on newer Android versions.
- Foreground services and background workers.
- Boot receivers and scheduled jobs.
- Exported activities, services, receivers and content providers.
- Cleartext traffic settings.
- Network security configuration.
- Deep links and custom URL schemes.

Create a table of permissions and explain why each permission may be needed. Permissions are clues, not proof of actual protocol behaviour.

### 5.3 Identify networking and IoT libraries

Search the decompiled code, resources and native libraries for:

- OkHttp, Retrofit, Volley, `HttpURLConnection`.
- WebSocket libraries.
- MQTT clients (Paho, HiveMQ, etc.).
- CoAP, UDP, TCP and raw socket APIs.
- mDNS, SSDP, UPnP and broadcast discovery.
- BLE/GATT APIs and Wi-Fi provisioning libraries.
- Firebase, AWS IoT, Aliyun, Tencent, Huawei or other IoT/cloud SDKs.
- Tuya SDK identifiers and classes, but do not assume Tuya merely because generic cloud/IoT libraries appear.
- Crypto libraries, TLS configuration and certificate pinning.
- Native `.so` libraries that may contain protocol code.

Useful search terms in the JADX output:

```text
https://
wss://
mqtt
tcp
udp
socket
DatagramSocket
BluetoothGatt
ScanResult
WifiManager
MDNS
SSDP
token
deviceId
productId
secret
encrypt
decrypt
AES
RSA
HMAC
SHA
certificatePinner
TrustManager
```

Also inspect:

- `assets/`
- `res/raw/`
- `lib/<abi>/*.so`
- JSON/XML configuration files
- embedded certificates and public keys
- strings containing hostnames, API paths, product identifiers or protocol labels

### 5.4 Trace the app's control flow

Locate the UI actions for:

- device pairing;
- device list and device selection;
- power on/off;
- target-temperature changes;
- mode changes;
- timers and schedules;
- device status refresh.

For each action, trace the call path from UI event to networking or device SDK call. Record:

| User action | App method/class | SDK/API method | Destination | Payload clue |
|---|---|---|---|---|
| Power on | TBD | TBD | TBD | TBD |
| Power off | TBD | TBD | TBD | TBD |
| Set temperature | TBD | TBD | TBD | TBD |
| Read status | TBD | TBD | TBD | TBD |
| Set mode | TBD | TBD | TBD | TBD |

Do not spend time fully decompiling unrelated screens or advertising/analytics code unless it affects the control path.

### 5.5 Static-analysis deliverables

Produce:

- APK metadata and checksum.
- Manifest permission report.
- List of networking/IoT libraries.
- Candidate domains, IPs, ports and API paths.
- Candidate device identifiers and protocol constants (redacted where sensitive).
- Call-flow notes for each relevant control action.
- A list of unresolved questions for dynamic testing.

## 6. Phase 2 — Establish the communication architecture

Determine which of these architectures applies. Multiple paths may coexist.

### Hypothesis A: Direct local control

The phone communicates directly with the radiator over the LAN using TCP, UDP, HTTP(S), WebSocket, MQTT, CoAP or a proprietary protocol.

Indicators:

- The app still controls the radiator with internet access blocked.
- Packets flow between the phone and radiator's private IP.
- Decompiled code contains local discovery, socket or local HTTP logic.

### Hypothesis B: Cloud-mediated control

The phone sends commands to a vendor cloud service, which forwards them to the radiator.

Indicators:

- Control fails when internet access is blocked.
- The app communicates with vendor API endpoints.
- The radiator maintains an outbound connection to a cloud endpoint.
- Commands work remotely when the phone is not on the home Wi-Fi.

### Hypothesis C: Hybrid local/cloud control

The app uses cloud APIs for login, provisioning or device metadata and a local protocol for normal control, or it falls back to cloud when local access fails.

### Hypothesis D: BLE-assisted Wi-Fi provisioning

Bluetooth is used to configure Wi-Fi credentials or initialise the device, after which normal control uses Wi-Fi/cloud.

### 6.1 Controlled connectivity experiments

Run these tests one at a time, recording timestamps and outcomes:

1. Phone and radiator on the same Wi-Fi; internet available.
2. Phone on Wi-Fi; internet blocked at router; radiator still on LAN.
3. Phone on mobile data; radiator on home Wi-Fi.
4. Phone and radiator on the same LAN but with DNS blocked.
5. Radiator isolated from the internet while the phone retains internet access.
6. App force-stopped; check whether existing integrations or local scripts can still communicate.

For each test, record whether the app can:

- show the device online/offline;
- read current temperature;
- turn the radiator on/off;
- change the setpoint;
- change mode.

Do not change several network variables simultaneously; otherwise results will be ambiguous.

## 7. Phase 3 — Dynamic traffic analysis

Static analysis suggests where to look; traffic analysis establishes what actually happens.

### 7.1 Capture traffic on a network you control

Preferred options:

- Router/AP packet capture or traffic-flow inspection.
- A dedicated test access point/VLAN.
- Wireshark or `tcpdump` on a gateway/monitoring host.
- Android's own diagnostic tools where suitable.

Example capture on a Linux gateway:

```bash
sudo tcpdump -i <LAN_INTERFACE> -nn -s0 \
  -w ikohs-test.pcap \
  host <RADIATOR_LAN_IP> or host <PHONE_LAN_IP>
```

Replace placeholders with values from the user's network. Protect the capture because it may contain sensitive metadata.

Useful Wireshark filters:

```text
ip.addr == <RADIATOR_LAN_IP>
ip.addr == <PHONE_LAN_IP>
tcp
udp
dns
mdns
ssdp
tls
http
```

Capture separate short sessions for:

1. App launch and login.
2. Device list refresh.
3. Status refresh.
4. Power on.
5. Power off.
6. Setpoint change by a small amount.
7. Mode change.
8. Pairing/provisioning, only if needed.

Use one action per capture and note its exact timestamp. This makes it easier to correlate a packet or message with an app action.

### 7.2 Handle encrypted traffic correctly

TLS traffic will normally be encrypted. Start by identifying:

- destination hostname/IP;
- port and transport;
- TLS SNI and certificate metadata where visible;
- timing and message sizes;
- whether the connection is phone-to-cloud or radiator-to-cloud.

Do not assume that a TLS packet capture can reveal the application payload.

If deeper inspection is necessary, use a test Android device and a controlled proxy such as mitmproxy. Check whether the app uses certificate pinning or a custom trust manager. Android versions and apps may reject user-installed proxy certificates.

Only test instrumentation and certificate-validation changes on the user's own test device and app instance. Do not weaken the production device's security or intercept other users' traffic. If pinning prevents inspection, prefer static code analysis, app-level instrumentation or endpoint/protocol documentation rather than indiscriminate security bypasses.

### 7.3 Dynamic analysis with instrumentation

If static analysis and packet captures are insufficient, consider:

- Android Studio debugger.
- Frida for observing calls in the user's own app process.
- Objection as a convenience layer around Frida.
- Logcat for app diagnostics.
- MobSF dynamic analysis in a controlled environment.

Potential observation points:

- HTTP client request creation.
- WebSocket send/receive.
- MQTT publish/subscribe.
- Socket connect/send/receive.
- Serialization and deserialization methods.
- Encryption/decryption boundaries.
- Device SDK command methods.

The preferred observation point is immediately before encryption or immediately after decryption, where the application may expose structured command data. Avoid dumping credentials or session tokens into logs.

### 7.4 Dynamic-analysis deliverables

Create a communication matrix:

| Operation | Source | Destination | Transport | Port | Encrypted? | Message clue |
|---|---|---|---|---|---|---|
| App login | Phone | TBD | TBD | TBD | TBD | TBD |
| Device status | TBD | TBD | TBD | TBD | TBD | TBD |
| Power command | TBD | TBD | TBD | TBD | TBD | TBD |
| Temperature command | TBD | TBD | TBD | TBD | TBD | TBD |
| Device heartbeat | Radiator | TBD | TBD | TBD | TBD | TBD |

Include a diagram of the phone, radiator, router and any cloud services.

## 8. Phase 4 — Identify and document the protocol

Once the transport is known, reverse-engineer the application-level protocol.

### 8.1 Discovery

Investigate:

- Static IP versus DHCP.
- DNS names and service discovery.
- mDNS service types.
- UDP broadcast/multicast discovery.
- TCP listener ports.
- Whether the radiator initiates an outbound connection.
- Whether the device exposes a local web interface.

Use targeted discovery on the user's own LAN. Avoid broad or aggressive port scanning. Start with observed traffic and the router's client list.

### 8.2 Message structure

For every captured request and response, document:

- framing: newline-delimited JSON, length-prefixed binary, fixed-size frames, etc.;
- byte order and length fields;
- message type/command identifier;
- device ID and sequence number;
- timestamp and nonce fields;
- encoding: JSON, CBOR, protobuf, custom binary;
- compression, if any;
- encryption and integrity checks;
- acknowledgement and retry behaviour;
- heartbeat and keepalive behaviour;
- error codes.

Compare messages from repeated identical actions. Then vary exactly one input, such as the setpoint, to isolate which bytes/fields represent it.

### 8.3 Authentication and cryptography

Determine whether communication uses:

- a static device secret;
- an app account access token;
- a per-device key;
- challenge-response;
- HMAC/signatures;
- AES or another authenticated encryption scheme;
- TLS client certificates;
- time-based or nonce-based anti-replay protection.

Record algorithm, mode, key derivation, IV/nonce format, padding, tag/MAC and byte encoding only when supported by evidence.

Never place real secrets in source code or commit them to Git. Use environment variables or a local secrets file excluded from version control. Redact captured secrets in documentation.

### 8.4 Build a protocol specification

Create `docs/protocol.md` containing:

1. Transport and connection lifecycle.
2. Discovery procedure.
3. Authentication sequence.
4. Message framing.
5. Status request and response.
6. Power command and acknowledgement.
7. Setpoint command and acknowledgement.
8. Operating-mode command and acknowledgement.
9. Heartbeat/reconnect behaviour.
10. Error handling.
11. Known unknowns and confidence level for each finding.

Distinguish confirmed facts from hypotheses. Include minimal redacted examples.

## 9. Phase 5 — Implement a proof of concept

Do not start with a full Home Assistant integration. First create the smallest client that proves the protocol.

### 9.1 Suggested implementation stack

Given the existing home-automation environment, use **Node.js** as the first implementation language unless the protocol or an existing reliable library makes another language clearly better.

Potential modules, selected only after the protocol is known:

- `net` / `tls` — TCP/TLS sockets.
- `dgram` — UDP.
- `http` / `https` — HTTP APIs.
- `ws` — WebSocket.
- MQTT client library — only if the device actually uses MQTT.
- `crypto` — supported cryptographic primitives.
- `bonjour-service` or equivalent — mDNS, if required.
- `pino` — structured logging.
- `zod` — input and message validation.

Keep transport, protocol encoding, authentication and device-control logic in separate modules.

### 9.2 Suggested project structure

```text
ikohs-radiator/
├── README.md
├── package.json
├── .env.example
├── .gitignore
├── config/
│   └── device.example.json
├── docs/
│   ├── apk-analysis.md
│   ├── network-findings.md
│   ├── protocol.md
│   └── safety-and-testing.md
├── src/
│   ├── index.js
│   ├── config.js
│   ├── transport/
│   │   ├── tcp.js
│   │   ├── udp.js
│   │   └── http.js
│   ├── protocol/
│   │   ├── codec.js
│   │   ├── crypto.js
│   │   └── messages.js
│   ├── device/
│   │   ├── radiator.js
│   │   └── state.js
│   └── cli/
│       └── commands.js
└── test/
    ├── fixtures/
    ├── codec.test.js
    ├── protocol.test.js
    └── device.test.js
```

Only implement the transport modules actually required. Do not create speculative protocol code.

### 9.3 Initial CLI interface

Aim for a simple interface such as:

```bash
node src/index.js status
node src/index.js power on
node src/index.js power off
node src/index.js temperature 21
node src/index.js mode <mode>
```

The exact supported modes and temperature range must come from verified device behaviour and manufacturer documentation, not assumptions.

Expected output should be machine-readable when requested, for example JSON:

```json
{
  "online": true,
  "power": true,
  "currentTemperature": 19.5,
  "targetTemperature": 21,
  "mode": "unknown"
}
```

The example is illustrative only; actual field names and values must match observed device data.

### 9.4 Implementation requirements

- Explicit connection and response timeouts.
- Bounded retries with exponential backoff.
- Sequence-number handling where required.
- Message validation and clear error messages.
- Idempotent power commands where possible.
- No automatic repeated heating command after an uncertain timeout.
- A status read-back after every state-changing command.
- Structured logs with secrets redacted.
- Configuration via environment variables or a local config file.
- Unit tests using captured, sanitised fixtures.
- Integration tests against the real radiator.

## 10. Phase 6 — Validate commands safely

Use a test matrix and record expected versus actual results.

| Test | Action | Expected result | Verification |
|---|---|---|---|
| 1 | Read status | Current state returned | Compare with radiator display/app |
| 2 | Power off | Heating disabled | Display/indicator and status |
| 3 | Power on | Heating enabled | Display/indicator and status |
| 4 | Set a conservative setpoint | Target updated | Display and status |
| 5 | Read status again | New target persists | Independent read-back |
| 6 | Disconnect network | Client reports offline cleanly | No unsafe command loop |
| 7 | Restart client | Reconnects and reads state | Logs and status |
| 8 | Restart router | Recovers after DHCP/network returns | Logs and status |

Additional tests:

- malformed response;
- invalid temperature input;
- authentication expiry;
- duplicate command;
- delayed acknowledgement;
- device reboot;
- Wi-Fi loss and recovery;
- cloud outage, if cloud is required.

Do not test maximum temperature, undocumented modes, factory reset or firmware update as part of the initial proof of concept.

## 11. Phase 7 — Expose a home-automation interface

After the CLI is reliable, choose the integration approach.

### Option A: MQTT bridge

A small Node.js service translates between the discovered radiator protocol and MQTT.

Illustrative topic design (adapt after implementation):

```text
home/ikohs_radiator/state
home/ikohs_radiator/availability
home/ikohs_radiator/set/power
home/ikohs_radiator/set/temperature
home/ikohs_radiator/set/mode
```

Use retained state only for confirmed state values. Use Last Will and Testament for availability if appropriate. Validate every command and publish the resulting state only after the device confirms it.

### Option B: Home Assistant integration

If the protocol is stable and local, implement a native Home Assistant integration or use MQTT discovery to create a climate entity. Decide only after confirming the supported HVAC features and state model.

### Option C: HTTP REST service

Expose a small authenticated local API for other scripts and automations. Restrict it to the trusted LAN, validate all inputs and avoid exposing it directly to the internet.

Do not expose an unauthenticated heater-control endpoint to the public internet.

## 12. Phase 8 — Reliability, security and maintenance

- Run the service as a non-root user or in a restricted container.
- Store secrets outside the image and source repository.
- Restrict network access to the radiator, broker and required services.
- Add health checks and restart policies.
- Use structured logs and rotate them.
- Document how to update device IP/configuration.
- Keep a copy of the original APK and analysis metadata.
- Re-run protocol tests after app, router or radiator firmware updates.
- Do not silently change command semantics when a firmware version changes.
- Keep a manual-control path available.

## 13. Decision tree

```text
Can the app control the radiator with internet blocked?
|
+-- YES --> Capture LAN traffic
|           |
|           +-- Phone <-> radiator traffic found
|           |      -> Reverse-engineer local protocol
|           |      -> Implement local client
|           |
|           +-- No direct traffic found
|                  -> Check BLE, broadcast discovery,
|                     gateway routing and app instrumentation
|
+-- NO --> Identify app cloud endpoints and radiator outbound traffic
            |
            +-- Cloud API is required
            |      -> Determine authentication and API lifecycle
            |      -> Assess whether a supported/local API exists
            |      -> Implement only if access is authorised and stable
            |
            +-- BLE provisioning is required
                   -> Analyse provisioning separately
                   -> Determine whether Wi-Fi control is local/cloud
```

## 14. Recommended toolset

| Tool | Purpose | When to use |
|---|---|---|
| JADX | Java/Kotlin decompilation | Static APK analysis |
| Apktool | Resources, manifest and smali | Static APK analysis |
| MobSF | Automated mobile security analysis | Initial triage |
| Android Studio / ADB | Device debugging and Logcat | Dynamic analysis |
| Wireshark | Packet inspection | Network discovery |
| tcpdump | Packet capture | LAN capture |
| mitmproxy | Controlled HTTP(S) proxy analysis | Only when appropriate and authorised |
| Frida | Runtime method observation | When static analysis is insufficient |
| Node.js | Standalone client/bridge | Implementation |
| MQTT Explorer | Inspect MQTT traffic | If MQTT is confirmed |
| Home Assistant | Final automation integration | After protocol validation |

## 15. Work breakdown and expected outputs

Treat the following as a proposed sequence, not a fixed duration. Estimate effort after the APK and hardware details are available.

| Work package | Main activities | Exit artefact |
|---|---|---|
| WP0 — Inventory | Hardware, APK, Android and LAN details | `docs/inventory.md` |
| WP1 — Static analysis | Manifest, libraries, code paths, endpoints | `docs/apk-analysis.md` |
| WP2 — Architecture discovery | Offline tests and traffic captures | `docs/network-findings.md` |
| WP3 — Protocol analysis | Framing, authentication, commands and state | `docs/protocol.md` |
| WP4 — Proof of concept | Read status and execute safe commands | Working CLI |
| WP5 — Validation | Functional, failure and recovery tests | `docs/test-report.md` |
| WP6 — Integration | MQTT, Home Assistant or REST | Working service |
| WP7 — Hardening | Secrets, logging, deployment and documentation | Release-ready project |

### Go/no-go checkpoints

- **Checkpoint 1:** APK analysis identifies a credible communication path.
- **Checkpoint 2:** A repeatable capture correlates at least one app action with a specific message or API call.
- **Checkpoint 3:** Authentication and command semantics are sufficiently understood to avoid guessing.
- **Checkpoint 4:** The proof of concept reads status and safely changes one state.
- **Checkpoint 5:** Reliability tests pass before unattended automation is enabled.

If the device is cloud-only and the vendor API requires account credentials or short-lived tokens, explicitly assess operational fragility and account-security implications before proceeding. A local solution may not be possible without vendor support or firmware-level changes; do not promise it prematurely.

## 16. Instructions for the coding agent

Act as a senior Android reverse-engineering, IoT protocol and Node.js engineer. Plan and execute this investigation incrementally.

1. Begin by inspecting the supplied APK and gathering the hardware/network facts that are genuinely missing.
2. Do not assume Tuya or any other platform.
3. Do not invent endpoints, ports, credentials, packet formats, encryption keys, device commands or temperature limits.
4. Separate confirmed findings, hypotheses and open questions in every report.
5. Prefer static analysis and passive observation before runtime instrumentation.
6. Ask for explicit approval before any action that changes radiator settings, resets/pairs the device, modifies firmware, or changes network security.
7. Do not send undocumented commands to the physical radiator.
8. Keep all secrets out of source control and redact them from reports.
9. After each phase, present:
   - evidence collected;
   - conclusions and confidence;
   - files or code created;
   - remaining unknowns;
   - proposed next steps.
10. Do not proceed to the next risky phase until the user has reviewed the findings and approved it.
11. Build a minimal proof of concept before designing a full service or Home Assistant integration.
12. Prefer local control, but only claim local operation after it has been demonstrated with internet access blocked.
13. Include automated tests and a reproducible setup guide.
14. Preserve the user's ability to operate the radiator manually if the service fails.

### First task for the agent

Start with **WP0 and WP1 only**:

- Locate and identify the supplied APK.
- Calculate its SHA-256 hash.
- Extract package/version/manifest information.
- Decompile it with JADX and Apktool.
- Identify likely networking, IoT, Bluetooth, crypto and cloud SDKs.
- Search for likely device-control code paths and endpoints.
- Produce `docs/inventory.md` and `docs/apk-analysis.md`.
- Do not connect to the radiator, capture traffic, alter app/device settings or send commands yet.

At the end, report the exact additional information and access needed to proceed to WP2.

## 17. Useful references

Use official project documentation for installation and current tool usage:

- Android APK Analyzer: https://developer.android.com/studio/debug/apk-analyzer
- Android Debug Bridge (ADB): https://developer.android.com/tools/adb
- JADX: https://github.com/skylot/jadx
- Apktool: https://apktool.org/
- MobSF: https://github.com/MobSF/Mobile-Security-Framework-MobSF
- Wireshark User Guide: https://www.wireshark.org/docs/
- tcpdump manual: https://www.tcpdump.org/manpages/tcpdump.1.html
- mitmproxy documentation: https://docs.mitmproxy.org/
- Frida documentation: https://frida.re/docs/
- Node.js documentation: https://nodejs.org/docs/latest/api/
- Home Assistant developer documentation: https://developers.home-assistant.io/
- MQTT specifications: https://mqtt.org/mqtt-specification/

---

**Key principle:** discover the real communication protocol from evidence first; implement only what has been demonstrated. The APK alone may reveal the cloud SDK and command logic, but a working independent controller will usually require correlating that analysis with controlled network observations and tests on the physical radiator.


## 18. Preliminary public research — treat as clues, not protocol evidence

Public documentation for some CREATE / IKOHS Wi-Fi heaters describes operation over a 2.4 GHz home Wi-Fi network and setup through CREATE HOME. Some manuals describe both quick-connect and hotspot provisioning modes. The app listing description also says that devices can be monitored and controlled from home and away. These details make Wi-Fi provisioning and a cloud/hybrid architecture worth investigating, but they do **not** prove the protocol used by this particular radiator or establish that local control is available.

The exact radiator model is therefore a critical input. Manuals for one CREATE heater must not be assumed to apply to another model.

Reference material to compare against the user's exact model:

- CREATE 2500 Warm Connect manual: https://manuals.plus/create/2500-warm-connect-oil-radiator-manual
- CREATE / IKOHS Warm Slim manual: https://device.report/manual/2140312
- Public app description for package `com.ikohs.home`: https://www.myandroid.org/apps/com-ikohs-home
- Google Play listing: https://play.google.com/store/apps/details?id=com.ikohs.home

Before WP2, ask the user for the exact radiator model and, if possible, its manual. Use the model-specific manual to identify pairing/reset controls and normal operating features. Do not reset or re-pair the device merely to investigate its protocol.
