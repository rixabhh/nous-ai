# Development state

Updated: 2026-12-01
Repository: `rixabhh/nous-ai`  
Branch: `phase/01-foundation-ui`  
Base: `main` at `8457a7d`  
Phase: 1 — Foundation and four-tab command center  
Subphase: 1.8 — Skills and Activity workspaces
Previous subphase commit: `4c36d93`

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

## Current limitations and risks

- R8/resource shrinking are disabled and release uses debug signing.
- The debug APK still contains `arm64-v8a`, `armeabi-v7a`, and `x86_64` native
  libraries; ARM64-only filtering belongs to the low-RAM release subphase.
- Android app control and Power mode are deliberately labeled unavailable on
  Home until Phase 3 supplies real capability probes and setup flows.
- Skills intentionally shows truthful pre-compiler/community guidance until
  later phases implement real compiled and signed community routines.
- Settings and secondary routes still carry inherited dense-card hierarchy;
  Subphase 1.9 covers every reachable screen and state, not only the hub.
- Engineering similarity screening is not a substitute for formal trademark
  clearance before public launch; relevant classes, jurisdictions, design-code
  records, and common-law use still require qualified review.
- The tablet was no longer visible to ADB during the final brand rebuild, so the
  newly packaged launcher/splash assets still need a fresh physical-device
  install check; earlier shell and tablet evidence remains valid.
- Telegram polling works only while the Nous process is alive; the native/OEM
  survival relay remains Phase 4 work.
- Android cleartext traffic remains process-wide so user-configured LAN and
  Tailscale inference endpoints continue to work. Phase 2 must validate and
  clearly warn for non-HTTPS provider URLs.
- Direct `/Download/Nous` access may still be denied by Android scoped storage;
  the app workspace remains available until a scoped-storage bridge is built.
- Phone-gallery copies are deliberately preserved because Nous does not yet
  persist exact owned MediaStore URIs; saved-state detection is not reliable.
- The identity migration is an intentional clean break: legacy PocketStrike
  persistence and deep links are not migrated.
- `llama_flutter_android` still applies legacy Kotlin Gradle configuration and
  must be reassessed in Phase 2 before future Flutter enforcement changes.
- The physical tablet exposed a concrete local-inference blocker:
  `libllama_jni.so` cannot load because `libomp.so` is missing. Local AI is
  disabled until the Phase 2 native-inference repair supplies a compatible
  OpenMP runtime or removes that dependency.
- Physical-device evidence does not yet cover thermal throttling,
  Accessibility automation, OEM survival, or background execution.

## Next action

Complete Subphase 1.9: rebuild onboarding, Settings, and every reachable
secondary screen around nontechnical tasks and progressive disclosure so no
inherited dense-card screen remains as a visual exception.
