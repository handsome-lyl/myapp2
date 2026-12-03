import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_net_lab/l10n/app_localizations.dart';
import 'package:flutter_net_lab/pages/home_page.dart';
import 'package:flutter_net_lab/services/course_db.dart';

Widget _app(Widget home, {Locale locale = const Locale('zh')}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: home,
  );
}

void main() {
  testWidgets('首页展示我的培养方案与添加按钮', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    await tester.pumpWidget(_app(const HomePage()));
    await tester.pumpAndSettle();

    expect(find.text('我的培养方案'), findsOneWidget);
    expect(find.text('高等数学'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('没有课程时提示添加课程', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'courses_list': <String>[],
    });

    await tester.pumpWidget(_app(const HomePage()));
    await tester.pumpAndSettle();

    expect(find.text('请添加您的课程'), findsOneWidget);
  });

  testWidgets('添加课程只接受课程库中存在的名称', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await CourseDb.instance.load();

    await tester.pumpWidget(_app(const HomePage()));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    // 非法名称：提示未找到，弹框不关闭
    await tester.enterText(find.byType(TextField), '123');
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();
    expect(find.text('未找到课程，请从联想列表中选择'), findsOneWidget);
    expect(find.text('添加课程'), findsOneWidget);

    // 合法名称：正常加入列表
    await tester.enterText(find.byType(TextField), '线性代数');
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();
    expect(find.text('添加课程'), findsNothing);
    expect(find.text('线性代数'), findsOneWidget);
  });

  testWidgets('可用英文课程名添加课程并按界面语言显示', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await CourseDb.instance.load();

    await tester.pumpWidget(_app(const HomePage(), locale: const Locale('en')));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    // 用英文名输入，命中课程库后仍以中文名存储
    await tester.enterText(find.byType(TextField), 'Linear Algebra');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.text('Linear Algebra'), findsOneWidget);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('courses_list'), contains('线性代数'));
  });

  testWidgets('可用越南语课程名添加课程', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await CourseDb.instance.load();

    await tester.pumpWidget(_app(const HomePage()));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Đại số tuyến tính');
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();

    expect(find.text('线性代数'), findsOneWidget);
  });
}
