---
version: alpha
name: Kiss Physical
description: Material-lit components and shared instrument mechanics.
colors:
  source: caller-supplied colors and materials
  pianoSidewallMix: "#000000"
  pianoSidewallMixAmount: 0.30
typography:
  source: caller widgets and Flutter Theme.textTheme
spacing:
  pianoKeyGap: 1
  pianoLedge: 6
  pianoBackLip: 4
rounded:
  pianoKeys: 0
components:
  pianoKeys:
    height: 72
    keyDepth: 6
    flex: 1
    roughness: 0.68
    bevel: 1.5
    relief: 1
    elevation: 1
---

# Physical component contract

Colors, labels, actions and musical meaning belong to the consuming app. Shared
geometry, material lighting, gesture mechanics and accessibility belong here.
Use existing surfaces and their shared world light for bevels and cast shadows.
Do not replace them with fixed shadow decorations in product screens.

## Instrument keys

`PhysicalPianoKeys` lays out any nonempty list of `PhysicalPianoKey` widgets.
Each key has a positive integer `flex`; gaps are removed before the remaining
width is divided. Key height, depth, gap, ledge, lip, materials and safe-area
padding are configurable. Defaults live in `PhysicalPianoDefaults`.

A key pivots around its rear edge. The front sinks into its sidewall and returns
on the material spring. The surface shader and hinge use the same animation;
labels move with the face and the hit target stays fixed. Each key is independent
and accepts pointer, keyboard and accessibility activation through
`PhysicalPressable`. Reduce Motion changes depth immediately without springing.
This is a bank of action keys, not a synthesizer or a chromatic keyboard layout.

Preview reusable changes in `example/lib/stories/inputs.dart`, including
unequal flex values and disabled keys. Test width allocation, the fixed hinge,
front travel, independent interaction, cancellation, keyboard and reduced motion
before consuming the component in a product app.

## Text input

`PhysicalTextField` forwards keyboard correction, suggestions, smart punctuation,
autofill and personalised learning controls. Code/token fields disable these
features and can use caller-supplied formatters; formatting belongs to the app.
The input showcase includes an invitation-code example.
