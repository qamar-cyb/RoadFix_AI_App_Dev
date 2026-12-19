import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class LocationCard extends StatelessWidget {
  final double? latitude;
  final double? longitude;
  final String? address;
  final bool isLoading;
  final bool isManualRequired;
  final String? errorMessage;
  final String? actionLabel;
  final VoidCallback? onActionPressed;
  final VoidCallback onSearchLocation;
  final VoidCallback onUseCurrentGps;

  const LocationCard({
    super.key,
    required this.latitude,
    required this.longitude,
    this.address,
    required this.isLoading,
    required this.isManualRequired,
    required this.errorMessage,
    this.actionLabel,
    this.onActionPressed,
    required this.onSearchLocation,
    required this.onUseCurrentGps,
  });

  @override
  Widget build(BuildContext context) {
    final hasCoords = latitude != null && longitude != null;
    final showAlert = errorMessage != null || (isManualRequired && !hasCoords);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: showAlert ? AppColors.warning : AppColors.border,
          width: showAlert ? 1.4 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: showAlert
                      ? const Color(0xFFFFF4E7)
                      : const Color(0xFFEAF5ED),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  hasCoords
                      ? Icons.location_on_rounded
                      : Icons.edit_location_alt_outlined,
                  color: showAlert ? AppColors.warning : AppColors.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Hazard Location (GPS)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (isLoading)
                      const Text(
                        'Fetching live GPS location in background...',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      )
                    else if (hasCoords)
                      Text(
                        address != null && address!.isNotEmpty
                            ? '$address\n(${latitude!.toStringAsFixed(5)}, ${longitude!.toStringAsFixed(5)})'
                            : 'Lat: ${latitude!.toStringAsFixed(6)}, Lng: ${longitude!.toStringAsFixed(6)}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      )
                    else if (errorMessage != null)
                      Text(
                        errorMessage!,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.danger,
                        ),
                      )
                    else if (isManualRequired)
                      const Text(
                        'Gallery photo selected — please search or pick road location.',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.warning,
                        ),
                      )
                    else
                      const Text(
                        'Capture photo for auto-GPS or search location below.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              if (isLoading)
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onSearchLocation,
                  icon: const Icon(Icons.search_rounded, size: 17),
                  label: Text(
                    hasCoords ? 'Change Location' : 'Search / Select GPS',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 40),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: isLoading ? null : onUseCurrentGps,
                icon: const Icon(Icons.my_location_rounded, size: 16),
                label: const Text(
                  'Live GPS',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  minimumSize: const Size(0, 40),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
              ),
            ],
          ),
          if (!isLoading &&
              errorMessage != null &&
              actionLabel != null &&
              onActionPressed != null) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 38,
              child: TextButton.icon(
                onPressed: onActionPressed,
                icon: const Icon(Icons.settings_outlined, size: 16),
                label: Text(actionLabel!),
                style: TextButton.styleFrom(foregroundColor: AppColors.danger),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
