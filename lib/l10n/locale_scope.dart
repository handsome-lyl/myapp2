import 'package:flutter/widgets.dart';

/// 向下层提供切换语言的方法（由应用根节点注入）
class LocaleScope extends InheritedWidget {
  const LocaleScope({
    super.key,
    required this.changeLocale,
    required super.child,
  });

  final ValueChanged<Locale> changeLocale;

  static LocaleScope of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<LocaleScope>()!;
  }

  @override
  bool updateShouldNotify(LocaleScope oldWidget) => false;
}
