import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:we_care/core/global/theming/app_text_styles.dart';
import 'package:we_care/core/global/theming/color_manager.dart';

/// The patient's photo in a circle, or the name's first letter when there is
/// no photo or it fails to load.
class PatientPhotoAvatarWidget extends StatelessWidget {
  const PatientPhotoAvatarWidget({
    super.key,
    required this.name,
    required this.imageUrl,
    this.size = 48,
  });

  final String name;
  final String? imageUrl;

  /// Diameter, before screen scaling.
  final double size;

  @override
  Widget build(BuildContext context) {
    final diameter = size.w;
    final trimmed = name.trim();
    final initial = Container(
      width: diameter,
      height: diameter,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColorsManager.examinationBadgeBackground,
        shape: BoxShape.circle,
      ),
      child: Text(
        trimmed.isEmpty ? "م" : trimmed.characters.first,
        style: AppTextStyles.font20blackWeight700.copyWith(
          fontSize: diameter * 0.42,
          color: AppColorsManager.examinationBadgeText,
        ),
      ),
    );
    final url = imageUrl;
    if (url == null) return initial;
    return ClipOval(
      child: Image.network(
        url,
        width: diameter,
        height: diameter,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => initial,
        loadingBuilder: (_, child, progress) =>
            progress == null ? child : initial,
      ),
    );
  }
}
