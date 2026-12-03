# Nous identity

Status: engineering candidate for Phase 1  
Canonical source: `assets/brand/nous-mark.svg`

## Meaning

The Nous mark is two authored paths meeting at a visible gate. The first path
turns private intent into a structured route; the break represents explicit
human approval; the second path carries approved work to a bounded action. The
unequal paths are deliberate: Nous assists and executes, but the user retains
the deciding handoff.

This is not a letterform. It must never be described or reconstructed as an
`N`, sparkle, brain, robot, chat bubble, orbit, knot, or generic AI glyph.

## Construction

- Canvas: 108 by 108 units.
- Background: `#0D0D0F` with a 24-unit corner radius for full-icon artwork.
- Foreground: `#FFFFFF`.
- Stroke: 9.75 units with round caps and joins.
- Path one: `M30.25 77.75V32.5H52.75V55H61.5`.
- Path two: `M72.5 55H79.5V77.75H57V68`.
- The 11-unit center gap is part of the mark and must remain open.

Use the transparent foreground for adaptive and monochrome icon masks. Use the
dark full icon where the platform does not supply a container. At 16 and 24 px,
preserve the silhouette and do not add a border, wordmark, effects, or internal
detail.

## Asset production

`tool/generate_brand_assets.dart` renders the same canonical geometry into the
existing Android, Apple, macOS, and web PNG slots without adding a build-time
dependency. Run:

```powershell
D:\PROJECTS\_toolchains\flutter-6b182d2\bin\dart.bat run tool/generate_brand_assets.dart
```

The Flutter painter and Android vector resources reproduce the same two paths.
The 24-unit notification resource is an optically reduced version of the same
silhouette.

## Provenance and exclusions

The geometry was authored for Nous on a numeric grid and is stored in source;
generated image output was not traced or shipped. Earlier explorations were
discarded rather than reused:

- the inherited single `N` path was too generic and did not express the product;
- plant, check, arrow, aperture, and square-spiral directions read as stock art;
- a stepped path with a detached square was rejected after an internet screen
  surfaced a materially close startup mark;
- the final geometry removes the detached square, changes both route structure
  and terminals, and makes the approval gate part of an asymmetric handoff.

## Clearance boundary

A preliminary internet and design search was performed for the geometry and
for broad classes such as stepped paths, interlocking routes, circuit marks,
and approval gates. It found common adjacent motifs but no exact match to this
construction. That is an engineering screen, not legal clearance.

Before public launch or trademark filing, the owner must commission a proper
clearance search across relevant jurisdictions, trademark classes, common-law
use, and design-code records. Do not state that the mark is unique, cleared,
registered, or legally safe until qualified counsel confirms it.

