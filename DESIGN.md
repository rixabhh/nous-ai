---
name: Nous Astryx
description: A calm Android workspace for bounded, understandable AI action.
colors:
  action-blue: "#0171E3"
  action-blue-pressed: "#0064E0"
  dark-body: "#0D0D0F"
  dark-surface: "#16161A"
  dark-interactive: "#1E1E24"
  dark-border: "#2A2A32"
  dark-text-primary: "#F4F4F5"
  dark-text-secondary: "#B0B5BB"
  light-body: "#F1F4F7"
  light-surface: "#FFFFFF"
  light-interactive: "#E7EDF2"
  light-border: "#D8E0E7"
  light-text-primary: "#0A1317"
  light-text-secondary: "#445564"
  success: "#0D8626"
  warning: "#F2C00B"
  error: "#F5394F"
typography:
  display:
    fontFamily: "system-ui, sans-serif"
    fontSize: "42px"
    fontWeight: 600
    lineHeight: 1.143
    letterSpacing: "-1px"
  headline:
    fontFamily: "system-ui, sans-serif"
    fontSize: "20px"
    fontWeight: 600
    lineHeight: 1.4
    letterSpacing: "-0.25px"
  body:
    fontFamily: "system-ui, sans-serif"
    fontSize: "14px"
    fontWeight: 400
    lineHeight: 1.429
  label:
    fontFamily: "system-ui, sans-serif"
    fontSize: "14px"
    fontWeight: 600
    lineHeight: 1.429
rounded:
  inner: "4px"
  element: "8px"
  container: "12px"
  page: "28px"
  full: "9999px"
spacing:
  half: "2px"
  xs: "4px"
  sm: "8px"
  md: "12px"
  lg: "16px"
  xl: "24px"
  2xl: "32px"
  3xl: "48px"
components:
  button-primary:
    backgroundColor: "{colors.action-blue}"
    textColor: "{colors.light-surface}"
    rounded: "{rounded.element}"
    padding: "12px 16px"
    height: "48px"
  button-secondary:
    backgroundColor: "{colors.dark-interactive}"
    textColor: "{colors.dark-text-primary}"
    rounded: "{rounded.element}"
    padding: "12px 16px"
    height: "48px"
  surface:
    backgroundColor: "{colors.dark-surface}"
    textColor: "{colors.dark-text-primary}"
    rounded: "{rounded.container}"
    padding: "16px"
  input:
    backgroundColor: "{colors.dark-interactive}"
    textColor: "{colors.dark-text-primary}"
    rounded: "{rounded.element}"
    padding: "14px"
    height: "48px"
---

# Design System: Nous Astryx

## Overview

**Creative North Star: "The Deterministic Path"**

Nous presents AI work as a calm route from private intent to visible, bounded action. The interface should feel like a mature Android productivity tool: direct, quiet, and trustworthy, with technical depth available only when it helps a decision.

The visual hierarchy is meaning-led. One primary action owns each state, status is expressed with words and icons as well as color, and evidence follows the action instead of competing with it. Astryx is the visual authority; inherited glass, glow, demo-console, and drawer-led patterns are not.

**Key Characteristics:**

- Flat tonal surfaces with precise borders
- Restrained blue used for decisions and active state
- Plain-language labels with progressive disclosure
- Responsive phone and tablet workspaces
- Minimum 48 dp interactive targets

## Colors

The palette pairs near-neutral work surfaces with a single crisp action blue and semantic colors reserved for actual status.

### Primary

- **Action Blue:** Primary actions, focus, selected navigation, and meaningful links.

### Neutral

- **Deep Workbench:** The dark body anchors the interface without becoming pure black.
- **Raised Work Surface:** Dark and light surfaces separate content through tone and border rather than decoration.
- **Primary Ink:** High-contrast text for decisions, titles, and completed output.
- **Secondary Ink:** Supporting copy, metadata, and non-primary navigation.

### Named Rules

**The One Decision Rule.** Blue identifies the action or selection that matters now; it is not decorative fill.

**The Semantic Status Rule.** Success, warning, and error colors appear only with a matching icon and plain-language state.

## Typography

