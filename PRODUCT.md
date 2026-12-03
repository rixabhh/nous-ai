# Product

<!-- impeccable:product-schema 1 -->

## Platform

android

## Users

Nous is for people who want to automate recurring work across apps on their own Android phone or tablet without depending on a desktop companion. It must remain usable on unrooted, resource-constrained devices with 3–4 GB of RAM while scaling to more capable hardware.

The primary audience is not expected to understand AI infrastructure or Android automation terminology. Their job is to describe an outcome locally or through a private Telegram bot, understand what Nous is about to do, approve sensitive actions, and inspect the result. Power users can still configure providers, local models, tools, memory, schedules, and community skills through progressive disclosure.

## Product Purpose

Nous is a local-first, hybrid Android AI agent and workstation. It combines deterministic Android capabilities, compiled reusable skills, optional local inference, and a cloud-provider cascade so users can automate cross-app work with fewer model calls and a clear safety boundary.

Success means a user can move from device setup to a useful command quickly, see whether the required services are ready, understand every consequential action, stop execution immediately, and revisit what happened without decoding raw logs.

## Positioning

Nous compiles successful exploratory agent runs into parameterized deterministic skills that can be replayed locally. Its distinguishing mechanism is “compile once, replay deterministically”: use the language model when reasoning is needed, then move repeated work to auditable Android primitives and reusable state graphs.

## Operating Context

Users operate Nous in two control planes: a native Android command center in the foreground and a private Telegram bot for remote commands. Work can involve Android intents, content providers, accessibility actions, optional Shizuku or loopback ADB capabilities, notifications, files, webhooks, MCP tools, local models, cloud providers, and scheduled tasks.

The local product is organized around four durable work areas: Home for commands and system readiness, Skills for compiled and community automations, Activity for conversation and execution evidence, and Settings for hardware, providers, integrations, privacy, and advanced controls.

## Capabilities and Constraints

- Flutter and Riverpod provide the local interface; Drift SQLite is the durable store; Android-native services and bridges provide platform capabilities.
- The app must not require root, a WebView runtime, a resident Python service, or a desktop companion.
- Local inference is optional and lazy-loaded. Cloud inference must remain usable when a local model does not fit or is unavailable.
- Model discovery must cover the models relevant to Nous workflows, explain each model's task fit in plain language, and show only artifacts that the measured device architecture, memory, storage, and runtime can actually support.
- Sensitive or destructive actions require explicit, scoped confirmation. Emergency stop must be immediately reachable while autonomous work is active.
- Telegram access is restricted to the configured chat identity, and secrets belong in platform-backed secure storage.
- The UI must be responsive across Android phones and tablets, honor system Back and insets, support system font scaling and reduced motion, and keep interactive targets at least 48 dp.
- Low-memory operation, battery impact, thermal behavior, startup time, and agent reliability figures in the PRD are engineering targets until release builds are benchmarked on representative hardware.
- Crowdsourced workflow sharing is opt-in and must pass on-device PII scrubbing, signing, version checks, and trust controls before execution.
- Android automation, background execution, community infrastructure, and hardware profiling remain phased capabilities; the interface must represent unavailable states truthfully rather than simulating readiness.

## Brand Commitments

The product name is Nous. Its two-route mark represents private intent crossing a visible human approval gate before becoming bounded action. The identity is minimal, grid-built, and free of letter, sparkle, brain, robot, orbit, aperture, and decorative mascot language. Preliminary similarity screening is required during engineering, and formal trademark clearance remains a pre-launch owner responsibility.

The native UI must be completely rebuilt around the Astryx design system direction supplied by the user; the previous glassmorphism and drawer-led interface is explicitly rejected and is not visual authority.

The voice is calm, direct, technically honest, and action-oriented. Labels describe the user outcome or current state; diagnostics remain available without dominating the primary workflow.

## Evidence on Hand

- `project_nous_prd.md` is the master product and engineering specification.
- `DEVELOPMENT_PLAN.md` defines the phased delivery, branch, commit, pull-request, and acceptance contract.
- The repository contains an existing Flutter implementation of chat, providers, local models, MCP, Telegram, memory, storage, schedules, and agent tooling. Existing behavior is implementation evidence, not approval of the inherited interface.
- The connected Samsung Galaxy Tab provides real-device Android validation for the current phase.
- No user-research study, production reliability dataset, verified performance benchmark, community adoption evidence, or commercial proof is currently present in the repository; future work must not present PRD targets as measured results.

## Product Principles

1. Show readiness before asking for trust: surface what is available, degraded, blocked, or still needs setup.
2. Prefer deterministic execution over repeated inference whenever a task can be made auditable and replayable.
3. Keep consequential actions explicit, scoped, reversible where possible, and easy to stop.
4. Make the common path calm, plain-language, and immediate; reveal technical names and power-user diagnostics only when they help a decision.
5. Spend memory, battery, bandwidth, and model tokens as deliberately as user attention.

## Accessibility & Inclusion

Nous must meet Android platform conventions for navigation, system Back, edge-to-edge insets, font scaling, reduced motion, semantic labels, non-color status cues, and 48 dp minimum touch targets. The information architecture and copy must remain understandable to users who do not know model, provider, or Android automation terminology.
