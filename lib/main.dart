import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n/app_localizations.dart';
import 'l10n/locale_scope.dart';
import 'pages/home_page.dart';
import 'services/course_db.dart';
import 'services/course_link_db.dart';

/// 语言偏好存储键
const String _localeKey = 'app_locale';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 启动前加载内置课程库与直达链接库，避免首屏读取资源时闪烁
  await CourseDb.instance.load();
  await CourseLinkDb.instance.load();
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final String code = prefs.getString(_localeKey) ?? 'zh';
  runApp(NetLabApp(initialLocale: Locale(code)));
}

class NetLabApp extends StatefulWidget {
  const NetLabApp({super.key, required this.initialLocale});

  final Locale initialLocale;

  @override
  State<NetLabApp> createState() => _NetLabAppState();
}

class _NetLabAppState extends State<NetLabApp> {
  late Locale _locale = widget.initialLocale;

  Future<void> _changeLocale(Locale locale) async {
    setState(() => _locale = locale);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, locale.languageCode);
  }

  @override
  Widget build(BuildContext context) {
    return LocaleScope(
      changeLocale: _changeLocale,
      child: MaterialApp(
        onGenerateTitle: (BuildContext context) =>
            AppLocalizations.of(context).appTitle,
        debugShowCheckedModeBanner: false,
        locale: _locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
        ),
        home: const HomePage(),
      ),
    );
  }
}
