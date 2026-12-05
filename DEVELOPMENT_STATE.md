# Development state

Updated: 2026-12-05
Repository: `rixabhh/nous-ai`  
Branch: `phase/03-android-automation`
Base: `main` at `a4c91df`
Phase: 3 — Six-layer Android automation
Subphase: 3.4 — Full-access approval profile
Previous phase merge: `a4c91df`

## Completed through this subphase

- Read the complete 604-line master PRD.
- Audited the Flutter, Drift, provider, local-model, MCP, Telegram, Android,
  Apple, web, and test scaffolding.
- Defined seven phase branches and one-commit subphase boundaries.
- Added phase acceptance gates and the security-first Phase 1 ordering.
- Verified the remote repository was empty before seeding `main`.
- Verified Git author identity as `rixabhh <rishabh0singh0@gmail.com>`.
- Renamed the Dart package and all package imports to `nous`.
- Renamed the root widget to `NousApp` and replaced visible PocketStrike copy.
- Set Android namespace/application ID and Kotlin package to `com.nous.agent`.
- Renamed the gallery method channel, notification IDs, preference keys,
  storage folders, and database identity to Nous.
- Applied the `nous_sec_*` namespace to all secure-storage keys.
- Updated iOS, macOS, and web bundle/product metadata consistently and removed
  the inherited Apple development-team ID.
- Renamed inherited Hermes memory code and routes to product-neutral Nous
  Markdown memory naming.
- Removed inherited creator/community attribution and pointed project links to
  `rixabhh/nous-ai`.
- Replaced the inherited illustrated robot with a flat, SVG-first Nous mark and
  propagated it to Flutter, Android adaptive/themed/notification icons, Apple,
  macOS, and the previously missing web icon set.
- Decoupled confirmation policy from theme, removed session-wide approvals,
  made legacy/missing policy values fail closed, and capped a run at 15 model
  turns and 15 tool actions.
- Made all MCP tools approval-gated and reclassified network, clipboard,
  persistent-memory, scheduling, and file tools by their actual side effects.
- Removed fabricated battery/network telemetry, the fake code sandbox, the
  unsandboxed document reader, and duplicate placeholder automation tools.
- Isolated storage tools to a dedicated agent workspace, the explicit Nous
  shared root, and user-added roots; canonicalized containment, denied empty
  roots and root deletion, and bounded reads, listings, searches, and batches.
- Required a valid numeric Telegram chat ID before polling, silently discarded
  unauthorized updates, redacted network errors, and invalidated in-flight
  poll responses when the bridge disconnects or restarts.
- Removed the no-op background relay and its foreground-service permissions and
  dependency; the Telegram UI now states its foreground-process limitation.
- Removed broad modern-storage permissions and filename-wide MediaStore
  deletion, restricted FileProvider paths, and validated image MIME types
  before gallery save or sharing.
- Replaced the fabricated 8 GB RAM default with an explicit unavailable state
  until native hardware profiling lands in Phase 2.
- Added `PRODUCT.md` as the durable product record and committed the pinned
  Astryx replacement direction in the application-shell surface brief.
- Replaced the inherited glass token model with semantic Astryx roles for body,
  surface, interaction, border, text, action, status, spacing, radius, shadow,
  and motion values.
- Ported the PRD dark palette (`#0D0D0F`, `#16161A`, `#1E1E24`, `#2A2A32`)
  and Astryx action/status ramps into a Material 3 light/dark theme.
- Removed runtime Google Fonts usage in favor of the Android platform typeface
  and a 14 px / 1.2-ratio semantic type scale that follows system font scaling.
- Replaced blur-backed cards and custom gesture buttons with flat Material
  surfaces and accessible 48 dp actions, then migrated every existing caller.
- Added reusable page-header, section, surface, button, empty-state, status-dot,
  and status-pill primitives for the four-tab shell and its workspaces.
- Removed all application `BackdropFilter` usage, decorative status glow, and
  animated whole-theme interpolation.
- Replaced the inherited hamburger drawer/chat entry point with Home, Skills,
  Activity, and Settings workspaces backed by one preserved selection state.
- Added bottom navigation for compact layouts and a labeled navigation rail at
  720 dp and wider; the same destinations and selected state drive both.
- Added a command-first Home viewport and a truthful pre-provider setup state
  instead of launching directly into an empty conversation.
- Moved conversation title, history, new conversation, execution mode, MCP,
  branch, and trace actions into Activity; history becomes a modal panel on
  compact screens and a persistent pane when the workspace budget permits.
- Removed the 632-line legacy drawer, its duplicate links/status chrome, the
  full-width Chat/Agent/Local strip, and the decorative toolbar controls.
- Preserved chat streaming, attachments, confirmations, local-mode status,
  conversation CRUD, and deep-linked `/chat/:id` behavior under the new shell.
- Embedded Settings as a top-level workspace while retaining every existing
  secondary route for the dedicated complete-screen overhaul.
- Added a distinct brand-identity subphase after the user rejected the generic
  letter mark; generated logo sketches were treated as disposable ideation and
  rejected when they resembled generic plant/check/arrow clip art.
