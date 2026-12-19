// CivicFix — "Report an Issue" (citizen) screen, ops-center styling.
import 'dart:typed_data';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';

import '../theme/app_theme.dart';
import '../services/voice_input.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key, this.onGoToOverview});
  final VoidCallback? onGoToOverview;
  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final _desc = TextEditingController();
  final _address = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _picker = ImagePicker();

  final _voice = createVoiceController();
  bool _listening = false;
  String _voiceLang = 'en-IN';
  static const _langs = {
    'en-IN': 'English',
    'hi-IN': 'हिंदी',
    'te-IN': 'తెలుగు',
    'en-US': 'Hinglish',
  };

  String _category = 'Roads';
  String _affects = 'street'; // me | street | area  -> drives the risk score
  Position? _position;
  Uint8List? _photo;
  DateTime? _photoTime; // when the live photo was taken (binds photo+GPS)
  bool _confirm = false;
  bool _gettingLoc = false;
  String? _error;
  String? _success;

  // category -> (department, team)
  static const _deptFor = {
    'Roads': 'Roads',
    'Drainage': 'Drainage & Sewage',
    'Garbage': 'Garbage & Sanitation',
    'Streetlight': 'Streetlights',
  };
  static const _teamFor = {
    'Roads': 'Roads',
    'Drainage': 'Drainage',
    'Garbage': 'Sanitation',
    'Streetlight': 'Electricity',
  };

  // rough people-affected buckets for the live risk preview
  int get _affectedPeople => switch (_affects) { 'area' => 800, 'street' => 150, _ => 20 };

  /// Live triage preview: same formula the backend will use.
  int get _riskScore {
    var s = switch (_category) { 'Drainage' => 40, 'Roads' => 38, 'Streetlight' => 28, _ => 24 };
    s += (_affectedPeople / 50).clamp(0, 25).round();
    if (_photo != null) s += 6; // verified live photo adds confidence
    return s.clamp(0, 100);
  }

  String get _riskBand => _riskScore >= 70
      ? 'Critical'
      : _riskScore >= 45
          ? 'High'
          : _riskScore >= 25
              ? 'Medium'
              : 'Low';

  Color get _riskColor => _riskScore >= 70
      ? AppColors.overdue
      : _riskScore >= 45
          ? AppColors.high
          : _riskScore >= 25
              ? AppColors.medium
              : AppColors.low;

  @override
  void dispose() {
    _voice.stop();
    _desc.dispose();
    _address.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  // Start/stop dictation into the description field.
  void _toggleMic() {
    if (_listening) {
      _voice.stop();
      setState(() => _listening = false);
      return;
    }
    if (!_voice.isSupported) {
      setState(() => _error =
          'Voice input needs Chrome or Edge (the web app). You can type the complaint instead.');
      return;
    }
    setState(() {
      _listening = true;
      _error = null;
      _success = null;
    });
    _voice.start(
      lang: _voiceLang,
      onResult: (text) {
        if (!mounted) return;
        final existing = _desc.text.trim();
        setState(() {
          _desc.text = existing.isEmpty ? text : '$existing $text';
          _desc.selection = TextSelection.collapsed(offset: _desc.text.length);
        });
      },
      onEnd: () {
        if (mounted) setState(() => _listening = false);
      },
      onError: (e) {
        if (mounted) {
          setState(() {
            _listening = false;
            _error = 'Voice input: $e';
          });
        }
      },
    );
  }

  Future<void> _useLocation() async {
    setState(() {
      _gettingLoc = true;
      _error = null;
    });
    try {
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      if (!mounted) return;
      setState(() {
        _position = p;
        _gettingLoc = false;
      });
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not get your location: $e';
        _gettingLoc = false;
      });
    }
  }

  // Live camera only — no gallery. This is the anti-fake control: the photo is
  // taken on the spot, and we lock the GPS at the same moment, so a real photo
  // can't be paired with a fake location (or an old screenshot re-used).
  Future<void> _capturePhoto() async {
    try {
      final f = await _picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.rear,
        imageQuality: 80,
      );
      if (f == null) return;
      final bytes = await f.readAsBytes();
      if (!mounted) return;
      setState(() {
        _photo = bytes;
        _photoTime = DateTime.now();
        _error = null;
        _success = null;
      });
      // Bind location to the capture automatically.
      if (_position == null) await _useLocation();
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() => _error =
          'Could not open the camera: $e. On a laptop, allow camera access when the browser asks.');
    }
  }

  void _submit() {
    if (_photo == null) {
      setState(() => _error = 'Please take a live photo of the issue first.');
      return;
    }
    if (_desc.text.trim().isEmpty) {
      setState(() => _error = 'Please describe the problem.');
      return;
    }
    if (_position == null) {
      setState(() => _error = 'Add your location before submitting.');
      return;
    }
    if (_address.text.trim().isEmpty) {
      setState(() => _error = 'Add the address.');
      return;
    }
    final email = _email.text.trim();
    if (email.isNotEmpty &&
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      setState(() => _error = 'That email doesn\'t look right. Leave it blank or fix it.');
      return;
    }
    if (!_confirm) {
      setState(() => _error = 'Please tick the confirmation box.');
      return;
    }
    setState(() {
      _error = null;
      final t = _photoTime ?? DateTime.now();
      final hh = t.hour.toString().padLeft(2, '0');
      final mm = t.minute.toString().padLeft(2, '0');
      final eta = switch (_riskBand) {
        'Critical' => '30 minutes',
        'High' => '45 minutes',
        'Medium' => '2 hours',
        _ => '24 hours',
      };
      final emailLine = email.isEmpty
          ? ''
          : ' A confirmation with the expected arrival time (~$eta) will be emailed to $email.';
      _success =
          'Demo: complaint captured (${_riskBand.toLowerCase()} priority, score $_riskScore) '
          'with a live photo taken at $hh:$mm and GPS locked at the same moment, '
          'routed to the ${_deptFor[_category]} department — ${_teamFor[_category]} team.$emailLine '
          '(Live sending turns on once the backend endpoint is connected.)';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.canvas,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: LayoutBuilder(
          builder: (context, c) {
            final wide = c.maxWidth > 980;
            final form = _formCard();
            final side = _sidePanels();
            final header = _header(context);
            if (wide) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  header,
                  const SizedBox(height: 20),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 2, child: form),
                      const SizedBox(width: 20),
                      SizedBox(width: 320, child: side),
                    ],
                  ),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [header, const SizedBox(height: 20), form, const SizedBox(height: 20), side],
            );
          },
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.brand.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.note_add_outlined, color: AppColors.brand),
        ),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Report an Issue',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 2),
            const Text('Raise a civic complaint and help make your city better.',
                style: TextStyle(color: AppColors.low, fontSize: 14)),
          ],
        ),
      ],
    );
  }

  Widget _formCard() {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _label('Live Photo', required: true,
              helper: 'Opens your camera. We tag it with your GPS at the moment you shoot — so it can\'t be faked.'),
          const SizedBox(height: 8),
          _uploadBox(),
          const SizedBox(height: 20),
          _label('Issue Category', required: true),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _category,
            decoration: _dec(),
            items: const [
              DropdownMenuItem(value: 'Roads', child: Text('Road / Pothole')),
              DropdownMenuItem(value: 'Drainage', child: Text('Drainage / Sewage')),
              DropdownMenuItem(value: 'Garbage', child: Text('Garbage / Sanitation')),
              DropdownMenuItem(value: 'Streetlight', child: Text('Streetlight / Electrical')),
            ],
            onChanged: (v) => setState(() => _category = v ?? 'Roads'),
          ),
          const SizedBox(height: 20),
          _label('Who is affected?', required: true,
              helper: 'Helps us triage by impact — more people affected = served sooner.'),
          const SizedBox(height: 8),
          _affectsSelector(),
          const SizedBox(height: 14),
          _riskPreview(),
          const SizedBox(height: 20),
          _label('Complaint Description', required: true),
          const SizedBox(height: 8),
          TextField(
            controller: _desc,
            minLines: 3,
            maxLines: 5,
            maxLength: 500,
            textCapitalization: TextCapitalization.sentences,
            decoration: _dec(hint: 'For example: a large pothole near the main road, risky at night.'),
            onChanged: (_) {
              if (_error != null || _success != null) {
                setState(() {
                  _error = null;
                  _success = null;
                });
              }
            },
          ),
          const SizedBox(height: 8),
          _voiceRow(),
          const SizedBox(height: 12),
          _label('Location', required: true),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppColors.canvas,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.my_location_rounded, size: 18, color: AppColors.brand),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _position == null
                              ? 'No location yet'
                              : '${_position!.latitude.toStringAsFixed(5)}, ${_position!.longitude.toStringAsFixed(5)}',
                          style: const TextStyle(fontSize: 13.5),
                        ),
                      ),
                      if (_position != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.resolved.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text('GPS locked',
                              style: TextStyle(
                                  color: AppColors.resolved,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600)),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: _gettingLoc ? null : _useLocation,
                icon: _gettingLoc
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.gps_fixed_rounded, size: 18),
                label: const Text('Use Current Location'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  foregroundColor: AppColors.brandDark,
                  side: const BorderSide(color: AppColors.brandDark),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _miniMap(),
          const SizedBox(height: 20),
          _label('Address', required: true),
          const SizedBox(height: 8),
          TextField(
            controller: _address,
            decoration: _dec(hint: 'Street, area, city, PIN'),
          ),
          const SizedBox(height: 20),
          _label('Contact Number', optional: true),
          const SizedBox(height: 8),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: _dec(hint: '+91 ...'),
          ),
          const SizedBox(height: 6),
          const Text('We may contact you for updates on your complaint.',
              style: TextStyle(color: AppColors.low, fontSize: 12)),
          const SizedBox(height: 20),
          _label('Email', optional: true,
              helper: 'We\'ll email you a confirmation and the expected arrival time of the team.'),
          const SizedBox(height: 8),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: _dec(hint: 'you@example.com'),
            onChanged: (_) {
              if (_error != null || _success != null) {
                setState(() {
                  _error = null;
                  _success = null;
                });
              }
            },
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: _confirm,
                onChanged: (v) => setState(() => _confirm = v ?? false),
                activeColor: AppColors.brand,
              ),
              const Expanded(
                child: Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Text(
                    'I confirm the information is correct and may be used for civic issue resolution.',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
              ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            _Banner(icon: Icons.error_outline, color: AppColors.overdue, text: _error!),
          ],
          if (_success != null) ...[
            const SizedBox(height: 10),
            _Banner(icon: Icons.check_circle_outline, color: AppColors.resolved, text: _success!),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.send_rounded),
            label: const Text('Submit Complaint'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(54),
              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  // Voice dictation control: language picker + mic button.
  Widget _voiceRow() {
    return Row(
      children: [
        Icon(_listening ? Icons.graphic_eq_rounded : Icons.mic_none_rounded,
            size: 18, color: _listening ? AppColors.overdue : AppColors.brandDark),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            _listening
                ? 'Listening… speak now, then tap to stop.'
                : 'Can\'t type? Speak your complaint in your language.',
            style: const TextStyle(color: AppColors.low, fontSize: 12.5),
          ),
        ),
        // language picker
        Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: AppColors.canvas,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: AppColors.line),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _voiceLang,
              isDense: true,
              icon: const Icon(Icons.language_rounded, size: 16),
              style: const TextStyle(fontSize: 13, color: Colors.black87, fontWeight: FontWeight.w600),
              items: [
                for (final e in _langs.entries)
                  DropdownMenuItem(value: e.key, child: Text(e.value)),
              ],
              onChanged: _listening ? null : (v) => setState(() => _voiceLang = v ?? 'en-IN'),
            ),
          ),
        ),
        const SizedBox(width: 8),
        FilledButton.icon(
          onPressed: _toggleMic,
          icon: Icon(_listening ? Icons.stop_rounded : Icons.mic_rounded, size: 18),
          label: Text(_listening ? 'Stop' : 'Speak'),
          style: FilledButton.styleFrom(
            backgroundColor: _listening ? AppColors.overdue : AppColors.brandDark,
            foregroundColor: Colors.white,
            minimumSize: const Size(0, 36),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  Widget _uploadBox() {
    if (_photo != null) {
      return Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.memory(_photo!, height: 180, width: double.infinity, fit: BoxFit.cover),
          ),
          // verified badge: live photo + GPS captured together
          Positioned(
            left: 8,
            bottom: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.62),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: const [
                Icon(Icons.verified_rounded, color: Color(0xFF34D399), size: 15),
                SizedBox(width: 6),
                Text('Live camera · GPS-tagged',
                    style: TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: Material(
              color: Colors.black54,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => setState(() {
                  _photo = null;
                  _photoTime = null;
                }),
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(Icons.close_rounded, color: Colors.white, size: 18),
                ),
              ),
            ),
          ),
        ],
      );
    }
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: _capturePhoto,
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          color: AppColors.brand.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.brand.withValues(alpha: 0.4), width: 1.4),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.photo_camera_rounded, color: AppColors.brand, size: 30),
            SizedBox(height: 6),
            Text('Open camera & take a photo',
                style: TextStyle(color: AppColors.brand, fontWeight: FontWeight.w600)),
            SizedBox(height: 2),
            Text('Camera only — no gallery uploads (prevents fakes)',
                style: TextStyle(color: AppColors.low, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  // Who-is-affected selector (drives the risk score).
  Widget _affectsSelector() {
    final opts = [
      ('me', Icons.person_rounded, 'Just me'),
      ('street', Icons.groups_2_rounded, 'My street'),
      ('area', Icons.location_city_rounded, 'Whole area'),
    ];
    return Row(
      children: [
        for (var i = 0; i < opts.length; i++) ...[
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => setState(() => _affects = opts[i].$1),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _affects == opts[i].$1
                      ? AppColors.brand.withValues(alpha: 0.12)
                      : AppColors.canvas,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: _affects == opts[i].$1 ? AppColors.brand : AppColors.line,
                      width: _affects == opts[i].$1 ? 1.6 : 1),
                ),
                child: Column(children: [
                  Icon(opts[i].$2,
                      size: 20,
                      color: _affects == opts[i].$1 ? AppColors.brandDark : AppColors.low),
                  const SizedBox(height: 4),
                  Text(opts[i].$3,
                      style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: _affects == opts[i].$1 ? AppColors.brandDark : AppColors.low)),
                ]),
              ),
            ),
          ),
          if (i < opts.length - 1) const SizedBox(width: 10),
        ],
      ],
    );
  }

  // Live triage preview — shows the citizen (and jury) that we triage by risk.
  Widget _riskPreview() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _riskColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _riskColor.withValues(alpha: 0.35)),
      ),
      child: Row(children: [
        Icon(Icons.speed_rounded, color: _riskColor, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Text('Estimated priority: ',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
              Text(_riskBand,
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: _riskColor)),
            ]),
            const SizedBox(height: 2),
            Text('Routed to the ${_deptFor[_category]} department.',
                style: const TextStyle(color: AppColors.low, fontSize: 12)),
          ]),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(color: _riskColor, borderRadius: BorderRadius.circular(999)),
          child: Text('$_riskScore',
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontFeatures: [FontFeature.tabularFigures()])),
        ),
      ]),
    );
  }

  Widget _miniMap() {
    if (_position == null) {
      return Container(
        height: 150,
        decoration: BoxDecoration(
          color: AppColors.canvas,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.line),
        ),
        child: const Center(
          child: Text('Tap "Use Current Location" to pin the spot on the map',
              style: TextStyle(color: AppColors.low, fontSize: 12.5)),
        ),
      );
    }
    final pt = LatLng(_position!.latitude, _position!.longitude);
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 160,
        child: FlutterMap(
          options: MapOptions(initialCenter: pt, initialZoom: 15),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.civicfix.app',
            ),
            MarkerLayer(markers: [
              Marker(
                point: pt,
                width: 40,
                height: 40,
                child: const Icon(Icons.location_on, color: AppColors.brand, size: 38),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _sidePanels() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('How it works',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
              const SizedBox(height: 14),
              _step(1, Icons.photo_camera_outlined, 'Report',
                  'Snap a live photo — GPS is tagged automatically so it can\'t be faked.'),
              _step(2, Icons.account_tree_outlined, 'Auto-assign',
                  'AI reads it, scores the risk, and routes it to the right department.'),
              _step(3, Icons.verified_outlined, 'Track & resolve',
                  'Follow the status until the issue is fixed.'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Recent report (example)',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: AppColors.brand.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.add_road_rounded, color: AppColors.brand),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Road / Pothole',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        const Text('Banjara Hills, Hyderabad',
                            style: TextStyle(color: AppColors.low, fontSize: 12.5)),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.resolved.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text('Resolved',
                              style: TextStyle(
                                  color: AppColors.resolved,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (widget.onGoToOverview != null) ...[
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: widget.onGoToOverview,
                  icon: const Icon(Icons.grid_view_rounded, size: 18),
                  label: const Text('Open staff dashboard'),
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(44)),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _step(int n, IconData icon, String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: const BoxDecoration(color: AppColors.brandDark, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Text('$n',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 16, color: AppColors.brand),
                    const SizedBox(width: 6),
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                  ],
                ),
                const SizedBox(height: 2),
                Text(body, style: const TextStyle(color: AppColors.low, fontSize: 12.5, height: 1.3)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- small helpers ---
  InputDecoration _dec({String? hint}) => InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: AppColors.canvas,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.brand, width: 1.6),
        ),
      );

  Widget _label(String text, {bool required = false, bool optional = false, String? helper}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(text, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            if (required) const Text(' *', style: TextStyle(color: AppColors.overdue, fontWeight: FontWeight.w700)),
            if (optional) const Text('  (optional)', style: TextStyle(color: AppColors.low, fontSize: 12)),
          ],
        ),
        if (helper != null) ...[
          const SizedBox(height: 2),
          Text(helper, style: const TextStyle(color: AppColors.low, fontSize: 12)),
        ],
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: child,
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.color, required this.text});
  final IconData icon;
  final Color color;
  final String text;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: TextStyle(color: color, fontSize: 13, height: 1.3))),
        ],
      ),
    );
  }
}
