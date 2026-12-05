# Nous development plan

Last updated: 2026-11-26  
Source of truth: [project_nous_prd.md](project_nous_prd.md)

## Product and architecture context

Nous is an Android-first autonomous agent for unrooted phones. Its defining
constraint is reliable operation on 3–4 GB devices. The architecture therefore
avoids resident WebView, JavaScript, and Python runtimes and uses deterministic
Android primitives before invoking an LLM or vision model.

The intended request path is:

1. Flutter, Telegram, or a scheduled trigger receives a command.
2. A tiered router looks for an approved compiled skill.
3. Unmatched work enters a bounded ReAct/System 2 path.
4. Inference is selected by task capability, device fit, provider health, and
   the user's local/cloud policy.
5. Android actions descend through intents, content providers, privileged
   system services, Accessibility, listeners/files/hardware, and finally
   screenshot vision.
6. Successful exploratory traces can be detected, user-approved, compiled,
   and replayed deterministically.
7. Opted-in structural workflow data can be scrubbed, quorum-reviewed, signed,
   and shared through Cloudflare.

## Non-negotiable gates

- Application identity: `com.nous.agent`, label `Nous`, Dart package `nous`.
- Persistence identity: `nous.db`, `nous_sec_*`, `/Download/Nous`.
- Telegram commands require a numeric allowed chat ID and unauthorized updates
  are dropped without a reply.
- Secrets are Keystore-backed and redacted from errors and telemetry.
- File access is restricted to explicit roots; an empty allowlist denies access.
- Destructive, financial, outbound, and sensitive actions require HITL approval.
- Community contribution is off by default and sensitive packages are excluded
  in the native bridge.
- Autonomous execution is bounded by step, scroll, retry, and stall limits.
- Runtime and performance claims require device evidence, not build success.
- Rust is reserved for measured hotspots such as tree compression, hostile-input
  parsers, signature verification, or a shared deterministic runtime. Every Rust
  adoption must define a Dart/Kotlin baseline first and demonstrate a material
  latency, peak-memory, battery/CPU, binary-size, or safety gain that justifies
  the FFI and build cost; ordinary Android APIs and product UI stay Kotlin/Dart.

## Git and review workflow

1. Fetch and verify the merged `origin/main` tip.
2. Create the phase branch named below.
3. Complete each numbered subphase as one commit.
4. Run the subphase checks before starting the next commit.
5. Run the full phase acceptance suite.
6. Push once the phase is complete, send the detailed Telegram push report,
   open one PR, and send the detailed PR report.
7. Merge only after checks and review. Create the next branch from the new
   verified `main` tip.

## Phase 1 — Foundation and four-tab command center

Branch: `phase/01-foundation-ui`  
PR target: `main`

### 1.1 Delivery plan and factual state

- Document product context, phase/subphase boundaries, acceptance gates, and
  current limitations.
- Establish a factual state handoff updated after every subphase.

Checks: Markdown links and Git branch/base verification.

### 1.2 Nous identity migration

- Rename Dart package/imports and root app widget.
- Set Android namespace/application ID and Kotlin package to `com.nous.agent`.
- Rename channels, notification IDs, labels, storage paths, database identity,
  secure-key prefixes, platform metadata, tests, and user-facing copy.
- Remove inherited PocketStrike creator attribution and unsupported claims.

Checks: zero stale identity references except migration notes; package-path and
manifest assertions; formatting/analyze/tests when the SDK is available.

### 1.3 Fail-closed trust boundaries

- Read the saved confirmation policy rather than deriving safety from theme.
- Make empty file roots deny access and supply explicit Nous roots.
- Reclassify write/overwrite/move/organize/delete operations conservatively.
- Require a valid Telegram token and numeric allowed chat ID before polling.
- Silently drop unauthorized Telegram messages and redact token-bearing errors.
- Remove fabricated device/network health fallbacks.
- Make Android background components non-exported unless explicitly required.
- Restrict FileProvider paths, reject non-image shares, and remove unsafe
  filename-wide MediaStore deletion. Saved gallery copies remain user-owned
  until exact URI ownership is implemented.

Checks: focused policy, path-containment, Telegram validation, telemetry, and
gallery-targeting tests.

### 1.4 Astryx design foundation

- Replace the inherited glass theme with semantic Flutter tokens ported from
  the PRD and official Astryx conventions: body/surface/muted/interactive,
  text/icon, border, overlay, status, spacing, size, radius, type, and motion.
