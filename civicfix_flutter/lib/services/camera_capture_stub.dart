// Non-web fallback: OS camera via image_picker (gallery still excluded).
import 'dart:typed_data';
import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';

Future<Uint8List?> captureFromCameraImpl(BuildContext context) async {
  final f = await ImagePicker().pickImage(
    source: ImageSource.camera,
    preferredCameraDevice: CameraDevice.rear,
    imageQuality: 80,
  );
  if (f == null) return null;
  return f.readAsBytes();
}
