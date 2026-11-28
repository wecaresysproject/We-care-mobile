import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:we_care/core/global/Helpers/functions.dart';
import 'package:we_care/core/global/theming/app_text_styles.dart';
import 'package:we_care/core/global/theming/color_manager.dart';
import 'package:we_care/features/doctor/bookings/data/models/appointment_type.dart';
import 'package:we_care/features/doctor/patient_files/data/models/patient_file_models.dart';
import 'package:we_care/features/doctor/scheduled_bookings/data/models/scheduled_booking_model.dart';

const _navy = AppColorsManager.prescriptionTitleColor;
const _muted = AppColorsManager.prescriptionSubtitleColor;
const _blue = AppColorsManager.prescriptionActionBlue;
const _border = AppColorsManager.prescriptionCardBorder;
const _chip = Color(0xFFE6EEFB);

/// One row of "الحجوزات المجدولة": the patient, their age and the booking
/// time, their country, and the booking type.
class ScheduledBookingCardWidget extends StatelessWidget {
  const ScheduledBookingCardWidget({super.key, required this.booking});

  final ScheduledBookingModel booking;

  @override
  Widget build(BuildContext context) {
    final patient = booking.patient;
    final photo = patient.photoUrl;
    final age = patient.age;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(
            color: _navy.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            CircleAvatar(
              radius: 20.r,
              backgroundColor: _border,
              backgroundImage: photo == null
                  ? const AssetImage('assets/images/user_avatar.png')
                  : NetworkImage(photo) as ImageProvider,
            ),
            horizontalSpacing(8),
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    patient.name.isEmpty ? "مريض" : patient.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.font16BlackSemiBold.copyWith(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: _navy,
                    ),
                  ),
                  verticalSpacing(3),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          "العمر: ${age == null ? "—" : "$age سنة"}",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _smallStyle,
                        ),
                      ),
                      horizontalSpacing(8),
                      // "توقيت الحجز".
                      Icon(Icons.access_time_rounded, size: 13.r, color: _blue),
                      horizontalSpacing(3),
                      Text(
                        bookingClockLabel(booking.startsAt),
                        style: _smallStyle.copyWith(
                          fontWeight: FontWeight.w700,
                          color: _blue,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const _VerticalDivider(),
            Expanded(
              flex: 3,
              child: Text(
                "البلد: ${patient.country.isEmpty ? "—" : patient.country}",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _smallStyle.copyWith(color: _navy),
              ),
            ),
            const _VerticalDivider(),
            _TypeChip(booking.type),
          ],
        ),
      ),
    );
  }
}

TextStyle get _smallStyle => AppTextStyles.font14blackWeight400.copyWith(
      fontSize: 11.sp,
      color: _muted,
    );

class _VerticalDivider extends StatelessWidget {
  const _VerticalDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      margin: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      color: _border,
    );
  }
}

/// "نوع الكشف: كشف" / "نوع الكشف: استشارة".
class _TypeChip extends StatelessWidget {
  const _TypeChip(this.type);

  final AppointmentType type;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: _chip,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
                text: "نوع الكشف: ",
                style: _smallStyle.copyWith(fontSize: 10.sp, color: _navy)),
            TextSpan(
              text: type.label,
              style: _smallStyle.copyWith(
                fontWeight: FontWeight.w700,
                color: _navy,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
