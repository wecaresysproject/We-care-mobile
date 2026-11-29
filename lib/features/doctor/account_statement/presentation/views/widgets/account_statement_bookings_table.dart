import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:we_care/core/global/Helpers/functions.dart';
import 'package:we_care/core/global/theming/app_text_styles.dart';
import 'package:we_care/features/doctor/account_statement/data/models/account_statement_model.dart';
import 'package:we_care/features/doctor/account_statement/presentation/views/widgets/account_statement_colors.dart';

/// "تفاصيل الحجوزات": a white card with the month chip and one row per
/// booking.
class AccountStatementBookingsTable extends StatelessWidget {
  const AccountStatementBookingsTable({
    super.key,
    required this.bookings,
    required this.periodLabel,
  });

  final List<AccountStatementBookingModel> bookings;

  /// "نوفمبر 2026".
  final String periodLabel;

  static final _amount = NumberFormat('#,##0.##', 'en');

  // Column widths, start (right) to end (left).
  static const _flex = [9, 17, 11, 12, 11, 16];

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: AccountStatementColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 14.h),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    "تفاصيل الحجوزات",
                    style: AppTextStyles.font16BlackSemiBold.copyWith(
                      fontSize: 17.sp,
                      fontWeight: FontWeight.w800,
                      color: AccountStatementColors.navy,
                    ),
                  ),
                ),
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: AccountStatementColors.tealSoft,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    periodLabel,
                    style: AppTextStyles.font12blackWeight400.copyWith(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                      color: AccountStatementColors.navy,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            color: AccountStatementColors.tableHeader,
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 10.h),
            child: _row([
              for (final title in const [
                "التاريخ",
                "اسم المريض",
                "قيمة الكشف",
                "المحول على الحساب",
                "المستحق",
                "وسيلة السداد",
              ])
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.font12blackWeight400.copyWith(
                    fontSize: 11.sp,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    color: AccountStatementColors.muted,
                  ),
                ),
            ]),
          ),
          if (bookings.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 32.h, horizontal: 16.w),
              child: Text(
                "لا توجد حجوزات فى هذا الشهر",
                textAlign: TextAlign.center,
                style: AppTextStyles.font14blackWeight400.copyWith(
                  color: AccountStatementColors.muted,
                ),
              ),
            )
          else
            for (final (index, booking) in bookings.indexed) ...[
              if (index != 0)
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: AccountStatementColors.border,
                ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
                child: _BookingRow(booking: booking, row: _row),
              ),
            ],
          verticalSpacing(6),
        ],
      ),
    );
  }

  static Widget _row(List<Widget> cells) => Row(
        children: [
          for (var i = 0; i < cells.length; i++)
            Expanded(flex: _flex[i], child: Center(child: cells[i])),
        ],
      );
}

class _BookingRow extends StatelessWidget {
  const _BookingRow({required this.booking, required this.row});

  final AccountStatementBookingModel booking;
  final Widget Function(List<Widget>) row;

  @override
  Widget build(BuildContext context) {
    final amountStyle = AppTextStyles.font14blackWeight400.copyWith(
      fontSize: 14.sp,
      fontWeight: FontWeight.w700,
      color: AccountStatementColors.navy,
    );
    Widget amount(num value, {Color? color}) => FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            AccountStatementBookingsTable._amount.format(value),
            style: amountStyle.copyWith(color: color),
          ),
        );
    final hasDue = booking.dueAmount > 0;
    final hasTransfer = booking.transferredAmount > 0;
    return row([
      Text(
        booking.shortDateLabel,
        style: AppTextStyles.font12blackWeight400.copyWith(
          fontSize: 12.sp,
          color: AccountStatementColors.muted,
        ),
      ),
      Text(
        booking.patientName,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: amountStyle.copyWith(fontSize: 13.sp, height: 1.25),
      ),
      amount(booking.consultationFee),
      amount(
        booking.transferredAmount,
        color: hasTransfer
            ? AccountStatementColors.teal
            : AccountStatementColors.muted,
      ),
      hasDue
          ? Container(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: AccountStatementColors.amberSoft,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: amount(
                booking.dueAmount,
                color: AccountStatementColors.amber,
              ),
            )
          : amount(booking.dueAmount, color: AccountStatementColors.muted),
      _PaymentMethodChip(method: booking.paymentMethod),
    ]);
  }
}

class _PaymentMethodChip extends StatelessWidget {
  const _PaymentMethodChip({required this.method});

  final StatementPaymentMethod method;

  @override
  Widget build(BuildContext context) {
    final (IconData? icon, Color background, Color foreground) =
        switch (method) {
      StatementPaymentMethod.bank => (
          Icons.account_balance_outlined,
          const Color(0xFFE8EEFB),
          const Color(0xFF2F4A8A),
        ),
      StatementPaymentMethod.instapay => (
          Icons.bolt_rounded,
          const Color(0xFFF1E8FB),
          const Color(0xFF6A3BA8),
        ),
      StatementPaymentMethod.wallet => (
          Icons.account_balance_wallet_outlined,
          AccountStatementColors.amberSoft,
          AccountStatementColors.amber,
        ),
      StatementPaymentMethod.unknown => (
          null,
          AccountStatementColors.tableHeader,
          AccountStatementColors.muted,
        ),
    };
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 13.r, color: foreground),
              horizontalSpacing(3),
            ],
            Text(
              method.label,
              style: AppTextStyles.font12blackWeight400.copyWith(
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
                color: foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
