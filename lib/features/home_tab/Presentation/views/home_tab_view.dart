import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:we_care/core/di/dependency_injection.dart';
import 'package:we_care/core/global/Helpers/app_toasts.dart';
import 'package:we_care/core/global/Helpers/extensions.dart';
import 'package:we_care/core/global/Helpers/functions.dart';
import 'package:we_care/core/global/SharedWidgets/custom_elevated_button.dart';
import 'package:we_care/core/global/theming/color_manager.dart';
import 'package:we_care/core/models/medical_module_enum.dart';
import 'package:we_care/core/networking/models/care_context_manager_model.dart';
import 'package:we_care/core/routing/routes.dart';
import 'package:we_care/features/contact_support/presentation/views/contact_support_modal.dart';
import 'package:we_care/features/doctor_patient_chat/presentation/chat_navigation.dart';
import 'package:we_care/features/home_tab/Presentation/views/widgets/banner_crausal_widget.dart';
import 'package:we_care/features/home_tab/Presentation/views/widgets/custom_home_app_bar.dart';
import 'package:we_care/features/home_tab/Presentation/views/widgets/faq_section_widget.dart';
import 'package:we_care/features/home_tab/Presentation/views/widgets/home_crausal_widget.dart';
import 'package:we_care/features/home_tab/Presentation/views/widgets/home_second_category_widget.dart';
import 'package:we_care/features/home_tab/Presentation/views/widgets/video_grid_section.dart';
import 'package:we_care/features/home_tab/cubits/home/home_cubit.dart';

class HomeTabView extends StatelessWidget {
  const HomeTabView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
        create: (context) => getIt<HomeCubit>()..initialRequests(),
        child: SafeArea(
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              shape: RoundedRectangleBorder(),
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 50.h),
              child: Column(
                children: [
                  HomeCustomAppBarWidget(),
                  verticalSpacing(10),
                  const HomeCarouselWidget(),
                  verticalSpacing(8),
                  const BannerCrausalWidget(),
                  verticalSpacing(8),

                  Image.asset("assets/images/indicators.png"),
                  verticalSpacing(16),
                  GridView.count(
                    crossAxisCount: 2,
                    childAspectRatio: 4 / 1,
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 16.w,
                    crossAxisSpacing: 16.h,
                    children: [
                      CustomElevatedButton(
                        text: "ملفى الطبى",
                        onPressed: () async {
                          await context.pushNamedWithSettingRootNavigator(
                            Routes.viewOrEditMedicalRecord,
                          );
                        },
                      ),
                      CustomElevatedButton(
                        text: "توافق دواء جديد",
                        onPressed: () => _openMedicinesCompatibility(
                          context,
                          Routes.newMedicationCompatibilityView,
                        ),
                      ),
                      CustomElevatedButton(
                        text: "طبيبك أونلاين",
                        onPressed: () async {
                          await context.pushNamedWithSettingRootNavigator(
                            Routes.onlineDoctorView,
                          );
                        },
                      ),
                      CustomElevatedButton(
                        text: "زيارة طبية للمنزل",
                        onPressed: () {},
                        isInactive: true,
                      ),
                    ],
                  ),
                  verticalSpacing(15),
                  GridView.count(
                    crossAxisCount: 4,
                    childAspectRatio: 1 / 1.7,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    crossAxisSpacing: 13.w,
                    children: [
                      HomeSecondCategoryItem(
                        categoryName: "تقاريرى\nالطبية",
                        imagePath: "assets/images/medical_file_icon.png",
                        onTap: () async {
                          await context.pushNamedWithSettingRootNavigator(
                            Routes.myMedicalReportsView,
                          );
                        },
                      ),
                      HomeSecondCategoryItem(
                        categoryName: "استشر \n ال AI",
                        imagePath: "assets/images/ai_image.png",
                        onTap: () async {
                          await context.pushNamedWithSettingRootNavigator(
                            Routes.aiConsultation,
                          );
                        },
                      ),
                      HomeSecondCategoryItem(
                        categoryName: "توافق\n أدويتي",
                        imagePath: "assets/images/medicines.png",
                        onTap: () => _openMedicinesCompatibility(
                          context,
                          Routes.medicinesCompatibilityView,
                        ),
                      ),
                      HomeSecondCategoryItem(
                        categoryName: "مفكرتي\n الطبية",
                        imagePath: "assets/images/medical_note.png",
                        onTap: () async {
                          await context.pushNamedWithSettingRootNavigator(
                            Routes.medicalNotesView,
                          );
                        },
                      ),
                      // HomeSecondCategoryItem(
                      //   categoryName: "امراضى\nالوراثيه",
                      //   imagePath: "assets/images/icon_family.png",
                      //   onTap: () {},
                      //   isInactive: true,
                      // ),
                      HomeSecondCategoryItem(
                        categoryName: "جودة\nالحياة",
                        imagePath: "assets/images/quality_of_life.png",
                        onTap: () async {
                          await context.pushNamedWithSettingRootNavigator(
                            Routes.qualityOfLifeMainView,
                          );
                        },
                        isInactive: false,
                      ),

                      HomeSecondCategoryItem(
                        categoryName: "تواصل مع\nطبيبك",
                        imagePath: "assets/images/Chat.png",
                        onTap: () => openChatConversations(context),
                      ),
                      HomeSecondCategoryItem(
                        categoryName: "بحث عن\nطبيب",
                        imagePath: "assets/images/search_for_doctor_icon.png",
                        onTap: () {},
                        isInactive: true,
                      ),
                      HomeSecondCategoryItem(
                        categoryName: "لست\nوحدك",
                        imagePath: "assets/images/support_rooms_icon.png",
                        onTap: () {},
                        isInactive: true,
                      ),
                    ],
                  ),
                  verticalSpacing(16),

                  GestureDetector(
                    onTap: () {
                      ContactSupportModal.show(context);
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 16.w, vertical: 10.h),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFF4F5F5), Color(0xFFDFEFFC)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            "assets/images/Chat.png",
                            width: 36.w,
                            height: 28.h,
                          ),
                          horizontalSpacing(8),
                          Text(
                            "تواصل معنا",
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium!
                                .copyWith(color: AppColorsManager.mainDarkBlue),
                          ),
                        ],
                      ),
                    ),
                  ),

                  verticalSpacing(30),

                  const ModulesGuidanceVideosGridSection(),
                  verticalSpacing(32),

                  /// Frequently asked questions
                  FAQSectionWidget(),
                ],
              ),
            ),
          ),
        ));
  }
}

/// Both compatibility checks need the patient's medications. In care mode
/// (family), they only open if the patient allowed that module — the same
/// rule as the doctor's call tiles. Always open for the patient.
Future<void> _openMedicinesCompatibility(
  BuildContext context,
  String route,
) async {
  if (!CareContextManager.hasModuleAccessForViewMedicalFilesCategory(
    MedicalModule.medications,
  )) {
    showError('المريض لم يسمح بالوصول إلى ${MedicalModule.medications.nameAr}');
    return;
  }
  await context.pushNamedWithSettingRootNavigator(route);
}
