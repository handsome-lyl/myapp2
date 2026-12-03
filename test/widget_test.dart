import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_net_lab/pages/home_page.dart';

void main() {
  testWidgets('首页展示我的培养方案与添加按钮', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    await tester.pumpWidget(const MaterialApp(home: HomePage()));
    await tester.pumpAndSettle();

    expect(find.text('我的培养方案'), findsOneWidget);
    expect(find.text('高等数学'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
