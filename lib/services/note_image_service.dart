import 'note_image_service_base.dart';
import 'note_image_service_io.dart'
    if (dart.library.js_interop) 'note_image_service_web.dart'
    as impl;

export 'note_image_service_base.dart';

NoteImageService createNoteImageService() => impl.createNoteImageService();
