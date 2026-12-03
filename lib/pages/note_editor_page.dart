import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/note.dart';
import '../services/note_image_service.dart';
import '../services/note_store.dart';
import '../utils/note_blocks.dart';

/// 正文里每个文字段的辅助结构：controller + focusNode + 稳定 id
class _TextSlot {
  _TextSlot({
    required this.id,
    required this.controller,
    required this.focusNode,
  });

  final int id;
  final TextEditingController controller;
  final FocusNode focusNode;
}

/// 单页笔记编辑页：标题 + 文字与图片混排，图片按光标位置插入。
///
/// 未保存退出时会提示用户选择「保存 / 不保存」。
class NoteEditorPage extends StatefulWidget {
  const NoteEditorPage({
    super.key,
    required this.courseName,
    required this.note,
  });

  final String courseName;
  final Note note;

  @override
  State<NoteEditorPage> createState() => _NoteEditorPageState();
}

class _NoteEditorPageState extends State<NoteEditorPage> {
  /// 每篇笔记最多插入的图片数量
  static const int _maxImages = 20;

  final NoteImageService _imageService = createNoteImageService();
  final List<_TextSlot> _slots = <_TextSlot>[];
  final Map<String, Future<Uint8List?>> _imageFutures =
      <String, Future<Uint8List?>>{};

  late List<NoteBlock> _blocks;
  late List<String> _images;
  late String _savedContent;
  late List<String> _savedImages;

