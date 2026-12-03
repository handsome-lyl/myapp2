import 'package:flutter/material.dart';

import '../models/note.dart';
import '../services/note_image_service.dart';
import '../services/note_store.dart';
import 'note_editor_page.dart';

/// 某门课程下的笔记列表页
class NoteListPage extends StatefulWidget {
  const NoteListPage({super.key, required this.courseName});

  final String courseName;

  @override
  State<NoteListPage> createState() => _NoteListPageState();
}

class _NoteListPageState extends State<NoteListPage> {
  final NoteImageService _imageService = createNoteImageService();
  List<Note> _notes = <Note>[];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    final List<Note> notes = await NoteStore.load(widget.courseName);
    notes.sort((Note a, Note b) => b.updatedAt.compareTo(a.updatedAt));
    if (!mounted) return;
    setState(() {
      _notes = notes;
      _loaded = true;
    });
  }

  /// 添加笔记：输入标题后直接进入编辑页
  Future<void> _addNote() async {
    final String? title = await _askTitle(dialogTitle: '添加笔记', hint: '输入笔记标题');
    if (title == null) return;

    final Note note = Note(
      id: NoteStore.newNoteId(),
      title: title.trim().isEmpty ? '未命名笔记' : title.trim(),
    );
    await NoteStore.upsert(widget.courseName, note);
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            NoteEditorPage(courseName: widget.courseName, note: note),
      ),
    );
    await _loadNotes();
  }

  Future<void> _openNote(Note note) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            NoteEditorPage(courseName: widget.courseName, note: note),
      ),
    );
    await _loadNotes();
  }

  /// 通用标题输入弹框
  Future<String?> _askTitle({
    required String dialogTitle,
    required String hint,
    String initialValue = '',
  }) async {
    String value = initialValue;
    return showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(dialogTitle),
          content: TextFormField(
            initialValue: initialValue,
            autofocus: true,
            decoration: InputDecoration(hintText: hint),
            onChanged: (String text) => value = text,
            onFieldSubmitted: (String text) =>
                Navigator.of(dialogContext).pop(text),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(value),
              child: const Text('确定'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _renameNote(Note note) async {
    final String? title = await _askTitle(
      dialogTitle: '重命名笔记',
      hint: '输入新的标题',
      initialValue: note.title,
    );
    if (title == null) return;
    if (title.trim().isEmpty) return;
    setState(() {
      note.title = title.trim();
      note.updatedAt = DateTime.now();
    });
    await NoteStore.saveAll(widget.courseName, _notes);
  }

  /// 删除笔记：二次确认后移除，并删除图片资源
  Future<void> _deleteNote(Note note) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('删除笔记'),
          content: Text('确定要删除笔记「${note.title}」吗？'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('删除'),
            ),
          ],
        );
      },
    );
    if (confirmed != true) return;

    for (final String ref in note.images) {
      await _imageService.delete(ref);
    }
    setState(() => _notes.remove(note));
    await NoteStore.saveAll(widget.courseName, _notes);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('已删除「${note.title}」')));
  }

  String _formatTime(DateTime time) {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${time.year}-${two(time.month)}-${two(time.day)} '
        '${two(time.hour)}:${two(time.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text('${widget.courseName} · 笔记')),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : _notes.isEmpty
          ? Center(
              child: Text(
                '还没有笔记，点击右下角添加',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            )
          : ListView.separated(
              itemCount: _notes.length,
              separatorBuilder: (BuildContext context, int index) =>
                  const Divider(height: 1),
              itemBuilder: (BuildContext context, int index) {
                final Note note = _notes[index];
                return ListTile(
                  leading: const Icon(Icons.sticky_note_2_outlined),
                  title: Text(
                    note.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text('更新于 ${_formatTime(note.updatedAt)}'),
                  trailing: PopupMenuButton<String>(
                    tooltip: '更多操作',
                    onSelected: (String value) {
                      if (value == 'rename') {
                        _renameNote(note);
                      } else if (value == 'delete') {
                        _deleteNote(note);
                      }
                    },
                    itemBuilder: (BuildContext context) =>
                        <PopupMenuEntry<String>>[
                          const PopupMenuItem<String>(
                            value: 'rename',
                            child: Text('重命名'),
                          ),
                          const PopupMenuItem<String>(
                            value: 'delete',
                            child: Text('删除'),
                          ),
                        ],
                  ),
                  onTap: () => _openNote(note),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNote,
        tooltip: '添加笔记',
        child: const Icon(Icons.add),
      ),
    );
  }
}