- Replaced the generic letter mark with two asymmetric grid-built routes whose
  visible center gate represents explicit human approval before bounded action.
- Reproduced the canonical path in the Flutter painter, Android adaptive and
  monochrome vectors, notification silhouette, and generated Android, Apple,
  macOS, and web rasters.
- Added a deterministic asset generator that preserves every platform slot's
  existing dimensions and transparently separates full-icon and foreground
  output without introducing another package.
- Documented the mark's meaning, numeric construction, usage, provenance,
  rejected directions, preliminary similarity screen, and the formal legal
  clearance boundary.
- Added focused brand tests for canonical vector consistency, removal of the
  inherited path, PNG decoding/dimensions, adaptive transparency, the visible
  approval gap, and small-icon content.
- Replaced the provisional Home view with an outcome-first command center that
  keeps the request draft usable before setup and changes its single primary
  action to the next required step.
- Translated execution choices from infrastructure language to Answer, Act,
  and On device while preserving the underlying chat, agent, and local modes.
- Added live AI-service and Telegram readiness, truthful unavailable states for
  Android app control and Power mode, and plain-language required-versus-
  optional guidance without fabricated probes.
- Added recent-work continuation from real conversation records and a
  persistent active-run banner with View progress and Stop now actions.
- Made shared buttons and status pills adapt their layout at 200% text instead
  of clipping labels, benefiting every current and future screen.
- Rebuilt Skills around Saved and Community workspaces with a plain-language
  explanation of how repeated work becomes an approved routine, without fake
  counts, packs, savings, or availability.
- Replaced Activity's inherited oversized centered state with a top-aligned,
  constrained setup or start panel that keeps the conversation hierarchy calm.
- Replaced the dense rounded chat composer with a flat, width-capped follow-up
  surface that preserves files, send/stop, and on-device image settings while
  removing the nonfunctional voice-listening simulation.
- Moved image-generation parameters behind one optional sheet and removed fake
  latency promises, inspirational prompt gimmicks, emoji mode chips, glow, and
  decorative image-generation controls from the primary composer.
- Reworked local-model status and scroll-to-latest controls into flat truthful
  rows, replaced technical empty-state copy, and stopped treating selected but
  unloaded local models as ready.
- Restored the Nous identity inside assistant responses, removed the stale
  `Strike` label and sparkle avatar, capped readable message widths, and removed
  decorative message shadows and thinking glow.
- Renamed Activity actions in outcome language and stopped exposing raw
  database error strings in conversation history.
- Rebuilt onboarding as four plain-language decisions: outcome, AI service,
  human control, and the first useful Home action, with skip and 200% text
  support.
- Reorganized Settings around user jobs—Get connected, Make Nous yours,
  Appearance, Advanced, and App—with real readiness summaries and technical
  controls disclosed only when requested.
- Rebuilt every reachable settings detail route, gallery state, image preview,
  and approval sheet on the shared Astryx page, section, and flat-surface
  primitives.
- Replaced provider, local-model, Telegram, storage, memory, schedule, persona,
  MCP, appearance, and export copy with task-first language and calm recovery
  states that do not expose raw platform errors.
- Removed the hard-coded MCP marketplace because its endpoints, tool counts,
  and compatibility claims were not verified; custom connections now require a
  user-supplied validated server address.
- Enforced the memory-update preference in the actual tool registry and made
  unavailable on-device image execution fail closed instead of simulating a
  successful load.
- Fixed local GGUF execution on ARM64 Android by packaging the missing 16 KB
  page-compatible OpenMP runtime required by `libggml-cpu.so`.
- Reset persisted RAM flags at process start so Settings never claims that a
  model survived an app restart, while retaining the selected model and file.
- Fixed Home's no-provider path to select the ready on-device model before
  sending, so Start carries the original request directly into Activity rather
  than asking the user to type it again.
- Removed Home's repeated Connections block and unavailable capability rows;
  first run now has one setup action while preserving the user's draft.
- Replaced the animated image-generation percentage and synthetic stage copy
  with a truthful indeterminate state and device-aware duration guidance.
- Made assistant responses content-first by removing repeated branding,
  duplicate menus, and raw token-speed chrome; response and tool actions now
  appear once with accessible 48 dp targets.
- Rebuilt the action timeline around readable outcomes, semantic Astryx icons,
  and explicit disclosure instead of tiny console text, Unicode markers, raw
  arguments, glow, and infrastructure-first labels.
- Simplified generated-image and table actions, removed decorative surface
  shadows, replaced technical snackbars with recovery language, and restored
  48 dp copy, save, expand, and spreadsheet actions.
- Captured the implemented visual system in `DESIGN.md` and
  `.impeccable/design.json`, including the Deterministic Path direction,
  normative tokens, component rules, and anti-slop guardrails.
- Added an isolated native hardware channel that captures total/available RAM,
  Android low-memory signals, app-partition storage, per-core maximum
  frequencies, CPU feature flags, supported ABIs, Vulkan version/level, SoC,
  and thermal state in one atomic snapshot.
