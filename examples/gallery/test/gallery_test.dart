import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_kit/platform_kit.dart';
import 'package:platform_kit_gallery/src/gallery_app.dart';

void main() {
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  testWidgets('gallery renders the Material kit and completes a dialog', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(900, 1500));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      const GalleryApp(
        environment: PlatformEnvironment(platform: TargetPlatform.android),
      ),
    );
    await settle(tester);

    expect(find.text('PlatformKit Gallery'), findsOneWidget);
    expect(find.text('当前 kit：material'), findsOneWidget);

    await tester.dragUntilVisible(
      find.text('确认对话框'),
      find.byType(ListView),
      const Offset(0, -240),
    );
    await settle(tester);
    await tester.tap(find.text('确认对话框'));
    await settle(tester);

    expect(find.text('删除草稿？'), findsOneWidget);
    expect(find.text('删除后无法恢复，请确认是否继续。'), findsOneWidget);
    await tester.tap(find.text('再想想'));
    await settle(tester);
    await tester.drag(find.byType(ListView), const Offset(0, 3000));
    await settle(tester);
    expect(find.text('最近结果：对话框：已取消'), findsOneWidget);
  });

  testWidgets(
    'gallery renders the Cupertino kit and completes an action sheet',
    (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(900, 1500));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const GalleryApp(
          environment: PlatformEnvironment(platform: TargetPlatform.iOS),
        ),
      );
      await settle(tester);

      expect(find.text('当前 kit：cupertino'), findsOneWidget);

      await tester.dragUntilVisible(
        find.text('操作面板'),
        find.byType(ListView),
        const Offset(0, -240),
      );
      await settle(tester);
      await tester.tap(find.text('操作面板'));
      await settle(tester);

      expect(find.text('选择分享方式'), findsOneWidget);
      await tester.tap(find.text('复制链接'));
      await settle(tester);
      await tester.drag(find.byType(ListView), const Offset(0, 3000));
      await settle(tester);
      expect(find.text('最近结果：操作面板：复制链接'), findsOneWidget);
    },
  );

  testWidgets('gallery supports PlatformHost embedding for both kits', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(900, 1500));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    for (final (TargetPlatform platform, String kitId) entry
        in <(TargetPlatform, String)>[
          (TargetPlatform.android, 'material'),
          (TargetPlatform.iOS, 'cupertino'),
        ]) {
      await tester.pumpWidget(
        GalleryApp(
          environment: PlatformEnvironment(platform: entry.$1),
          useHost: true,
        ),
      );
      await settle(tester);

      expect(find.byType(PlatformHost), findsOneWidget);
      expect(find.text('当前 kit：${entry.$2}'), findsOneWidget);
    }
  });

  testWidgets('gallery opens a kit-native detail route and preserves input', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(900, 1500));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      const GalleryApp(
        environment: PlatformEnvironment(platform: TargetPlatform.android),
      ),
    );
    await settle(tester);

    await tester.dragUntilVisible(
      find.text('昵称'),
      find.byType(ListView),
      const Offset(0, -240),
    );
    await settle(tester);
    await tester.enterText(find.byType(EditableText).first, 'Ada');
    await settle(tester);

    await tester.dragUntilVisible(
      find.text('打开详情页'),
      find.byType(ListView),
      const Offset(0, -240),
    );
    await settle(tester);
    await tester.tap(find.text('打开详情页'));
    await settle(tester);

    expect(find.text('Gallery 详情页'), findsOneWidget);
    expect(find.text('当前 kit：material'), findsOneWidget);

    await tester.tap(find.text('返回 Gallery'));
    await settle(tester);
    expect(find.text('Gallery 详情页'), findsNothing);

    await tester.dragUntilVisible(
      find.text('昵称'),
      find.byType(ListView),
      const Offset(0, 240),
    );
    await settle(tester);
    expect(find.text('Ada'), findsOneWidget);
  });
}
