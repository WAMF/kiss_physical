# kiss_physical

A physically lit UI kit for Flutter. Cards, buttons, sliders and panels are
solid bodies made of real materials: wood, stone, marble, metal, plastic and
glass, with bevels, highlights and cast shadows. They are drawn by fragment
shaders and lit by one light that stays put in the world while the device
turns beneath it.

**[Try the live demo](https://wamf.github.io/kiss_physical/)** — move the
pointer, or drag a finger, to carry the light. In an installed app the light
follows the tilt of the device instead.

![Showpiece materials: a slate wall in the rain, a burning log, weathered copper, a ruin in the dew, a neon tube and tinted glass](https://raw.githubusercontent.com/WAMF/kiss_physical/main/screenshots/showpieces.jpg)

- **One light.** A `WorldLight` at the root follows the device's tilt and,
  optionally, the sun and moon through the day. Every surface below reads it.
- **Materials.** A `PhysicalMaterial` is a finish (satin, gloss, bead, well,
  glass) over a substance (twelve woods, five marbles, four stones, six
  metals, plastic). Wear ages, scratches and dents it; dew, rain, flame and
  neon play over it.
- **Components made of them.** Buttons, cards, panels, a slider and a
  progress bar can each be made of any material and keep their own colour.
- **Depth layers.** A pegboard background lies beneath the content and a
  parallax layer floats above it, so tilting the device shows real depth.
- **Cheap to run.** Each body is one analytic shader pass in its own layer.
  A change of light repaints that layer and never rebuilds a widget; a
  device left still costs no frames.

Runs on iOS, Android, macOS and the web (CanvasKit or Skwasm). Until the
shaders load, and wherever they cannot, bodies paint as flat shapes in their
own colour.

## Install

```yaml
dependencies:
  kiss_physical: ^0.1.0
```

The shaders ship inside the package and are bundled with your app
automatically; there is nothing to declare in your own `pubspec.yaml`.

## Set up

Compile the shaders before the first frame and hang a light over the app:

```dart
import 'package:flutter/material.dart';
import 'package:kiss_physical/kiss_physical.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PhysicalShader.precache();
  runApp(const WorldLight(child: MyApp()));
}
```

`precache` compiles the programs nearly every app uses. Each texture
family (wood, metal, plastic, stone, marble) and the effects have
programs of their own, compiled the first time a body needs one; until
then that body paints flat in its own colour. To avoid that moment for
materials you show at launch, name them:

```dart
await PhysicalShader.precacheFor([
  PhysicalMaterial.satin.withTexture(PhysicalTexture.stainlessSteel),
]);
```

`WorldLight` samples the gyroscope and accelerometer at a modest rate, only
on handheld devices, only while the app is in the foreground, and not at all
when the user asked for reduced motion. On desktop and web, where there is
no tilt to follow, the light rests above the top-left of the screen; use
`PointerLight` there to carry it with the mouse or a dragged finger:

```dart
runApp(const PointerLight(child: MyApp()));
```

With reduced motion the light rests, and flames, rain and neon
flicker hold still.

If a program cannot be compiled on a device, the bodies it draws stay flat
and `PhysicalShader.hasFailed` turns true, so an app can fall back to a
plainer look.

Without any light above them, surfaces use that same resting light
(`PhysicalLight.still`), so widget tests and previews need no set-up.

The ready-made components (`PhysicalCard`, `PhysicalPanel` and friends) need
no set-up either. Where an app uses
[`kiss_layout`](https://pub.dev/packages/kiss_layout) and
[`kiss_color`](https://pub.dev/packages/kiss_color), they take their corner
radius from the nearest `Layout` and their colour from the nearest
`SemanticColors`. Without those they use the standard layout and the
surface colour of the theme.

## Surfaces

`PhysicalSurface` is the lit body behind any content.

```dart
PhysicalSurface(
  color: const Color(0xFF3B393E),
  material: PhysicalMaterial.satin,
  borderRadius: BorderRadius.circular(20),
  child: const Padding(
    padding: EdgeInsets.all(16),
    child: Text('A moulded slab'),
  ),
)
```

Use `PhysicalSurface.stadium` as the radius for a pill or a disc, and
`PhysicalPressable` for a surface that sinks under the finger:

```dart
PhysicalPressable(
  onTap: save,
  color: accent,
  semanticLabel: 'Save',
  child: const Center(child: Text('Save')),
)
```

`PhysicalGlass` lays a clear lens over a photograph, and `PhysicalLens`
refracts whatever is beneath it at the rim.

## Materials

A material is built in layers: a finish, what the body is made of, what has
happened to it, and what is happening to it now.

### Finish

Start from a preset, which gives the body its shape and how it catches the
light:

| Preset | Suited to |
|---|---|
| `satin` | Cards and panels |
| `matte` | Flat, flush slabs |
| `gloss` | Pills and buttons |
| `bead` | Discs, spheres, slider thumbs |
| `glass` | Glass over photographs |
| `well` | Tracks and recessed boxes |
| `socket` | Unselected chips |
| `peg` | Pegboard sockets |
| `panel`, `floatingPanel` | Panels flush with, or raised above, a background |

### Substance

![Walnut, oak, zebrano, Carrara marble, Nero Marquina marble, granite, brass and stainless steel](https://raw.githubusercontent.com/WAMF/kiss_physical/main/screenshots/textures.jpg)

`withTexture` says what the body is made of:

| Family | Textures |
|---|---|
| Woods | `walnut`, `oak`, `smokedOak`, `mahogany`, `teak`, `rosewood`, `macassarEbony`, `maple`, `ash`, `cherry`, `wenge`, `zebrano` |
| Marbles | `carrara`, `calacattaGold`, `neroMarquina`, `verdeAlpi`, `emperador` |
| Stones | `travertine`, `granite`, `slate`, `concrete` |
| Metals | `brass`, `bronze`, `copper`, `stainlessSteel`, `blackenedSteel`, `polishedNickel` |
| Plastic | `plastic` |

```dart
final brushed = PhysicalMaterial.satin
    .withTexture(PhysicalTexture.stainlessSteel);
```

A texture comes in its natural colour. `tinted` gives it another, keeping
its grain, veins or flecks as dark against the new colour as they
naturally are; `scaled` and `faded` change how large and how strong the
figure is.

### Wear

A texture can be aged, scratched and dented, or all three at once with
`imperfect`. Metal dulls and blooms with patina as it ages; wood and stone
mellow and stain.

```dart
final weathered = PhysicalMaterial.satin
    .withTexture(PhysicalTexture.copper.aged(0.8).scratched(amount: 0.4));
```

### Dew, glass and effects

```dart
final dewy = PhysicalMaterial.satin
    .withTexture(PhysicalTexture.granite.imperfect(0.7))
    .withDecals(const PhysicalDecals(dew: 0.4));

final burning = PhysicalMaterial.gloss
    .withTexture(PhysicalTexture.walnut)
    .withEffect(const PhysicalEffect.flame());

final pane = PhysicalMaterial.gloss
    .withVessel(const PhysicalVessel.glass());
```

The effects are rain, flame and neon. Rain runs and flames rise by real
gravity as the device is tilted, and water beads or soaks in according to
how rough the finish is.

## Light

```dart
WorldLight(
  sky: sky, // a ValueListenable<SkyLight>, optional
  child: app,
)
```

`SkyLight.at(DateTime.now(), latitude: latitude)` gives where the sun or moon stands and the
colour of its light: warm and low at dusk, cool and dim by moonlight. Leave
`sky` out for a white light straight overhead. The kit reads no location:
pass your own latitude, or `SkyLight.latitudeForCountry` for a typical one
in the right hemisphere.

To place the light yourself, in a storybook or a screenshot test, use
`PhysicalLight.fixed` in place of `WorldLight`:

```dart
PhysicalLight.fixed(
  direction: const Offset(-0.25, -0.45),
  child: child,
)
```

The direction is the screen-plane part of the unit vector pointing at the
light: `Offset.zero` is straight above the screen, negative y is beyond its
top edge and negative x beyond its left edge.

## Depth layers

```dart
PhysicalPegboard(
  color: background,
  scrollsWithContent: true,
  depth: 28,
  child: Stack(
    children: [
      content,
      Align(
        alignment: Alignment.bottomCenter,
        child: PhysicalParallaxLayer(child: navigationMenu),
      ),
    ],
  ),
)
```

The pegboard's sockets lie `depth` pixels beneath the content and slide with
its scrolling; the parallax layer floats above it. As the device tilts the
two shift in opposite directions.

## Controls and panels

![The same slider, progress bar and buttons three times: in plastic, in brass on oak, and in steel on marble](https://raw.githubusercontent.com/WAMF/kiss_physical/main/screenshots/controls.jpg)

| Widget | What it is |
|---|---|
| `PhysicalPillButton` | A Material button drawn as a glossy pill |
| `physicalButtonStyle` | The same look for any `FilledButton`, `TextButton` or `ElevatedButton`, as a `ButtonStyle` or theme |
| `PhysicalIconButton` | A round bead carrying an icon, with a tooltip and a label for screen readers |
| `PhysicalPianoKeys` | Adjoining hinged keys, each with its own flex and material |
| `PhysicalSlider` | A progress bar with a bead to drag along it |
| `PhysicalSwitch` | A bead that slides across a recessed track, on or off |
| `PhysicalSegmentedControl` | A thumb that slides between choices along a track, tapped, dragged or thrown |
| `PhysicalTextField` | A recessed text field with controls for autocorrect, suggestions, smart punctuation, autofill and keyboard learning. See the invite code example in [the input showcase](example/lib/stories/inputs.dart). |
| `PhysicalSpinner` | A bead running round a dish while something is happening |
| `PhysicalProgressBar` | A glossy bar filling a recessed track |
| `PhysicalCard`, `PhysicalCard.pill`, `PhysicalCard.disc` | A body that clips its content: slab, pill or disc |
| `PhysicalPanel`, `PhysicalPanel.bottom` | A panel, flat or raised, free-standing or docked to the bottom edge |
| `PhysicalDotGrid` | Hundreds of beads and sockets in one shader pass |

```dart
PhysicalSlider(
  value: volume,
  onChanged: setVolume,
  semanticLabel: 'Volume',
  barColor: accent,
  trackColor: Colors.white24,
  thumbColor: Colors.white,
)

PhysicalIconButton(
  icon: const Icon(Icons.add),
  diameter: 48,
  tooltip: 'Add',
  onPressed: add,
)
```

Every component takes its content as `child` and its colour as `color`.
Buttons take `onPressed`; `PhysicalPressable`, a surface that can be tapped,
takes `onTap`. A button or slider with no callback is frosted over and
inert.

### What a component is made of

Buttons and cards take a `material`, and a panel, whose finish is its
own, takes a `texture`. Each keeps its own colour whatever it is made of:
the texture is tinted to the component's colour. The slider and the
progress bar take a material for each part.

```dart
PhysicalCard(
  color: slate,
  material: PhysicalMaterial.satin.withTexture(PhysicalTexture.oak),
  child: content,
)

PhysicalSlider(
  value: volume,
  onChanged: setVolume,
  semanticLabel: 'Volume',
  barColor: accent,
  trackColor: slate,
  thumbColor: Colors.white,
  thumbMaterial: PhysicalMaterial.bead.withTexture(PhysicalTexture.brass),
  trackMaterial: PhysicalMaterial.well.withTexture(PhysicalTexture.oak),
)
```

A texture is pinned to the centre of its body. On a body that grows from
one side, pin it there with `PhysicalSurface.textureAlignment` and the
grain stays put while more of it is uncovered, as it does on the bar of a
progress bar.

### Keyboard

Pressable surfaces, buttons, switches, the slider and the segmented
control can be reached with Tab and show a ring while they have keyboard
focus. Enter and Space press a button or flip a switch; the arrow keys move
the slider a step and the segmented control a choice.


### Hinged instrument keys

```dart
PhysicalPianoKeys(
  color: const Color(0xFFDEDEDA),
  keys: [
    PhysicalPianoKey(flex: 44, color: Colors.orange, onTap: record,
      child: const Center(child: Text('REC / PLAY'))),
    PhysicalPianoKey(flex: 34, color: Colors.white, onTap: stop,
      child: const Center(child: Text('STOP'))),
    PhysicalPianoKey(flex: 22, color: Colors.white, onTap: clear,
      child: const Center(child: Text('CLEAR'))),
  ],
)
```

Each key pivots at its rear edge and sinks into its sidewall. Its surface,
label and light-reactive shadow share the material's press spring. The bank
accepts any positive flex per key, plus configurable height, depth, gap, ledge,
materials and padding. Keys are pressed from the keyboard and by screen
readers as any pressable is, and with reduced motion they move without a
spring.

### Theme

To give every Material button in an app the physical look, set the style
in its theme:

```dart
MaterialApp(
  theme: ThemeData(
    filledButtonTheme: FilledButtonThemeData(
      style: physicalButtonStyle(
        color: accent,
        foregroundColor: Colors.white,
      ),
    ),
  ),
)
```

## Gestures

Each of these settles on a spring and gives a little where it cannot go.

| Widget | What it is |
|---|---|
| `PhysicalSheet` | A sheet dragged or thrown down out of the way |
| `PhysicalSwipeRow` | A row that slides aside to show the actions behind it |
| `PhysicalPager` | Pages thrown from one to the next, built only while in view |

```dart
PhysicalSwipeRow(
  endActions: [deleteAction],
  child: PhysicalCard(color: slate, child: row),
)
```

How a body springs and taps the hand follows from what it is made of
(`PhysicalFeel`): plastic bounces, stone settles. `PhysicalHaptics` turns
the taps off. `SpringController` and `PhysicalMotion` are there for
gestures of your own.

## Storybook

[`example/`](example) is a Widgetbook,
[hosted here](https://wamf.github.io/kiss_physical/), with every component, a
gallery of the materials, a playground with a knob for each material
parameter, a "Made of" knob on every control, card and panel, and controls
for the light: its position, the hour of the day, and whether it follows
the device.

```bash
cd example
dart run build_runner build --delete-conflicting-outputs
flutter run
```

## Testing your app

Widgets from the kit need no set-up in widget tests: with no light and no
compiled programs, bodies paint flat in their own colour. To have them
shaded, for golden images say, compile the programs first:

```dart
await tester.runAsync(PhysicalShader.precacheAll);
```

The kit's own golden images are recorded on macOS. Other platforms round
the noise behind textures differently, so expect to record yours on the
platform that checks them.

## Performance notes

- Give long lists of small lit shapes to one `PhysicalDotGrid` rather than
  one `PhysicalSurface` each.
- Set `isFaceCovered` on a `PhysicalSurface` whose child hides its whole
  face, such as a photograph, so only the shadow is drawn.
- Animated materials (rain, flame) repaint every frame while on
  screen; plain ones rest until the light moves.
- A body only makes what it shows: a plain card carries no rain or
  flame machinery, and no baked layers.
