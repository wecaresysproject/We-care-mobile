import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:we_care/core/global/Helpers/app_enums.dart';
import 'package:we_care/core/global/theming/app_text_styles.dart';
import 'package:we_care/core/networking/auth_api_constants.dart';
import 'package:we_care/core/routing/routes.dart';
import 'package:we_care/features/doctor_patient_chat/logic/chat_cubit.dart';
import 'package:we_care/features/doctor_patient_chat/logic/conversations_cubit.dart';
import 'package:we_care/features/doctor_patient_chat/presentation/widgets/chat_ui_kit.dart';
import 'package:we_care/features/doctor_patient_chat/presentation/widgets/conversation_tile.dart';

/// "المحادثات" — المريض بيشوف الأطباء اللى راسلهم، والطبيب بيشوف المرضى
/// اللى راسلوه. محتاجة [ConversationsCubit] فوقها (شوف `AppRouter`).
class ConversationsView extends StatelessWidget {
  const ConversationsView({super.key});

  bool get _isDoctor => currentUserType == UserTypes.doctor;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: ChatTheme.backgroundGradient),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(8.w, 6.h, 8.w, 4.h),
                child: Row(
                  children: [
                    SizedBox(width: 48.w),
                    Expanded(
                      child: Text(
                        "المحادثات",
                        textAlign: TextAlign.center,
                        style: ChatTheme.title.copyWith(fontSize: 24.sp),
                      ),
                    ),
                    const ChatBackButton(),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
                child: _SearchField(
                  hint: _isDoctor
                      ? "ابحث عن مريض بالاسم ..."
                      : "ابحث عن طبيب بالاسم ...",
                  onChanged: context.read<ConversationsCubit>().search,
                ),
              ),
              Expanded(child: _Body(isDoctor: _isDoctor)),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.hint, required this.onChanged});

  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(30.r),
      borderSide: const BorderSide(color: ChatTheme.cardBorder, width: 1.5),
    );
    return TextField(
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: AppTextStyles.font14blackWeight400.copyWith(color: ChatTheme.navy),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        isDense: true,
        hintText: hint,
        hintStyle: AppTextStyles.font14blackWeight400.copyWith(
          fontSize: 14.sp,
          color: ChatTheme.muted,
        ),
        prefixIcon: Icon(Icons.search_rounded, size: 26.r, color: ChatTheme.navy),
        contentPadding: EdgeInsets.symmetric(vertical: 14.h),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: ChatTheme.brandBlue),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.isDoctor});

  final bool isDoctor;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ConversationsCubit, ConversationsState>(
      builder: (context, state) {
        final cubit = context.read<ConversationsCubit>();

        if (state.status == RequestStatus.failure && state.items.isEmpty) {
          return ChatCenteredMessage(
            icon: Icons.wifi_off_rounded,
            text: state.message ?? "تعذر تحميل المحادثات",
            actionLabel: "إعادة المحاولة",
            onAction: cubit.load,
          );
        }
        if (state.status != RequestStatus.success) {
          return const Center(child: CircularProgressIndicator());
        }

        final list = RefreshIndicator(
          onRefresh: cubit.load,
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification.metrics.extentAfter < 200) cubit.loadMore();
              return false;
            },
            child: state.items.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(height: 90.h),
                      ChatCenteredMessage(
                        icon: Icons.forum_outlined,
                        text: state.query.isNotEmpty
                            ? "لا توجد نتائج"
                            : isDoctor
                                ? "لا توجد رسائل من المرضى بعد"
                                : "لا توجد محادثات بعد\nيمكنك التواصل مع طبيبك من "
                                    "\"السجل السابق\" فى طبيبك أونلاين",
                      ),
                    ],
                  )
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
                    itemCount: state.items.length + (state.hasMore ? 1 : 0),
                    separatorBuilder: (_, __) => SizedBox(height: 12.h),
                    itemBuilder: (context, index) {
                      if (index >= state.items.length) {
                        return Padding(
                          padding: EdgeInsets.all(8.r),
                          child: const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        );
                      }
                      final conversation = state.items[index];
                      return ConversationTile(
                        conversation: conversation,
                        onTap: () => Navigator.pushNamed(
                          context,
                          Routes.doctorPatientChatView,
                          arguments: ChatViewArgs.conversation(conversation),
                        ),
                      );
                    },
                  ),
          ),
        );

        return Stack(
          children: [
            list,
            if (state.isSearching)
              const Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: LinearProgressIndicator(minHeight: 2),
              ),
          ],
        );
      },
    );
  }
}
