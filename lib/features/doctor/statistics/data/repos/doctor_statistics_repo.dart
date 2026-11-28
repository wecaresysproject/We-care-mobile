import 'package:we_care/core/networking/api_error_handler.dart';
import 'package:we_care/core/networking/api_result.dart';
import 'package:we_care/features/doctor/doctor_services.dart';
import 'package:we_care/features/doctor/statistics/data/models/doctor_statistics_model.dart';

/// "إحصائيات" (docs/doctor_app_ui_updates_backend.md, section 3).
class DoctorStatisticsRepo {
  DoctorStatisticsRepo(this._doctorServices);

  final DoctorServices _doctorServices;

  /// [month] is 1–12.
  Future<ApiResult<DoctorStatisticsModel>> getStatistics({
    required int month,
    required int year,
  }) async {
    try {
      final response = await _doctorServices.getStatistics(month, year);
      final data = response is Map ? response['data'] : null;
      return ApiResult.success(
        DoctorStatisticsModel.fromJson(
          data is Map ? Map<String, dynamic>.from(data) : const {},
        ),
      );
    } catch (error) {
      return ApiResult.failure(ApiErrorHandler.handle(error));
    }
  }
}