- Use the PRD dark palette (`#0D0D0F`, `#16161A`, `#1E1E24`, `#2A2A32`),
  platform-native sans typography, a 14 px / 1.2 type scale, and 4/8 dp rhythm.
- Build only the shared primitives required by the product: page header,
  section, surface, status pill, empty state, and action/control treatments.
- Remove live blur, colored glow, nested-card, gradient-text, and decorative
  animation patterns; honor reduced motion and 48 dp mobile touch targets.

Checks: token assertions, WCAG contrast review, semantics, large-text layout,
and zero scrolling `BackdropFilter` usage.

### 1.5 Responsive four-tab shell

- Replace the drawer/chat entry point with Home, Skills, Activity, and Settings.
- Use bottom navigation on compact portrait layouts and a labeled navigation
  rail on wide/landscape layouts without duplicating navigation state.
- Preserve each tab's scroll/navigation state and retain existing deep routes.
- Introduce a consistent page header and content-width/grid strategy for phone
  and tablet rather than stretching mobile cards across wide screens.

Checks: selected-state semantics, state preservation, back behavior, 320 dp
phone, 600 dp tablet portrait, and 840+ dp landscape layouts.

### 1.6 Meaning-led brand identity and platform assets

- Replace the generic letter mark with original grid-built geometry expressing
  the Nous promise: private intent, bounded local reasoning, controlled action,
  and a visible human approval gate.
- Reject familiar AI/startup motifs, generated clip art, and marks that depend
  on an `N`, sparkle, knot, aperture, orbit, brain, robot, or chat bubble.
- Build the canonical mark as authored vector/path geometry and verify optical
  balance, negative space, and recognition at 16, 24, 48, and launcher sizes.
- Propagate the final mark to Flutter, splash, Android adaptive/monochrome and
  notification resources, Apple/macOS assets, and web icons.
- Record construction and provenance, perform a preliminary internet/design
  similarity screen, and require formal trademark clearance before public
  launch rather than representing an engineering review as legal approval.

Checks: vector/XML parsing, raster dimensions and modes, Android adaptive-icon
safe zone, notification silhouette, small-size legibility, asset consistency,
and documented similarity-screen limits.

### 1.7 Home command and health center

- Add truthful status rows for Telegram, Accessibility, Power Mode, and active
  inference; unavailable signals remain explicitly unavailable.
- Add the quick-command entry, recent activity summary, primary setup action,
  and a persistent emergency stop whenever an agent run is active.
- Use progressive disclosure for diagnostics so first-run users see a clear
  next action instead of infrastructure detail.

Checks: first-run/configured/running/error states, emergency-stop behavior,
semantics, and compact/tablet golden-style screenshots.

### 1.8 Skills and Activity workspaces

- Skills: segmented My Skills / Community view, honest pre-Phase-5/6 empty
  states, future-compatible skill cards, and no fake counts or savings.
- Activity: make chat, conversations, and execution traces one coherent work
  surface; remove the inherited drawer and keep confirmation sheets reachable.
- Keep chat streaming, attachments, tables, generated images, and trace data
  functional under the new hierarchy.

Checks: chat regression tests, empty/populated activity states, tab switching
during streaming, trace expansion, and responsive layouts.

### 1.9 Settings, onboarding, and secondary-screen overhaul

- Replace the long undifferentiated settings list with task-based sections,
  concise status summaries, search-friendly labels, and honest availability.
- Rebuild onboarding around privacy/trust, provider choice, optional local AI,
  and the first useful command; remove inherited illustrations and claims.
- Apply shared Astryx controls and task-first hierarchy to every reachable
  secondary surface: providers and provider editing, local models, model
  parameters, personas, MCP and connection sheets, Telegram, storage,
  capability controls, memory/context and Markdown memory, schedules, gallery,
  data/export/about, agent traces, confirmations, and their empty/loading/error
  states. No inherited dense-card screen remains as a visual exception.

Checks: complete first-run journey, keyboard/focus order, 200% text, settings
route reachability, destructive confirmations, and tablet screenshots.

### 1.10 Low-RAM Android and persistence foundation

- Enable R8 code optimization and resource shrinking for release.
- Remove debug signing from release; use environment-provided signing only.
- Enforce a 20 MB Flutter image cache until Phase 2 can make it hardware-aware.
- Open `nous.db` with SQLite WAL enabled.
- Add the PRD's compiled-skill, trajectory, deduplication, provider-cascade,
  and community-sync tables with a migration path and focused database tests.
