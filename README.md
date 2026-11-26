# Nous

Nous is an Android-first autonomous mobile AI agent and local/hybrid AI
workstation. It is designed for unrooted Android 8+ devices, with 3–4 GB RAM
phones treated as the baseline rather than an edge case.

The product combines:

- a native Flutter command center;
- a Kotlin background and Android automation layer;
- hardware-aware local GGUF inference;
- an ordered, capability-aware cloud provider fallback cascade;
- deterministic skills compiled from successful exploratory runs;
- a private Telegram control plane; and
- an opt-in, PII-scrubbed community workflow hub.

The complete product and engineering source of truth is
[project_nous_prd.md](project_nous_prd.md). The delivery sequence, commit
boundaries, and acceptance gates are in
[DEVELOPMENT_PLAN.md](DEVELOPMENT_PLAN.md). Current factual progress is tracked
in [DEVELOPMENT_STATE.md](DEVELOPMENT_STATE.md).

## Current status

Phase 1 is in progress on `phase/01-foundation-ui`. The repository began from
an inherited PocketStrike Flutter prototype. That code provides reusable chat,
provider, local-model, MCP, Telegram, and Drift foundations, but it does not yet
meet Nous identity, safety, resource, native-service, automation, or UI
requirements.

Do not treat the current app as production-ready. In particular, physical-device
RAM, thermal, Accessibility, OEM background-survival, and 24-hour Telegram
claims remain unverified until Phase 7.

## Delivery contract

- One numbered subphase equals one focused commit.
- One phase equals one branch and one pull request.
- A new phase branch starts only from the verified, merged `main` tip.
- Each commit is checked in proportion to its risk; phase PRs require the full
  phase acceptance suite.
- Secrets remain in Android Keystore-backed storage and must never enter Git,
  logs, screenshots, or Telegram progress reports.
- Destructive, financial, outbound, or privacy-sensitive actions fail closed
  and require explicit user approval.

## Target stack

- Flutter 3.29+ with Impeller and Riverpod
- Kotlin/Android SDK 37, min SDK 26
- Drift SQLite in WAL mode
- Native `llama.cpp` JNI behind a pluggable inference boundary
- Direct HTTP/SSE provider and MCP clients
- Cloudflare Workers, D1, and R2 for the optional community hub

## Local verification

The exact commands will be finalized once the Flutter SDK is available in the
development environment. The Phase 1 minimum is:

```powershell
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build apk --debug
flutter build apk --release --target-platform android-arm64 --obfuscate --tree-shake-icons
```

Release signing credentials are environment-owned and are never committed.
