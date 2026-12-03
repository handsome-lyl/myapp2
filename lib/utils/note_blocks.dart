/// 笔记正文的块结构：文字段 或 图片段。
///
/// 与笔记本程序保持一致的设计：正文保存为带 `![imgN]` 占位符的字符串，
/// 编辑时解析成块列表渲染，保存时再序列化回字符串。
library;

/// 正文块
sealed class NoteBlock {
  const NoteBlock();
}

/// 文字段
class TextBlock extends NoteBlock {
  TextBlock(this.text);
  String text;
}

/// 图片段，[imageIndex] 对应 Note.images 的下标
class ImageBlock extends NoteBlock {
  ImageBlock(this.imageIndex);
  int imageIndex;
}

final RegExp _imgPattern = RegExp(r'!\[img(\d+)\]');

/// 把 content 字符串解析为块列表
List<NoteBlock> parseNoteBlocks(String content) {
  final List<NoteBlock> result = <NoteBlock>[];
  int last = 0;
  for (final Match m in _imgPattern.allMatches(content)) {
    if (m.start > last) {
      result.add(TextBlock(content.substring(last, m.start)));
    }
    result.add(ImageBlock(int.parse(m.group(1)!)));
    last = m.end;
  }
  if (last < content.length) {
    result.add(TextBlock(content.substring(last)));
  }
  return result;
}

/// 把块列表序列化为 content 字符串
String serializeNoteBlocks(List<NoteBlock> blocks) {
  final StringBuffer buffer = StringBuffer();
  for (final NoteBlock block in blocks) {
    if (block is TextBlock) {
      buffer.write(block.text);
    } else if (block is ImageBlock) {
      buffer.write('![img${block.imageIndex}]');
    }
  }
  return buffer.toString();
}

/// 删除图片后重排块中的图片下标
void remapImageIndices(List<NoteBlock> blocks, int removedIndex) {
  for (final NoteBlock block in blocks) {
    if (block is ImageBlock && block.imageIndex > removedIndex) {
      block.imageIndex -= 1;
    }
  }
}