- Added a typed Dart hardware profile and Riverpod provider with trust-boundary
  validation for capacities, ABIs, core topology, feature flags, Vulkan tiers,
  and future thermal states.
- Kept performance-core count unknown unless every core has a measured
  frequency and at least two frequency clusters; no generic logical-core count
  is presented as Big-core evidence.
- Replaced the agent's static OS/core response with the same measured profiler
  while returning a calm unavailable result if the native bridge cannot answer.
- Added a pure device-fit policy that accounts for GGUF weight size, KV cache,
  compute overhead, the 65/80 percent RAM bands, 1.5× free-storage headroom,
  ARM64 runtime support, thermal pressure, and current low-memory pressure.
- Kept temporary heat and memory pressure separate from permanent device
  incompatibility so discovery remains stable while unsafe loads fail closed.
- Added the 2,048-token tight-fit cap and unload-before-actuate requirement for
  tight fits and devices with at most 6 GiB RAM.
- Replaced the inherited hype-heavy and nonfunctional preset list with three
  verified, directly downloadable GGUF artifacts from Qwen and Hugging Face,
  organized by quick-task, assistant, and structured-work roles.
- Recorded FunctionGemma as a tool-routing candidate but kept it out of the
  visible/runtime-ready set until its specialized prompt contract is enforced.
- Added a non-destructive preset migration that removes retired undownloaded
  cards, retains imported/downloaded models, refreshes current artifact
  metadata, and recovers from a stale active-model preference.
- Added a bounds-checked GGUF v2/v3 parser for architecture, file type,
  context, layer, embedding, attention, grouped-query, and K/V dimensions
  without reading tensor weights or allocating from untrusted length fields.
- Added a Hugging Face-only remote inspector that performs one bounded `HEAD`
  and one `Range: bytes=0-65535` request, validates the reported total size and
  `Content-Range`, caps redirects and time, and rejects range-ignoring hosts.
- Validated imported files before saving them to the model list, validates
  downloads both before transfer and again before promotion, and rechecks a
  local header before handing any file to the native runtime.
- Stopped overwriting existing model files during a repeated download and
  replaced filename-guessed quantization with `general.file_type` metadata.
- Defaulted imported GGUF files to CPU execution instead of the inherited 16
  GPU layers, matching the current runtime and the PRD's Vulkan-safe baseline.
- Replaced raw import/download/load exceptions with short recovery guidance
  suitable for nontechnical users.
- Added a pluggable local-inference engine boundary so chat and model management
  share one validated native runtime instead of loading files through separate
  paths.
- Added a fail-closed load plan for the supported GGUF architectures,
  `Q4_0`/`Q4_K_M`/`Q8_0` quantizations, known prompt families, measured CPU
  performance cores, context limits, current memory pressure, and thermal state.
- Kept FunctionGemma blocked rather than applying a generic Gemma template; its
  developer-role and tool-call contract must be implemented and tested before it
  can become runtime-ready.
- Re-evaluates the fully downloaded local GGUF instead of trusting remote header
  metadata, applies download storage headroom only while storage is needed, and
  prevents concurrent or automatic native loads from bypassing the store policy.
- Made local model switching single-resident and fail-closed: stale native model
  identity is cleared before initialization, failed loads clear false residency,
  and each successful switch marks every other model unloaded.
- Bounded local replies to 512 output tokens inside the native runtime's 2,048
  token context ceiling and replaced raw native generation exceptions with a
  plain-language recovery path.
- Added a version-3 data migration that converts legacy duplicate provider
  priorities into a stable order and keeps the order contiguous after saves and
  removals.
- Centralized provider endpoint, capability, context, and generation-parameter
  normalization. Hosted services require HTTPS; custom and Ollama endpoints may
  use local HTTP; credentials, query text, fragments, unknown provider types,
  and out-of-range parameters fail closed.
- Made secure storage the source of truth for provider keys instead of trusting
  the database hint. Changing provider type clears the previous service's key,
  failed database writes restore the prior key, and removal restores it if the
  database deletion fails.
- Replaced unbounded/raw connection tests with a non-billable model-discovery
  probe: 12-second total timeout, 1 MiB response cap, redirects disabled, no
  prompt or generation request, non-empty live model evidence, and sanitized
  recovery messages.
- Updated provider setup readiness so key-optional local endpoints can be ready,
  missing required secure keys cannot appear ready, and changing the key, model,
  address, or service type invalidates stale connection evidence.

## Checks

- Credential-pattern scan: no embedded token/key patterns found.
- Secret-file scan: no `.env`, keystore, `key.properties`, or
  `google-services.json` files found.
- Oversized-file scan: no file above 10 MB found.
- Git base: local `main` equals `origin/main` at `8457a7d`.
- GitHub authentication: active account `rixabhh`.
- Android CLI: available, version `1.0.16500706`.
- Android SDK: available; SDK 37 is installed.
- Flutter/Dart: pinned project revision available from the portable toolchain;
  Flutter analysis reports no issues and all 48 tests pass.
