import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:we_care/core/global/Helpers/app_enums.dart';
import 'package:we_care/core/global/Helpers/functions.dart';
import 'package:we_care/core/global/theming/app_text_styles.dart';
import 'package:we_care/core/global/theming/color_manager.dart';
import 'package:we_care/features/doctor/bookings/data/models/appointment_type.dart';
import 'package:we_care/features/doctor/patient_files/data/models/patient_file_models.dart';
import 'package:we_care/features/doctor/scheduled_bookings/logic/scheduled_bookings_cubit.dart';
import 'package:we_care/features/doctor/scheduled_bookings/presentation/views/widgets/scheduled_booking_card_widget.dart';
import 'package:we_care/features/doctor/shared/widgets/doctor_list_filter_widgets.dart';
import 'package:we_care/features/online_doctor/data/models/booking_model.dart';
import 'package:we_care/features/online_doctor/presentation/views/widgets/we_care_brand_mark.dart';

const _navy = AppColorsManager.prescriptionTitleColor;
const _border = AppColorsManager.prescriptionCardBorder;

/// "الحجوزات المجدولة" — from the doctor home's quick actions. The doctor's
/// upcoming bookings grouped by day, with a name search and a "نوع الكشف"
/// filter. Expects a [ScheduledBookingsCubit] above it (see `AppRouter`).
class ScheduledBookingsView extends StatelessWidget {
  const ScheduledBookingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorsManager.prescriptionScaffoldBackground,
      body: SafeArea(
        child: BlocBuilder<ScheduledBookingsCubit, ScheduledBookingsState>(
          builder: (context, state) {
            final cubit = context.read<ScheduledBookingsCubit>();
            return Column(
              children: [
                const _Header(),
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 12.h),
                  child: Row(
                    children: [
                      Expanded(
                        child:
                            DoctorPatientSearchField(onChanged: cubit.search),
                      ),
                      horizontalSpacing(8),
                      DoctorFilterChip<AppointmentType>(
                        label: "نوع الكشف",
                        value: state.typeFilter,
                        options: AppointmentType.values,
                        optionLabel: (type) => type.label,
                        onChanged: cubit.filterType,
                      ),
                    ],
                  ),
                ),
                Expanded(child: _Body(state: state)),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 6.h),
      child: Row(
        children: [
          Icon(Icons.calendar_month_rounded, size: 26.r, color: _navy),
          horizontalSpacing(6),
          Expanded(
            child: Text(
              "الحجوزات المجدولة",
              style: AppTextStyles.font20blackWeight700.copyWith(
                fontSize: 20.sp,
                color: _navy,
              ),
            ),
          ),
          WeCareBrandMark(width: 64.w),
          horizontalSpacing(10),
          Material(
            color: Colors.white,
            shape: const CircleBorder(side: BorderSide(color: _border)),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => Navigator.of(context).pop(),
              child: Padding(
                padding: EdgeInsets.all(8.r),
                child: Icon(
                  // Points left like the other doctor screens.
                  Icons.keyboard_arrow_left_rounded,
                  size: 22.r,
                  color: _navy,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "السبت 22 نوفمبر 2026".
String _dayLabel(DateTime date) => "${arabicWeekdayName(date.weekday)} "
    "${date.day} ${arabicMonthName(date.month)} ${date.year}";

/// Loading / error / empty / grouped list, with pull to refresh.
class _Body extends StatelessWidget {
  const _Body({required this.state});

  final ScheduledBookingsState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ScheduledBookingsCubit>();
    if (state.status == RequestStatus.failure) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                state.message ?? "تعذر تحميل الحجوزات المجدولة",
                textAlign: TextAlign.center,
                style: AppTextStyles.font16BlackSemiBold.copyWith(color: _navy),
              ),
              verticalSpacing(8),
              TextButton(
                onPressed: cubit.load,
                child: const Text("إعادة المحاولة"),
              ),
            ],
          ),
        ),
      );
    }
    if (state.status != RequestStatus.success) {
      return const Center(child: CircularProgressIndicator());
    }
    final days = state.visibleDays;
    final list = RefreshIndicator(
      onRefresh: cubit.load,
      child: days.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 80.h),
                  child: Text(
                    state.query.isEmpty && state.typeFilter == null
                        ? "لا توجد حجوزات مجدولة"
                        : "لا توجد نتائج",
                    textAlign: TextAlign.center,
                    style: AppTextStyles.font16BlackSemiBold.copyWith(
                      color: AppColorsManager.prescriptionSubtitleColor,
                    ),
                  ),
                ),
              ],
            )
          : ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 24.h),
              children: [
                for (final day in days) ...[
                  Padding(
                    padding: EdgeInsets.only(top: 6.h, bottom: 8.h),
                    child: Text(
                      _dayLabel(day.date),
                      style: AppTextStyles.font18blackWight500.copyWith(
                        fontSize: 17.sp,
                        fontWeight: FontWeight.w700,
                        color: _navy,
                      ),
                    ),
                  ),
                  for (final booking in day.bookings)
                    Padding(
                      padding: EdgeInsets.only(bottom: 8.h),
                      child: ScheduledBookingCardWidget(booking: booking),
                    ),
                ],
              ],
            ),
    );
    return Stack(
      children: [
        list,
        if (state.isSearching)
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(minHeight: 2),
          ),
      ],
    );
  }
}
