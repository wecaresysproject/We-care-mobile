import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:we_care/core/global/theming/app_text_styles.dart';
import 'package:we_care/core/global/theming/color_manager.dart';
import 'package:we_care/features/online_doctor/data/models/booking_model.dart';

/// ألوان وعناصر مشتركة بين شاشتى المحادثات والشات.
class ChatTheme {
  ChatTheme._();

  static const navy = AppColorsManager.prescriptionTitleColor;
  static const muted = AppColorsManager.prescriptionSubtitleColor;
  static const brandBlue = AppColorsManager.mainDarkBlue;
  static const cardBorder = Color(0xFFDCE7F5);
  static const peerBubble = Color(0xFFE9EEF7);
  static const bannerBlue = Color(0xFF2F6FB0);
  static const datePill = Color(0xFFE3EEFA);
  static const readTick = Color(0xFF7FD3F7);
  static const onlineGreen = Color(0xFF1FA34A);
  static const badgeRed = Color(0xFFE53935);

  static const backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFEAF2FC), Color(0xFFF6F9FE)],
  );

  static TextStyle get title => AppTextStyles.font20blackWeight700.copyWith(
        fontSize: 20.sp,
        color: navy,
      );
}

/// "09:15 م".
String chatClockLabel(DateTime time) {
  final hour12 = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final period = time.hour < 12 ? "ص" : "م";
  return "${hour12.toString().padLeft(2, '0')}:"
      "${time.minute.toString().padLeft(2, '0')} $period";
}

/// "اليوم" / "أمس" / "السبت، 20 نوفمبر 2026".
String chatDayLabel(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(date.year, date.month, date.day);
  final difference = today.difference(day).inDays;
  if (difference == 0) return "اليوم";
  if (difference == 1) return "أمس";
  return "${arabicWeekdayName(date.weekday)}، ${arabicShortDateLabel(date)}";
}

/// صورة دايرية بصورة بديلة للطبيب/المريض.
class ChatAvatar extends StatelessWidget {
  const ChatAvatar({
    super.key,
    required this.imageUrl,
    required this.isDoctor,
    required this.size,
  });

  final String? imageUrl;
  final bool isDoctor;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      color: ChatTheme.datePill,
      padding: EdgeInsets.all(size * 0.14),
      child: Image.asset(
        isDoctor
            ? "assets/images/doctor_or_specialist.png"
            : "assets/images/user_avatar.png",
        fit: BoxFit.contain,
      ),
    );
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: ChatTheme.navy.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipOval(
        child: imageUrl == null
            ? fallback
            : CachedNetworkImage(
                imageUrl: imageUrl!,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(color: ChatTheme.datePill),
                errorWidget: (_, __, ___) => fallback,
              ),
      ),
    );
  }
}

/// دايرة حمرا بعدد غير المقروء — مبتظهرش لو العدد صفر.
class ChatUnreadBadge extends StatelessWidget {
  const ChatUnreadBadge({super.key, required this.count, this.size});

  final int count;
  final double? size;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();
    final diameter = size ?? 20.r;
    return Container(
      constraints: BoxConstraints(minWidth: diameter, minHeight: diameter),
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: ChatTheme.badgeRed,
        borderRadius: BorderRadius.circular(diameter),
        border: Border.all(color: Colors.white, width: 1.5),
      ),
      child: Text(
        count > 99 ? "99+" : "$count",
        style: TextStyle(
          color: Colors.white,
          fontSize: diameter * 0.55,
          fontWeight: FontWeight.w700,
          height: 1.1,
        ),
      ),
    );
  }
}

/// زرار الرجوع الدايرى — السهم لليسار زى باقى الشاشات.
class ChatBackButton extends StatelessWidget {
  const ChatBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () => Navigator.of(context).maybePop(),
      icon: Icon(
        Icons.arrow_back_ios_new_rounded,
        size: 24.r,
        color: ChatTheme.brandBlue,
        // بيشاور لليسار حتى فى الـ RTL زى التصميم.
        textDirection: TextDirection.ltr,
      ),
    );
  }
}

/// بانر "التواصل مع طبيبك" / "التواصل مع المريض" أعلى الشات.
class ChatIntroBanner extends StatelessWidget {
  const ChatIntroBanner({super.key, required this.isPeerDoctor});

  /// `true` = المستخدم مريض بيكلم طبيب.
  final bool isPeerDoctor;

  @override
  Widget build(BuildContext context) {
    final body = AppTextStyles.font14blackWeight400.copyWith(
      fontSize: 12.sp,
      height: 1.6,
      color: Colors.white.withValues(alpha: 0.95),
    );
    return Container(
      margin: EdgeInsets.fromLTRB(14.w, 6.h, 14.w, 4.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: ChatTheme.bannerBlue,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [
          BoxShadow(
            color: ChatTheme.bannerBlue.withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        isPeerDoctor ? "التواصل مع طبيبك" : "التواصل مع المريض",
                        style: AppTextStyles.font16BlackSemiBold.copyWith(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        isPeerDoctor
                            ? "هل لديك استفسار طبي أو ترغب في متابعة حالتك؟"
                            : "يمكنك متابعة رسائل المريض والرد على استفساراته.",
                        style: body,
                      ),
                    ],
                  ),
                ),
                VerticalDivider(
                  color: Colors.white.withValues(alpha: 0.8),
                  thickness: 1.5,
                  width: 24.w,
                  indent: 4.h,
                  endIndent: 4.h,
                ),
                Icon(
                  isPeerDoctor
                      ? Icons.medical_services_outlined
                      : Icons.textsms_outlined,
                  size: 36.r,
                  color: Colors.white,
                ),
              ],
            ),
          ),
          if (isPeerDoctor) ...[
            SizedBox(height: 4.h),
            Text(
              "اكتب رسالتك هنا وسيتمكن طبيبك من الاطلاع عليها والرد عليك.",
              style: body,
            ),
          ],
        ],
      ),
    );
  }
}

/// رسالة فى نص الشاشة (فاضى / خطأ) بزرار اختيارى.
class ChatCenteredMessage extends StatelessWidget {
  const ChatCenteredMessage({
    super.key,
    required this.icon,
    required this.text,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56.r, color: ChatTheme.brandBlue.withAlpha(90)),
            SizedBox(height: 12.h),
            Text(
              text,
              textAlign: TextAlign.center,
              style: AppTextStyles.font16BlackSemiBold.copyWith(
                fontSize: 14.sp,
                height: 1.6,
                color: ChatTheme.muted,
              ),
            ),
            if (actionLabel != null) ...[
              SizedBox(height: 8.h),
              TextButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
