import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:silky_scroll/silky_scroll.dart';

import 'test_app.dart';

void main() {
  group('SilkyScroll — scroll event simulation', () {
    testWidgets('physics update via didUpdateWidget', (tester) async {
      ScrollPhysics currentPhysics = const ScrollPhysics();
      late StateSetter stateSetter;

      await tester.pumpWidget(
        TestApp(
          home: StatefulBuilder(
            builder: (context, setState) {
              stateSetter = setState;
              return SilkyScroll(
                physics: currentPhysics,
                builder: (context, controller, physics, _) => ListView(
                  controller: controller,
                  physics: physics,
                  children: const [SizedBox(height: 100, child: Text('A'))],
                ),
              );
            },
          ),
        ),
      );

      // Change physics
      stateSetter(() {
        currentPhysics = const BouncingScrollPhysics();
      });
      await tester.pump();

      // No errors expected
      expect(find.text('A'), findsOneWidget);
    });

    testWidgets('nested SilkyScroll widgets render', (tester) async {
      await tester.pumpWidget(
        TestApp(
          home: SilkyScroll(
            builder: (context, controller, physics, _) => ListView(
              controller: controller,
              physics: physics,
              children: [
                SizedBox(
                  height: 200,
                  child: SilkyScroll(
                    builder: (context, innerCtrl, innerPhysics, _) =>
                        ListView.builder(
                          controller: innerCtrl,
                          physics: innerPhysics,
                          itemCount: 10,
                          itemBuilder: (_, i) =>
                              SizedBox(height: 50, child: Text('Inner $i')),
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Inner 0'), findsOneWidget);
    });
  });

  group('SilkyScrollController — attach/detach safety', () {
    testWidgets('attach does not double-register position', (tester) async {
      final clientController = ScrollController();
      final silkyController = SilkyScrollController(
        clientController: clientController,
      );

      await tester.pumpWidget(
        TestApp(
          home: ListView.builder(
            controller: silkyController,
            itemCount: 50,
            itemBuilder: (_, i) => SizedBox(height: 100, child: Text('$i')),
          ),
        ),
      );

      // Both should have exactly one client
      expect(silkyController.positions.length, 1);
      expect(clientController.positions.length, 1);

      silkyController.dispose();
      clientController.dispose();
    });

    testWidgets('detach is safe when position already removed', (tester) async {
      final clientController = ScrollController();
      final silkyController = SilkyScrollController(
        clientController: clientController,
      );

      await tester.pumpWidget(
        TestApp(
          home: ListView.builder(
            controller: silkyController,
            itemCount: 50,
            itemBuilder: (_, i) => SizedBox(height: 100, child: Text('$i')),
          ),
        ),
      );

      // Dispose should not throw even with guarded detach
      await tester.pumpWidget(const TestApp(home: SizedBox()));
      await tester.pump();

      silkyController.dispose();
      clientController.dispose();
    });
  });
}
