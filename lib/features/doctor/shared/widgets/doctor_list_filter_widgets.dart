import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:we_care/core/global/Helpers/functions.dart';
import 'package:we_care/core/global/theming/app_text_styles.dart';
import 'package:we_care/core/global/theming/color_manager.dart';

const _navy = AppColorsManager.prescriptionTitleColor;
const _border = AppColorsManager.prescriptionCardBorder;

/// "ابحث باسم المريض" — the search box of the doctor's patient lists.
class DoctorPatientSearchField extends StatelessWidget {
  const DoctorPatientSearchField({super.key, required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: const BorderSide(color: _border),
    );
    return TextField(
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: AppTextStyles.font14blackWeight400.copyWith(color: _navy),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: Colors.white,
        hintText: "ابحث باسم المريض",
        hintStyle: AppTextStyles.font14blackWeight400.copyWith(
          fontSize: 13.sp,
          color: AppColorsManager.prescriptionSubtitleColor,
        ),
        prefixIcon: Icon(Icons.search_rounded, size: 22.r, color: _navy),
        contentPadding: EdgeInsets.symmetric(vertical: 13.h),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: _navy),
        ),
      ),
    );
  }
}

/// "حالة الكشف: الكل" — small, opens a menu with "الكل" and [options].
class DoctorFilterChip<T> extends StatelessWidget {
  const DoctorFilterChip({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.optionLabel,
    required this.onChanged,
  });

  final String label;
  final T? value;
  final List<T> options;
  final String Function(T) optionLabel;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    final current = value;
    return PopupMenuButton<int>(
      // -1 = الكل; otherwise the option's index.
      onSelected: (index) => onChanged(index < 0 ? null : options[index]),
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      itemBuilder: (_) => [
        const PopupMenuItem(value: -1, child: Text("الكل")),
        for (var i = 0; i < options.length; i++)
          PopupMenuItem(value: i, child: Text(optionLabel(options[i]))),
      ],
      child: Container(
        padding: EdgeInsets.fromLTRB(6.w, 6.h, 8.w, 6.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: _border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "$label:",
              style: AppTextStyles.font14blackWeight400.copyWith(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: _navy,
              ),
            ),
            horizontalSpacing(4),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
              decoration: BoxDecoration(
                color: _navy,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                current == null ? "الكل" : optionLabel(current),
                style: AppTextStyles.font14blackWeight400.copyWith(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