- Android build: debug APK completed successfully; `aapt2` verifies package
  `com.nous.agent`, label `Nous`, launch activity `com.nous.agent.MainActivity`,
  compile SDK 37, and minimum SDK 26.
- Trust tests: confirmation defaults/retries/forced gates, 15-action cap, MCP
  classification, storage denial/containment/root protection/size bounds,
  Telegram allowlisting, and polling invalidation all pass.
- Packaged manifest: broad storage, background-service, boot, wake-lock, and
  battery-optimization permissions are absent; FileProvider is non-exported
  and there is no application background service.
- Astryx theme tests: exact PRD dark roles, 14/1.2 type scale, WCAG AA
  text/action contrast, 48 dp actions, and zero shared-surface blur all pass.
- Astryx-foundation debug APK SHA-256:
  `0AA558B7EC754C9A034E9F30FBA5A023C636CBF413415D3580F195E32553B0A4`.
- Four-workspace shell debug APK SHA-256:
  `174A9D48FF4FAAB9EAB7E780E32BFE0D79FF9A92D3BD365E1F1B8BB9365F2248`.
- Windows build reliability: disabled Kotlin incremental compilation because
  Pub sources on `C:` cannot share incremental path caches with this `D:` repo.
- Physical-device smoke test: the debug APK installed and cold-launched on a
  Samsung SM-X115 tablet running Android 16 / API 36 at 800×1340. Onboarding,
  the inherited chat shell, drawer, and settings rendered without a Flutter
  exception, overflow, or process crash.
- Astryx-foundation device check: the rebuilt APK reinstalled on the same
  tablet, rendered the semantic dark theme and accessible primary action, and
  produced no sampled fatal exception or RenderFlex overflow. Evidence is at
  `build/verification/nous_astryx_foundation_tablet.png` (gitignored).
- Observed debug-device baseline: 4.773 s cold activity launch and 379 MB total
  PSS after launch. Debug/JIT/Vulkan validation overhead means these figures
  are diagnostic only, not release acceptance evidence.
- Identity scan: no case-insensitive `pocketstrike`, `com.pocketstrike`,
  `Hermes`, or inherited creator references remain in application source,
  platform config, or tests.
- Branding assets: canonical SVG and Android XML parsed successfully; all
  generated PNGs have the expected square dimensions and iOS icons are RGB.
- Shell widget checks cover a 320 dp phone, expanded rail layout, tab-state
  preservation, and conversation deep links opening Activity.
- The new debug APK installed on the Galaxy Tab and exercised Home, Skills,
  Activity, Settings, and landscape rail adaptation without a sampled fatal
  exception or RenderFlex overflow. Evidence is in
  `build/verification/nous_shell_*_tablet.png` (gitignored).
- Brand asset verification: the canonical SVG and Android vectors agree, the
  generated foreground keeps transparent adaptive-icon space, the center gate
  remains open, the 32 px favicon stays non-empty, and the debug APK built with
  SHA-256 `341A41266DB36BF5CFF9BEED55641E9A4EE31BC6EF40512CF7755F8A16A382A3`.
- Preliminary identity search: broad searches for stepped paths, interlocking
  routes, circuit marks, and approval gates found adjacent motifs but no exact
  match to the final asymmetric construction. This is not legal clearance.
- Home widget checks cover first-run setup language, an editable pre-setup
  draft, optional capability disclosure, functional emergency stop wiring,
  preserved navigation state, phone layout, expanded layout, and 200% text.
- Rendered web review at wide and 390×844 viewports confirmed the command-first
  hierarchy, responsive composer, connections, recent work, and bottom
  navigation without visible overlap; this was layout evidence, not Android
  platform-behavior evidence.
- Home-command debug APK SHA-256:
  `8A17DE4F1C28754F679527C6286353FB2345B10A46C2653BACB0C4A641A93F45`.
- Skills and Activity widget checks preserve streaming autoscroll, file and
  message composition, deep links, shell state, responsive navigation, and
  200% text without overflow. They also assert the fake voice action and stale
  product label are absent.
- Rendered phone review at 390×844 confirmed Skills' saved-routine hierarchy
  and Activity's compact header/composer; the initially centered Activity setup
  state was then corrected to a top-aligned constrained panel.
- Skills-and-Activity debug APK SHA-256:
  `6AD142FAB9EDBC79B06D4B89B1DE33F28352BD550AA6321EB2988340537D9BEA`.
- Onboarding and Settings widget checks cover the four-step introduction,
  compact Settings hierarchy at 200% text, enforced memory-tool disabling,
  restart-safe local-model RAM state, and direct Home-to-local-mode handoff.
- Flutter analysis reports no issues and all 53 tests pass after the complete
  secondary-screen overhaul.
- Rendered review covered onboarding and Settings at wide and 390×844 phone
  viewports; the local-model screen was corrected after the first review so
  optional downloads stay collapsed instead of flooding the common path.
- Galaxy Tab acceptance covered the native 800×1340 Home, Settings, and local
  model routes with no sampled fatal exception, Flutter error, or RenderFlex
  overflow. Evidence is under `build/verification/` and remains gitignored.
