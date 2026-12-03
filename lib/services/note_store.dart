import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/note.dart';
import 'note_image_service.dart';

/// 笔记存储：按课程名分组保存到本地存储，图片文件由 [NoteImageService] 管理。
class NoteStore {
  static String _key(String courseName) => 'notes::$courseName';

  /// 生成笔记 id
  static String newNoteId() => 'n${DateTime.now().microsecondsSinceEpoch}';

  /// 读取某门课程下的全部笔记
  static Future<List<Note>> load(String courseName) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? raw = prefs.getString(_key(courseName));
      if (raw == null || raw.isEmpty) return <Note>[];
      final List<dynamic> list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((dynamic e) => Note.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // 本地数据损坏或格式不兼容时按空列表处理，避免页面卡死
      return <Note>[];
    }
  }

  /// 覆盖保存某门课程的全部笔记
  static Future<void> saveAll(String courseName, List<Note> notes) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String raw = jsonEncode(
      notes.map((Note note) => note.toJson()).toList(),
    );
    await prefs.setString(_key(courseName), raw);
  }

  /// 保存或更新单条笔记
  static Future<void> upsert(String courseName, Note note) async {
    final List<Note> notes = await load(courseName);
    final int index = notes.indexWhere((Note item) => item.id == note.id);
    if (index >= 0) {
      notes[index] = note;
    } else {
      notes.add(note);
    }
    await saveAll(courseName, notes);
  }

  /// 某门课程的笔记数量
  static Future<int> count(String courseName) async {
    return (await load(courseName)).length;
  }

  /// 删除某门课程的全部笔记及其图片资源
  static Future<void> deleteAll(String courseName) async {
    final List<Note> notes = await load(courseName);
    final NoteImageService imageService = createNoteImageService();
    for (final Note note in notes) {
      for (final String ref in note.images) {
        await imageService.delete(ref);
      }
    }
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key(courseName));
  }
}
