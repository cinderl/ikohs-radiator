# Local analysis tools

Installed for this investigation on Linux x86_64. Tools are user-local; no system packages were installed. The original XAPK remains unchanged.

| Tool | Version | Source | Verification |
|---|---|---|---|
| JADX | 1.5.7 | [Official GitHub release](https://github.com/skylot/jadx/releases/tag/v1.5.7) | Release API SHA-256: `1755e4242ade71a077438723689f404079592ec7764a3a0572f98fef94ebcbf3` |
| Apktool | 3.0.3 | [Official GitHub release](https://github.com/iBotPeaches/Apktool/releases/tag/v3.0.3) | Release API SHA-256: `dbf930b076c6b9be08d57c449cacefc3bdd6b71ebd59b3066fc0e1f5b14f9423` |
| Android SDK Command-Line Tools | 24.0 | [Official Android SDK tools](https://developer.android.com/studio/command-line) | Google repository SHA-1: `004febf4fc1c08a429c3a8bb9811ce5b48c69652`; downloaded archive SHA-256: `c71a5ad028f8cd0ed744b0876beb0007f93d082a7ba3e215685bb2b6420da9d3` |
| Android SDK Build Tools | 37.0.0 | Installed through the official SDK Manager for `aapt` dependency | SDK package; installed after owner approval of its license |
| Java runtime | OpenJDK 25.0.5.1 | Existing system runtime | `java -version` |

## Local commands

Executables are available through `~/.local/bin`:

```sh
jadx --version
apktool --version
apkanalyzer --help
```

`apkanalyzer` is wrapped to use the local SDK at `~/.local/opt/android-sdk`. `~/.androidrc` sets that SDK path and disables Android CLI metrics. The Android SDK license was accepted for this user-local installation; no Android platform or emulator image was installed.

## Smoke test

The base APK was streamed from the XAPK to `/tmp/opencode/ikohs-tools/` (not into the project or public repository). `apkanalyzer apk summary` and manifest identity commands completed successfully and confirmed package `com.ikohs.home`, version `4.38.0`, version code `3636578`.

Apktool completed a base-APK decode. The full JADX run exceeded the execution limit at approximately 14%; targeted classes were decompiled separately to private temporary output. See [`apk-analysis.md`](apk-analysis.md) for what was reviewed and the remaining limitations. The APK has not been installed or executed.