- Document the ARM64 release artifact command and naming contract.

Checks: generated Drift code, migration tests, debug APK, and ARM64 release APK
with R8 when the toolchain is available.

### 1.11 Phase 1 verification and cleanup

- Remove stale names, dead routes, misleading always-on/native claims, and
  dependencies made unnecessary by the flat theme.
- Run format, analyze, tests, debug build, and ARM64 R8 release build.
- Inspect APK identity and manifest with Android tooling.
- Record limitations and objective evidence in `DEVELOPMENT_STATE.md`.

Phase acceptance:

- App launches as Nous into the four-tab shell.
- The inherited drawer/glass interface is absent from top-level journeys.
- The letter-only `N` mark is absent and every platform asset uses the same
  authored, meaning-led Nous geometry with provenance recorded.
- Phone and tablet screenshots show the Astryx hierarchy without overflow.
- `com.nous.agent`, `nous`, and `nous.db` are verified.
- Release optimization is enabled and no debug signing is used.
- Trust-boundary tests pass.
- No scrolling live blur or fabricated health signal remains.
- Flutter checks and Android builds pass, or the PR is explicitly blocked.

## Phase 2 — Hardware safety and hybrid inference

Branch: `phase/02-hardware-inference`

### 2.1 Native hardware profiler

RAM, storage, CPU topology, ISA extensions, Vulkan tier, thermal status, and a
typed Flutter channel contract.

### 2.2 Fit-check engine and catalog

Pure memory/storage calculation, Green/Yellow/Red policy, context cap,
unload-before-actuate decision, and curated role-based model catalog.

### 2.3 GGUF header inspector

Bounded `HEAD` and `Range: bytes=0-65535` requests, local parser, malformed and
truncated input tests, and zero-full-download fit estimates.

### 2.4 Local inference safety boundary

Pluggable engine, CPU Big-core default, quantized KV policy, FunctionGemma
template enforcement, thermal failover, and opt-in Vulkan smoke test/revert.

### 2.5 Provider configuration normalization

Priority, capabilities, context limits, secure key references, and safe provider
test requests.

### 2.6 Capability-aware failover cascade

429 daily/transient cooldowns, timeouts, 5xx backoff, capability skipping, and
all-cloud-exhausted local fallback.

### 2.7 Hardware and provider UI

Live settings state, recommendations, cooldown indicators, reordering, and test
actions with accessible alternatives to drag.

Phase acceptance: unsafe loads are blocked, inspection is header-only, and
deterministic tests cover storage, thermal, 429, 5xx, timeout, and capability
paths.

## Phase 3 — Six-layer Android automation

Branch: `phase/03-android-automation`

### 3.1 Native safety gate and emergency stop

Risk classification, keyguard/sensitive-app checks, bounded execution, and a
cross-layer kill switch.

### 3.2 Layer 1 intents and deep links

Validated launch, compose, settings, alarm/timer, maps, media, and broadcast
operations.

### 3.3 Layer 2 content providers

Allowlisted projections/operations, runtime permission handling, and HITL for
writes.

### 3.4 Full-access approval profile

A locally confirmed mode that removes repeated Nous and MCP approval prompts
for enabled tools, including commands from the authorized Telegram owner. Keep
the emergency stop, run bounds, owner allowlist, and one-time Android grants.

### 3.5 Layer 4 Accessibility perception

Service lifecycle, fresh snapshots, indexed tree compression, prompt-data
sandbox, and token-reduction measurement.

### 3.6 Semantic Accessibility actions

Click, text, scroll, global action, gesture, check-before-act batching, and
stale-node prevention.

### 3.7 Layer 5 listeners, files, clipboard, and hardware

Notification listener/reply, scoped Nous files, clipboard, torch/location, and
truthful telemetry.

### 3.8 Optional Power Mode

Shizuku and loopback ADB with explicit setup, capability detection, and
graceful Standard Mode fallback.

### 3.9 Layer 6 vision and guardrails

Screenshot cooldown, 720p/quality-70 compression, immediate buffer disposal,
Set-of-Mark IDs, stall hashing, and hard budgets.

Phase acceptance: Standard Mode covers Layers 1/2/4/5 without ADB, sensitive
apps cannot be captured/uploaded, and loops cannot run unbounded.

## Phase 4 — Telegram control plane and OEM survival

Branch: `phase/04-telegram-oem`

### 4.1 Native foreground daemon

Kotlin lifecycle, restart/boot handling, wake policy, and process-independent
polling.

