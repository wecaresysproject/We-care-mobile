import 'package:we_care/core/networking/api_error_handler.dart';
import 'package:we_care/core/networking/api_result.dart';
import 'package:we_care/features/doctor/account_statement/data/models/account_statement_model.dart';
import 'package:we_care/features/doctor/doctor_services.dart';

/// "كشوف الحساب" (docs/doctor_app_ui_updates_backend.md, section 4).
class AccountStatementRepo {
  AccountStatementRepo(this._doctorServices);

  final DoctorServices _doctorServices;

  /// [month] is 1–12.
  Future<ApiResult<AccountStatementModel>> getAccountStatement({
    required int month,
    required int year,
  }) async {
    try {
      final response = await _doctorServices.getAccountStatement(month, year);
      final data = response is Map ? response['data'] : null;
      return ApiResult.success(
        AccountStatementModel.fromJson(
          data is Map ? Map<String, dynamic>.from(data) : const {},
        ),
      );
    } catch (error) {
      return ApiResult.failure(ApiErrorHandler.handle(error));
    }
  }
}
