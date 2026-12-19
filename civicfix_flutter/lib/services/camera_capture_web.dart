// Web live-camera using the browser's getUserMedia (works on desktop AND
// mobile browsers). Shows a live preview and captures a frame to JPEG — no
// gallery/file picker, so a photo can't be an old screenshot.
import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';
import 'dart:ui_web' as ui_web;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

Future<Uint8List?> captureFromCameraImpl(BuildContext context) {
  return showDialog<Uint8List?>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const _CameraDialog(),
  );
}

class _CameraDialog extends StatefulWidget {
  const _CameraDialog();
  @override
  State<_CameraDialog> createState() => _CameraDialogState();
}

class _CameraDialogState extends State<_CameraDialog> {
  late final String _viewType;
  late final web.HTMLVideoElement _video;
  web.MediaStream? _stream;
  String? _error;
  bool _starting = true;

  @override
  void initState() {
    super.initState();
    _viewType = 'civicfix-cam-${DateTime.now().microsecondsSinceEpoch}';
    _video = web.HTMLVideoElement()
      ..autoplay = true
      ..muted = true;
    _video.setAttribute('playsinline', 'true');
    _video.style.setProperty('width', '100%');
    _video.style.setProperty('height', '100%');
    _video.style.setProperty('object-fit', 'cover');
    ui_web.platformViewRegistry
        .registerViewFactory(_viewType, (int id) => _video);
    _start();
  }

  Future<void> _start() async {
    try {
      // Ask for the REAR camera on phones ("environment"); "ideal" so laptops
      // with only a front camera still work.
      final videoConstraints = <String, Object>{
        'facingMode': <String, Object>{'ideal': 'environment'},
      }.jsify();
      final constraints = web.MediaStreamConstraints(
          video: videoConstraints ?? true.toJS, audio: false.toJS);
      final stream = await web.window.navigator.mediaDevices
          .getUserMedia(constraints)
          .toDart;
      _stream = stream;
      _video.srcObject = stream;
      if (mounted) setState(() => _starting = false);
    } catch (_) {
      if (mounted) {
        setState(() {
          _error =
              'Could not open the camera. Allow camera access in the browser, then try again.';
          _starting = false;
        });
      }
    }
  }

  Future<void> _capture() async {
    try {
      final w = _video.videoWidth;
      final h = _video.videoHeight;
      if (w == 0 || h == 0) return;
      final canvas = web.HTMLCanvasElement()
        ..width = w
        ..height = h;
      final ctx = canvas.getContext('2d') as web.CanvasRenderingContext2D;
      ctx.drawImage(_video, 0, 0);
      final dataUrl = canvas.toDataURL('image/jpeg', 0.8.toJS);
      final comma = dataUrl.indexOf(',');
      final b64 = comma >= 0 ? dataUrl.substring(comma + 1) : dataUrl;
      final bytes = base64Decode(b64);
      _stopStream();
      if (mounted) Navigator.of(context).pop(bytes);
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not capture the photo. Try again.');
    }
  }

  void _stopStream() {
    try {
      final tracks = _stream?.getTracks().toDart;
      if (tracks != null) {
        for (final t in tracks) {
          t.stop();
        }
      }
    } catch (_) {}
    _stream = null;
  }

  @override
  void dispose() {
    _stopStream();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 10, 8),
              child: Row(
                children: [
                  const Icon(Icons.photo_camera_rounded, size: 20),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text('Take a live photo',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () {
                      _stopStream();
                      Navigator.of(context).pop(null);
                    },
                  ),
                ],
              ),
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: Container(
                  color: Colors.black,
                  child: _error != null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Text(_error!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.white)),
                          ),
                        )
                      : _starting
                          ? const Center(
                              child: CircularProgressIndicator(color: Colors.white))
                          : HtmlElementView(viewType: _viewType),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        _stopStream();
                        Navigator.of(context).pop(null);
                      },
                      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: (_error != null || _starting) ? null : _capture,
                      icon: const Icon(Icons.camera_rounded, size: 18),
                      label: const Text('Capture'),
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