### 4.2 Strict Telegram ingress

Keystore token use, numeric allowlist for messages/callbacks, update offsets,
and silent unauthorized drops.

### 4.3 Draft streaming and chunking

300–500 ms buffered `sendMessageDraft`, rate limiting, retry, final send, and
safe 4,096-character HTML-aware splitting.

### 4.4 Universal delivery

Validated text, photo, album, document, audio, video, voice, and location
dispatch.

### 4.5 Inline HITL callbacks

Generic compile, checkout, patch, provider, and other approval decisions that
survive restart.

### 4.6 OEM survival wizard

Manufacturer-specific battery/autostart/restricted-settings routes and Xiaomi
Power Mode guidance.

Phase acceptance: token never appears in logs/errors, unauthorized traffic has
no observable action, native polling survives UI process loss, and callbacks
persist correctly.

## Phase 5 — Trajectory-to-skill compiler

Branch: `phase/05-skill-compiler`

### 5.1 Successful trajectory recorder

Pruned, minimal durable traces with app/version and LLM-call metadata.

### 5.2 Zero-LLM pattern detector

Intent similarity, structural overlap, and the three-run/70% candidate rule.

### 5.3 Compilation approval

Telegram and local HITL choices for compile, not-now, and ignore.

### 5.4 Compiler schema and parameter lifting

Typed parameters, fixed/dynamic separation, and strict graph validation.

### 5.5 Deterministic executor

Pre-filters, deduplication, batched extraction, action budgets, and HITL nodes.

### 5.6 System 1 router

Sub-500-token skill matching with System 2 fallback.

### 5.7 Self-healing circuit breaker

Two-strike locator failure, live handoff, recorded repair, and approved patching.

### 5.8 Skills UI and local evals

Parameters, readable steps, run/schedule, saved-call metrics, and status.

Phase acceptance: only validated, approved skills activate; duplicate work is
skipped; two locator failures hand off rather than loop.

## Phase 6 — Privacy-preserving community hub

Branch: `phase/06-community-hub`

### 6.1 Cloudflare foundation

Workers, D1 migration, R2 layout, environments, and deployment checks.

### 6.2 On-device structural scrubber

Fixed telemetry allowlist, placeholder lifting, sensitive-package exclusion,
and opt-in state.

### 6.3 Candidate ingest and quorum

Authentication, static linter, app-version keys, device independence, and
candidate/approved/rejected transitions.

### 6.4 Signed pack publishing

Ed25519 signing and local rejection of invalid/unknown signatures.

### 6.5 ETag delta sync

Manifest cache, version-safe activation, retries, and failure reports.

### 6.6 Community UI and privacy controls

Readable steps, manual sync, source/status, and transparent contribution state.

Phase acceptance: upload/sync is off by default; sensitive packages never
contribute; unsigned, poisoned, mismatched, or unsafe graphs are rejected.

## Phase 7 — Physical-device validation and release

Branch: `phase/07-validation-release`

### 7.1 Eval aggregation and fixtures

TCR, amortized calls, step efficiency, failover reliability, and reproducible
fixtures.

### 7.2 LinkedIn benchmark

Three exploratory runs, compilation approval, one-call-or-less replay, dedup,
and validated Sheets webhook output.

### 7.3 Blinkit benchmark

Composable state graphs and a mandatory approval stop before checkout, without
executing payment.

### 7.4 Measurement tooling

RSS, LMK, thermal, battery, latency, compressed-tree size, and background
survival capture.

### 7.5 Cross-device 24-hour validation

At least one 4 GB device plus representative OEM/flagship coverage and failure
recovery evidence.

### 7.6 Measured tuning and release

Fix only observed failures, build `Nous_Release_arm64.apk`, publish evidence,
and retain explicit unverified limits.

Phase acceptance: physical evidence supports the stated targets; no financial
action occurs without approval; the final artifact and report are reproducible.

## Known project risks

- The inherited prototype includes unsafe defaults; Phase 1 must close them
  before exposing additional capabilities.
- Android Accessibility, OEM survival, LMK, Vulkan, and thermal behavior cannot
  be proved by unit tests or an emulator.
- Provider names, quotas, model catalogs, Telegram behavior, and Android
  platform rules are time-sensitive and must be re-verified in their phase.
- The current machine does not expose Flutter/Dart on `PATH`; no Flutter check
  is considered passed until a compatible SDK is installed or located.
- The repository is public and the inherited code has no license file; source
  provenance and licensing remain an owner responsibility.
