import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/course_entry.dart';

/// 内置课程库：启动时从 assets 读取 JSON，提供课程查找与联想
class CourseDb {
  CourseDb._();

  static final CourseDb instance = CourseDb._();

  /// 课程库资源文件（按学科门类拆分，便于维护）
  static const List<String> _assetPaths = <String>[
    'assets/course_db/social.json',
    'assets/course_db/science.json',
    'assets/course_db/engineering_a.json',
    'assets/course_db/engineering_b.json',
    'assets/course_db/agri_med_mgmt_art.json',
    'assets/course_db/public_basic.json',
  ];

  /// 外语别名文件，key 为语言代码
  static const Map<String, String> _i18nPaths = <String, String>{
    'en': 'assets/course_db/names_en.json',
    'vi': 'assets/course_db/names_vi.json',
    'id': 'assets/course_db/names_id.json',
    'th': 'assets/course_db/names_th.json',
  };

  final List<CourseEntry> _entries = <CourseEntry>[];
  final Map<String, CourseEntry> _byName = <String, CourseEntry>{};

  /// 中文课程名 -> {语言代码: 别名}
  final Map<String, Map<String, String>> _names =
      <String, Map<String, String>>{};

  /// 归一化后的外语别名 -> 中文课程名
  final Map<String, String> _aliasToName = <String, String>{};

  bool _loaded = false;

  /// 课程总数
  int get count => _entries.length;

  bool get isLoaded => _loaded;

  /// 加载全部课程数据（应用启动时调用一次）
  Future<void> load() async {
    if (_loaded) return;
    for (final String path in _assetPaths) {
      try {
        final String raw = await rootBundle.loadString(path);
        final Map<String, dynamic> data =
            jsonDecode(raw) as Map<String, dynamic>;
        final String discipline = data['discipline'] as String? ?? '';
        final List<dynamic> categories =
            data['categories'] as List<dynamic>? ?? <dynamic>[];
        for (final dynamic categoryRaw in categories) {
          final Map<String, dynamic> category =
              categoryRaw as Map<String, dynamic>;
          final String categoryName = category['name'] as String? ?? '';
          final List<dynamic> courses =
              category['courses'] as List<dynamic>? ?? <dynamic>[];
          for (final dynamic courseRaw in courses) {
            final CourseEntry entry = CourseEntry.fromJson(
              courseRaw as Map<String, dynamic>,
              discipline: discipline,
              category: categoryName,
            );
            _entries.add(entry);
            if (entry.name.isNotEmpty) _byName[entry.name] = entry;
          }
        }
      } catch (error) {
        // 单个资源文件损坏不影响其他文件加载
        assert(() {
          // ignore: avoid_print
          print('课程库加载失败 $path: $error');
          return true;
        }());
      }
    }
    _loaded = true;
    await _loadI18nNames();
  }

  /// 加载各语言课程名别名，用于外语输入匹配与按语言显示
  Future<void> _loadI18nNames() async {
    for (final MapEntry<String, String> item in _i18nPaths.entries) {
      try {
        final String raw = await rootBundle.loadString(item.value);
        final Map<String, dynamic> data =
            jsonDecode(raw) as Map<String, dynamic>;
        data.forEach((String chinese, dynamic translated) {
          if (translated is! String || translated.trim().isEmpty) return;
          final String text = translated.trim();
          _names.putIfAbsent(chinese, () => <String, String>{})[item.key] = text;
          _aliasToName[_normalize(text)] = chinese;
        });
      } catch (error) {
        // 别名文件缺失或损坏时，该语言回退为中文名
        assert(() {
          // ignore: avoid_print
          print('课程别名加载失败 ${item.value}: $error');
          return true;
        }());
      }
    }
  }

  /// 规范化输入：去首尾空格、转小写、合并连续空格，便于大小写与空格不敏感匹配
  static String _normalize(String value) =>
      value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  /// 课程在当前界面语言下的显示名；无对应别名时回退中文名
  String localizedName(String courseName, String languageCode) {
    if (languageCode == 'zh') return courseName;
    return _names[courseName]?[languageCode] ?? courseName;
  }

  /// 按课程名精确查找（中文名或任一语言别名）
  CourseEntry? exact(String courseName) {
    final String name = courseName.trim();
    if (name.isEmpty) return null;
    final CourseEntry? direct = _byName[name];
    if (direct != null) return direct;
    final String? chinese = _aliasToName[_normalize(name)];
    if (chinese == null) return null;
    return _byName[chinese];
  }

  /// 按课程名查找：先精确匹配，再模糊包含匹配（含外语别名）
  CourseEntry? find(String courseName) {
    final String name = courseName.trim();
    if (name.isEmpty) return null;
    final CourseEntry? exactHit = exact(name);
    if (exactHit != null) return exactHit;
    for (final CourseEntry entry in _entries) {
      if (entry.name.contains(name) || name.contains(entry.name)) {
        return entry;
      }
    }
    final String key = _normalize(name);
    for (final MapEntry<String, String> pair in _aliasToName.entries) {
      if (pair.key.contains(key)) {
        final CourseEntry? entry = _byName[pair.value];
        if (entry != null) return entry;
      }
    }
    return null;
  }

  /// 输入联想：返回中文名或任一语言别名包含关键字的课程
  List<CourseEntry> suggest(String keyword, {int limit = 8}) {
    final String key = _normalize(keyword);
    if (key.isEmpty) return const <CourseEntry>[];
    final List<CourseEntry> startsWith = <CourseEntry>[];
    final List<CourseEntry> contains = <CourseEntry>[];
    final Set<String> seen = <String>{};
    for (final CourseEntry entry in _entries) {
      if (entry.name == keyword.trim()) continue;
      final List<String> candidates = <String>[
        _normalize(entry.name),
        ...?_names[entry.name]?.values.map(_normalize),
      ];
      bool hitStart = false;
      bool hitContains = false;
      for (final String candidate in candidates) {
        if (candidate.startsWith(key)) {
          hitStart = true;
          break;
        } else if (candidate.contains(key)) {
          hitContains = true;
        }
      }
      if (!hitStart && !hitContains && !entry.category.contains(keyword.trim())) {
        continue;
      }
      if (seen.add(entry.name)) {
        if (hitStart) {
          startsWith.add(entry);
        } else {
          contains.add(entry);
        }
      }
    }
    return <CourseEntry>[...startsWith, ...contains].take(limit).toList();
  }
}
