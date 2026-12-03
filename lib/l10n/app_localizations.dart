import 'package:flutter/material.dart';

/// 应用多语言文案。
///
/// 支持简体中文、英文、越南语、印尼语、泰语；
/// 界面文案统一从这里取，数据层（课程名、推荐教程标题）保持原文。
class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static const List<Locale> supportedLocales = <Locale>[
    Locale('zh'),
    Locale('en'),
    Locale('vi'),
    Locale('id'),
    Locale('th'),
  ];

  /// 语言菜单展示用的本地名称
  static const Map<String, String> nativeNames = <String, String>{
    'zh': '简体中文',
    'en': 'English',
    'vi': 'Tiếng Việt',
    'id': 'Bahasa Indonesia',
    'th': 'ไทย',
  };

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  String _v(String key) {
    return _all[locale.languageCode]?[key] ?? _all['zh']![key] ?? key;
  }

  String _f(String key, Map<String, String> args) {
    String text = _v(key);
    args.forEach((String name, String value) {
      text = text.replaceAll('{$name}', value);
    });
    return text;
  }

  String get appTitle => _v('appTitle');
  String get emptyCourses => _v('emptyCourses');
  String get addCourse => _v('addCourse');
  String get courseNameHint => _v('courseNameHint');
  String get notFoundCourse => _v('notFoundCourse');
  String get enterCourseName => _v('enterCourseName');
  String get cancel => _v('cancel');
  String get confirm => _v('confirm');
  String get delete => _v('delete');
  String get rename => _v('rename');
  String get moreActions => _v('moreActions');
  String get deleteCourseTitle => _v('deleteCourseTitle');
  String get deleteTooltip => _v('deleteTooltip');
  String get courseIntro => _v('courseIntro');
  String get notes => _v('notes');
  String get tutorials => _v('tutorials');
  String get loadingIntro => _v('loadingIntro');
  String get introNotFound => _v('introNotFound');
  String get networkError => _v('networkError');
  String get viewOnBaike => _v('viewOnBaike');
  String get viewBaikeEntry => _v('viewBaikeEntry');
  String get noIntro => _v('noIntro');
  String get notInLibrary => _v('notInLibrary');
  String get sourceLocal => _v('sourceLocal');
  String get sourceBaike => _v('sourceBaike');
  String get addNote => _v('addNote');
  String get noteTitleHint => _v('noteTitleHint');
  String get renameNote => _v('renameNote');
  String get newTitleHint => _v('newTitleHint');
  String get deleteNoteTitle => _v('deleteNoteTitle');
  String get emptyNotes => _v('emptyNotes');
  String get untitledNote => _v('untitledNote');
  String get noteBodyHint => _v('noteBodyHint');
  String get inputHint => _v('inputHint');
  String get insertImage => _v('insertImage');
  String get fromAlbum => _v('fromAlbum');
  String get fromFile => _v('fromFile');
  String get save => _v('save');
  String get saved => _v('saved');
  String get unsavedTitle => _v('unsavedTitle');
  String get unsavedMsg => _v('unsavedMsg');
  String get dontSave => _v('dontSave');
  String get imageMissing => _v('imageMissing');
  String get maxImages => _v('maxImages');
  String get language => _v('language');

  String alreadyInList(String name) =>
      _f('alreadyInList', <String, String>{'name': name});
  String deleted(String name) => _f('deleted', <String, String>{'name': name});
  String deleteCourseMsg(String name) =>
      _f('deleteCourseMsg', <String, String>{'name': name});
  String deleteCourseNotesMsg(String name, int count) => _f(
    'deleteCourseNotesMsg',
    <String, String>{'name': name, 'count': '$count'},
  );
  String noteListTitle(String course) =>
      _f('noteListTitle', <String, String>{'course': course});
  String deleteNoteMsg(String title) =>
      _f('deleteNoteMsg', <String, String>{'title': title});
  String updatedAt(String time) =>
      _f('updatedAt', <String, String>{'time': time});

  static const Map<String, Map<String, String>>
  _all = <String, Map<String, String>>{
    'zh': <String, String>{
      'appTitle': '我的培养方案',
      'emptyCourses': '请添加您的课程',
      'addCourse': '添加课程',
      'courseNameHint': '输入课程名称，如 数据结构',
      'notFoundCourse': '未找到课程，请从联想列表中选择',
      'enterCourseName': '请输入课程名称',
      'cancel': '取消',
      'confirm': '确定',
      'delete': '删除',
      'rename': '重命名',
      'moreActions': '更多操作',
      'deleteCourseTitle': '删除课程',
      'deleteTooltip': '删除课程',
      'courseIntro': '课程简介',
      'notes': '笔记',
      'tutorials': '推荐教程',
      'loadingIntro': '正在获取课程介绍…',
      'introNotFound': '未找到该课程的百科条目',
      'networkError': '网络请求失败',
      'viewOnBaike': '在百度百科中查看',
      'viewBaikeEntry': '查看百科词条',
      'noIntro': '暂无介绍',
      'notInLibrary': '该课程暂未收录本地课程库',
      'sourceLocal': '内置课程库',
      'sourceBaike': '百度百科',
      'addNote': '添加笔记',
      'noteTitleHint': '输入笔记标题',
      'renameNote': '重命名笔记',
      'newTitleHint': '输入新的标题',
      'deleteNoteTitle': '删除笔记',
      'emptyNotes': '还没有笔记，点击右下角添加',
      'untitledNote': '未命名笔记',
      'noteBodyHint': '正文（把光标放到插入点，再点左下角插入图片）',
      'inputHint': '在此输入文字…',
      'insertImage': '插入图片',
      'fromAlbum': '从相册选择',
      'fromFile': '从文件选择',
      'save': '保存',
      'saved': '已保存',
      'unsavedTitle': '是否保存？',
      'unsavedMsg': '当前笔记有未保存的修改。',
      'dontSave': '不保存',
      'imageMissing': '图片已丢失',
      'maxImages': '每篇笔记最多插入 20 张图片',
      'language': '语言',
      'alreadyInList': '「{name}」已在列表中',
      'deleted': '已删除「{name}」',
      'deleteCourseMsg': '确定要从培养方案中删除「{name}」吗？',
      'deleteCourseNotesMsg': '确定要从培养方案中删除「{name}」吗？\n该课程下的 {count} 条笔记将一并删除。',
      'noteListTitle': '{course} · 笔记',
      'deleteNoteMsg': '确定要删除笔记「{title}」吗？',
      'updatedAt': '更新于 {time}',
    },
    'en': <String, String>{
      'appTitle': 'My Curriculum',
      'emptyCourses': 'Please add your courses',
      'addCourse': 'Add Course',
      'courseNameHint': 'Enter a course name, e.g. Data Structures',
      'notFoundCourse':
          'Course not found. Please pick one from the suggestions.',
      'enterCourseName': 'Please enter a course name',
      'cancel': 'Cancel',
      'confirm': 'OK',
      'delete': 'Delete',
      'rename': 'Rename',
      'moreActions': 'More',
      'deleteCourseTitle': 'Delete course',
      'deleteTooltip': 'Delete course',
      'courseIntro': 'Course Overview',
      'notes': 'Notes',
      'tutorials': 'Recommended Courses',
      'loadingIntro': 'Loading course overview…',
      'introNotFound': 'No encyclopedia entry found for this course',
      'networkError': 'Network request failed',
      'viewOnBaike': 'View on Baidu Baike',
      'viewBaikeEntry': 'View encyclopedia entry',
      'noIntro': 'No overview available',
      'notInLibrary': 'This course is not in the built-in library yet',
      'sourceLocal': 'Built-in library',
      'sourceBaike': 'Baidu Baike',
      'addNote': 'Add note',
      'noteTitleHint': 'Enter a note title',
      'renameNote': 'Rename note',
      'newTitleHint': 'Enter a new title',
      'deleteNoteTitle': 'Delete note',
      'emptyNotes': 'No notes yet. Tap + to add one.',
      'untitledNote': 'Untitled note',
      'noteBodyHint':
          'Body (place the cursor, then insert an image from bottom-left)',
      'inputHint': 'Type here…',
      'insertImage': 'Insert image',
      'fromAlbum': 'Choose from gallery',
      'fromFile': 'Choose from files',
      'save': 'Save',
      'saved': 'Saved',
      'unsavedTitle': 'Save changes?',
      'unsavedMsg': 'You have unsaved changes in this note.',
      'dontSave': "Don't save",
      'imageMissing': 'Image missing',
      'maxImages': 'Up to 20 images per note',
      'language': 'Language',
      'alreadyInList': '"{name}" is already in the list',
      'deleted': 'Deleted "{name}"',
      'deleteCourseMsg': 'Remove "{name}" from your curriculum?',
      'deleteCourseNotesMsg': 'Remove "{name}" from your curriculum?\n{count} note(s) under this course will be deleted too.',
      'noteListTitle': '{course} · Notes',
      'deleteNoteMsg': 'Delete note "{title}"?',
      'updatedAt': 'Updated {time}',
    },
    'vi': <String, String>{
      'appTitle': 'Kế hoạch học tập',
      'emptyCourses': 'Vui lòng thêm môn học của bạn',
      'addCourse': 'Thêm môn học',
      'courseNameHint': 'Nhập tên môn học, ví dụ Cấu trúc dữ liệu',
      'notFoundCourse': 'Không tìm thấy môn học. Vui lòng chọn từ gợi ý.',
      'enterCourseName': 'Vui lòng nhập tên môn học',
      'cancel': 'Hủy',
      'confirm': 'Đồng ý',
      'delete': 'Xóa',
      'rename': 'Đổi tên',
      'moreActions': 'Thêm',
      'deleteCourseTitle': 'Xóa môn học',
      'deleteTooltip': 'Xóa môn học',
      'courseIntro': 'Giới thiệu môn học',
      'notes': 'Ghi chú',
      'tutorials': 'Khóa học gợi ý',
      'loadingIntro': 'Đang tải giới thiệu môn học…',
      'introNotFound': 'Không tìm thấy mục từ bách khoa cho môn học này',
      'networkError': 'Yêu cầu mạng thất bại',
      'viewOnBaike': 'Xem trên Baidu Baike',
      'viewBaikeEntry': 'Xem mục từ bách khoa',
      'noIntro': 'Chưa có giới thiệu',
      'notInLibrary': 'Môn học này chưa có trong thư viện tích hợp',
      'sourceLocal': 'Thư viện tích hợp',
      'sourceBaike': 'Baidu Baike',
      'addNote': 'Thêm ghi chú',
      'noteTitleHint': 'Nhập tiêu đề ghi chú',
      'renameNote': 'Đổi tên ghi chú',
      'newTitleHint': 'Nhập tiêu đề mới',
      'deleteNoteTitle': 'Xóa ghi chú',
      'emptyNotes': 'Chưa có ghi chú. Nhấn + để thêm.',
      'untitledNote': 'Ghi chú chưa đặt tên',
      'noteBodyHint': 'Nội dung (đặt con trỏ rồi chèn ảnh ở góc dưới bên trái)',
      'inputHint': 'Nhập nội dung tại đây…',
      'insertImage': 'Chèn ảnh',
      'fromAlbum': 'Chọn từ thư viện ảnh',
      'fromFile': 'Chọn từ tệp',
      'save': 'Lưu',
      'saved': 'Đã lưu',
      'unsavedTitle': 'Lưu thay đổi?',
      'unsavedMsg': 'Ghi chú có thay đổi chưa được lưu.',
      'dontSave': 'Không lưu',
      'imageMissing': 'Ảnh bị mất',
      'maxImages': 'Tối đa 20 ảnh mỗi ghi chú',
      'language': 'Ngôn ngữ',
      'alreadyInList': '"{name}" đã có trong danh sách',
      'deleted': 'Đã xóa "{name}"',
      'deleteCourseMsg': 'Xóa "{name}" khỏi kế hoạch học tập?',
      'deleteCourseNotesMsg': 'Xóa "{name}" khỏi kế hoạch học tập?\n{count} ghi chú của môn này cũng sẽ bị xóa.',
      'noteListTitle': '{course} · Ghi chú',
      'deleteNoteMsg': 'Xóa ghi chú "{title}"?',
      'updatedAt': 'Cập nhật {time}',
    },
    'id': <String, String>{
      'appTitle': 'Rencana Studi Saya',
      'emptyCourses': 'Silakan tambah mata kuliah Anda',
      'addCourse': 'Tambah Mata Kuliah',
      'courseNameHint': 'Masukkan nama mata kuliah, mis. Struktur Data',
      'notFoundCourse': 'Mata kuliah tidak ditemukan. Pilih dari saran.',
      'enterCourseName': 'Masukkan nama mata kuliah',
      'cancel': 'Batal',
      'confirm': 'OK',
      'delete': 'Hapus',
      'rename': 'Ganti nama',
      'moreActions': 'Lainnya',
      'deleteCourseTitle': 'Hapus mata kuliah',
      'deleteTooltip': 'Hapus mata kuliah',
      'courseIntro': 'Ringkasan Mata Kuliah',
      'notes': 'Catatan',
      'tutorials': 'Kursus Rekomendasi',
      'loadingIntro': 'Memuat ringkasan mata kuliah…',
      'introNotFound':
          'Entri ensiklopedia untuk mata kuliah ini tidak ditemukan',
      'networkError': 'Permintaan jaringan gagal',
      'viewOnBaike': 'Lihat di Baidu Baike',
      'viewBaikeEntry': 'Lihat entri ensiklopedia',
      'noIntro': 'Belum ada ringkasan',
      'notInLibrary': 'Mata kuliah ini belum ada di perpustakaan bawaan',
      'sourceLocal': 'Perpustakaan bawaan',
      'sourceBaike': 'Baidu Baike',
      'addNote': 'Tambah catatan',
      'noteTitleHint': 'Masukkan judul catatan',
      'renameNote': 'Ganti nama catatan',
      'newTitleHint': 'Masukkan judul baru',
      'deleteNoteTitle': 'Hapus catatan',
      'emptyNotes': 'Belum ada catatan. Ketuk + untuk menambah.',
      'untitledNote': 'Catatan tanpa judul',
      'noteBodyHint':
          'Isi (letakkan kursor, lalu sisipkan gambar dari kiri bawah)',
      'inputHint': 'Tulis di sini…',
      'insertImage': 'Sisipkan gambar',
      'fromAlbum': 'Pilih dari galeri',
      'fromFile': 'Pilih dari file',
      'save': 'Simpan',
      'saved': 'Tersimpan',
      'unsavedTitle': 'Simpan perubahan?',
      'unsavedMsg': 'Ada perubahan yang belum disimpan.',
      'dontSave': 'Jangan simpan',
      'imageMissing': 'Gambar hilang',
      'maxImages': 'Maksimal 20 gambar per catatan',
      'language': 'Bahasa',
      'alreadyInList': '"{name}" sudah ada dalam daftar',
      'deleted': '"{name}" dihapus',
      'deleteCourseMsg': 'Hapus "{name}" dari rencana studi?',
      'deleteCourseNotesMsg': 'Hapus "{name}" dari rencana studi?\n{count} catatan pada mata kuliah ini juga akan dihapus.',
      'noteListTitle': '{course} · Catatan',
      'deleteNoteMsg': 'Hapus catatan "{title}"?',
      'updatedAt': 'Diperbarui {time}',
    },
    'th': <String, String>{
      'appTitle': 'หลักสูตรของฉัน',
      'emptyCourses': 'กรุณาเพิ่มรายวิชาของคุณ',
      'addCourse': 'เพิ่มรายวิชา',
      'courseNameHint': 'กรอกชื่อรายวิชา เช่น โครงสร้างข้อมูล',
      'notFoundCourse': 'ไม่พบรายวิชา กรุณาเลือกจากรายการแนะนำ',
      'enterCourseName': 'กรุณากรอกชื่อรายวิชา',
      'cancel': 'ยกเลิก',
      'confirm': 'ตกลง',
      'delete': 'ลบ',
      'rename': 'เปลี่ยนชื่อ',
      'moreActions': 'เพิ่มเติม',
      'deleteCourseTitle': 'ลบรายวิชา',
      'deleteTooltip': 'ลบรายวิชา',
      'courseIntro': 'ภาพรวมรายวิชา',
      'notes': 'บันทึก',
      'tutorials': 'คอร์สแนะนำ',
      'loadingIntro': 'กำลังโหลดภาพรวมรายวิชา…',
      'introNotFound': 'ไม่พบข้อมูลสารานุกรมสำหรับรายวิชานี้',
      'networkError': 'การเชื่อมต่อเครือข่ายล้มเหลว',
      'viewOnBaike': 'ดูใน Baidu Baike',
      'viewBaikeEntry': 'ดูรายการสารานุกรม',
      'noIntro': 'ยังไม่มีข้อมูล',
      'notInLibrary': 'รายวิชานี้ยังไม่มีในคลังรายวิชาของแอป',
      'sourceLocal': 'คลังรายวิชาในแอป',
      'sourceBaike': 'Baidu Baike',
      'addNote': 'เพิ่มบันทึก',
      'noteTitleHint': 'กรอกชื่อบันทึก',
      'renameNote': 'เปลี่ยนชื่อบันทึก',
      'newTitleHint': 'กรอกชื่อใหม่',
      'deleteNoteTitle': 'ลบบันทึก',
      'emptyNotes': 'ยังไม่มีบันทึก แตะ + เพื่อเพิ่ม',
      'untitledNote': 'บันทึกไม่มีชื่อ',
      'noteBodyHint': 'เนื้อหา (วางเคอร์เซอร์แล้วแทรกรูปจากมุมล่างซ้าย)',
      'inputHint': 'พิมพ์ที่นี่…',
      'insertImage': 'แทรกรูปภาพ',
      'fromAlbum': 'เลือกจากอัลบั้ม',
      'fromFile': 'เลือกจากไฟล์',
      'save': 'บันทึก',
      'saved': 'บันทึกแล้ว',
      'unsavedTitle': 'บันทึกการเปลี่ยนแปลงหรือไม่?',
      'unsavedMsg': 'มีข้อมูลที่ยังไม่ได้บันทึก',
      'dontSave': 'ไม่บันทึก',
      'imageMissing': 'รูปภาพหายไป',
      'maxImages': 'สูงสุด 20 รูปต่อบันทึก',
      'language': 'ภาษา',
      'alreadyInList': '"{name}" มีอยู่ในรายการแล้ว',
      'deleted': 'ลบ "{name}" แล้ว',
      'deleteCourseMsg': 'ลบ "{name}" ออกจากหลักสูตรหรือไม่?',
      'deleteCourseNotesMsg': 'ลบ "{name}" ออกจากหลักสูตรหรือไม่?\nบันทึก {count} รายการจะถูกลบด้วย',
      'noteListTitle': '{course} · บันทึก',
      'deleteNoteMsg': 'ลบบันทึก "{title}"?',
      'updatedAt': 'อัปเดต {time}',
    },
  };
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return AppLocalizations.supportedLocales.any(
      (Locale item) => item.languageCode == locale.languageCode,
    );
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
