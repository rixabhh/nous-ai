---
version: 1
slug: "lib-features-chat-ui-home-shell-dart"
primary_target: "lib/features/chat/ui/home_shell.dart"
related_targets: ["lib/app/app.dart","lib/app/router.dart"]
---

# Nous application shell

## Scope and mode

Operate. This brief governs the native application shell and the Home, Skills, Activity, and Settings top-level work areas on Android phones and tablets.

## Audience, job, and success

The user wants to issue or review an agent command, understand device and service readiness, inspect prior work, or configure a capability. Success is reaching the relevant task in one navigation action, seeing truthful state before acting, and retaining an immediate route to stop autonomous execution.

## Content and constraints

Use the product’s real state and existing features. The shell must preserve deep routes and system Back, adapt from a Material navigation bar to a labeled navigation rail, honor safe areas, font scaling, reduced motion, 48 dp targets, and low-RAM performance. The inherited glassmorphism, drawer-first information architecture, decorative glow, fake readiness, and nested-card density are explicitly out of scope.

## Direction contract

**THESIS:** Nous is a calm command surface that makes capability and consequence visible before action. It refuses the category-default chat window with hidden setup and a drawer full of features; the shell leads with readiness, a direct command, and legible evidence.

**OWN-WORLD:** Restrained Astryx dark neutrals use the PRD canvas, surface, interaction, and hairline roles, with the Astryx blue action accent and semantic emerald, amber, and crimson states. Material 3 supplies native controls and navigation. Compact type, 4/8 dp rhythm, concentric 4/8/12/28 radii, flat tonal surfaces, and a minimal line mark replace blur, glow, gradient text, and ornamental motion.

**STORY:** The user first learns whether Nous can act safely, then starts a command or resolves the one setup item blocking it. Skills turn repeated work into replayable automations; Activity makes conversations and execution traces auditable; Settings progressively discloses hardware, providers, integrations, privacy, and advanced controls.

**FIRST VIEWPORT:** On compact screens, a quiet identity row and four-destination bottom navigation frame Home. A generous greeting and “What should Nous do?” lead into one wide command canvas in the upper half; execution mode is a compact control inside that canvas instead of a page-wide segmented strip. Readiness and recent activity follow in the reading flow, while Emergency stop replaces the normal primary action whenever work is active. Activity owns conversation history and trace inspection as a separate workspace, never the Home scaffold. On expanded screens, a labeled left rail anchors the same destinations, the Home content column caps at a readable width, and Activity may add a budgeted history pane without moving the command canvas back into chat.

**FORM:** seed: none (pinned). The user pinned the world and replacement scope with “completely based on Asterix design system, completely like that” and “revamp it completely,” while `project_nous_prd.md` pins the Astryx token language and four-tab command-center experience.

**FINISH:** unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance

## Memorable interaction

Readiness resolves in place: selecting a blocked service reveals one clear next action without leaving Home unless platform setup requires it. Status always combines icon, label, and explanation; motion is a short fade-through or instant change when reduced motion is enabled.

## Unresolved decisions

No production capability may be shown as healthy until it has a real probe. Dynamic color is deferred because the user pinned the Astryx palette. Phone verification will use an emulator if no physical phone is attached; the connected Galaxy Tab is the required expanded-device check.

## Explicit correction

On 2026-11-27 the user rejected the recolored inherited shell as “AI slop” and explicitly required repositioning and reorganizing the complete experience. The old hamburger drawer, top Chat/Agent/Local strip, oversized centered key empty state, bottom chat-first composition, and long undifferentiated settings menu are anti-references. Current Gemini and ChatGPT mobile products set the quality bar for hierarchy, restraint, composer clarity, and state organization; Astryx remains the binding component and token language, and Nous keeps its own four-workspace product structure.
