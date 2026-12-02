import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:we_care/core/global/theming/app_text_styles.dart';
import 'package:we_care/features/doctor_patient_chat/data/models/chat_models.dart';
import 'package:we_care/features/doctor_patient_chat/doctor_patient_chat_api_constants.dart';
import 'package:we_care/features/doctor_patient_chat/presentation/widgets/chat_ui_kit.dart';

/// فاصل اليوم فى الشات: "📅 السبت، 20 نوفمبر 2026".
class ChatDateSeparator extends StatelessWidget {
  const ChatDateSeparator({super.key, required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 12.h),
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: ChatTheme.datePill,
          borderRadius: BorderRadius.circular(30.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.calendar_month_outlined,
              size: 18.r,
              color: ChatTheme.navy,
            ),
            SizedBox(width: 6.w),
            Text(
              chatDayLabel(date),
              style: AppTextStyles.font14blackWeight400.copyWith(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: ChatTheme.navy,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// فقاعة رسالة. رسايلى على البداية بالأزرق الغامق، ورسايل الطرف التانى على
/// النهاية بالرمادى المزرق وجنبها صورته. الوقت والعلامات (⏱ / ✓ / ✓✓) جوه
/// الفقاعة، والرسالة الفاشلة تحتها زرار إعادة.
class ChatMessageBubble extends StatelessWidget {
  const ChatMessageBubble({
    super.key,
    required this.message,
    required this.peer,
    required this.onRetry,
  });

  final ChatMessageModel message;
  final ChatPeerModel peer;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final mine = message.isMine;
    final maxWidth = MediaQuery.sizeOf(context).width * 0.72;
    final radius = Radius.circular(20.r);

    final bubble = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Container(
        padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 8.h),
        decoration: BoxDecoration(
          color: mine ? ChatTheme.brandBlue : ChatTheme.peerBubble,
          borderRadius: BorderRadiusDirectional.only(
            topStart: radius,
            topEnd: radius,
            bottomStart: mine ? Radius.circular(6.r) : radius,
            bottomEnd: mine ? radius : Radius.circular(6.r),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message.text,
              style: AppTextStyles.font14blackWeight400.copyWith(
                fontSize: 15.sp,
                height: 1.55,
                color: mine ? Colors.white : ChatTheme.navy,
              ),
            ),
            SizedBox(height: 4.h),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  chatClockLabel(message.createdAt),
                  style: AppTextStyles.font14blackWeight400.copyWith(
                    fontSize: 11.sp,
                    color: mine
                        ? Colors.white.withValues(alpha: 0.85)
                        : ChatTheme.muted,
                  ),
                ),
                if (mine) ...[
                  SizedBox(width: 4.w),
                  _StatusIcon(status: message.status),
                ],
              ],
            ),
          ],
        ),
      ),
    );

    if (mine) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 4.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            bubble,
            if (message.status == ChatMessageStatus.failed)
              _RetryButton(onRetry: onRetry),
          ],
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(child: bubble),
          SizedBox(width: 8.w),
          ChatAvatar(
            imageUrl: peer.profileImage,
            isDoctor: peer.isDoctor,
            size: 44.r,
          ),
        ],
      ),
    );
  }
}

class _StatusIcon extends StatelessWidget {
  const _StatusIcon({required this.status});

  final ChatMessageStatus status;

  @override
  Widget build(BuildContext context) {
    final faded = Colors.white.withValues(alpha: 0.75);
    return switch (status) {
      ChatMessageStatus.sending =>
        Icon(Icons.access_time_rounded, size: 13.r, color: faded),
      ChatMessageStatus.failed =>
        Icon(Icons.error_outline_rounded, size: 14.r, color: Colors.white),
      ChatMessageStatus.sent => Icon(Icons.done_rounded, size: 15.r, color: faded),
      ChatMessageStatus.read =>
        Icon(Icons.done_all_rounded, size: 16.r, color: ChatTheme.readTick),
    };
  }
}

class _RetryButton extends StatelessWidget {
  const _RetryButton({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onRetry,
      borderRadius: BorderRadius.circular(8.r),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.refresh_rounded, size: 15.r, color: ChatTheme.badgeRed),
            SizedBox(width: 4.w),
            Text(
              "لم يتم الإرسال، اضغط لإعادة المحاولة",
              style: AppTextStyles.font14blackWeight400.copyWith(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: ChatTheme.badgeRed,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// خانة الكتابة وزرار الإرسال.
class ChatInputBar extends StatefulWidget {
  const ChatInputBar({
    super.key,
    required this.hint,
    required this.enabled,
    required this.onSend,
  });

  final String hint;

  /// مقفولة لحد ما المحادثة تتفتح.
  final bool enabled;
  final ValueChanged<String> onSend;

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final hasText = _controller.text.trim().isNotEmpty;
      if (hasText != _hasText) setState(() => _hasText = hasText);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty || !widget.enabled) return;
    widget.onSend(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final canSend = widget.enabled && _hasText;
    return Container(
      padding: EdgeInsets.fromLTRB(14.w, 8.h, 14.w, 10.h),
      color: Colors.transparent,
      child: Container(
        padding: EdgeInsetsDirectional.fromSTEB(6.w, 6.h, 6.w, 6.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(34.r),
          border: Border.all(color: ChatTheme.cardBorder, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: ChatTheme.navy.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SizedBox(width: 12.w),
            Expanded(
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                enabled: widget.enabled,
                minLines: 1,
                maxLines: 5,
                textInputAction: TextInputAction.newline,
                keyboardType: TextInputType.multiline,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(
                    DoctorPatientChatApiConstants.maxMessageLength,
                  ),
                ],
                style: AppTextStyles.font14blackWeight400.copyWith(
                  fontSize: 15.sp,
                  color: ChatTheme.navy,
                ),
                decoration: InputDecoration(
                  hintText: widget.hint,
                  hintStyle: AppTextStyles.font14blackWeight400.copyWith(
                    fontSize: 14.sp,
                    color: ChatTheme.muted,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                ),
              ),
            ),
            Container(
              width: 1.5,
              height: 34.h,
              margin: EdgeInsets.symmetric(horizontal: 8.w, vertical: 10.h),
              color: ChatTheme.cardBorder,
            ),
            Material(
              color: canSend
                  ? ChatTheme.brandBlue
                  : ChatTheme.brandBlue.withValues(alpha: 0.45),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: canSend ? _send : null,
                child: SizedBox(
                  width: 52.r,
                  height: 52.r,
                  child: Icon(
                    Icons.send_rounded,
                    size: 24.r,
                    color: Colors.white,
                    // السهم بيشاور ناحية اليسار زى التصميم.
                    textDirection: TextDirection.rtl,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
