import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:we_care/core/global/Helpers/app_enums.dart';
import 'package:we_care/core/global/Helpers/functions.dart';
import 'package:we_care/features/doctor/account_statement/data/models/account_statement_model.dart';
import 'package:we_care/features/doctor/account_statement/data/repos/account_statement_repo.dart';

/// "كشوف الحساب": opens on the current month; picking a year or a month
/// loads it right away (the design has no "عرض" button).
class AccountStatementCubit extends Cubit<AccountStatementState>
    with SafeEmitMixin {
  AccountStatementCubit(this._repo)
      : super(AccountStatementState.initial(DateTime.now()));

  final AccountStatementRepo _repo;

  void selectMonth(int month) {
    if (month == state.selectedMonth) return;
    safeEmit(state.copyWith(selectedMonth: month));
    load();
  }

  void selectYear(int year) {
    if (year == state.selectedYear) return;
    safeEmit(state.copyWith(selectedYear: year));
    load();
  }

  Future<void> load() async {
    final month = state.selectedMonth;
    final year = state.selectedYear;
    safeEmit(state.copyWith(status: RequestStatus.loading));
    final result = await _repo.getAccountStatement(month: month, year: year);
    // The doctor picked another month while this one was loading.
    if (month != state.selectedMonth || year != state.selectedYear) return;
    result.when(
      success: (statement) => safeEmit(
        state.copyWith(
          status: RequestStatus.success,
          statement: () => statement,
          loadedMonth: month,
          loadedYear: year,
        ),
      ),
      failure: (error) => safeEmit(
        state.copyWith(
          status: RequestStatus.failure,
          message: () => error.errors.firstOrNull,
        ),
      ),
    );
  }
}

@immutable
class AccountStatementState extends Equatable {
  const AccountStatementState({
    required this.selectedMonth,
    required this.selectedYear,
    required this.loadedMonth,
    required this.loadedYear,
    this.status = RequestStatus.initial,
    this.statement,
    this.message,
  });

  factory AccountStatementState.initial(DateTime now) => AccountStatementState(
        selectedMonth: now.month,
        selectedYear: now.year,
        loadedMonth: now.month,
        loadedYear: now.year,
      );

  /// 1–12.
  final int selectedMonth;
  final int selectedYear;

  /// The month [statement] belongs to — differs from the selected one while
  /// another month loads.
  final int loadedMonth;
  final int loadedYear;
  final RequestStatus status;

  /// The last loaded month — stays on screen while another one loads.
  final AccountStatementModel? statement;
  final String? message;

  AccountStatementState copyWith({
    int? selectedMonth,
    int? selectedYear,
    int? loadedMonth,
    int? loadedYear,
    RequestStatus? status,
    AccountStatementModel? Function()? statement,
    String? Function()? message,
  }) =>
      AccountStatementState(
        selectedMonth: selectedMonth ?? this.selectedMonth,
        selectedYear: selectedYear ?? this.selectedYear,
        loadedMonth: loadedMonth ?? this.loadedMonth,
        loadedYear: loadedYear ?? this.loadedYear,
        status: status ?? this.status,
        statement: statement != null ? statement() : this.statement,
        message: message != null ? message() : this.message,
      );

  @override
  List<Object?> get props => [
        selectedMonth,
        selectedYear,
        loadedMonth,
        loadedYear,
        status,
        statement,
        message,
      ];
}
