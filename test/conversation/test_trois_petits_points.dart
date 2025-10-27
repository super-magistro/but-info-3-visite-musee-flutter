import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jumping_dot/jumping_dot.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/widgets/molecules/attente_avatar.dart';

void main() {
  testWidgets('Test du radius des points en fonction du device',
      (WidgetTester tester) async {
    Device.width = 360;
    Device.height = 640;
    Device.screenType = ScreenType.mobile;
    Device.aspectRatio = 360 / 640;
    Device.pixelRatio = 2.0;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: AttenteAvatar(),
      ),
    ));

    expect(find.byType(JumpingDots), findsOneWidget);
    final jumpingDots = tester.widget<JumpingDots>(find.byType(JumpingDots));
    expect(jumpingDots.radius, equals(8.0));

    Device.width = 1024;
    Device.height = 768;
    Device.screenType = ScreenType.tablet;
    Device.aspectRatio = 1024 / 768;
    Device.pixelRatio = 3.0;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: AttenteAvatar(),
      ),
    ));

    expect(find.byType(JumpingDots), findsOneWidget);
    final jumpingDotsTablet =
        tester.widget<JumpingDots>(find.byType(JumpingDots));
    expect(jumpingDotsTablet.radius, equals(14.0));
  });
}
