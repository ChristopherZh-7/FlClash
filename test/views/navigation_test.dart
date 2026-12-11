import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/views/navigation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('no navigation view carries a global key of its own', (
    tester,
  ) async {
    late BuildContext context;
    await tester.pumpWidget(
      Builder(
        builder: (value) {
          context = value;
          return const SizedBox();
        },
      ),
    );

    final items = navigation.getItems(openLogs: true, hasProxies: true);

    for (final item in items) {
      expect(item.builder(context).key, isNot(isA<GlobalKey>()));
    }
  });

  test('legacy PageLabel.processRouting falls back to unified Apps hub', () {
    final items = navigation.getItems(openLogs: true, hasProxies: true);
    if (system.isWindows) {
      expect(items.any((item) => item.label == PageLabel.aiApps), isTrue);
      expect(
        items.any((item) => item.label == PageLabel.processRouting),
        isFalse,
      );
      expect(
        shownPageLabelOf(PageLabel.processRouting, items),
        PageLabel.aiApps,
      );
    }
  });
}
