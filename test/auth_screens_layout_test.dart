import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:day_life/app/router/app_router.dart';

void main() {
  const viewports = [
    Size(360, 567),
    Size(430, 932),
    Size(768, 1024),
    Size(1024, 600),
  ];
  const routes = ['/login', '/register'];

  for (final route in routes) {
    for (final viewport in viewports) {
      testWidgets('$route fits ${viewport.width}x${viewport.height}', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = viewport;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);

        final router = createAppRouter(initialLocation: route);
        addTearDown(router.dispose);

        await tester.pumpWidget(MaterialApp.router(routerConfig: router));
        await tester.pump(const Duration(milliseconds: 500));

        expect(tester.takeException(), isNull);
      });
    }
  }
}
