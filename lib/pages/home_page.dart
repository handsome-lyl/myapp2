import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_localizations.dart';
import '../l10n/locale_scope.dart';
import '../models/course_entry.dart';
import '../services/course_db.dart';
import '../services/note_store.dart';
import 'course_detail_page.dart';

const String _storageKey = 'courses_list';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // 默认课程，本地存储为空时展示
  final List<String> _courses = <String>['高等数学'];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? stored = prefs.getStringList(_storageKey);
    if (!mounted) return;
    // 首次启动（无存储）沿用默认课程；已存储（包括空列表）则以存储为准
    if (stored != null) {
      setState(() {
        _courses
          ..clear()
          ..addAll(stored);
      });
    }
    setState(() => _loaded = true);
  }

  Future<void> _saveCourses() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_storageKey, _courses);
  }

  Future<void> _addCourseDialog() async {
    final AppLocalizations t = AppLocalizations.of(context);
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        // 输入联想结果，随输入实时更新
        List<CourseEntry> suggestions = const <CourseEntry>[];
        // 课程库校验失败时的提示文字
        String? errorText;
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) {
            return AlertDialog(
              title: Text(t.addCourse),
              content: SizedBox(
                width: 360,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    TextField(
                      controller: controller,
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: t.courseNameHint,
                        errorText: errorText,
                      ),
                      onChanged: (String value) {
                        setDialogState(() {
                          suggestions = CourseDb.instance.suggest(value);
                          errorText = null;
                        });
                      },
                      onSubmitted: (String value) {
                        // 只接受课程库中存在的课程名
                        final CourseEntry? matched = CourseDb.instance.exact(
                          value,
                        );
                        if (matched == null) {
                          setDialogState(() {
                            errorText = t.notFoundCourse;
                          });
                          return;
                        }
                        Navigator.of(context).pop(matched.name);
                      },
                    ),
                    if (suggestions.isNotEmpty)
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 220),
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: suggestions.length,
                          itemBuilder: (BuildContext context, int index) {
                            final CourseEntry item = suggestions[index];
                            final String displayName = CourseDb.instance
                                .localizedName(item.name, t.locale.languageCode);
                            return ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.menu_book_outlined),
                              title: Text(displayName),
                              subtitle: Text('${item.category} · ${item.type}'),
                              onTap: () => Navigator.of(context).pop(item.name),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(t.cancel),
                ),
                FilledButton(
                  onPressed: () {
                    final String input = controller.text.trim();
                    final CourseEntry? matched = CourseDb.instance.exact(input);
                    if (matched == null) {
                      setDialogState(() {
                        errorText = input.isEmpty
                            ? t.enterCourseName
                            : t.notFoundCourse;
                      });
                      return;
                    }
                    Navigator.of(context).pop(matched.name);
                  },
                  child: Text(t.confirm),
                ),
              ],
            );
          },
        );
      },
    );
    if (name == null || name.isEmpty) return;
    // 去重，防止输入已有的课程
    if (_courses.contains(name)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(t.alreadyInList(name))));
      return;
    }
    setState(() => _courses.add(name));
    await _saveCourses();
  }

  /// 删除课程（二次确认，提示该课程下的笔记会一并删除）
  Future<void> _confirmDelete(String course) async {
    final AppLocalizations t = AppLocalizations.of(context);
    final String displayName = CourseDb.instance.localizedName(
      course,
      t.locale.languageCode,
    );
    final int noteCount = await NoteStore.count(course);
    if (!mounted) return;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(t.deleteCourseTitle),
          content: Text(
            noteCount > 0
                ? t.deleteCourseNotesMsg(displayName, noteCount)
                : t.deleteCourseMsg(displayName),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(t.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(t.delete),
            ),
          ],
        );
      },
    );
    if (confirmed != true) return;
    if (noteCount > 0) {
      await NoteStore.deleteAll(course);
    }
    setState(() => _courses.remove(course));
    await _saveCourses();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(t.deleted(displayName))));
  }

  /// 语言切换菜单
  Widget _buildLanguageMenu(AppLocalizations t) {
    return PopupMenuButton<Locale>(
      tooltip: t.language,
      icon: const Icon(Icons.translate),
      onSelected: (Locale locale) =>
          LocaleScope.of(context).changeLocale(locale),
      itemBuilder: (BuildContext context) {
        return AppLocalizations.supportedLocales.map((Locale locale) {
          final bool selected = locale.languageCode == t.locale.languageCode;
          return PopupMenuItem<Locale>(
            value: locale,
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    AppLocalizations.nativeNames[locale.languageCode] ?? '',
                  ),
                ),
                if (selected) const Icon(Icons.check, size: 18),
              ],
            ),
          );
        }).toList();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(t.appTitle),
        actions: <Widget>[_buildLanguageMenu(t)],
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : _courses.isEmpty
          ? Center(
              child: Text(
                t.emptyCourses,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _courses.length,
              separatorBuilder: (BuildContext context, int index) =>
                  const SizedBox(height: 12),
              itemBuilder: (BuildContext context, int index) {
                final course = _courses[index];
                final String displayName = CourseDb.instance.localizedName(
                  course,
                  t.locale.languageCode,
                );
                return Row(
                  children: <Widget>[
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (BuildContext context) =>
                                  CourseDetailPage(courseName: course),
                            ),
                          );
                        },
                        child: Text(displayName),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _confirmDelete(course),
                      icon: const Icon(Icons.delete_outline),
                      tooltip: t.deleteTooltip,
                    ),
                  ],
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addCourseDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