  int _nextSlotId = 0;
  bool _allowPop = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _images = List<String>.of(widget.note.images);
    _blocks = parseNoteBlocks(widget.note.content);
    if (!_blocks.any((NoteBlock block) => block is TextBlock)) {
      _blocks.add(TextBlock(''));
    }
    for (final NoteBlock block in _blocks) {
      if (block is TextBlock) {
        _slots.add(_newSlot(block.text));
      }
    }
    _savedContent = widget.note.content;
    _savedImages = List<String>.of(_images);
  }

  @override
  void dispose() {
    for (final _TextSlot slot in _slots) {
      slot.controller.dispose();
      slot.focusNode.dispose();
    }
    super.dispose();
  }

  _TextSlot _newSlot(String text) {
    return _TextSlot(
      id: _nextSlotId++,
      controller: TextEditingController(text: text),
      focusNode: FocusNode(),
    );
  }

  int _blockIndexOfSlot(int slotIndex) {
    int count = 0;
    for (int i = 0; i < _blocks.length; i++) {
      if (_blocks[i] is TextBlock) {
        if (count == slotIndex) return i;
        count++;
      }
    }
    return -1;
  }

  int _slotIndexOfBlock(int blockIndex) {
    int count = 0;
    for (int i = 0; i < blockIndex; i++) {
      if (_blocks[i] is TextBlock) count++;
    }
    return count;
  }

  /// 把各输入框的当前文字同步回块模型
  void _syncBlocksFromSlots() {
    int slotIndex = 0;
    for (final NoteBlock block in _blocks) {
      if (block is TextBlock) {
        block.text = _slots[slotIndex].controller.text;
        slotIndex++;
      }
    }
  }

  bool _isDirty() {
    _syncBlocksFromSlots();
    final String content = serializeNoteBlocks(_blocks);
    if (content != _savedContent || _images.length != _savedImages.length) {
      return true;
    }
    for (int i = 0; i < _images.length; i++) {
      if (_images[i] != _savedImages[i]) return true;
    }
    return false;
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);

    _syncBlocksFromSlots();
    final String content = serializeNoteBlocks(_blocks);
    widget.note
      ..content = content
      ..updatedAt = DateTime.now();
    widget.note.images
      ..clear()
      ..addAll(_images);
    await NoteStore.upsert(widget.courseName, widget.note);

    _savedContent = content;
    _savedImages = List<String>.of(_images);
    if (!mounted) return;
    final AppLocalizations t = AppLocalizations.of(context);
    setState(() => _saving = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(t.saved)));
  }

  void _popNow() {
    setState(() => _allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  Future<void> _handleBack() async {
    if (!_isDirty()) {
      _popNow();
      return;
    }
    final AppLocalizations t = AppLocalizations.of(context);
    final String? choice = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(t.unsavedTitle),
          content: Text(t.unsavedMsg),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop('discard'),
              child: Text(t.dontSave),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop('save'),
              child: Text(t.save),
            ),
          ],
        );
      },
    );
    if (!mounted) return;
    if (choice == 'save') {
      await _save();
      if (mounted) _popNow();
    } else if (choice == 'discard') {
      _popNow();
    }
  }

  /// 底部弹窗选择图片来源
  Future<void> _showImageSourceSheet() async {
    final AppLocalizations t = AppLocalizations.of(context);
    if (_images.length >= _maxImages) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(t.maxImages)));
      return;
    }
    final bool? fromAlbum = await showModalBottomSheet<bool>(
      context: context,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: Text(t.fromAlbum),
                onTap: () => Navigator.of(sheetContext).pop(true),
              ),
              ListTile(
                leading: const Icon(Icons.folder_open_outlined),
                title: Text(t.fromFile),
                onTap: () => Navigator.of(sheetContext).pop(false),
              ),
            ],
          ),
        );
      },
    );
    if (fromAlbum == null || !mounted) return;
    await _insertImage(fromAlbum: fromAlbum);
  }

  /// 选图、压缩、保存，并按光标位置插入到正文中
  Future<void> _insertImage({required bool fromAlbum}) async {
    final String? ref = await _imageService.pickAndSave(
      widget.note.id,
      fromAlbum: fromAlbum,
    );
    if (ref == null || !mounted) return;

    final int focusedSlot = _slots.indexWhere(
      (_TextSlot slot) => slot.focusNode.hasFocus,
    );
    final int imageIndex = _images.length;
    _images.add(ref);

    late _TextSlot afterSlot;
    setState(() {
      if (focusedSlot >= 0) {
        final _TextSlot slot = _slots[focusedSlot];
        final int blockIndex = _blockIndexOfSlot(focusedSlot);
        final int textLength = slot.controller.text.length;
        final TextSelection selection = slot.controller.selection;
        final int cursor = selection.isValid
            ? selection.baseOffset.clamp(0, textLength)
            : textLength;
        final String rawBefore = slot.controller.text.substring(0, cursor);
        final String after = slot.controller.text.substring(cursor);

        // 图片前先换行，保证图片独占一行
        final String before = rawBefore.isEmpty || rawBefore.endsWith('\n')
            ? rawBefore
            : '$rawBefore\n';

        slot.controller.value = TextEditingValue(
          text: before,
          selection: TextSelection.collapsed(offset: before.length),
        );
        (_blocks[blockIndex] as TextBlock).text = before;

        _blocks.insert(blockIndex + 1, ImageBlock(imageIndex));
        _blocks.insert(blockIndex + 2, TextBlock(after));
        afterSlot = _newSlot(after);
        _slots.insert(focusedSlot + 1, afterSlot);
      } else {
        // 没有焦点时插到最后一个文字段之后
        final int lastTextBlockIndex = _blocks.lastIndexWhere(
          (NoteBlock block) => block is TextBlock,
        );
        if (lastTextBlockIndex >= 0) {
          final int slotIndex = _slotIndexOfBlock(lastTextBlockIndex);
          final TextEditingController controller = _slots[slotIndex].controller;
          if (controller.text.isNotEmpty && !controller.text.endsWith('\n')) {
            controller.text = '${controller.text}\n';
          }
          (_blocks[lastTextBlockIndex] as TextBlock).text = controller.text;

          _blocks.insert(lastTextBlockIndex + 1, ImageBlock(imageIndex));
          _blocks.insert(lastTextBlockIndex + 2, TextBlock(''));
          afterSlot = _newSlot('');
          _slots.insert(slotIndex + 1, afterSlot);
        } else {
          _blocks.add(TextBlock(''));
          _slots.add(_newSlot(''));
          _blocks.add(ImageBlock(imageIndex));
          _blocks.add(TextBlock(''));
          afterSlot = _newSlot('');
          _slots.add(afterSlot);
        }
      }
    });

    // 插入后把光标送到图片下方的文字段
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      afterSlot.focusNode.requestFocus();
      afterSlot.controller.selection = const TextSelection.collapsed(offset: 0);
    });
  }

  /// 删除图片（不需要二次确认）
  Future<void> _removeImage(int blockIndex) async {
    if (_blocks[blockIndex] is! ImageBlock) return;
    final ImageBlock imageBlock = _blocks[blockIndex] as ImageBlock;
    final String ref = _images[imageBlock.imageIndex];

    setState(() {
      _images.removeAt(imageBlock.imageIndex);
      remapImageIndices(_blocks, imageBlock.imageIndex);
      _imageFutures.remove(ref);

      _blocks.removeAt(blockIndex);

      // 图片两侧的文字段合并，避免留下断裂的空段
      final bool canMerge =
          blockIndex > 0 &&
          blockIndex < _blocks.length &&
          _blocks[blockIndex - 1] is TextBlock &&
          _blocks[blockIndex] is TextBlock;
      if (canMerge) {
        final int aSlotIndex = _slotIndexOfBlock(blockIndex - 1);
        final _TextSlot aSlot = _slots[aSlotIndex];
        final _TextSlot bSlot = _slots[aSlotIndex + 1];
        final String merged =
            '${aSlot.controller.text}${bSlot.controller.text}';
        aSlot.controller.value = TextEditingValue(
          text: merged,
          selection: TextSelection.collapsed(offset: merged.length),
        );
        (_blocks[blockIndex - 1] as TextBlock).text = merged;
        _blocks.removeAt(blockIndex);

        bSlot.controller.dispose();
        bSlot.focusNode.dispose();
        _slots.removeAt(aSlotIndex + 1);
      }

      if (!_blocks.any((NoteBlock block) => block is TextBlock)) {
        _blocks.add(TextBlock(''));
        _slots.add(_newSlot(''));
      }
    });

    await _imageService.delete(ref);
  }

  Future<Uint8List?> _imageBytes(String ref) {
    return _imageFutures.putIfAbsent(ref, () => _imageService.loadBytes(ref));
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations t = AppLocalizations.of(context);
    return PopScope(
      canPop: _allowPop,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) return;
        _handleBack();
      },
      child: Scaffold(
        appBar: AppBar(title: Text(widget.note.title)),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: <Widget>[
                Text(t.noteBodyHint, style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                ..._buildBlocks(),
              ],
            ),
          ),
        ),
        bottomNavigationBar: BottomAppBar(
          child: Row(
            children: <Widget>[
              IconButton(
                tooltip: t.insertImage,
                onPressed: _showImageSourceSheet,
                icon: const Icon(Icons.add_photo_alternate_outlined),
              ),
              Text(
                '${_images.length}/$_maxImages',
                style: theme.textTheme.bodySmall,
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: const Icon(Icons.save_outlined),
                label: Text(t.save),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildBlocks() {
    final List<Widget> widgets = <Widget>[];
    for (int i = 0; i < _blocks.length; i++) {
      final NoteBlock block = _blocks[i];
      if (block is TextBlock) {
        widgets.add(_buildTextBlock(i));
      } else if (block is ImageBlock) {
        widgets.add(_buildImageBlock(i, block));
      }
    }
    return widgets;
  }

  Widget _buildTextBlock(int blockIndex) {
    final int slotIndex = _slotIndexOfBlock(blockIndex);
    if (slotIndex >= _slots.length) return const SizedBox.shrink();
    final _TextSlot slot = _slots[slotIndex];
    return KeyedSubtree(
      key: ValueKey<int>(slot.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: TextField(
          controller: slot.controller,
          focusNode: slot.focusNode,
          minLines: 1,
          maxLines: null,
          textInputAction: TextInputAction.newline,
          decoration: InputDecoration(
            isDense: true,
            hintText: AppLocalizations.of(context).inputHint,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 4,
              vertical: 8,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImageBlock(int blockIndex, ImageBlock block) {
    if (block.imageIndex >= _images.length) return const SizedBox.shrink();
    final String ref = _images[block.imageIndex];
    return Container(
      key: ValueKey<String>('img-${block.imageIndex}'),
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: FutureBuilder<Uint8List?>(
              future: _imageBytes(ref),
              builder:
                  (BuildContext context, AsyncSnapshot<Uint8List?> snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const SizedBox(
                        height: 160,
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    final Uint8List? bytes = snapshot.data;
                    if (bytes == null) {
                      return SizedBox(
                        height: 80,
                        child: Center(
                          child: Text(
                            AppLocalizations.of(context).imageMissing,
                          ),
                        ),
                      );
                    }
                    return Image.memory(
                      bytes,
                      width: double.infinity,
                      fit: BoxFit.contain,
                    );
                  },
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: AppLocalizations.of(context).delete,
            onPressed: () => _removeImage(blockIndex),
          ),
        ],
      ),
    );
  }
}
