import 'package:we_care/core/networking/api_error_handler.dart';
import 'package:we_care/core/networking/api_result.dart';
import 'package:we_care/features/doctor/doctor_services.dart';
import 'package:we_care/features/doctor/scheduled_bookings/data/models/scheduled_booking_model.dart';

/// "الحجوزات المجدولة" (docs/doctor_app_ui_updates_backend.md, section 5).
class ScheduledBookingsRepo {
  ScheduledBookingsRepo(this._doctorServices);

  final DoctorServices _doctorServices;

  /// [search] filters by patient name on the server; null = everyone.
  Future<ApiResult<List<ScheduledBookingModel>>> getScheduledBookings({
    String? search,
  }) async {
    try {
      final response = await _doctorServices.getScheduledBookings(search);
      return ApiResult.success(
        ScheduledBookingModel.listFromJson(
          response is Map ? response['data'] : null,
        ),
      );
    } catch (error) {
      return ApiResult.failure(ApiErrorHandler.handle(error));
    }
  }
}