**Display Font:** Android system sans serif
**Body Font:** Android system sans serif
**Label/Mono Font:** Platform monospace, only for literal code or raw diagnostic data

**Character:** Native, compact, and readable. The hierarchy relies on weight and spacing rather than ornamental type.

### Hierarchy

- **Display** (semibold): Rare identity and first-run moments.
- **Headline** (semibold): Page and section orientation.
- **Title** (semibold): Surface and row titles.
- **Body** (regular): Explanations, responses, and settings descriptions.
- **Label** (semibold): Buttons, navigation, statuses, and compact metadata.

### Named Rules

**The Human First Rule.** User outcomes use body type; monospace and raw identifiers stay inside explicitly opened technical details.

## Layout

Screens use a 4 dp base rhythm, 16 dp default surface padding, and generous 24–32 dp separation between major groups. Content stays centered and width-constrained on tablets instead of stretching edge to edge. Phones use a persistent bottom navigation bar; expanded layouts use a labeled navigation rail. Layouts must survive 200% text scaling without hiding primary actions.

Home is command-first. Skills organizes reusable outcomes, Activity owns conversations and execution evidence, and Settings groups user tasks before optional advanced controls. A capability appears in one primary location and is linked rather than duplicated.

## Elevation & Depth

The system is flat by default. Body, surface, and interactive tones plus one-pixel semantic borders establish hierarchy. Low ambient shadow is reserved for transient or intentionally lifted elements; normal cards, navigation, and content blocks remain shadowless.

### Named Rules

**The Flat by Default Rule.** If tone and border can explain hierarchy, do not add a shadow, glow, blur, or gradient.

## Shapes

Controls use gently rounded 8 dp corners, content containers use 12 dp corners, and modal page transitions may use 28 dp top corners. Pills are reserved for short statuses, filters, and compact selections. Nested rounded cards are avoided when spacing or a divider can express the same relationship.

## Components

### Buttons

- **Shape:** Gently rounded (8 dp) with a minimum 48 dp touch target.
- **Primary:** Solid action blue with high-contrast text; one primary button per decision state.
- **Secondary / Ghost:** Tonal or text treatments for reversible and lower-priority actions.
- **Focus / Disabled:** Use platform focus behavior and semantic disabled tokens; never rely on opacity alone to explain status.

### Chips

- **Style:** Compact tonal surface with a border and 48 dp interaction envelope.
- **State:** Selected chips use muted action blue plus readable text, not a bright decorative fill.

### Cards / Containers

- **Corner Style:** Soft container radius (12 dp).
- **Background:** Semantic surface or interactive tone.
- **Shadow Strategy:** Flat at rest.
- **Border:** One-pixel semantic border where separation is needed.
- **Internal Padding:** 16 dp by default.

### Inputs / Fields

- **Style:** Filled interactive tone, 8 dp radius, and at least 48 dp height.
- **Focus:** Two-pixel action-blue border.
- **Error / Disabled:** Semantic error border or disabled text with a written explanation.

### Navigation

Navigation uses always-visible labels. Phones show four durable destinations in a bottom bar; tablets use a labeled rail. Selection is tonal and stable, never a floating decorative capsule.

### Status and Approval

Status pills pair icon, label, and semantic color. Consequential actions use a scoped confirmation sheet that states the action, target, and effect before approval. Emergency stop remains directly reachable while work is active.

## Do's and Don'ts

### Do:

- **Do** lead each screen with the user outcome and current readiness.
- **Do** reuse semantic Astryx tokens and shared components.
- **Do** keep controls at least 48 dp and support system text scaling.
- **Do** reveal diagnostics and raw data only after an explicit user action.
- **Do** use empty states to explain one useful next step.

### Don't:

- **Don't** use glassmorphism, ambient glow, decorative gradients, sparkles, or pulsing chrome.
- **Don't** duplicate setup actions or capability entry points on the same journey.
- **Don't** present simulated progress, readiness, speed, or compatibility as measured truth.
- **Don't** expose tool identifiers, JSON, model jargon, or infrastructure terms in the primary path.
- **Don't** use tiny icon-only controls, Unicode glyphs as icons, or color as the only status signal.
