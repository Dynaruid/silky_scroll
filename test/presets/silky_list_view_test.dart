import 'package:flutter/rendering.dart' as rendering show ScrollCacheExtent;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:silky_scroll/silky_scroll.dart';

import '../test_app.dart';

void main() {
  group('SilkyListView', () {
    setUp(SilkyScrollGlobalManager.instance.resetForTesting);
    tearDown(SilkyScrollGlobalManager.instance.resetForTesting);

    testWidgets('default constructor renders children', (tester) async {
      await tester.pumpWidget(
        TestApp(
          home: SilkyListView(children: [const Text('A'), const Text('B')]),
        ),
      );

      expect(find.text('A'), findsOneWidget);
      expect(find.text('B'), findsOneWidget);
    });

    testWidgets('.builder renders items', (tester) async {
      await tester.pumpWidget(
        TestApp(
          home: SilkyListView.builder(
            itemCount: 5,
            itemBuilder: (_, i) => Text('Item $i'),
          ),
        ),
      );

      expect(find.text('Item 0'), findsOneWidget);
      expect(find.text('Item 4'), findsOneWidget);
    });

    testWidgets('.separated renders items and separators', (tester) async {
      const itemKey = ValueKey('Item 2');

      await tester.pumpWidget(
        TestApp(
          home: SilkyListView.separated(
            itemCount: 3,
            itemBuilder: (_, i) => Text('Item $i', key: ValueKey('Item $i')),
            separatorBuilder: (_, __) => const Text('Separator'),
            findItemIndexCallback: (key) => key == itemKey ? 2 : null,
          ),
        ),
      );

      expect(find.text('Item 0'), findsOneWidget);
      expect(find.text('Item 2'), findsOneWidget);
      expect(find.text('Separator'), findsNWidgets(2));

      final listView = tester.widget<ListView>(find.byType(ListView));
      expect(listView.childrenDelegate.findIndexByKey(itemKey), 4);
    });

    testWidgets('converts legacy cache extent and prefers the typed value', (
      tester,
    ) async {
      Widget buildList({rendering.ScrollCacheExtent? scrollCacheExtent}) {
        return TestApp(
          home: SilkyListView(
            // ignore: deprecated_member_use_from_same_package
            cacheExtent: 0,
            scrollCacheExtent: scrollCacheExtent,
          ),
        );
      }

      await tester.pumpWidget(buildList());
      final finder = find.byType(ListView);
      expect(
        tester.widget<ListView>(finder).scrollCacheExtent,
        const rendering.ScrollCacheExtent.pixels(0),
      );

      const viewportExtent = rendering.ScrollCacheExtent.viewport(0.5);
      await tester.pumpWidget(buildList(scrollCacheExtent: viewportExtent));
      expect(tester.widget<ListView>(finder).scrollCacheExtent, viewportExtent);
    });

    testWidgets('respects external ScrollController', (tester) async {
      final controller = ScrollController();

      await tester.pumpWidget(
        TestApp(
          home: SilkyListView.builder(
            controller: controller,
            itemCount: 50,
            itemBuilder: (_, i) => SizedBox(height: 100, child: Text('$i')),
          ),
        ),
      );

      expect(controller.hasClients, isTrue);
      controller.dispose();
    });

    testWidgets('silkyConfig overrides individual params', (tester) async {
      const config = SilkyScrollConfig(
        scrollSpeed: 2.0,
        mouseWheelVerticalDeltaBehavior:
            MouseWheelVerticalDeltaBehavior.forwardToVerticalAncestor,
      );

      await tester.pumpWidget(
        TestApp(
          home: SilkyListView.builder(
            silkyConfig: config,
            scrollSpeed: 5.0, // should be overridden by config
            mouseWheelVerticalDeltaBehavior:
                MouseWheelVerticalDeltaBehavior.always,
            itemCount: 3,
            itemBuilder: (_, i) => Text('$i'),
          ),
        ),
      );

      // Widget builds successfully — config takes priority
      expect(find.text('0'), findsOneWidget);
      final silky = tester.widget<SilkyScroll>(find.byType(SilkyScroll));
      expect(
        silky.mouseWheelVerticalDeltaBehavior,
        MouseWheelVerticalDeltaBehavior.forwardToVerticalAncestor,
      );
    });

    testWidgets('accepts mouse wheel vertical-delta behavior parameter', (
      tester,
    ) async {
      await tester.pumpWidget(
        TestApp(
          home: SilkyListView.builder(
            mouseWheelVerticalDeltaBehavior:
                MouseWheelVerticalDeltaBehavior.always,
            itemCount: 1,
            itemBuilder: (_, i) => Text('$i'),
          ),
        ),
      );

      final silky = tester.widget<SilkyScroll>(find.byType(SilkyScroll));
      expect(
        silky.mouseWheelVerticalDeltaBehavior,
        MouseWheelVerticalDeltaBehavior.always,
      );
    });

    testWidgets('passes scrollDirection and reverse', (tester) async {
      await tester.pumpWidget(
        TestApp(
          home: SilkyListView.builder(
            scrollDirection: Axis.horizontal,
            reverse: true,
            itemCount: 5,
            itemBuilder: (_, i) => SizedBox(width: 100, child: Text('Item $i')),
          ),
        ),
      );

      expect(find.text('Item 0'), findsOneWidget);
    });

    testWidgets('passes padding and shrinkWrap', (tester) async {
      await tester.pumpWidget(
        TestApp(
          home: SilkyListView(
            padding: const EdgeInsets.all(16),
            shrinkWrap: true,
            children: const [Text('Padded')],
          ),
        ),
      );

      expect(find.text('Padded'), findsOneWidget);
    });
  });
}