- The tablet reproduced the local-model failure as a missing `libomp.so` native
  dependency, then verified `libllama_jni.so` loaded after packaging the NDK 28
  ARM64 runtime.
- The same tablet loaded the existing 100.6 MB SmolLM2 GGUF, marked it active,
  carried a Home request into Activity, and generated a persisted response at a
  sampled 37.8 tokens/s. This debug observation is functional evidence, not a
  release performance claim.
- Onboarding-and-Settings debug APK SHA-256:
  `960EE5BC08423530194F205A43ADDD6A8595E1E4B49E36FFDAD160521C1EDF13`.
- Drift schema version 2 migrates the existing provider table additively and
  creates compiled-skill, execution-trace, per-skill deduplication, and
  community-pack sync storage. A file-backed v1 simulation preserved its
  existing conversation, upgraded to version 2, and reopened in WAL mode.
- Flutter analysis reports no issues and all 55 tests pass after the
  persistence and low-memory changes.
- The debug APK built with SHA-256
  `F8DF81374A0AD6BB3397ECB5416F153FFA95854C53A54D0FBBBA922F860F09AD`.
- The R8/resource-shrunk ARM64 release APK built at 29.4 MB with SHA-256
  `585A4D821737F9F3FF03C28EEF09B3F2BA089FC4FDA88179406A68C5196D14C0`.
  Manifest inspection reports `com.nous.agent`, label `Nous`, minimum API 26,
  target API 36, and only `arm64-v8a` native code; the packaged native set
  includes the required `libomp.so` runtime.
- Release signing now accepts only a complete four-variable environment
  configuration. With no credentials present, the verified build is unsigned
  rather than reusing the debug key.
- Impeccable project setup records the code-first build path and its doctor
  reports no remaining setup findings.
- The final Impeccable native audit scored 17/20 (Good): no P0/P1 UI issue is
  open; current-build TalkBack/device refresh, advanced window states, and
  representative release performance remain explicit verification gaps. The
  persisted report is under `.impeccable/audit/` and remains gitignored.
- Final formatting and Flutter analysis report no issues; all 56 tests pass,
  including the action-timeline privacy/readability and 48 dp table-action
  regressions added during cleanup.
- The final debug APK built at 215,688,154 bytes with SHA-256
  `4448B4ECAB8C701E164A955820AA92C533495F4892E65FAAA68D3813DA7CDBE1`.
- The final R8/resource-shrunk ARM64 release APK built at 30,852,678 bytes with
  SHA-256
  `85ECE0224454F457B5A26AF2AE703D4CF94999E37597210004E1317BE18BB6A3`.
  It is 16 KB zip-aligned, unsigned by design, and contains only ARM64 native
  libraries including `libomp.so`.
- Final `aapt2` inspection reports package `com.nous.agent`, label `Nous`,
  launch activity `com.nous.agent.MainActivity`, minimum API 26, target API 36,
  compile API 37, and native code `arm64-v8a`.
- Final UI source checks find no application `BackdropFilter`, raw
  red/teal/orange status colors, explicit sub-48 dp action size, tiny
  user-facing type below 12 px, synthetic speed label, or legacy agent-console
  copy in the audited path.
- Phase 2.1 Flutter analysis reports no issues and all 61 tests pass. Profiler
  tests cover complete parsing, performance-core clustering, missing frequency
  evidence, invalid topology/capacities/ABIs, and the single-call method-channel
  contract.
- The exact Phase 2.1 debug APK built at 215,688,154 bytes with SHA-256
  `C285389BA142C64989AF1BDA3D46523A6B97945518B4FA20EF4EECA153D23441`.
- Android CLI documentation lookup confirmed the platform memory, app-storage,
  thermal, Vulkan-feature, and ABI guidance used by the native probes.
- Phase 2.2 Flutter analysis reports no issues and all 70 tests pass. New tests
  cover exact 65/80 percent boundaries, context capping, storage headroom,
  ARM64/runtime rejection, temporary pressure, six-GiB unload behavior,
  discoverability filtering, and non-destructive preset migration.
- Direct artifact headers verified exact catalog sizes and reachable download
  URLs for Qwen2.5 0.5B Q4_K_M, Qwen3 0.6B Q8_0, SmolLM2 360M Q8_0, and the
  deferred FunctionGemma 270M Q8_0 candidate.
- The exact Phase 2.2 debug APK built at 215,688,154 bytes with SHA-256
  `856418483920E39D713776A1564507EBF2BB5E0C12C7A843CEB4F09C176E8A56`;
  `aapt2` reports package `com.nous.agent`, label `Nous`, launch activity
  `com.nous.agent.MainActivity`, and compile API 37.
- Phase 2.3 Flutter analysis reports no issues and all 78 tests pass. New tests
  cover valid scalar/array parsing, quantization metadata, malformed magic,
  unsupported versions, truncated values, local bounded reads, exact HEAD/range
  behavior, range refusal, and production URL restrictions.
- A live zero-download smoke check successfully inspected all four curated
  Hugging Face GGUF artifacts. It measured KV-cache costs of 40,960 bytes/token
  for SmolLM2, 12,288 for Qwen2.5, 57,344 for Qwen3, and 11,520 for
  FunctionGemma; those values now replace the prior generic estimate.
