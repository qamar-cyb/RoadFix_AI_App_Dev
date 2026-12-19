import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/theme/app_colors.dart';

class LocationCard extends StatelessWidget {
  final Position? position;
  final bool isLoading;
  final String? errorMessage;
  final String? actionLabel;
  final VoidCallback? onActionPressed;
  final VoidCallback onRefresh;

  const LocationCard({
    super.key,
    required this.position,
    required this.isLoading,
    required this.errorMessage,
    this.actionLabel,
    this.onActionPressed,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: errorMessage != null ? AppColors.danger : AppColors.border,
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
                  color: errorMessage != null
                      ? const Color(0xFFFFEEEE)
                      : const Color(0xFFEAF5ED),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  errorMessage != null
                      ? Icons.location_off_rounded
                      : Icons.location_on_rounded,
                  color: errorMessage != null
                      ? AppColors.danger
                      : AppColors.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'GPS Coordinates',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (isLoading)
                      const Text(
                        'Fetching current GPS location...',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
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
                    else if (position != null)
                      Text(
                        'Lat: ${position!.latitude.toStringAsFixed(6)}, '
                        'Lng: ${position!.longitude.toStringAsFixed(6)}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      )
                    else
                      const Text(
                        'Tap refresh to capture location',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.primary,
                      ),
                    )
                  : IconButton(
                      onPressed: onRefresh,
                      icon: const Icon(
                        Icons.my_location_rounded,
                        color: AppColors.primary,
                      ),
                      tooltip: 'Refresh GPS',
                    ),
            ],
          ),
          if (!isLoading &&
              errorMessage != null &&
              actionLabel != null &&
              onActionPressed != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 40,
              child: ElevatedButton.icon(
                onPressed: onActionPressed,
                icon: const Icon(Icons.settings_outlined, size: 17),
                label: Text(
                  actionLabel!,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.danger,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 40),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
