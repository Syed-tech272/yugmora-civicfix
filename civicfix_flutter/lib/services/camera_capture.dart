// Live camera capture with a platform-appropriate implementation:
//  - Web (desktop + mobile browsers): an in-app getUserMedia camera with a
//    live preview and a Capture button — no gallery, so photos can't be faked.
//  - Other platforms: falls back to the OS camera via image_picker.
import 'dart:typed_data';
import 'package:flutter/widgets.dart';

import 'camera_capture_stub.dart'
    if (dart.library.js_interop) 'camera_capture_web.dart';

/// Opens the live camera and returns the captured JPEG bytes, or null if the
/// user cancelled / it couldn't open.
Future<Uint8List?> captureFromCamera(BuildContext context) =>
    captureFromCameraImpl(context);