- The exact Phase 2.3 debug APK built at 215,688,154 bytes with SHA-256
  `7B78F152F86A5D0161A6A48BA6C0F95FDEA0CE90A3039A4565106A69D88413EE`.
- Phase 2.4 Flutter analysis reports no issues and all 85 tests pass. New tests
  cover supported and blocked runtime plans, conservative core selection,
  temporary thermal rejection, local-file storage semantics, and prevention of
  provider-side load bypasses.
- The exact Phase 2.4 debug APK built at 215,688,154 bytes with SHA-256
  `C35B7F35C7A807968B4AAA5A9B2D582AE2544E87385A4F24B772D96EDD3FE64C`;
  `aapt2` reports package `com.nous.agent`, minimum API 26, target API 36, and
  compile API 37.
- Phase 2.5 Flutter analysis reports no issues and all 90 tests pass. New tests
  cover version-1-to-3 priority migration, endpoint and parameter normalization,
  secure-key preservation/reset, actual-key readiness, safe timeouts, response
  byte bounds, redirect refusal, error redaction, and keyless custom endpoints.
- The exact Phase 2.5 debug APK built at 215,688,154 bytes with SHA-256
  `547B98FD860685869A25F5B2F1CC05770B55B3EE6B6C1E4B7E35116C5B99FD91`;
  `aapt2` reports package `com.nous.agent`, minimum API 26, target API 36, and
  compile API 37.
- Phase 2.6 routes plain chat and agent turns through one capability-aware
  cascade. It keeps the selected provider first, follows stored priority,
  skips disabled, cooling, undersized, vision-incompatible, and structured-
  output-incompatible services, and never retries after response content has
  started.
- Streaming failures now carry typed timeout, minute-limit, daily-quota, 5xx,
  and permanent classifications. Minute limits honor bounded `Retry-After`,
  daily quotas cool down until UTC midnight, and timeout/5xx failures receive
  short persisted backoffs before the next provider is tried.
- After every eligible cloud service fails, Nous lazily validates and loads the
  active downloaded GGUF model and uses it only when it is already compatible
  with the request. Cooldown-storage or local-preparation failures cannot block
  the remaining recovery path, and provider error details are not surfaced to
  the user.
- Phase 2.6 Flutter analysis reports no issues and all 96 tests pass. New tests
  cover provider/model parameter switching, transient and daily cooldown math,
  `Retry-After`, no retry after partial output, lazy local fallback, and
  capability/cooldown filtering.
- The exact Phase 2.6 debug APK built at 215,688,154 bytes with SHA-256
  `B1851CEA8B3491E3FE4C7FB25018903A2104D4FD7C209F27696A4812B95CBBA4`;
  `aapt2` reports package `com.nous.agent`, minimum API 26, target API 36, and
  compile API 37.
- Phase 2.7 replaces the generic service list with the real automatic backup
  order. The first row is atomically the default provider, drag and accessible
  move actions write the same persisted priority the cascade reads, and every
  row exposes plain-language ready, missing-key, paused, or live cooldown state.
- Saved providers can now be tested, paused, resumed, retried, promoted, moved,
  edited, or removed from one journey. Successful tests clear stale cooldowns,
  missing configurations no longer fall through to a different default, and
  all failures retain calm recovery copy without exposing credentials.
- Provider editing now exposes model-specific image, structured-action, and
  context capabilities behind progressive disclosure. Both provider selectors
  were corrected for 200% text after regression tests reproduced horizontal
  overflows on a 390 dp screen.
- The local-model screen now consumes the native hardware profile instead of
  displaying an unavailable placeholder. It reports current free RAM/storage,
  temporary thermal or memory pressure, a role-appropriate recommendation,
  and a refresh action; optional downloads are fail-closed and filtered to the
  catalog entries compatible with the current device.
- A rendered 390×844 provider-stack review confirmed the order-first hierarchy,
  native controls, semantic status colors, wrapped actions, and phone density.
  The capture remains gitignored under `build/verification/`.
- Phase 2 acceptance reports no formatting or analysis findings and all 100
  tests pass. Deterministic coverage includes storage, thermal pressure, 429
  transient/daily limits, numeric `Retry-After`, timeout, 5xx, capability
  skipping, atomic ordering, local fallback, and 200% provider/hardware UI.
- The exact Phase 2.7 debug APK built at 215,688,154 bytes with SHA-256
  `77A16862635BCF3E1F99427BBE3DB290B8B63AFA7E011400CBE77C04B790C1D1`.
- The R8/resource-shrunk ARM64 release APK built at 31,000,458 bytes with
  SHA-256
  `AEE92B6640B6000878E5BEFE09D59A56BFB17004A74D8F6174477418D6DC9A4B`.
  It is intentionally unsigned, passes 16 KB zip alignment, and contains only
  ARM64 native libraries including the required `libomp.so` runtime.
- Final `aapt2` inspection reports package `com.nous.agent`, version code 2001,
  label `Nous`, minimum API 26, target API 36, and compile API 37.
