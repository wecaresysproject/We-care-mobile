import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:we_care/core/global/Helpers/app_enums.dart';
import 'package:we_care/core/global/Helpers/app_logger.dart';
import 'package:we_care/core/global/Helpers/app_toasts.dart';
import 'package:we_care/core/global/Helpers/functions.dart';
import 'package:we_care/core/global/theming/app_text_styles.dart';
import 'package:we_care/features/doctor/account_statement/logic/account_statement_cubit.dart';
import 'package:we_care/features/doctor/account_statement/logic/account_statement_pdf_generator.dart';
import 'package:we_care/features/doctor/account_statement/presentation/views/widgets/account_statement_bookings_table.dart';
import 'package:we_care/features/doctor/account_statement/presentation/views/widgets/account_statement_colors.dart';
import 'package:we_care/features/doctor/account_statement/presentation/views/widgets/account_statement_filters_row.dart';
import 'package:we_care/features/doctor/account_statement/presentation/views/widgets/account_statement_summary_row.dart';
import 'package:we_care/features/online_doctor/data/models/booking_model.dart';

/// "كشوف الحساب" — from the doctor home's quick actions. Opens on the
/// current month; picking a year or a month loads it. The download button
/// shares the loaded month as a PDF. Expects an [AccountStatementCubit]
/// above it that is already loading (see `AppRouter`).
class AccountStatementView extends StatelessWidget {
  const AccountStatementView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AccountStatementColors.background,
      body: SafeArea(
        child: BlocBuilder<AccountStatementCubit, AccountStatementState>(
          builder: (context, state) {
            final statement = state.statement;
            final isLoading = state.status == RequestStatus.loading;
            return Column(
              children: [
                _Header(state: state),
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
                  child: AccountStatementFiltersRow(state: state),
                ),
                SizedBox(
                  height: 2,
                  child: isLoading && statement != null
                      ? const LinearProgressIndicator(minHeight: 2)
                      : null,
                ),
                Expanded(
                  child: switch (state.status) {
                    // A failed reload still shows the error, not the old
                    // month under the new month's name.
                    RequestStatus.failure => _LoadError(
                        message: state.message,
                        onRetry: context.read<AccountStatementCubit>().load,
                      ),
                    _ when statement != null => RefreshIndicator(
                        onRefresh: context.read<AccountStatementCubit>().load,
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                          children: [
                            AccountStatementSummaryRow(statement: statement),
                            verticalSpacing(20),
                            AccountStatementBookingsTable(
                              bookings: statement.bookings,
                              periodLabel:
                                  "${arabicMonthName(state.loadedMonth)} "
                                  "${state.loadedYear}",
                            ),
                          ],
                        ),
                      ),
                    _ => const Center(child: CircularProgressIndicator()),
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Back (start), the title with the doctor's name, and download (end).
class _Header extends StatelessWidget {
  const _Header({required this.state});

  final AccountStatementState state;

  @override
  Widget build(BuildContext context) {
    final doctorName = state.statement?.displayDoctorName ?? '';
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 4.h),
      child: Row(
        children: [
          _SquareButton(
            tooltip: "رجوع",
            icon: Icons.arrow_back_ios_new_rounded,
            onTap: () => Navigator.of(context).pop(),
          ),
          horizontalSpacing(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "كشوف الحساب",
                  style: AppTextStyles.font20blackWeight700.copyWith(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w800,
                    color: AccountStatementColors.navy,
                  ),
                ),
                if (doctorName.isNotEmpty)
                  Text(
                    doctorName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.font14blackWeight400.copyWith(
                      fontSize: 13.sp,
                      color: AccountStatementColors.muted,
                    ),
                  ),
              ],
            ),
          ),
          const _DownloadButton(),
        ],
      ),
    );
  }
}

class _DownloadButton extends StatefulWidget {
  const _DownloadButton();

  @override
  State<_DownloadButton> createState() => _DownloadButtonState();
}

class _DownloadButtonState extends State<_DownloadButton> {
  bool _isExporting = false;

  Future<void> _export(BuildContext buttonContext) async {
    final state = context.read<AccountStatementCubit>().state;
    final statement = state.statement;
    if (statement == null || state.status == RequestStatus.loading) return;
    // iPad needs the button's position to anchor the share popover.
    final box = buttonContext.findRenderObject() as RenderBox?;
    final origin =
        box == null ? null : box.localToGlobal(Offset.zero) & box.size;

    setState(() => _isExporting = true);
    try {
      final bytes = await const AccountStatementPdfGenerator().build(
        statement,
        month: state.loadedMonth,
        year: state.loadedYear,
      );
      final directory = await getTemporaryDirectory();
      final month = state.loadedMonth.toString().padLeft(2, '0');
      final file = File(
        '${directory.path}/account_statement_${state.loadedYear}_$month.pdf',
      );
      await file.writeAsBytes(bytes);
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'application/pdf')],
        text:
            "كشف الحساب - ${arabicMonthName(state.loadedMonth)} ${state.loadedYear}",
        sharePositionOrigin: origin,
      );
    } catch (error) {
      AppLogger.debug('AccountStatementView: PDF export failed — $error');
      await showError("تعذر تحميل كشف الحساب");
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canExport = context.select<AccountStatementCubit, bool>(
      (cubit) =>
          cubit.state.statement != null &&
          cubit.state.status == RequestStatus.success,
    );
    return Builder(
      builder: (buttonContext) => _SquareButton(
        tooltip: "تحميل",
        icon: Icons.file_download_outlined,
        iconColor: AccountStatementColors.teal,
        isBusy: _isExporting,
        onTap: canExport && !_isExporting ? () => _export(buttonContext) : null,
      ),
    );
  }
}

class _SquareButton extends StatelessWidget {
  const _SquareButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
    this.iconColor = AccountStatementColors.navy,
    this.isBusy = false,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onTap;
  final Color iconColor;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16.r);
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white,
        borderRadius: radius,
        elevation: 0,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Container(
            width: 46.r,
            height: 46.r,
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: AccountStatementColors.border),
            ),
            child: Center(
              child: isBusy
                  ? SizedBox(
                      width: 18.r,
                      height: 18.r,
                      child: const CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      icon,
                      size: 22.r,
                      color: onTap == null
                          ? iconColor.withValues(alpha: 0.4)
                          : iconColor,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String? message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message ?? "تعذر تحميل كشف الحساب",
              textAlign: TextAlign.center,
              style: AppTextStyles.font16BlackSemiBold.copyWith(
                color: AccountStatementColors.navy,
              ),
            ),
            verticalSpacing(8),
            TextButton(
              onPressed: onRetry,
              child: const Text("إعادة المحاولة"),
            ),
          ],
        ),
      ),
    );
  }
}
