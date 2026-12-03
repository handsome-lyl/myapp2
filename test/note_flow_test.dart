import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_net_lab/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_net_lab/models/note.dart';
import 'package:flutter_net_lab/pages/note_list_page.dart';
import 'package:flutter_net_lab/services/note_store.dart';

Widget _app(Widget home) {
  return MaterialApp(
    locale: const Locale('zh'),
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
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('笔记列表为空时显示提示', (WidgetTester tester) async {
    await tester.pumpWidget(_app(const NoteListPage(courseName: '高等数学')));
    await tester.pumpAndSettle();

    expect(find.text('高等数学 · 笔记'), findsOneWidget);
    expect(find.text('还没有笔记，点击右下角添加'), findsOneWidget);
  });

  testWidgets('添加笔记、输入正文并保存后回到列表', (WidgetTester tester) async {
    await tester.pumpWidget(_app(const NoteListPage(courseName: '高等数学')));
    await tester.pumpAndSettle();

    // 打开添加笔记弹框并输入标题
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '第一章 极限');
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();

    // 已进入编辑页
    expect(find.text('第一章 极限'), findsOneWidget);

    // 输入正文并保存
    await tester.enterText(find.byType(TextField).last, '数列极限的定义');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(find.text('已保存'), findsOneWidget);

    // 返回列表后能看到笔记
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('第一章 极限'), findsOneWidget);
    expect(find.textContaining('更新于'), findsOneWidget);

    final List<Note> notes = await NoteStore.load('高等数学');
    expect(notes.length, 1);
    expect(notes.first.content, '数列极限的定义');
  });

  testWidgets('有未保存修改时返回会提示保存', (WidgetTester tester) async {
    await tester.pumpWidget(_app(const NoteListPage(courseName: '线性代数')));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '行列式');
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();

    // 输入内容但不保存，直接返回
    await tester.enterText(find.byType(TextField).last, '未保存的内容');
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.text('是否保存？'), findsOneWidget);

    // 选择不保存
    await tester.tap(find.text('不保存'));
    await tester.pumpAndSettle();

    expect(find.text('线性代数 · 笔记'), findsOneWidget);
    final List<Note> notes = await NoteStore.load('线性代数');
    expect(notes.first.content, '');
  });

  testWidgets('重命名与删除笔记', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'notes::大学物理': '[{"id":"n1","title":"旧标题","content":"","images":[]}]',
    });

    await tester.pumpWidget(_app(const NoteListPage(courseName: '大学物理')));
    await tester.pumpAndSettle();
    expect(find.text('旧标题'), findsOneWidget);

    // 重命名
    await tester.tap(find.byTooltip('更多操作'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('重命名'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '新标题');
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();
    expect(find.text('新标题'), findsOneWidget);

    // 删除需要二次确认
    await tester.tap(find.byTooltip('更多操作'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('删除'));
    await tester.pumpAndSettle();
    expect(find.text('删除笔记'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, '删除'));
    await tester.pumpAndSettle();
    expect(find.text('还没有笔记，点击右下角添加'), findsOneWidget);
  });
}
