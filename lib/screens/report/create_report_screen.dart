import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_strings.dart';
import '../../providers/settings_provider.dart';
import '../../services/ai/ai_api_service.dart';
import '../../services/firebase/report_service.dart';
import '../../services/location/location_service.dart';
import 'widgets/hazard_type_selector.dart';
import 'widgets/image_picker_card.dart';
import 'widgets/location_card.dart';
import 'widgets/location_picker_sheet.dart';

class CreateReportScreen extends StatefulWidget {
  const CreateReportScreen({super.key});

  @override
  State<CreateReportScreen> createState() => _CreateReportScreenState();
}

class _CreateReportScreenState extends State<CreateReportScreen>
    with WidgetsBindingObserver {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _imagePicker = ImagePicker();
  final _locationService = LocationService();
  final _aiApiService = AiApiService();
  final _reportService = ReportService();

  File? _selectedImage;
  String? _uploadedImageUrl;
  String? _aiDetectedClass;
  double? _aiConfidence;
  bool _isAnalyzingAi = false;
  String? _aiBannerMessage;

  double? _latitude;
  double? _longitude;
  String? _address;
  bool _isFetchingLocation = false;
  bool _isGallerySource = false;
  String? _locationError;
  String? _locationActionLabel;
  VoidCallback? _locationActionCallback;

  String _selectedHazardType = AppConstants.hazardTypes.first;
  String _selectedSeverity = AppConstants.severityLevels[1];
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        !_isGallerySource &&
        _selectedImage != null &&
        _latitude == null) {
      _fetchLocation();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final isCamera = source == ImageSource.camera;

    if (isCamera) {
      setState(() {
        _isGallerySource = false;
      });
      _fetchLocation();
    }

    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1600,
      );

      if (picked == null || !mounted) return;

      final file = File(picked.path);
      setState(() {
        _selectedImage = file;
        _uploadedImageUrl = null;
        _aiDetectedClass = null;
        _aiConfidence = null;
        _aiBannerMessage = null;
        if (!isCamera) {
          _isGallerySource = true;
          _latitude = null;
          _longitude = null;
          _address = null;
          _locationError = null;
        }
      });

      await _runAiAutoFill(file);

      if (!isCamera && mounted && _latitude == null) {
        await _openLocationSearchPicker();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Photo select nahi ho saki: $e')));
    }
  }

  Future<void> _openLocationSearchPicker() async {
    final initial = (_latitude != null && _longitude != null)
        ? LatLng(_latitude!, _longitude!)
        : const LatLng(33.6007, 73.0679);

    final picked = await showModalBottomSheet<PickedLocationResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LocationPickerSheet(initialCenter: initial),
    );

    if (picked != null && mounted) {
      setState(() {
        _latitude = picked.latitude;
        _longitude = picked.longitude;
        _address = picked.address;
        _locationError = null;
        _locationActionLabel = null;
        _locationActionCallback = null;
      });
    }
  }

  Future<void> _runAiAutoFill(File imageFile) async {
    setState(() => _isAnalyzingAi = true);

    try {
      final result = await _aiApiService.analyzeAndUploadImage(imageFile);
      if (!mounted) return;

      setState(() {
        _uploadedImageUrl = result.imageUrl;
        _aiDetectedClass = result.detectedClass;
        _aiConfidence = result.confidence;

        if (AppConstants.hazardTypes.contains(result.hazardType)) {
          _selectedHazardType = result.hazardType;
        }
        if (AppConstants.severityLevels.contains(result.severity)) {
          _selectedSeverity = result.severity;
        }
        if (result.suggestedDescription.isNotEmpty) {
          _descriptionController.text = result.suggestedDescription;
        }

        _aiBannerMessage = result.detected
            ? 'AI Auto-Filled: ${result.hazardType} (${(result.confidence * 100).toStringAsFixed(1)}%) • ${result.severity} Priority'
            : 'Photo uploaded. Please select hazard category & priority below.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _aiBannerMessage =
            'AI/Upload note: ${e.toString().replaceFirst('Exception: ', '')}';
      });
    } finally {
      if (mounted) {
        setState(() => _isAnalyzingAi = false);
      }
    }
  }

  Future<void> _fetchLocation() async {
    setState(() {
      _isFetchingLocation = true;
      _locationError = null;
      _locationActionLabel = null;
      _locationActionCallback = null;
    });

    try {
      final pos = await _locationService.getCurrentLocation();
      if (!mounted) return;
      setState(() {
        _latitude = pos.latitude;
        _longitude = pos.longitude;
        _address = null;
      });
    } on LocationDisabledException catch (e) {
      if (!mounted) return;
      setState(() {
        _locationError = e.message;
        _locationActionLabel = 'Turn On Phone GPS';
        _locationActionCallback = () async {
          await Geolocator.openLocationSettings();
        };
      });
    } on LocationPermissionDeniedException catch (e) {
      if (!mounted) return;
      setState(() {
        _locationError = e.message;
        _locationActionLabel = e.isPermanent
            ? 'Open App Settings'
            : 'Grant Permission';
        _locationActionCallback = () async {
          if (e.isPermanent) {
            await Geolocator.openAppSettings();
          } else {
            await _fetchLocation();
          }
        };
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _locationError = e.toString().replaceFirst('Exception: ', '');
        _locationActionLabel = 'Retry GPS';
        _locationActionCallback = _fetchLocation;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isFetchingLocation = false;
        });
      }
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _descriptionController.clear();
    setState(() {
      _selectedImage = null;
      _uploadedImageUrl = null;
      _aiDetectedClass = null;
      _aiConfidence = null;
      _aiBannerMessage = null;
      _latitude = null;
      _longitude = null;
      _address = null;
      _isGallerySource = false;
      _locationError = null;
      _locationActionLabel = null;
      _locationActionCallback = null;
      _selectedHazardType = AppConstants.hazardTypes.first;
      _selectedSeverity = AppConstants.severityLevels[1];
    });
  }

  Future<void> _submitReport() async {
    if (_selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pehle road hazard ki photo capture ya select karein.'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    if (_latitude == null || _longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select or fetch hazard GPS location first.'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      String imageUrl = _uploadedImageUrl ?? '';

      if (imageUrl.isEmpty) {
        try {
          final res = await _aiApiService.analyzeAndUploadImage(
            _selectedImage!,
          );
          imageUrl = res.imageUrl;
          _aiDetectedClass ??= res.detectedClass;
          _aiConfidence ??= res.confidence;
        } catch (_) {}
      }

      await _reportService.createReport(
        imageUrl: imageUrl,
        hazardType: _selectedHazardType,
        severity: _selectedSeverity,
        description: _descriptionController.text,
        latitude: _latitude!,
        longitude: _longitude!,
        address: _address,
        aiDetectedClass: _aiDetectedClass,
        aiConfidence: _aiConfidence,
      );

      if (!mounted) return;

      _resetForm();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Report submit ho gayi! Ab Reports aur Map tab mein live nazar aayegi.',
          ),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Report save nahi ho saki: $e'),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<SettingsProvider>().language;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardBg = theme.colorScheme.surface;
    final borderColor = isDark ? const Color(0xFF2B3A30) : AppColors.border;
    final textPrimary = isDark
        ? const Color(0xFFF0F5F1)
        : AppColors.textPrimary;
    final textSecondary = isDark
        ? const Color(0xFFABB9AF)
        : AppColors.textSecondary;
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          AppStrings.tr(lang, 'report_hazard'),
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        ),
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _resetForm,
            icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
            tooltip: 'Reset Form',
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.tr(lang, 'make_roads_safer'),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: textPrimary,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  AppStrings.tr(lang, 'report_page_sub'),
                  style: TextStyle(
                    color: textSecondary,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 20),
                ImagePickerCard(
                  selectedImage: _selectedImage,
                  onPickCamera: () => _pickImage(ImageSource.camera),
                  onPickGallery: () => _pickImage(ImageSource.gallery),
                  onRemoveImage: () => setState(() {
                    _selectedImage = null;
                    _uploadedImageUrl = null;
                    _aiBannerMessage = null;
                  }),
                ),
                if (_isAnalyzingAi) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF5ED),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      children: [
                        SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primary,
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'AI model photo analyze karke details auto-fill kar raha hai...',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else if (_aiBannerMessage != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF5ED),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.secondary),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.auto_awesome_rounded,
                          color: AppColors.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _aiBannerMessage!,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                LocationCard(
                  latitude: _latitude,
                  longitude: _longitude,
                  address: _address,
                  isLoading: _isFetchingLocation,
                  isManualRequired: _isGallerySource,
                  errorMessage: _locationError,
                  actionLabel: _locationActionLabel,
                  onActionPressed: _locationActionCallback,
                  onSearchLocation: _openLocationSearchPicker,
                  onUseCurrentGps: _fetchLocation,
                ),
                const SizedBox(height: 22),
                HazardTypeSelector(
                  selectedType: _selectedHazardType,
                  onTypeSelected: (val) =>
                      setState(() => _selectedHazardType = val),
                  selectedSeverity: _selectedSeverity,
                  onSeveritySelected: (val) =>
                      setState(() => _selectedSeverity = val),
                ),
                const SizedBox(height: 22),
                Text(
                  AppStrings.tr(lang, 'description'),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  style: TextStyle(color: textPrimary),
                  decoration: InputDecoration(
                    hintText: AppStrings.tr(lang, 'description_hint'),
                    alignLabelWithHint: true,
                    hintStyle: TextStyle(fontSize: 13, color: textSecondary),
                    filled: true,
                    fillColor: cardBg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: borderColor),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: borderColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 1.5,
                      ),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().length < 5) {
                      return 'Kam az kam 5 characters ki description likhein.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 26),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: (_isSubmitting || _isAnalyzingAi)
                        ? null
                        : _submitReport,
                    icon: _isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.2,
                            ),
                          )
                        : const Icon(Icons.send_rounded, size: 20),
                    label: Text(
                      _isSubmitting
                          ? AppStrings.tr(lang, 'submitting_report')
                          : AppStrings.tr(lang, 'submit_report'),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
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
