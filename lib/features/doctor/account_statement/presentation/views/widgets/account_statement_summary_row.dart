import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:we_care/core/global/Helpers/functions.dart';
import 'package:we_care/core/global/theming/app_text_styles.dart';
import 'package:we_care/features/doctor/account_statement/data/models/account_statement_model.dart';
import 'package:we_care/features/doctor/account_statement/presentation/views/widgets/account_statement_colors.dart';

/// The four totals: عدد الحجوزات · قيمة الحجوزات · المحول على الحساب ·
/// المستحق — each title above its card.
class AccountStatementSummaryRow extends StatelessWidget {
  const AccountStatementSummaryRow({super.key, required this.statement});

  final AccountStatementModel statement;

  static final _amount = NumberFormat('#,##0.##', 'en');

  @override
  Widget build(BuildContext context) {
    final currency = currencyLabel(statement.currency);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SummaryItem(
          title: "عدد الحجوزات",
          value: '${statement.bookingsCount}',
          unit: "حجز",
        ),
        horizontalSpacing(8),
        _SummaryItem(
          title: "قيمة الحجوزات",
          value: _amount.format(statement.bookingsValue),
          unit: currency,
        ),
        horizontalSpacing(8),
        _SummaryItem(
          title: "المحول على الحساب",
          value: _amount.format(statement.transferredAmount),
          unit: currency,
          background: AccountStatementColors.tealSoft,
          borderColor: AccountStatementColors.tealBorder,
        ),
        horizontalSpacing(8),
        _SummaryItem(
          title: "المستحق",
          value: _amount.format(statement.dueAmount),
          unit: currency,
          titleColor: AccountStatementColors.amber,
          valueColor: AccountStatementColors.amber,
          background: AccountStatementColors.amberSoft,
          borderColor: AccountStatementColors.amberBorder,
        ),
      ],
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.title,
    required this.value,
    required this.unit,
    this.titleColor = AccountStatementColors.muted,
    this.valueColor = AccountStatementColors.navy,
    this.background = Colors.white,
    this.borderColor = AccountStatementColors.border,
  });

  final String title;
  final String value;
  final String unit;
  final Color titleColor;
  final Color valueColor;
  final Color background;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          // Two lines tall for every title, so the cards line up.
          SizedBox(
            height: 38.h,
            child: Center(
              child: Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: AppTextStyles.font12blackWeight400.copyWith(
                  fontSize: 12.sp,
                  height: 1.25,
                  fontWeight: FontWeight.w700,
                  color: titleColor,
                ),
              ),
            ),
          ),
          verticalSpacing(6),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: borderColor),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value,
                    maxLines: 1,
                    style: AppTextStyles.font20blackWeight700.copyWith(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w800,
                      color: valueColor,
                    ),
                  ),
                ),
                Text(
                  unit,
                  style: AppTextStyles.font12blackWeight400.copyWith(
                    fontSize: 11.sp,
                    color: AccountStatementColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
