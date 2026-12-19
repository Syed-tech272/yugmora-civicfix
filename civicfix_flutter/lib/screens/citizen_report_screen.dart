import 'dart:typed_data';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

import '../theme/app_theme.dart';

class CitizenReportScreen extends StatefulWidget {
  const CitizenReportScreen({super.key, this.onOpenDashboard});

  final VoidCallback? onOpenDashboard;

  @override
  State<CitizenReportScreen> createState() => _CitizenReportScreenState();
}

class _CitizenReportScreenState extends State<CitizenReportScreen> {
  final _descriptionController = TextEditingController();
  final _imagePicker = ImagePicker();

  Position? _position;
  Uint8List? _photoBytes;
  String? _photoName;
  String? _locationError;
  String? _formError;
  String? _reportNotice;
  bool _isGettingLocation = false;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _useCurrentLocation() async {
    setState(() {
      _isGettingLocation = true;
      _locationError = null;
      _formError = null;
    });

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      if (!mounted) return;
      setState(() {
        _position = position;
        _isGettingLocation = false;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _locationError = 'Could not get your location: $error';
        _isGettingLocation = false;
      });
    }
  }

  Future<void> _pickPhoto() async {
    try {
      final photo = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (photo == null) return;

      final bytes = await photo.readAsBytes();
      if (!mounted) return;
      setState(() {
        _photoBytes = bytes;
        _photoName = photo.name;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _formError = 'Could not open that photo: $error';
      });
    }
  }

  void _report() {
    final description = _descriptionController.text.trim();
    if (description.isEmpty) {
      setState(() {
        _formError = 'Please describe the problem before reporting it.';
        _reportNotice = null;
      });
      return;
    }
    if (_position == null) {
      setState(() {
        _formError = 'Add your location before reporting the problem.';
        _reportNotice = null;
      });
      return;
    }

    setState(() {
      _formError = null;
      _reportNotice = 'Not sent: the generated client does not yet include the complaint API.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: AppColors.brand,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.location_city_rounded,
                  color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            const Text('CivicFix',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
          ],
        ),
        actions: [
          if (widget.onOpenDashboard != null)
            IconButton(
              tooltip: 'Staff dashboard',
              onPressed: widget.onOpenDashboard,
              icon: const Icon(Icons.dashboard_outlined),
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              children: [
                Text(
                  'CITIZEN REPORT',
                  style: TextStyle(
                    color: colors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Help make your neighborhood better.',
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700, height: 1.2),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tell us what needs attention and where it is.',
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 24),
                Card(
                  color: colors.surface,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(color: colors.outlineVariant),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: _descriptionController,
                          minLines: 4,
                          maxLines: 6,
                          maxLength: 500,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: const InputDecoration(
                            labelText: 'Describe the problem',
                            hintText: 'For example: a pothole on the corner of Main Street',
                            alignLabelWithHint: true,
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (_) {
                            if (_formError != null || _reportNotice != null) {
                              setState(() {
                                _formError = null;
                                _reportNotice = null;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: _isGettingLocation
                              ? null
                              : _useCurrentLocation,
                          icon: _isGettingLocation
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.my_location),
                          label: Text(
                            _isGettingLocation
                                ? 'Getting location...'
                                : 'Use my location',
                          ),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(50),
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                          ),
                        ),
                        if (_position case final position?) ...[
                          const SizedBox(height: 10),
                          _InfoMessage(
                            icon: Icons.check_circle_outline,
                            message:
                                '${position.latitude.toStringAsFixed(5)}, '
                                '${position.longitude.toStringAsFixed(5)}',
                            color: colors.primary,
                          ),
                        ],
                        if (_locationError case final error?) ...[
                          const SizedBox(height: 10),
                          _InfoMessage(
                            icon: Icons.location_off_outlined,
                            message: error,
                            color: colors.error,
                          ),
                        ],
                        const SizedBox(height: 20),
                        Text(
                          'ADD A PHOTO  ·  OPTIONAL',
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: _pickPhoto,
                          icon: const Icon(Icons.add_a_photo_outlined),
                          label: Text(
                            _photoName == null
                                ? 'Choose a photo'
                                : 'Change photo',
                          ),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                          ),
                        ),
                        if (_photoBytes case final bytes?) ...[
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.memory(
                              bytes,
                              height: 180,
                              fit: BoxFit.cover,
                            ),
                          ),
                          if (_photoName case final name?) ...[
                            const SizedBox(height: 6),
                            Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: colors.onSurfaceVariant,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ],
                        if (_formError case final error?) ...[
                          const SizedBox(height: 16),
                          _InfoMessage(
                            icon: Icons.error_outline,
                            message: error,
                            color: colors.error,
                          ),
                        ],
                        if (_reportNotice case final notice?) ...[
                          const SizedBox(height: 16),
                          _InfoMessage(
                            icon: Icons.info_outline,
                            message: notice,
                            color: colors.tertiary,
                          ),
                        ],
                        const SizedBox(height: 20),
                        FilledButton.icon(
                          onPressed: _report,
                          icon: const Icon(Icons.send_outlined),
                          label: const Text('Report'),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(54),
                            backgroundColor: AppColors.brand,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoMessage extends StatelessWidget {
  const _InfoMessage({
    required this.icon,
    required this.message,
    required this.color,
  });

  final IconData icon;
  final String message;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(message, style: TextStyle(color: color)),
        ),
      ],
    );
  }
}
