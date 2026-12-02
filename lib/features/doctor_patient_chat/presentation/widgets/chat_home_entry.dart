import 'package:flutter/material.dart';
import 'package:we_care/core/global/theming/app_text_styles.dart';
import 'package:we_care/core/global/theming/color_manager.dart';
import 'package:we_care/features/doctor_patient_chat/logic/chat_unread_counter.dart';
import 'package:we_care/features/doctor_patient_chat/presentation/chat_navigation.dart';

/// بيشغل [ChatUnreadCounter] (اتصال الـ hub + أول تحميل للعدد) أول ما الهوم
/// يتبنى — فالـ badge يبقى صح وبيتحدث لحظيًا. ملفوف حوالين نقطة الدخول.
class ChatUnreadCounterStarter extends StatefulWidget {
  const ChatUnreadCounterStarter({super.key, required this.child});

  final Widget child;

  @override
  State<ChatUnreadCounterStarter> createState() =>
      _ChatUnreadCounterStarterState();
}

class _ChatUnreadCounterStarterState extends State<ChatUnreadCounterStarter> {
  @override
  void initState() {
    super.initState();
    ChatUnreadCounter.start();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// أيقونة الرسائل فى app bar هوم المريض — جنب الجرس وبنفس شكله، ولونها
/// أزرق عشان تتفرق عنه.
class ChatHomeAppBarIcon extends StatelessWidget {
  const ChatHomeAppBarIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return ChatUnreadCounterStarter(
      child: GestureDetector(
        onTap: () async {
          await openChatConversations(context);
          ChatUnreadCounter.refresh();
        },
        child: ValueListenableBuilder<int>(
          valueListenable: ChatUnreadCounter.count,
          builder: (context, count, _) => Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                height: 36,
                width: 36,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColorsManager.mainDarkBlue,
                ),
                child: const Center(
                  child: Icon(
                    Icons.textsms_outlined,
                    color: Colors.white,
                    size: 21,
                  ),
                ),
              ),
              if (count > 0)
                Positioned(
                  top: -5,
                  right: -5,
                  child: Container(
                    height: 18,
                    width: 18,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFE53935),
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    child: Center(
                      child: FittedBox(
                        child: Text(
                          count > 99 ? "99+" : "$count",
                          textAlign: TextAlign.center,
                          style: AppTextStyles.font18blackWight500.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