- Phase 2 pull request #2 merged cleanly into `main` as `a4c91df`; the Phase 3
  branch was created from that verified remote merge.
- Phase 3.1 adds one process-wide native automation safety gate shared by every
  later Android control layer. It rejects locked-device runs, unknown risk
  classifications, missing target packages, declared/recognized sensitive apps,
  and unapproved high-impact actions.
- Native automation runs are capped at 15 actions and two minutes even when a
  caller requests more. Run IDs prevent stale callers from authorizing work,
  and limit/lock failures latch a stopped state until an explicit new run.
- Home, Chat, and Telegram already converge on `ChatController.stopGeneration`;
  that shared stop path now also trips the native automation kill switch while
  retaining the existing provider cancellation behavior.
- Kotlin unit tests cover device lock, sensitive targets, high-impact approval,
  action/time ceilings, and emergency-stop latching. Flutter channel tests
  cover the native contract and fail-closed malformed/unavailable responses.
- The Phase 3.1 debug APK built at 215,688,154 bytes with SHA-256
  `4FAF64ED316384671FB239EED5CE2C224EFB92F9742232A83A66415EF07B4D12`.
- Phase 3.2 exposes one approval-gated Android action instead of a confusing set
  of overlapping tools. Its fixed native operation allowlist covers app launch,
  web/deep links, email/SMS drafts, the dialer, system settings, alarm/timer
  confirmation, maps, media, and explicit package-scoped broadcasts.
- Android intent inputs are validated and bounded before platform APIs see them:
  no arbitrary actions or flags, no direct calls or message sending, no alarm
  UI bypass, no file/content/intent URI schemes, and no system-wide broadcasts.
- Agent runs now arm the native safety gate before Android tools are exposed,
  reuse the database run ID across the Dart/Kotlin boundary, consume the shared
  action/time budget, and always finish the native run when generation exits.
- The user approval sheet and activity timeline use plain “Android action” copy
  while keeping normalized technical details available behind disclosure.
- Rust adoption is now benchmark-gated in the development plan. Kotlin remains
  the Android API boundary and Dart remains the product layer; tree compression,
  hostile-input parsing, signatures, and shared deterministic execution are the
  first candidates only when measurements justify FFI and binary cost.
- Phase 3.2 analysis is clean and all 103 Flutter tests plus the native Kotlin
  safety/intent tests pass. The debug APK built at 215,688,154 bytes with
  SHA-256
  `A9A0A2C9009775585D06BF38673C74B6289C8B1DCB6BE78DF8039BBEE3112AB3`.
- That exact APK installed and launched on the connected Galaxy Tab SM-X115;
  `MainActivity` became the resumed activity with no sampled fatal exception.
  A native 800×1340 screenshot confirms the existing command-first layout.
- Device package resolution found real handlers for HTTPS/deep links, Maps,
  email and SMS drafts, dialer, alarm, timer, and Wi-Fi settings. App launch
  uses a validated package-scoped launcher intent so Android 11+ package
  visibility does not require broad installed-app enumeration.
- The OpenCode Zen connection test now exercises the selected model with a
  bounded real completion instead of treating a successful model-list request
  as proof that inference is ready. Safe failure guidance distinguishes rate
  limits, quota, timeout, server, and model/account-access failures.
- Tablet reproduction identified the configured `big-pickle` model as rate
  limited by OpenCode Zen for about eight hours. The final debug APK preserves
  that cooldown and shows the same actionable wait/model guidance in both Test
  and chat instead of the generic “no ready AI service” failure.
- Provider regression coverage now includes real-probe success/failure,
  redaction of upstream details, final failover guidance, and a selected
  provider already in cooldown. Analysis is clean and all 106 Flutter tests
  pass; the final debug APK is 215,688,154 bytes with SHA-256
  `8EBFF7960385FE09DEDA0B3A262B1D82418DB0C23C9410FDF299E0AFD1848EB7`.
- NVIDIA Nemotron 3 Ultra action turns now send the provider-required thinking
  and non-empty-content template controls, require a tool on the first action
  turn, and return to automatic tool selection after an observation. An empty
  action response is reported as a failure instead of false completion.
- Android app launch now uses the API 33+ package launch intent sender, with a
  package-scoped launcher fallback on older devices. A small common-app alias
  prevents models from guessing OEM calculator package names.
- On the connected Galaxy Tab, NVIDIA NIM produced
  `launchApp(appName: "calculator")`; after approval, Samsung Calculator
  `com.sec.android.app.popupcalculator/.Calculator` became the resumed
  activity. The verified debug APK is 215,688,154 bytes with SHA-256
  `5D7FD6AA181D948C80F731B7FC83096D43C3319B8EBC665096470BCE7A08FBBD`.
- Phase 3.3 adds one bounded device-record tool for contacts, calendar events,
  image metadata, calls, and SMS, plus approved calendar-event creation. Every
  native operation has a fixed projection, a 20-row ceiling, bounded text and
  time ranges, and permission checks before its shared safety-budget charge.
