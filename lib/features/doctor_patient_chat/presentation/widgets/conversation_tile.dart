import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:we_care/core/global/theming/app_text_styles.dart';
import 'package:we_care/features/doctor_patient_chat/data/models/chat_models.dart';
import 'package:we_care/features/doctor_patient_chat/presentation/widgets/chat_ui_kit.dart';
import 'package:we_care/features/online_doctor/data/models/booking_model.dart';

/// صف فى "المحادثات": الصورة والاسم، وتحتهم التخصص (للطبيب) أو السن
/// والبلد (للمريض) و"آخر كشف"، وعلى الطرف أيقونة الرسائل بعدد غير المقروء.
class ConversationTile extends StatelessWidget {
  const ConversationTile({
    super.key,
    required this.conversation,
    required this.onTap,
  });

  final ChatConversationModel conversation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final peer = conversation.peer;
    final subtitle = peer.isDoctor ? peer.specialty : peer.ageAndCountryLabel;
    final lastExam = conversation.lastExaminationDate;
    final radius = BorderRadius.circular(24.r);
    final small = AppTextStyles.font14blackWeight400.copyWith(
      fontSize: 13.sp,
      color: ChatTheme.navy.withValues(alpha: 0.8),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: ChatTheme.navy.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: const BorderSide(color: ChatTheme.cardBorder),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  ChatAvatar(
                    imageUrl: peer.profileImage,
                    isDoctor: peer.isDoctor,
                    size: 66.r,
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          peer.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.font16BlackSemiBold.copyWith(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w800,
                            color: ChatTheme.navy,
                          ),
                        ),
                        if (subtitle != null && subtitle.isNotEmpty) ...[
                          SizedBox(height: 4.h),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: small,
                          ),
                        ],
                        if (lastExam != null) ...[
                          SizedBox(height: 4.h),
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_month_outlined,
                                size: 15.r,
                                color: ChatTheme.navy,
                              ),
                              SizedBox(width: 4.w),
                              Flexible(
                                child: Text(
                                  "آخر كشف: ${arabicShortDateLabel(lastExam)}",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: small,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  VerticalDivider(
                    color: ChatTheme.cardBorder,
                    thickness: 1.5,
                    width: 24.w,
                    indent: 6.h,
                    endIndent: 6.h,
                  ),
                  SizedBox(
                    width: 52.r,
                    height: 52.r,
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        Icon(
                          Icons.textsms_outlined,
                          size: 38.r,
                          color: ChatTheme.brandBlue,
                        ),
                        PositionedDirectional(
                          top: -2.r,
                          start: -2.r,
                          child: ChatUnreadBadge(
                            count: conversation.unreadCount,
                            size: 22.r,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
