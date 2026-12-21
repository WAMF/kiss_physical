import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiss_physical/kiss_physical.dart';

Widget harness({
  bool reduced = false,
  VoidCallback? first,
  VoidCallback? second,
}) =>
    PhysicalLight.fixed(
      child: MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: Scaffold(
            body: Center(
              child: SizedBox(
                width: 402,
                child: PhysicalPianoKeys(
                  color: Colors.grey,
                  keys: [
                    PhysicalPianoKey(
                      key: const ValueKey('a'),
                      flex: 3,
                      onTap: first,
                      color: Colors.white,
                      child: const Center(child: Text('A')),
                    ),
                    PhysicalPianoKey(
                      key: const ValueKey('b'),
                      onTap: second,
                      color: Colors.white,
                      child: const Center(child: Text('B')),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

Finder pressable(String name) => find.descendant(
      of: find.byKey(ValueKey(name)),
      matching: find.byType(PhysicalPressable),
    );
Transform hinge(WidgetTester tester, String name) => tester.widget<Transform>(
      find
          .descendant(of: pressable(name), matching: find.byType(Transform))
          .first,
    );

void main() {
  testWidgets('flex controls independent widths after the thin gap',
      (tester) async {
    await tester.pumpWidget(harness(first: () {}, second: () {}));
    final a = tester.getRect(find.byKey(const ValueKey('a')));
    final b = tester.getRect(find.byKey(const ValueKey('b')));
    expect(a.width / b.width, closeTo(3, 1e-8));
    expect(b.left - a.right, 1);
    expect(a.height, PhysicalPianoDefaults.height);
  });

  testWidgets(
      'rear hinge stays fixed while front descends, only touched key moves',
      (tester) async {
    var taps = 0;
    await tester.pumpWidget(harness(first: () => taps++, second: () {}));
    final before = hinge(tester, 'a').transform.clone();
    final finger = await tester.startGesture(tester.getCenter(pressable('a')));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump(const Duration(milliseconds: 150));
    final down = hinge(tester, 'a');
    expect(down.alignment, Alignment.topCenter);
    expect(down.transform.entry(1, 3), 0);
    expect(down.transform.entry(1, 1), greaterThan(before.entry(1, 1)));
    expect(down.transform.entry(2, 1), greaterThan(0));
    expect(hinge(tester, 'b').transform.entry(1, 1), 1);
    await finger.up();
    await tester.pumpAndSettle();
    expect(taps, 1);
    expect(hinge(tester, 'a').transform.entry(1, 1), closeTo(1, 1e-6));
  });

  testWidgets('cancel returns the key without activation', (tester) async {
    var taps = 0;
    await tester.pumpWidget(harness(first: () => taps++));
    final finger = await tester.startGesture(tester.getCenter(pressable('a')));
    await tester.pump(const Duration(milliseconds: 200));
    await finger.cancel();
    await tester.pumpAndSettle();
    expect(taps, 0);
    expect(hinge(tester, 'a').transform.entry(1, 1), closeTo(1, 1e-6));
  });

  testWidgets('disabled key is inert and disabling a held key resets depth',
      (tester) async {
    var taps = 0;
    await tester.pumpWidget(harness(first: () => taps++));
    final finger = await tester.startGesture(tester.getCenter(pressable('a')));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpWidget(harness());
    await finger.up();
    await tester.pumpAndSettle();
    expect(taps, 0);
    expect(hinge(tester, 'a').transform.entry(1, 1), 1);
  });

  testWidgets('reduced motion moves immediately and never springs on release',
      (tester) async {
    await tester.pumpWidget(harness(reduced: true, first: () {}));
    final finger = await tester.startGesture(tester.getCenter(pressable('a')));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump();
    expect(hinge(tester, 'a').transform.entry(1, 1), greaterThan(1));
    await finger.up();
    await tester.pump();
    expect(hinge(tester, 'a').transform.entry(1, 1), 1);
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets('removing a held key safely cancels its gesture', (tester) async {
    var taps = 0;
    await tester.pumpWidget(harness(first: () => taps++));
    final finger = await tester.startGesture(tester.getCenter(pressable('a')));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpWidget(const SizedBox());
    await finger.up();
    expect(tester.takeException(), isNull);
    expect(taps, 0);
  });

  testWidgets('keyboard activation works without a pointer', (tester) async {
    var taps = 0;
    await tester.pumpWidget(harness(first: () => taps++));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(taps, 1);
  });
}
