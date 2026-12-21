import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:kiss_physical/src/material/physical_material.dart';
import 'package:kiss_physical/src/motion/physical_feel.dart';
import 'package:kiss_physical/src/surface/physical_pressable.dart';
import 'package:kiss_physical/src/surface/physical_surface.dart';

/// Shared dimensions and finishes of a bank of hinged instrument keys.
abstract final class PhysicalPianoDefaults {
  /// Default key height in logical pixels.
  static const height = 72.0;

  /// Default front-edge travel in logical pixels.
  static const depth = 6.0;

  /// Default divider width between adjacent keys.
  static const gap = 1.0;

  /// Default ledge height below the keys.
  static const ledge = 6.0;

  /// Default lip height behind the hinge.
  static const backLip = 4.0;

  /// Moulded finish of the moving key face.
  static const face = PhysicalMaterial(
    roughness: 0.68,
    bevel: 1.5,
    crown: 0.006,
    elevation: 1,
  );

  /// Moulded finish of the ledge and key sidewalls.
  static const body = PhysicalMaterial(
    roughness: 0.72,
    bevel: 1,
    crown: 0,
    elevation: 0,
  );
}

/// Adjoining piano/tape-recorder keys on one lit ledge. Each [PhysicalPianoKey]
/// supplies its own [PhysicalPianoKey.flex]; there is no fixed key count or
/// equal-width requirement. The caller owns actions and labels.
class PhysicalPianoKeys extends StatelessWidget {
  /// Creates a bank of independently hinged, flex-sized keys.
  const PhysicalPianoKeys({
    required this.keys,
    required this.color,
    this.height = PhysicalPianoDefaults.height,
    this.gap = PhysicalPianoDefaults.gap,
    this.ledge = PhysicalPianoDefaults.ledge,
    this.backLip = PhysicalPianoDefaults.backLip,
    this.padding = EdgeInsets.zero,
    this.material = PhysicalPianoDefaults.body,
    super.key,
  })  : assert(keys.length > 0, 'Provide at least one key.'),
        assert(height > 0, 'Key height must be positive.'),
        assert(gap >= 0, 'Divider width cannot be negative.'),
        assert(ledge >= 0, 'Ledge height cannot be negative.'),
        assert(backLip >= 0, 'Lip height cannot be negative.');

  /// Keys in visual order, each supplying its own flex.
  final List<PhysicalPianoKey> keys;

  /// Base colour of this surface.
  final Color color;

  /// Key height, excluding the ledge, lip and padding.
  final double height;

  /// Divider width between neighbouring keys.
  final double gap;

  /// Height of the exposed ledge below the keys.
  final double ledge;

  /// Height of the lip behind the key hinges.
  final double backLip;

  /// May include system safe-area insets supplied by a product app.
  final EdgeInsetsGeometry padding;

  /// Physical finish of the primary surface.
  final PhysicalMaterial material;

  @override
  Widget build(BuildContext context) => PhysicalSurface(
        color: color,
        material: material,
        child: Padding(
          padding: padding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: backLip),
              SizedBox(
                height: height,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var index = 0; index < keys.length; index++) ...[
                      if (index > 0) SizedBox(width: gap),
                      Expanded(flex: keys[index].flex, child: keys[index]),
                    ],
                  ],
                ),
              ),
              SizedBox(height: ledge),
            ],
          ),
        ),
      );
}

/// A key that pivots at its rear (top) edge. Its front travels into its lit
/// sidewall, then springs back with its material's feel. The face, label and
/// shader shadow share the same press animation. Hit testing stays on the
/// resting footprint so a held key cannot move away from the finger.
class PhysicalPianoKey extends StatelessWidget {
  /// Creates a hinged action key; a null callback disables it.
  const PhysicalPianoKey({
    required this.onTap,
    required this.color,
    required this.child,
    this.flex = 1,
    this.depth = PhysicalPianoDefaults.depth,
    this.material = PhysicalPianoDefaults.face,
    this.sideMaterial = PhysicalPianoDefaults.body,
    this.semanticLabel,
    this.feel,
    this.focusNode,
    this.autofocus = false,
    super.key,
  })  : assert(flex > 0, 'Key flex must be positive.'),
        assert(depth >= 0, 'Key travel cannot be negative.');

  /// Action invoked on activation; null disables the key.
  final VoidCallback? onTap;

  /// Base colour of this surface.
  final Color color;

  /// Content that moves with the key face.
  final Widget child;

  /// Relative width within a PhysicalPianoKeys bank.
  final int flex;

  /// Requested front-edge travel, limited to a third of key height.
  final double depth;

  /// Physical finish of the primary surface.
  final PhysicalMaterial material;

  /// Physical finish of the exposed key sidewall.
  final PhysicalMaterial sideMaterial;

  /// Accessible name of the key.
  final String? semanticLabel;

  /// Optional spring response overriding the material default.
  final PhysicalFeel? feel;

  /// Optional externally managed keyboard focus node.
  final FocusNode? focusNode;

  /// Whether this key requests initial keyboard focus.
  final bool autofocus;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final height = constraints.hasBoundedHeight
              ? constraints.maxHeight
              : PhysicalPianoDefaults.height;
          final travel = math.min(depth, height / 3);
          final faceHeight = height - travel;
          return SizedBox(
            height: height,
            child: PhysicalSurface(
              color: Color.lerp(color, Colors.black, 0.30)!,
              material: sideMaterial,
              child: Padding(
                padding: EdgeInsets.only(bottom: travel),
                child: PhysicalPressable(
                  onTap: onTap,
                  color: color,
                  material: material,
                  borderRadius: BorderRadius.zero,
                  semanticLabel: semanticLabel,
                  feel: feel,
                  focusNode: focusNode,
                  autofocus: autofocus,
                  surfaceBuilder: (context, press, face) => AnimatedBuilder(
                    animation: press,
                    child: face,
                    builder: (context, child) {
                      // An orthographic side-view projects downward depth onto Y.
                      // Rotate about the rear hinge: that edge remains fixed and
                      // the front sinks. No scaling of X or adjacent key widths.
                      const projection = 0.8;
                      final angle = faceHeight <= 0
                          ? 0.0
                          : math.asin(
                                (travel / (faceHeight * projection))
                                    .clamp(0.0, 0.5),
                              ) *
                              press.value.clamp(-0.15, 1.0);
                      final transform = Matrix4.identity()
                        ..setEntry(1, 2, projection)
                        ..multiply(Matrix4.rotationX(angle));
                      return Transform(
                        alignment: Alignment.topCenter,
                        transform: transform,
                        transformHitTests: false,
                        child: child,
                      );
                    },
                  ),
                  child: child,
                ),
              ),
            ),
          );
        },
      );
}
