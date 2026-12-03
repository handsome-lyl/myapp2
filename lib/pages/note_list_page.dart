import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/note.dart';
import '../services/course_db.dart';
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
    final AppLocalizations t = AppLocalizations.of(context);
    final String? title = await _askTitle(
      dialogTitle: t.addNote,
      hint: t.noteTitleHint,
    );
    if (title == null) return;

    final Note note = Note(
      id: NoteStore.newNoteId(),
      title: title.trim().isEmpty ? t.untitledNote : title.trim(),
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
    final AppLocalizations t = AppLocalizations.of(context);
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
              child: Text(t.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(value),
              child: Text(t.confirm),
            ),
          ],
        );
      },
    );
  }

  Future<void> _renameNote(Note note) async {
    final AppLocalizations t = AppLocalizations.of(context);
    final String? title = await _askTitle(
      dialogTitle: t.renameNote,
      hint: t.newTitleHint,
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
    final AppLocalizations t = AppLocalizations.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(t.deleteNoteTitle),
          content: Text(t.deleteNoteMsg(note.title)),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(t.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(t.delete),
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
        .showSnackBar(SnackBar(content: Text(t.deleted(note.title))));
  }

  String _formatTime(DateTime time) {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${time.year}-${two(time.month)}-${two(time.day)} '
        '${two(time.hour)}:${two(time.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations t = AppLocalizations.of(context);
    final String displayName = CourseDb.instance.localizedName(
      widget.courseName,
      t.locale.languageCode,
    );
    return Scaffold(
      appBar: AppBar(title: Text(t.noteListTitle(displayName))),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : _notes.isEmpty
          ? Center(
              child: Text(
                t.emptyNotes,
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
                  subtitle: Text(t.updatedAt(_formatTime(note.updatedAt))),
                  trailing: PopupMenuButton<String>(
                    tooltip: t.moreActions,
                    onSelected: (String value) {
                      if (value == 'rename') {
                        _renameNote(note);
                      } else if (value == 'delete') {
                        _deleteNote(note);
                      }
                    },
                    itemBuilder: (BuildContext context) =>
                        <PopupMenuEntry<String>>[
                          PopupMenuItem<String>(
                            value: 'rename',
                            child: Text(t.rename),
                          ),
                          PopupMenuItem<String>(
                            value: 'delete',
                            child: Text(t.delete),
                          ),
                        ],
                  ),
                  onTap: () => _openNote(note),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNote,
        tooltip: t.addNote,
        child: const Icon(Icons.add),
      ),
    );
  }
}
