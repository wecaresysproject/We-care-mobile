import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:we_care/core/global/Helpers/app_enums.dart';
import 'package:we_care/core/global/theming/app_text_styles.dart';
import 'package:we_care/features/doctor_patient_chat/data/models/chat_models.dart';
import 'package:we_care/features/doctor_patient_chat/logic/chat_cubit.dart';
import 'package:we_care/features/doctor_patient_chat/presentation/widgets/chat_message_widgets.dart';
import 'package:we_care/features/doctor_patient_chat/presentation/widgets/chat_ui_kit.dart';

/// شاشة الشات بين المريض والطبيب — نفس الشاشة للطرفين، والفرق فى الهيدر
/// والبانر بس. محتاجة [ChatCubit] فوقها (شوف `AppRouter`).
class ChatView extends StatelessWidget {
  const ChatView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: ChatTheme.backgroundGradient),
        child: SafeArea(
          child: BlocBuilder<ChatCubit, ChatState>(
            builder: (context, state) {
              final cubit = context.read<ChatCubit>();
              final peer = state.peer;
              return Column(
                children: [
                  _ChatHeader(peer: peer),
                  ChatIntroBanner(isPeerDoctor: peer.isDoctor),
                  Expanded(child: _Messages(state: state)),
                  ChatInputBar(
                    hint: peer.isDoctor
                        ? "اكتب رسالتك إلى طبيبك ..."
                        : "اكتب رسالتك إلى المريض ...",
                    enabled: state.status == RequestStatus.success,
                    onSend: cubit.send,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ChatHeader extends StatelessWidget {
  const _ChatHeader({required this.peer});

  final ChatPeerModel peer;

  @override
  Widget build(BuildContext context) {
    final subtitle = peer.isDoctor ? peer.specialty : peer.ageAndCountryLabel;
    return Container(
      padding: EdgeInsets.fromLTRB(12.w, 8.h, 4.w, 10.h),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.6),
        border: const Border(
          bottom: BorderSide(color: ChatTheme.cardBorder),
        ),
      ),
      child: Row(
        children: [
          ChatAvatar(
            imageUrl: peer.profileImage,
            isDoctor: peer.isDoctor,
            size: 64.r,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  peer.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ChatTheme.title,
                ),
                if (subtitle != null && subtitle.isNotEmpty) ...[
                  SizedBox(height: 2.h),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.font14blackWeight400.copyWith(
                      fontSize: 13.sp,
                      color: ChatTheme.muted,
                    ),
                  ),
                ],
                if (peer.isDoctor) ...[
                  SizedBox(height: 2.h),
                  Row(
                    children: [
                      Container(
                        width: 9.r,
                        height: 9.r,
                        decoration: const BoxDecoration(
                          color: ChatTheme.onlineGreen,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        "المحادثة مع طبيبك",
                        style: AppTextStyles.font14blackWeight400.copyWith(
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w600,
                          color: ChatTheme.onlineGreen,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const ChatBackButton(),
        ],
      ),
    );
  }
}

/// عنصر واحد فى القايمة: فاصل يوم أو رسالة.
sealed class _ChatItem {}

class _DayItem extends _ChatItem {
  _DayItem(this.date);
  final DateTime date;
}

class _MessageItem extends _ChatItem {
  _MessageItem(this.message);
  final ChatMessageModel message;
}

/// الرسائل مع فواصل الأيام، من تحت لفوق (الأحدث تحت). الوصول لأول الشات
/// بيجيب الصفحة الأقدم.
class _Messages extends StatelessWidget {
  const _Messages({required this.state});

  final ChatState state;

  List<_ChatItem> _buildItems() {
    final items = <_ChatItem>[];
    DateTime? currentDay;
    for (final message in state.messages) {
      final at = message.createdAt;
      final day = DateTime(at.year, at.month, at.day);
      if (day != currentDay) {
        items.add(_DayItem(day));
        currentDay = day;
      }
      items.add(_MessageItem(message));
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ChatCubit>();

    if (state.status == RequestStatus.failure) {
      return ChatCenteredMessage(
        icon: Icons.wifi_off_rounded,
        text: state.message ?? "تعذر تحميل المحادثة",
        actionLabel: "إعادة المحاولة",
        onAction: cubit.load,
      );
    }
    if (state.status != RequestStatus.success) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.messages.isEmpty) {
      return ChatCenteredMessage(
        icon: Icons.chat_bubble_outline_rounded,
        text: state.peer.isDoctor
            ? "ابدأ المحادثة واكتب استفسارك لطبيبك"
            : "لا توجد رسائل بعد",
      );
    }

    // `reverse` عشان الشات يفتح على آخر رسالة ويفضل تحت لما رسالة توصل.
    final items = _buildItems().reversed.toList();
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.extentAfter < 300) cubit.loadOlder();
        return false;
      },
      child: ListView.builder(
        reverse: true,
        padding: EdgeInsets.fromLTRB(14.w, 8.h, 14.w, 8.h),
        itemCount: items.length + (state.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= items.length) {
            return Padding(
              padding: EdgeInsets.all(10.r),
              child: const Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            );
          }
          return switch (items[index]) {
            _DayItem(:final date) => ChatDateSeparator(date: date),
            _MessageItem(:final message) => ChatMessageBubble(
                key: ValueKey(message.clientMessageId ?? message.id),
                message: message,
                peer: state.peer,
                onRetry: () => cubit.retry(message),
              ),
          };
        },
      ),
    );
  }
}