- Runtime permission requests accept only the manifest-declared allowlist and
  retry the same normalized operation after Android grants access. Malformed
  native responses, denied permissions, unsupported operations, and provider
  failures all fail closed without exposing platform errors.
- On the connected Galaxy Tab, NVIDIA NIM chose `listImages`, Android presented
  its one-time photo-access grant, and the retried tool returned 12 real image
  records. The UI rendered those records as a table while preserving the active
  run and emergency stop.
- Phase 3.4 adds a locally confirmed Full access policy alongside Always ask
  and Ask for risky actions. Full access bypasses every Nous and forced MCP
  confirmation for enabled tools, including commands from the one authorized
  Telegram chat, while preserving native run bounds and emergency stop.
- Settings explains that Android system grants remain separate and requires a
  one-time warning before persisting Full access. Home, onboarding, Settings,
  and About no longer claim every sensitive action must always pause.
- On the connected Galaxy Tab, Full access persisted through the settings
  flow. A fresh NVIDIA NIM `Open calculator` request launched Samsung Calculator
  in about 25 seconds with no Nous approval sheet or repeated prompt.

## Current limitations and risks

- The release artifact is intentionally unsigned until production keystore
  values are supplied through the documented environment-only contract.
- Layer 1 Android intents are implemented; content-provider, Accessibility,
  listener/hardware, vision, and optional Power Mode actuation remain pending.
- Skills intentionally shows truthful pre-compiler/community guidance until
  later phases implement real compiled and signed community routines.
- Engineering similarity screening is not a substitute for formal trademark
  clearance before public launch; relevant classes, jurisdictions, design-code
  records, and common-law use still require qualified review.
- Telegram polling works only while the Nous process is alive; the native/OEM
  survival relay remains Phase 4 work.
- Android cleartext traffic remains process-wide so user-configured LAN and
  Tailscale inference endpoints continue to work. Provider validation now
  permits HTTP only for custom/Ollama endpoints, but a scoped Android network
  security configuration is still preferable before public release.
- Direct `/Download/Nous` access may still be denied by Android scoped storage;
  the app workspace remains available until a scoped-storage bridge is built.
- Android 14 photo access can be limited by the user to selected media, and SMS
  and call-log access are installer-restricted permissions. Nous reports those
  states honestly; Power setup must pre-grant every capability the device and
  installation channel permit before unattended Telegram execution.
- Phone-gallery copies are deliberately preserved because Nous does not yet
  persist exact owned MediaStore URIs; saved-state detection is not reliable.
- The identity migration is an intentional clean break: legacy PocketStrike
  persistence and deep links are not migrated.
- `llama_flutter_android` still applies legacy Kotlin Gradle configuration and
  must be upgraded before future Flutter enforcement turns the warning into a
  build failure.
- The pinned `llama_flutter_android` 0.2.6 build compiles with `GGML_VULKAN=OFF`
  and exposes no KV-cache-type parameter through its Dart load API. Nous therefore
  remains CPU-only with the conservative F16 KV fit calculation; an opt-in Vulkan
  smoke test and Q8/Q4 KV selection cannot be shipped truthfully on this runtime.
- FunctionGemma remains intentionally undiscoverable and unload-before-actuate
  remains a fit-policy decision until the Phase 3 actuation path exists to consume
  it; neither behavior is simulated in the interface.
- Provider capabilities start from conservative family defaults and are now
  user-editable per selected model. Most provider discovery APIs do not expose
  authoritative capability metadata, so Nous cannot infer every model's image
  or structured-action support automatically.
- The OpenMP repair currently targets the plugin's only supported native ABI,
  ARM64. The release still needs low-memory, thermal, long-generation, and
  background-interruption acceptance on representative devices.
- The verified catalog is intentionally curated rather than exhaustive. The
  Settings journey now filters it against the live device profile, but broad
  live repository search is intentionally deferred until it can preserve the
  same header-only verification and provenance guarantees.
- Physical-device evidence does not yet cover thermal throttling,
  Accessibility automation, OEM survival, or background execution.
- The sensitive-target check combines explicit service classification, known
  security package signals, and conservative package-name categories. Package
  names are not a complete security oracle; Phase 3 perception must supply the
  actual foreground package and deny capture when the OS will not provide a
  trustworthy frame rather than trusting model input.
- The Galaxy Tab is visible to ADB again and now covers install, cold launch,
  activity-resume, intent-handler resolution, real OpenCode Zen and NVIDIA NIM
  completion probes, provider cooldown behavior, native Home/chat screenshots,
  and a live model-driven launch of Samsung Calculator.
- The aggregate Gradle `testDebugUnitTest` task is blocked on Windows because a
  third-party Flutter plugin creates test paths across the `D:` project and
  `C:` pub-cache roots. Focused Flutter tests and the full APK build pass; the
  Kotlin logic remains covered by its existing JVM tests but that aggregate
  task could not be rerun in this checkout.

## Next action

Complete Phase 3.5 with the native Accessibility service, compressed semantic
screen state, bounded gestures/text actions, screenshot capture, and one-time
Power setup required for unattended full-access operation.
