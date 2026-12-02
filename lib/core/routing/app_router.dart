import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:we_care/core/di/dependency_injection.dart';
import 'package:we_care/core/global/theming/app_text_styles.dart';
import 'package:we_care/features/Biometrics/biometrics_data_entry/Presentation/views/biometrics_data_entry_view.dart';
import 'package:we_care/features/Biometrics/biometrics_view/Presention/biometrics_view.dart';
import 'package:we_care/features/allergy/allergy_data_entry_view/Presentation/views/allergy_data_entry_view.dart';
import 'package:we_care/features/allergy/allergy_view/views/allergy_details_view.dart';
import 'package:we_care/features/allergy/allergy_view/views/allergy_view.dart';
import 'package:we_care/features/allergy/data/models/allergy_details_data_model.dart';
import 'package:we_care/features/allowed_care_access/data/models/module_permission_dto.dart';
import 'package:we_care/features/allowed_care_access/presentation/logic/access_management_cubit.dart';
import 'package:we_care/features/allowed_care_access/presentation/logic/who_care_access/who_care_access_cubit.dart';
import 'package:we_care/features/allowed_care_access/presentation/views/allowed_care_access_view.dart';
import 'package:we_care/features/allowed_care_access/presentation/views/care_access_requests_view.dart';
import 'package:we_care/features/allowed_care_access/presentation/views/join_care_request_view.dart';
import 'package:we_care/features/allowed_care_access/presentation/views/module_permissions_view.dart';
import 'package:we_care/features/allowed_care_access/presentation/views/review_care_access_request_view.dart';
import 'package:we_care/features/allowed_care_access/presentation/views/who_can_access_module_permissions_view.dart';
import 'package:we_care/features/allowed_care_access/presentation/views/who_can_access_my_record_view.dart';
import 'package:we_care/features/chronic_disease/chronic_disease_data_entry/Presentation/views/add_new_medicine_view.dart';
import 'package:we_care/features/chronic_disease/chronic_disease_data_entry/Presentation/views/chronic_disease_data_entry_view.dart';
import 'package:we_care/features/chronic_disease/chronic_disease_view/views/chronic_disease_details_view.dart';
import 'package:we_care/features/chronic_disease/chronic_disease_view/views/chronic_disease_view.dart';
import 'package:we_care/features/chronic_disease/data/models/add_new_medicine_model.dart';
import 'package:we_care/features/chronic_disease/data/models/post_chronic_disease_model.dart';
import 'package:we_care/features/dental_module/dental_data_entry_view/Presentation/views/dental_anatomy_diagram_entry_view.dart';
import 'package:we_care/features/dental_module/dental_data_entry_view/Presentation/views/dental_data_entry_view.dart';
import 'package:we_care/features/dental_module/dental_view/views/tooth_anatomy_view.dart';
import 'package:we_care/features/doctor/awards/presentation/views/awards_form_view.dart';
import 'package:we_care/features/doctor/bank_info/presentation/views/bank_info_form_view.dart';
import 'package:we_care/features/doctor/basic_data/presentation/views/basic_data_view.dart';
import 'package:we_care/features/doctor/basic_data/presentation/views/doctor_basic_data_form_view.dart';
import 'package:we_care/features/doctor/booking_settings/presentation/views/booking_settings_form_view.dart';
import 'package:we_care/features/doctor/bookings/presentation/views/bookings_view.dart';
import 'package:we_care/features/doctor/bookings/presentation/views/doctor_today_appointments_view.dart';
import 'package:we_care/features/doctor/bookings/presentation/views/doctor_waiting_list_view.dart';
import 'package:we_care/features/doctor/certificates/presentation/views/certificates_form_view.dart';
import 'package:we_care/features/doctor/experience/presentation/views/experience_form_view.dart';
import 'package:we_care/features/doctor/home/presentation/views/doctor_home_view.dart';
import 'package:we_care/features/doctor/media_articles/presentation/views/media_articles_form_view.dart';
import 'package:we_care/features/doctor/medical_specialty/presentation/views/medical_specialty_form_view.dart';
import 'package:we_care/features/doctor/membership/presentation/views/membership_form_view.dart';
import 'package:we_care/features/doctor/monthly_examination_target/presentation/views/monthly_examination_target_view.dart';
import 'package:we_care/features/doctor/professional_licenses/presentation/views/professional_licenses_form_view.dart';
import 'package:we_care/features/doctor/research_and_papers/presentation/views/research_and_papers_form_view.dart';
import 'package:we_care/features/doctor/service_prices/presentation/views/service_prices_form_view.dart';
import 'package:we_care/features/doctor/prescription/logic/cubit/doctor_prescription_cubit.dart';
import 'package:we_care/features/doctor/prescription/presentation/views/doctor_prescription_view.dart';
import 'package:we_care/features/doctor/prescription/presentation/views/doctor_prescription_preview_view.dart';
import 'package:we_care/features/doctor/patient_files/logic/patient_files_cubit.dart';
import 'package:we_care/features/doctor/scheduled_bookings/logic/scheduled_bookings_cubit.dart';
import 'package:we_care/features/doctor_patient_chat/data/repos/doctor_patient_chat_repo.dart';
import 'package:we_care/features/doctor_patient_chat/logic/chat_cubit.dart';
import 'package:we_care/features/doctor_patient_chat/logic/conversations_cubit.dart';
import 'package:we_care/features/doctor_patient_chat/presentation/views/chat_view.dart';
import 'package:we_care/features/doctor_patient_chat/presentation/views/conversations_view.dart';
import 'package:we_care/features/doctor/scheduled_bookings/presentation/views/scheduled_bookings_view.dart';
import 'package:we_care/features/doctor/account_statement/logic/account_statement_cubit.dart';
import 'package:we_care/features/doctor/account_statement/presentation/views/account_statement_view.dart';
import 'package:we_care/features/doctor/statistics/logic/doctor_statistics_cubit.dart';
import 'package:we_care/features/doctor/statistics/presentation/views/doctor_statistics_view.dart';
import 'package:we_care/features/doctor/patient_files/presentation/views/doctor_patient_files_view.dart';
import 'package:we_care/features/doctor/prescription/presentation/views/doctor_previous_prescriptions_view.dart';
import 'package:we_care/features/doctor/prescription/presentation/views/doctor_prescription_copy_view.dart';
import 'package:we_care/features/doctor/prescription/logic/cubit/previous_prescriptions_cubit.dart';
import 'package:we_care/features/doctor/prescription/logic/doctor_prescription_document_builder.dart';
import 'package:we_care/features/doctor/video_call/logic/cubit/doctor_video_call_cubit.dart';
import 'package:we_care/features/doctor/video_call/presentation/views/video_call_view.dart';
import 'package:we_care/features/emergency_complaints/data/models/get_single_complaint_response_model.dart';
import 'package:we_care/features/emergency_complaints/emergency_complaints_data_entry/Presentation/views/create_new_complaint_details_data_entry_view.dart';
import 'package:we_care/features/emergency_complaints/emergency_complaints_data_entry/Presentation/views/emergency_complaints_data_entry_view.dart';
import 'package:we_care/features/emergency_complaints/emergency_complaints_view/views/emergency_complaints_view.dart';
import 'package:we_care/features/essential_info/data/models/get_user_essential_info_response_model.dart';
import 'package:we_care/features/essential_info/essential_info_data_entry/Presentation/views/essential_info_data_entry_view.dart';
import 'package:we_care/features/essential_info/essential_info_view/views/essential_data_view.dart';
import 'package:we_care/features/eyes/data/models/eye_glasses_details_model.dart';
import 'package:we_care/features/eyes/data/models/eye_procedures_and_symptoms_details_model.dart';
import 'package:we_care/features/eyes/eyes_data_entry_view/Presentation/views/eye_data_entry.dart';
import 'package:we_care/features/eyes/eyes_data_entry_view/Presentation/views/eye_procedures_and_syptoms_data_entry.dart';
import 'package:we_care/features/eyes/eyes_data_entry_view/Presentation/views/glasses_information_category_data_entry_view.dart';
import 'package:we_care/features/eyes/eyes_data_entry_view/eye_or_galsses_view.dart';
import 'package:we_care/features/eyes/eyes_data_entry_view/logic/cubit/eyes_data_entry_cubit.dart';
import 'package:we_care/features/eyes/eyes_view/Presentation/eyes_or_glasses_data_view.dart';
import 'package:we_care/features/eyes/eyes_view/Presentation/glasses_records_view.dart';
import 'package:we_care/features/genetic_diseases/data/models/family_member_genatics_diseases_response_model.dart';
import 'package:we_care/features/genetic_diseases/data/models/new_genetic_disease_model.dart';
import 'package:we_care/features/genetic_diseases/data/models/personal_genetic_disease_detaills.dart';
import 'package:we_care/features/genetic_diseases/genetic_diseases_data_entry/Presentation/family_tree_view_from_data_entry.dart';
import 'package:we_care/features/genetic_diseases/genetic_diseases_data_entry/Presentation/views/create_new_genetic_disease_view.dart';
import 'package:we_care/features/genetic_diseases/genetic_diseases_data_entry/Presentation/views/family_memeber_genetic_disease_data_entry_view.dart';
import 'package:we_care/features/genetic_diseases/genetic_diseases_data_entry/Presentation/views/personal_genetic_disease_data_entry_view.dart';
import 'package:we_care/features/genetic_diseases/genetic_diseases_data_entry/genetic_diseaese_main_view.dart';
import 'package:we_care/features/genetic_diseases/genetic_diseases_data_entry/number_of_family_members_data_entry_view.dart.dart';
import 'package:we_care/features/genetic_diseases/genetic_diseases_view/presentation/views/current_personal_genetic_disease_details_view.dart';
import 'package:we_care/features/genetic_diseases/genetic_diseases_view/presentation/views/expected_personal_genatic_diseases_details_view.dart';
import 'package:we_care/features/genetic_diseases/genetic_diseases_view/presentation/views/family_member_genatic_disease_details_view.dart';
import 'package:we_care/features/genetic_diseases/genetic_diseases_view/presentation/views/family_member_genetic_diesases.dart';
import 'package:we_care/features/genetic_diseases/genetic_diseases_view/presentation/views/family_tree_view.dart';
import 'package:we_care/features/genetic_diseases/genetic_diseases_view/presentation/views/genetic_diseases_homw_screen.dart';
import 'package:we_care/features/genetic_diseases/genetic_diseases_view/presentation/views/personal_genatic_diseases_screen.dart';
import 'package:we_care/features/home_tab/Presentation/views/ai_consultation_screen.dart';
import 'package:we_care/features/home_tab/Presentation/views/medicines_compatibility_view.dart';
import 'package:we_care/features/notifications/data/models/app_notification_model.dart';
import 'package:we_care/features/notifications/logic/notifications_cubit.dart';
import 'package:we_care/features/notifications/presentation/views/meeting_invitation_details_view.dart';
import 'package:we_care/features/notifications/presentation/views/notification_details_view.dart';
import 'package:we_care/features/notifications/presentation/views/notifications_view.dart';
import 'package:we_care/features/medical_illnesses/data/models/fcm_message_model.dart';
import 'package:we_care/features/medical_illnesses/medical_illnesses_data_entry_view/Presentation/views/disable_we_care_mental_health_umbrella_view.dart';
import 'package:we_care/features/medical_illnesses/medical_illnesses_data_entry_view/Presentation/views/enable_we_care_mental_health_umbrella_view.dart';
import 'package:we_care/features/medical_illnesses/medical_illnesses_data_entry_view/Presentation/views/medical_illnesses_data_entry.dart';
import 'package:we_care/features/medical_illnesses/medical_illnesses_data_entry_view/Presentation/views/mental_health_questionare_view.dart';
import 'package:we_care/features/medical_illnesses/medical_illnesses_data_entry_view/Presentation/views/mental_ilness_choice_screen.dart';
import 'package:we_care/features/medical_illnesses/medical_illnesses_data_entry_view/logic/cubit/mental_illnesses_data_entry_cubit.dart';
import 'package:we_care/features/medical_illnesses/medical_illnesses_view/Presentation/medical_illnesses_records_view.dart';
import 'package:we_care/features/medical_illnesses/medical_illnesses_view/Presentation/mental_illness_answered_questions_view.dart';
import 'package:we_care/features/medical_illnesses/medical_illnesses_view/Presentation/mental_illness_details_view.dart';
import 'package:we_care/features/medical_illnesses/medical_illnesses_view/Presentation/mental_illness_follow_up_report_details_view.dart';
import 'package:we_care/features/medical_illnesses/medical_illnesses_view/Presentation/mental_illness_follow_up_reports_data_view.dart';
import 'package:we_care/features/medical_illnesses/medical_illnesses_view/Presentation/mental_illnesses_or_mind_umbrella_view.dart';
import 'package:we_care/features/medical_illnesses/medical_illnesses_view/Presentation/umbrella_mental_ilnesss_records_view.dart';
import 'package:we_care/features/medical_notes/data/models/medical_note_model.dart';
import 'package:we_care/features/medical_notes/logic/medical_notes_cubit.dart';
import 'package:we_care/features/medical_notes/presentation/views/create_edit_medical_note_view.dart';
import 'package:we_care/features/medical_notes/presentation/views/medical_notes_view.dart';
import 'package:we_care/features/medication_compatibility/presentation/views/new_medication_compatibility_view.dart';
import 'package:we_care/features/medicine/data/models/get_all_user_medicines_responce_model.dart';
import 'package:we_care/features/medicine/medicine_view/Presention/medicine_view.dart';
import 'package:we_care/features/medicine/medicines_data_entry/Presentation/views/alarm/alarm_demo/screens/alarm_home_view.dart';
import 'package:we_care/features/medicine/medicines_data_entry/Presentation/views/medicine_syptoms_details_view.dart';
import 'package:we_care/features/medicine/medicines_data_entry/Presentation/views/medicines_data_entry_view.dart';
import 'package:we_care/features/medicine/medicines_data_entry/logic/cubit/medicines_data_entry_cubit.dart';
import 'package:we_care/features/medicine/scheduled_medicines/presentation/views/scheduled_medicines_list_view.dart';
import 'package:we_care/features/my_medical_reports/presentation/views/my_medical_reports_view.dart';
import 'package:we_care/features/nutration/nutration_data_entry/Presentation/views/effect_on_body_organs_view.dart';
import 'package:we_care/features/nutration/nutration_data_entry/Presentation/views/follow_up_nutration_plans_view.dart';
import 'package:we_care/features/nutration/nutration_data_entry/Presentation/views/nutration_table_view.dart';
import 'package:we_care/features/nutration/nutration_data_entry/Presentation/views/organ_affected_view.dart';
import 'package:we_care/features/nutration/nutration_data_entry/Presentation/views/system_output_json_view.dart';
import 'package:we_care/features/nutration/nutration_data_entry/Presentation/views/user_nutration_info_data_entry_view.dart';
import 'package:we_care/features/nutration/nutration_data_entry/Presentation/views/view_and_edit_diet_plan_view.dart';
import 'package:we_care/features/nutration/nutration_view/Presention/views/food_alternatives_view.dart';
import 'package:we_care/features/nutration/nutration_view/Presention/views/food_recomendation_view.dart';
import 'package:we_care/features/nutration/nutration_view/Presention/views/nutration_plan_data_view.dart';
import 'package:we_care/features/physical_activaty/physical_activaty_data_entry/Presentation/views/daily_activity_logger_view.dart';
import 'package:we_care/features/physical_activaty/physical_activaty_data_entry/Presentation/views/physical_activaty_plans_data_entry_view.dart';
import 'package:we_care/features/physical_activaty/physical_activaty_data_entry/Presentation/views/user_physical_activaty_info_data_entry_view.dart';
import 'package:we_care/features/physical_activaty/physical_activaty_view/Presention/views/calories_follow_up_report_view.dart';
import 'package:we_care/features/physical_activaty/physical_activaty_view/Presention/views/physical_activity_data_view.dart';
import 'package:we_care/features/prescription/Presentation_view/views/prescription_details_view.dart';
import 'package:we_care/features/prescription/Presentation_view/views/prescription_view.dart';
import 'package:we_care/features/prescription/data/models/get_user_prescriptions_response_model.dart';
import 'package:we_care/features/prescription/prescription_data_entry/Presentation/views/prescription_data_entry_view.dart';
import 'package:we_care/features/quality_of_life/logic/quality_of_life_cubit.dart';
import 'package:we_care/features/quality_of_life/presentation/views/quality_of_life_main_view.dart';
import 'package:we_care/features/quality_of_life/presentation/views/quality_of_life_questions_view.dart';
import 'package:we_care/features/quality_of_life/presentation/views/quality_of_life_table_view.dart';
import 'package:we_care/features/risky_behaviors/data/models/risky_behavior_models.dart';
import 'package:we_care/features/risky_behaviors/risky_behaviors_data_entry_view/Presentation/views/risky_behaviors_data_entry_view.dart';
import 'package:we_care/features/risky_behaviors/risky_behaviors_view/logic/cubit/risky_behaviors_view_cubit.dart';
import 'package:we_care/features/risky_behaviors/risky_behaviors_view/presentation/views/risky_behavior_data_view.dart';
import 'package:we_care/features/show_data_entry_types/Presentation/views/medical_categories_types_view.dart';
import 'package:we_care/features/supplements/supplements_data_entry/supplements_data_entry_view.dart';
import 'package:we_care/features/supplements/supplements_data_entry/views/supplements_plans_view.dart';
import 'package:we_care/features/supplements/supplements_data_entry/views/supplements_report_table_view.dart';
import 'package:we_care/features/supplements/supplements_view/views/supplements_view.dart';
import 'package:we_care/features/surgeries/data/models/get_user_surgeries_response_model.dart';
import 'package:we_care/features/surgeries/surgeries_data_entry_view/Presentation/views/surgeries_data_entry_view.dart';
import 'package:we_care/features/surgeries/surgeries_view/views/surgeries_view.dart';
import 'package:we_care/features/test_laboratory/analysis_view/Presention/analysis_view.dart';
import 'package:we_care/features/test_laboratory/data/models/get_analysis_by_id_response_model.dart';
import 'package:we_care/features/test_laboratory/test_analysis_data_entry/Presentation/views/test_analysis_data_entry_view.dart';
import 'package:we_care/features/vaccine/data/models/get_vaccine_details_response_model.dart';
import 'package:we_care/features/vaccine/vaccine_data_entry/Presentation/views/vaccine_data_entry_view.dart';
import 'package:we_care/features/vaccine/vaccine_view/Presention/vaccine_view.dart';
import 'package:we_care/features/x_ray/data/models/user_radiology_data_reponse_model.dart';
import 'package:we_care/features/x_ray/x_ray_data_entry/Presentation/views/x_ray_data_entry_view.dart';
import 'package:we_care/features/x_ray/x_ray_view/Presentation/views/x_ray_view.dart';

import '../../features/change_password/Presentation/views/change_password_view.dart';
import '../../features/create_new_password/Presentation/views/create_new_password_view.dart';
import '../../features/forget_password/Presentation/views/forget_password_view.dart';
import '../../features/home_tab/Presentation/views/view_or_edit_medical_record_view.dart';
import '../../features/login/Presentation/views/login_view.dart';
import '../../features/otp/Presentation/views/otp_view.dart';
import '../../features/show_data_entry_types/Presentation/views/medical_categories_data_entry_types_view.dart';
import '../../features/online_doctor/presentation/views/doctor_search_view.dart';
import '../../features/online_doctor/data/models/doctor_model.dart';
import '../../features/online_doctor/presentation/views/book_appointment_view.dart';
import '../../features/online_doctor/data/models/book_appointment_request.dart';
import '../../features/online_doctor/presentation/views/checkout_view.dart';
import '../../features/online_doctor/presentation/views/doctor_profile_view.dart';
import '../../features/online_doctor/presentation/views/doctors_list_view.dart';
import '../../features/online_doctor/presentation/views/medical_examination_view.dart';
import '../../features/online_doctor/data/models/booking_history_model.dart';
import '../../features/online_doctor/data/models/booking_model.dart';
import '../../features/online_doctor/logic/cubit/examination_call_cubit.dart';
import '../../features/online_doctor/presentation/views/consultation_review_view.dart';
import '../../features/online_doctor/presentation/views/examination_call_view.dart';
import '../../features/online_doctor/presentation/views/examination_room_view.dart';
import '../../features/online_doctor/presentation/views/participant_call_view.dart';
import '../../features/online_doctor/presentation/views/booking_details_view.dart';
import '../../features/online_doctor/presentation/views/booking_prescription_images_view.dart';
import '../../features/online_doctor/presentation/views/bookings_history_view.dart';
import '../../features/online_doctor/presentation/views/edit_booking_comment_view.dart';
import '../../features/online_doctor/presentation/views/edit_booking_rating_view.dart';
import '../../features/online_doctor/presentation/views/my_bookings_view.dart';
import '../../features/online_doctor/presentation/views/online_doctor_view.dart';
import '../../features/online_doctor/presentation/views/reschedule_appointment_view.dart';
import '../../features/sign_up/Presentation/views/sign_up_view.dart';
import '../../features/user_type/Presentation/views/user_type_view.dart';
import '../global/SharedWidgets/bottom_nav_bar.dart';
import '../global/app_strings.dart';
import 'routes.dart';

class AppRouter {
//automatically recalled when we use Navigator in our screen
  Route<dynamic>? onGenerateRoutes(RouteSettings route) {
    String routeName = route.name!;
    // ignore: unused_local_variable
    final arguments = route.arguments
        as dynamic; //!recheck as later , as it can be dynamic for most cases

    //! provide the nedded bloc providers here

    switch (routeName) {
      case Routes.userTypesView:
        return MaterialPageRoute(
          builder: (context) => const UserTypesView(),
        );
      case Routes.signUpView:
        return MaterialPageRoute(
          builder: (context) => const SignUpView(),
        );
      case Routes.loginView:
        return MaterialPageRoute(
          builder: (context) => const LoginView(),
        );
      case Routes.forgetPasswordView:
        return MaterialPageRoute(
          builder: (context) => const ForgetPasswordView(),
        );
      case Routes.otpView:

        /// false by default => signUp => otp => home view
        return MaterialPageRoute(
          builder: (context) => OtpView(
            isForgetPasswordFlow:
                arguments?[AppStrings.isForgetPasswordFlowArgumentKey] ?? false,
            phoneNumber: arguments?[AppStrings.phoneNumberArgumentKey] ?? "+20",
          ),
        );
      case Routes.createNewPasswordView:
        return MaterialPageRoute(
          builder: (context) => CreateNewPasswordView(
            phoneNumber: arguments?[AppStrings.phoneNumberArgumentKey] ?? "+20",
          ),
        );
      case Routes.changePasswordView:
        return MaterialPageRoute(
          builder: (context) => const ChangePasswordView(),
        );
      case Routes.bottomNavBar:
        return MaterialPageRoute(
          builder: (context) => const CustomBottomNavBar(),
        );
      case Routes.viewOrEditMedicalRecord:
        return MaterialPageRoute(
          builder: (context) => const ViewOrEditMedicalRecord(),
        );
      case Routes.medicalDataEntryTypesView:
        return MaterialPageRoute(
          builder: (context) => MedicalDataEntryCategoryTypesView(),
        );
      case Routes.medicalCategoriesTypesView:
        return MaterialPageRoute(
          builder: (context) => MedicalCategoriesTypesView(),
        );
      case Routes.xrayCategoryDataEntryView:
        final xrayDetailsModel = arguments as RadiologyData?;
        return MaterialPageRoute(
          builder: (context) => XrayCategoryDataEntryView(
            editingXRayDetailsData: xrayDetailsModel,
          ),
        );
      case Routes.dentalAnatomyDiagramEntryView:
        return MaterialPageRoute(
          builder: (context) => DentalAnatomyDiagramEntryView(),
        );
      case Routes.toothAnatomyView:
        return MaterialPageRoute(
          builder: (context) => ToothAnatomyView(),
        );
      case Routes.prescriptionView:
        return MaterialPageRoute(
          builder: (context) => PrescriptionView(),
        );
      case Routes.prescriptionCategoryDataEntryView:
        final prescriptionDetailsModel = arguments
            as PrescriptionModel?; // Replace with your actual model type
        return MaterialPageRoute(
          builder: (context) => PrescriptionCategoryDataEntryView(
            editingPrescriptionDetailsData: prescriptionDetailsModel,
          ),
        );
      case Routes.prescriptionDetailsView:
        return MaterialPageRoute(
          builder: (context) => PrescriptionDetailsView(
            documentId: arguments?['id'] ?? "",
            guidanceData: arguments?['guidanceData'],
          ),
        );
      case Routes.medicalAnalysisView:
        return MaterialPageRoute(
          builder: (context) => MedicalAnalysisView(),
        );
      case Routes.testAnalsisDataEntryView:
        final testAnalysisDetails = arguments
            as AnalysisDetailedData?; // Replace with your actual model type

        return MaterialPageRoute(
          builder: (context) => TestAnalysisDataEntryView(
            editingAnalysisDetailsData: testAnalysisDetails,
          ),
        );

      case Routes.xRayDataView:
        return MaterialPageRoute(
          builder: (context) => const XRayView(),
        );
      case Routes.surgeriesView:
        return MaterialPageRoute(
          builder: (context) => const SurgeriesView(),
        );
      case Routes.surgeriesDataEntryView:
        final surgeryDetails = arguments as SurgeryModel?;
        return MaterialPageRoute(
          builder: (context) => SurgeriesDataEntryView(
            existingSurgeryModel: surgeryDetails,
          ),
        );
      case Routes.vaccineDataEntryView:
        final vaccineDetails = arguments as VaccineUserEntryDetailsModel?;
        return MaterialPageRoute(
          builder: (context) => VaccineDataEntryView(
            editingVaccineData: vaccineDetails,
          ),
        );
      case Routes.vaccineView:
        return MaterialPageRoute(
          builder: (context) => VaccineView(),
        );
      case Routes.emergenciesComplaintDataEntryView:
        final complaintModelToBeEdited = arguments as DetailedComplaintModel?;

        return MaterialPageRoute(
          builder: (context) => EmergencyComplaintCategoryDataEntryView(
            complaint: complaintModelToBeEdited,
          ),
        );
      case Routes.addNewComplaintDetails:
        final complaintDetails = arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (context) => CreateNewComplaintDetailsView(
            editingComplaintDetails: complaintDetails?['complaint'],
            complaintId: complaintDetails?['id'],
          ),
        );

      case Routes.familyMemberGeneticDiseaseDetailsView:
        final diseaseDetails = arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (context) => FamilyMemberGeneticDiseaseDetailsView(
            disease: diseaseDetails?['disease'] ?? "",
            familyMemberCode: diseaseDetails?['familyMemberCode'] ?? "",
            familyMemberName: diseaseDetails?['familyMemberName'] ?? "",
          ),
        );
      case Routes.familyMemberGeneticDiseases:
        final memberDetails = arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (context) => FamilyMemberGeneticDiseases(
            familyMemberCode: memberDetails?['familyMemberCode'] ?? "",
            familyMemberName: memberDetails?['familyMemberName'] ?? "",
          ),
        );
      case Routes.geneticDiseasesHomeScreen:
        return MaterialPageRoute(
          builder: (context) => const GeneticDiseasesHomeScreen(),
        );
      case Routes.personalGeneticDiseasesScreen:
        return MaterialPageRoute(
          builder: (context) => const PersonalGenaticDiseasesScreen(),
        );
      case Routes.personalGeneticDiseasesDetailsView:
        return MaterialPageRoute(
          builder: (context) => PersonalGenaticDiseasesDetailsView(
            disease: arguments,
          ),
        );

      case Routes.currentPersonalGeneticDiseasesDetailsView:
        return MaterialPageRoute(
          builder: (context) => CurrentPersonalGeneticDiseaseDetailsView(
            documentId: arguments,
          ),
        );

      case Routes.emergenciesComplaintDataView:
        return MaterialPageRoute(
          builder: (context) => const EmergencyComplaintsView(),
        );
      case Routes.medcinesView:
        return MaterialPageRoute(
          builder: (context) => MedicinesView(),
        );
      case Routes.medcinesDataEntryView:
        final medicineModel = arguments as MedicineModel?;
        return MaterialPageRoute(
          builder: (context) => MedicinesDataEntryView(
            medicineToEdit: medicineModel,
          ),
        );

      case Routes.medicationSymptomsFormFieldView:
        return MaterialPageRoute(
          builder: (context) => MedicineSyptomsDetailsView(
            //* null to path through getAllRequestsForAddingNewComplaintView flow
            editingComplaintDetails: null,
            complaintId: 2,
          ),
        );
      case Routes.dentalDataEntryView:
        final result = arguments as Map<String, dynamic>?;

        return MaterialPageRoute(
          builder: (context) => DentalDataEntryView(
            existingToothModel: result?['existingToothModel'],
            toothNumber: result?['toothNumber'],
            toothId: result?['teethDocumentId'] ?? "",
          ),
        );
      case Routes.alarmHomeView:
        return MaterialPageRoute(
          builder: (context) => AlarmHomeScreen(),
        );
      case Routes.personalGeneticDiseasesDataEnrtyView:
        final result = arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (context) => PersonalGeneticDiseaseDataEntryView(
            personalGeneticDiseasesEditModel:
                result?['editModel'] as PersonalGeneticDiseasDetails?,
            editModelId: result?['editModelID'],
          ),
        );
      case Routes.numberOfFamilyMembersView:
        return MaterialPageRoute(
          builder: (context) => const NumberOfFamilyMembersView(),
        );
      case Routes.familyTreeViewFromDataEntry:
        return MaterialPageRoute(
          builder: (context) => const FamilyTreeViewFromDataEntry(),
        );
      case Routes.familyTreeScreen:
        return MaterialPageRoute(
          builder: (context) => const FamilyTreeView(),
        );
      case Routes.eyeDataEntry:
        final result = arguments as Map<String, dynamic>?;

        return MaterialPageRoute(
          builder: (context) => EyeDataEntry(
            selectedSyptoms: result?['selectedSymptoms'] ??
                [] as List<SymptomAndProcedureItem>,
            selectedProcedures: result?['selectedProcedures'] ??
                [] as List<SymptomAndProcedureItem>,
            affectedEyePart: result?['affectedEyePart'] as String,
            editModelId: result?['editModelId'] as String?,
            pastEyeData:
                result?['pastEyeData'] as EyeProceduresAndSymptomsDetailsModel?,
          ),
        );
      case Routes.eyeProceduresAndSyptomsDataEntry:
        final result = arguments as Map<String, dynamic>?;

        return MaterialPageRoute(
          builder: (context) => BlocProvider<EyesDataEntryCubit>(
            create: (context) => getIt.get<EyesDataEntryCubit>(),
            child: EyeProceduresAndSyptomsDataEntry(
              selectedEyePart: result?['eyePart'] as String,
            ),
          ),
        );
      case Routes.familyMemeberGeneticDiseaseDataEntryView:
        final result = arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (context) => FamilyMemeberGeneticDiseaseDataEntryView(
            editModel: result?['familyMemberGeneticDiseases']
                as FamilyMemberGeneticsDiseasesResponseModel?,
            familyCodes: result!['memberCode'] as String,
            memberName: result['memberName'] as String,
          ),
        );
      case Routes.createNewGeneticDiseaseView:
        final argumentsMap = arguments as Map<String, dynamic>?;

        return MaterialPageRoute(
          builder: (context) => CreateNewGeneticDiseaseView(
            complaintId: argumentsMap?['id'] as int?,
            editingGeneticDiseaseDetails:
                argumentsMap?['geneticDisease'] as NewGeneticDiseaseModel?,
          ),
        );
      case Routes.geneticDiseaeseMainView:
        return MaterialPageRoute(
          builder: (context) => const GeneticDiseaeseMainView(),
        );
      case Routes.biometricsDataEntryView:
        return MaterialPageRoute(
          builder: (context) => const BiometricsDataEntryView(),
        );
      case Routes.biometricsView:
        return MaterialPageRoute(
          builder: (context) => const BiometricsView(), //!To be changed later
        );
      case Routes.eyeOrGlassesView:
        return MaterialPageRoute(
          builder: (context) => const EyeOrGlassesView(),
        );
      case Routes.eyesOrGlassesDataView:
        return MaterialPageRoute(
          builder: (context) => const EyesOrGlassesDataView(),
        );

      case Routes.glassesInformationView:
        return MaterialPageRoute(
            builder: (context) => const EyeGlassesRecordsView());
      case Routes.glassesInformationDataEntryView:
        final argumentsMap = arguments as Map<String, dynamic>?;

        return MaterialPageRoute(
          builder: (context) => GlassesInformationCategoryDataEntryView(
            glassesEditModel:
                argumentsMap?['glassesEditModel'] as EyeGlassesDetailsModel?,
            documentId: argumentsMap?['documentId'] as String?,
          ), //!To be changed later
        );
      case Routes.medicalIllnessOrMindUmbrellaView:
        return MaterialPageRoute(
          builder: (context) => const MedicalIllnessOrMindUmbrellaView(),
        );

      case Routes.mentalIllnessesRecordsView:
        return MaterialPageRoute(
          builder: (context) => const MentalIllnessRecordsView(),
        );
      case Routes.mentalIllnessesDataEntryView:
        return MaterialPageRoute(
          builder: (context) => const MentalIllnessDataEntry(),
        );
      case Routes.mentalIllnessChoiceScreen:
        return MaterialPageRoute(
          builder: (context) => BlocProvider<MedicalIllnessesDataEntryCubit>(
            create: (context) => getIt<MedicalIllnessesDataEntryCubit>(),
            child: const MentalIllnessChoiceScreen(),
          ),
        );
      case Routes.mentalIlnesssUmbrellaView:
        return MaterialPageRoute(
          builder: (context) => MentalIllnessesUmbrellRecordsView(),
        );
      case Routes.mentalIllnessFollowUpReports:
        return MaterialPageRoute(
          builder: (context) => MentalIllnessFollowUpReports(),
        );
      case Routes.mentalIllnessFollowUpReportDetailsView:
        final argumentsMap = arguments as Map<String, dynamic>?;

        return MaterialPageRoute(
          builder: (context) => MentalIllnessFollowUpReportDetailsView(
            docId: argumentsMap?['docId'],
          ), //MentalIllnessFollowUpReportDetailsView(),
        );
      case Routes.mentalUmbrellaHealthQuestionnairePage:
        final argumentsMap = arguments as Map<String, dynamic>?;

        return MaterialPageRoute(
          builder: (context) => BlocProvider<MedicalIllnessesDataEntryCubit>(
            create: (context) => getIt<MedicalIllnessesDataEntryCubit>(),
            child: MentalHealthQuestionnaireView(
              questions: argumentsMap?['questions'] as List<FcmQuestionModel>,
              patchNumber: argumentsMap?['patchNumber'],
            ),
          ),
        );
      case Routes.mentalIllnessDocDetailsView:
        final argumentsMap = arguments as Map<String, dynamic>;

        return MaterialPageRoute(
          builder: (_) => MentalIllnessDetailsView(
            docId: argumentsMap['docId'],
          ),
        );
      case Routes.enableViewForWeCareMentalHealthUmbrella:
        return MaterialPageRoute(
            builder: (_) => EnableViewForWeCareMentalHealthUmbrella());
      case Routes.addNewMedicationView:
        final medicineDetails = arguments as Map<String, dynamic>?;

        return MaterialPageRoute(
          builder: (_) => BlocProvider<MedicinesDataEntryCubit>(
            create: (context) =>
                getIt<MedicinesDataEntryCubit>()..initialDataEntryRequests(),
            child: AddNewMedicationView(
              medicineId: medicineDetails?['id'] as int?,
              editingMedicineDetailsData:
                  medicineDetails?['medicine'] as AddNewMedicineModel?,
            ),
          ),
        );
      case Routes.disableViewForWeCareMentalHealthUmbrella:
        return MaterialPageRoute(
            builder: (_) => DisableViewForWeCareMentalHealthUmbrella());
      case Routes.mentalIllnessAnsweredQuestionsView:
        return MaterialPageRoute(
          builder: (_) => MentalIllnessYesAnswersView(),
        );
      case Routes.chronicDiseaseDataView:
        return MaterialPageRoute(
          builder: (_) => ChronicDiseaseView(),
        );

      case Routes.chronicDiseaseDetailsView:
        final argumentsMap = arguments as Map<String, dynamic>;

        return MaterialPageRoute(
          builder: (_) => ChronicDiseaseDetailsView(
            documentId: argumentsMap['docId'] ?? "",
          ),
        );
      case Routes.chronicDiseaseDataEntry:
        final argumentsMap = arguments as Map<String, dynamic>?;

        return MaterialPageRoute(
          builder: (_) => ChronicDiseaseDataEntryView(
            editModel: argumentsMap?['editModel'] as PostChronicDiseaseModel?,
            documentId: argumentsMap?['id'] as String?,
          ),
        );
      case Routes.userInfoNutrationDataEntry:
        return MaterialPageRoute(
          builder: (_) => UserNutrationInfoDataEntryView(),
        );
      case Routes.allergyDataEntry:
        final argumentsMap = arguments as Map<String, dynamic>?;

        return MaterialPageRoute(
          builder: (_) => AllergyDataEntryView(
            existingAllergyModel:
                argumentsMap?['editModel'] as AllergyDetailsData?,
          ),
        );
      case Routes.followUpNutrationPlansView:
        return MaterialPageRoute(
          builder: (_) => FollowUpNutrationPlansView(),
        );
      case Routes.nutritionFollowUpReportTableView:
        final argumentsMap = arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => NutritionFollowUpReportView(
            date: argumentsMap?['date'] as String?,
            userDietPlan: argumentsMap?['userDietPlan'] as String?,
          ),
        );
      case Routes.foodAlternativesView:
        return MaterialPageRoute(
          builder: (_) => FoodAlternativesView(
            elementName: arguments as String,
          ),
        );
      case Routes.foodRecomendationView:
        return MaterialPageRoute(
          builder: (_) => FoodRecomendationView(
            elementName: arguments as String,
          ),
        );
      case Routes.allergyDataView:
        return MaterialPageRoute(
          builder: (_) => AllergyDataView(),
        );
      case Routes.allergyDocDetailsView:
        final argumentsMap = arguments as Map<String, dynamic>?;

        return MaterialPageRoute(
          builder: (_) => AllergyDetailsView(
            documentId: argumentsMap?['docId'] as String,
          ),
        );
      case Routes.nutritionPlanDataView:
        return MaterialPageRoute(
          builder: (_) => NutrationPlanDataView(),
        );
      case Routes.effectOnBodyOrgans:
        return MaterialPageRoute(
          builder: (_) => EffectOnBodyOrgansView(),
        );
      case Routes.selectedOrganAffectedDetailsView:
        return MaterialPageRoute(
          builder: (_) => OrganAffectedDetailsView(
            organName: arguments as String,
          ),
        );
      case Routes.physicalActivatyPlansDataEntry:
        return MaterialPageRoute(
          builder: (_) => PhysicalActivatyPlansDataEntryView(),
        );
      case Routes.userPhysicalActivatyInfoDataEntry:
        return MaterialPageRoute(
          builder: (_) => UserPhysicalActivatyInfoDataEntryView(),
        );
      case Routes.physicalActivityDataView:
        return MaterialPageRoute(
          builder: (_) => const PhysicalActivityDataView(),
        );
      case Routes.dailyActivityLogger:
        final argumentsMap = arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) =>
              DailyActivityLogger(day: argumentsMap?['day'] as String),
        );
      case Routes.essentialInfoView:
        return MaterialPageRoute(
          builder: (_) => const EssentialDataView(),
        );
      case Routes.viewAndEditDietPlanView:
        final argumentsMap = arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => ViewAndEditDietPlanView(
            writtenDietPlan: argumentsMap?['userDietPlan'] as String,
            date: argumentsMap?['date'] as String,
          ),
        );
      case Routes.essentialInfoDataEntry:
        final argumentsMap = arguments as UserEssentialInfoData?;

        return MaterialPageRoute(
          builder: (_) => EssentialDataEntryView(
            editingModel: argumentsMap,
          ),
        );
      case Routes.medicalNotesView:
        return MaterialPageRoute(
          builder: (_) => BlocProvider<MedicalNotesCubit>(
            create: (context) => getIt<MedicalNotesCubit>()..initialRequests(),
            child: const MedicalNotesView(),
          ),
        );
      case Routes.createEditMedicalNote:
        final note = arguments as MedicalNote?;

        return MaterialPageRoute(
          builder: (_) => BlocProvider<MedicalNotesCubit>(
            create: (context) => getIt<MedicalNotesCubit>(),
            child: CreateEditMedicalNoteView(
              note: note,
            ),
          ),
        );
      case Routes.supplementsView:
        return MaterialPageRoute(
          builder: (_) => const SupplementsView(),
        );
      case Routes.supplementsFollowUpPlansView:
        return MaterialPageRoute(
          builder: (_) => const SupplementsPlansView(),
        );
      case Routes.supplementsReportTableView:
        final argumentsMap = arguments as Map<String, dynamic>?;
        final date = argumentsMap?['date'] as String;
        return MaterialPageRoute(
          builder: (_) => SupplementsReportTableView(
            date: date,
          ),
        );
      case Routes.supplementsDataEntry:
        return MaterialPageRoute(
          builder: (_) => const SupplementsDataEntryView(),
        );
      case Routes.notificationsScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider<NotificationsCubit>(
            create: (_) => getIt<NotificationsCubit>()..loadNotifications(),
            child: const NotificationsView(),
          ),
        );
      case Routes.meetingInvitationDetailsView:
        final notification = arguments as AppNotificationModel;
        return MaterialPageRoute(
          builder: (_) =>
              MeetingInvitationDetailsView(notification: notification),
        );
      case Routes.notificationDetailsView:
        final notification = arguments as AppNotificationModel;
        return MaterialPageRoute(
          builder: (_) => NotificationDetailsView(notification: notification),
        );
      case Routes.newMedicationCompatibilityView:
        return MaterialPageRoute(
          builder: (_) => const NewMedicationCompatibilityView(),
        );
      case Routes.caloriesFollowUpReportView:
        return MaterialPageRoute(
          builder: (_) => const CaloriesFollowUpReportTableView(),
        );
      case Routes.myMedicalReportsView:
        return MaterialPageRoute(
          builder: (_) => const MyMedicalReportsView(),
        );
      case Routes.scheduledMedicinesListView:
        return MaterialPageRoute(
          builder: (_) => const ScheduledMedicinesListView(),
        );
      case Routes.aiConsultation:
        return MaterialPageRoute(
          builder: (_) => const AIConsultationScreen(),
        );
      case Routes.medicinesCompatibilityView:
        return MaterialPageRoute(
          builder: (context) => const MedicinesCompatibilityView(),
        );
      case Routes.qualityOfLifeMainView:
        return MaterialPageRoute(
          builder: (context) => BlocProvider<QualityOfLifeCubit>(
            create: (context) => getIt<QualityOfLifeCubit>(),
            child: const QualityOfLifeMainView(),
          ),
        );
      case Routes.qualityOfLifeQuestionsView:
        return MaterialPageRoute(
          builder: (context) => BlocProvider<QualityOfLifeCubit>.value(
            value: getIt<QualityOfLifeCubit>(),
            child: const QualityOfLifeQuestionsView(),
          ),
        );
      case Routes.qualityOfLifeTableView:
        return MaterialPageRoute(
          builder: (context) => BlocProvider<QualityOfLifeCubit>.value(
            value: getIt<QualityOfLifeCubit>(),
            child: const QualityOfLifeTableView(),
          ),
        );

      case Routes.riskyBehaviorsDataEntryView:
        final argumentsMap = arguments as RiskyBehaviorDetailsModel?;

        return MaterialPageRoute(
          builder: (context) => RiskyBehaviorsDataEntryView(
            existingData: argumentsMap,
          ),
        );

      case Routes.riskyBehaviorsDataView:
        return MaterialPageRoute(
          builder: (context) => BlocProvider<RiskyBehaviorsViewCubit>(
            create: (context) => getIt<RiskyBehaviorsViewCubit>(),
            child: const RiskyBehaviorsDataView(),
          ),
        );
      case Routes.systemOutputJsonResponseView:
        return MaterialPageRoute(
          builder: (context) => const SystemOutputJsonResponseView(),
        );
      case Routes.allowedCareAccessView:
        return MaterialPageRoute(
          builder: (context) => BlocProvider<AccessManagementCubit>(
            create: (context) => getIt<AccessManagementCubit>(),
            child: const AllowedCareAccessScreen(),
          ),
        );

      case Routes.joinCareRequestView:
        return MaterialPageRoute(
          builder: (context) => BlocProvider<AccessManagementCubit>(
            create: (context) => getIt<AccessManagementCubit>(),
            child: const JoinCareRequestScreen(),
          ),
        );
      case Routes.modulePermissionsView:
        final cubit = arguments as AccessManagementCubit;
        return MaterialPageRoute(
          builder: (context) => BlocProvider<AccessManagementCubit>.value(
            value: cubit,
            child: const ModulePermissionsScreen(),
          ),
        );
      case Routes.careAccessRequestsView:
        return MaterialPageRoute(
          builder: (context) => BlocProvider<AccessManagementCubit>(
            create: (context) =>
                getIt<AccessManagementCubit>()..getIncomingCareAccessRequests(),
            child: const CareAccessRequestsScreen(),
          ),
        );
      case Routes.reviewCareAccessRequestView:
        final requestId = arguments as String;
        return MaterialPageRoute(
          builder: (context) => BlocProvider<AccessManagementCubit>.value(
            value: getIt<AccessManagementCubit>(),
            child: ReviewCareAccessRequestScreen(requestId: requestId),
          ),
        );
      case Routes.whoCanAccessMyRecordView:
        return MaterialPageRoute(
          builder: (context) => BlocProvider<WhoCareAccessCubit>(
            create: (context) => getIt<WhoCareAccessCubit>()..getWhoCanAccess(),
            child: const WhoCanAccessMyRecordView(),
          ),
        );
      case Routes.whoCanAccessModulePermissionsView:
        final argumentsMap = arguments as Map<String, dynamic>?;
        final requestId = argumentsMap?['requestId'] as String? ?? '';
        final permissions =
            argumentsMap?['modulePermissions'] as List<ModulePermissionDto>? ??
                [];

        return MaterialPageRoute(
          builder: (context) => BlocProvider<WhoCareAccessCubit>(
            create: (context) {
              final Map<String, ModulePermissionDto> permissionsMap = {};
              for (var p in permissions) {
                permissionsMap[p.moduleName] = p;
              }
              return getIt<WhoCareAccessCubit>()
                ..initPermissions(
                    requestId: requestId, permissions: permissionsMap);
            },
            child: const WhoCanAccessModulePermissionsView(),
          ),
        );

      //! طبيبك أون لاين
      case Routes.onlineDoctorView:
        return MaterialPageRoute(
          builder: (_) => const OnlineDoctorView(),
        );
      case Routes.doctorSearchView:
        return MaterialPageRoute(
          builder: (_) => const DoctorSearchView(),
        );
      case Routes.myBookingsView:
        return MaterialPageRoute(
          builder: (_) => const MyBookingsView(),
        );
      case Routes.rescheduleAppointmentView:
        final booking = arguments as BookingModel;
        return MaterialPageRoute(
          builder: (_) => RescheduleAppointmentView(booking: booking),
        );
      case Routes.bookingsHistoryView:
        return MaterialPageRoute(
          builder: (_) => const BookingsHistoryView(),
        );
      case Routes.bookingDetailsView:
        final booking = arguments as BookingHistoryModel;
        return MaterialPageRoute(
          builder: (_) => BookingDetailsView(booking: booking),
        );
      case Routes.bookingPrescriptionImagesView:
        final images = arguments as List<String>;
        return MaterialPageRoute(
          builder: (_) => BookingPrescriptionImagesView(images: images),
        );
      case Routes.editBookingRatingView:
        final booking = arguments as BookingHistoryModel;
        return MaterialPageRoute(
          builder: (_) => EditBookingRatingView(booking: booking),
        );
      case Routes.editBookingCommentView:
        final booking = arguments as BookingHistoryModel;
        return MaterialPageRoute(
          builder: (_) => EditBookingCommentView(booking: booking),
        );
      case Routes.medicalExaminationView:
        return MaterialPageRoute(
          builder: (_) => const MedicalExaminationView(),
        );
      case Routes.examinationRoomView:
        final booking = arguments as BookingModel;
        return MaterialPageRoute(
          builder: (_) => ExaminationRoomView(booking: booking),
        );
      case Routes.examinationCallView:
        final args = arguments as ExaminationCallArgs;
        return MaterialPageRoute(
          builder: (_) => BlocProvider<ExaminationCallCubit>(
            create: (_) => getIt<ExaminationCallCubit>()
              ..loadMeeting(args.booking.bookingId),
            child: ExaminationCallView(
              booking: args.booking,
              questions: args.questions,
            ),
          ),
        );
      case Routes.consultationReviewView:
        final booking = arguments as BookingModel;
        return MaterialPageRoute(
          builder: (_) => ConsultationReviewView(booking: booking),
        );
      case Routes.participantCallView:
        final appointmentId = arguments as String;
        return MaterialPageRoute(
          builder: (_) => BlocProvider<ExaminationCallCubit>(
            create: (_) =>
                getIt<ExaminationCallCubit>()..loadMeeting(appointmentId),
            child: ParticipantCallView(appointmentId: appointmentId),
          ),
        );
      case Routes.doctorsListView:
        final specialtyIdentifier = arguments as String? ?? '';
        return MaterialPageRoute(
          builder: (_) =>
              DoctorsListView(specialtyIdentifier: specialtyIdentifier),
        );
      case Routes.doctorProfileView:
        final doctorId = arguments as String;
        return MaterialPageRoute(
          builder: (_) => DoctorProfileView(doctorId: doctorId),
        );
      case Routes.bookAppointmentView:
        return MaterialPageRoute(
          builder: (_) => BookAppointmentView(doctor: arguments as DoctorModel),
        );
      case Routes.checkoutView:
        return MaterialPageRoute(
          builder: (_) =>
              CheckoutView(request: arguments as BookAppointmentRequest),
        );
      //! Doctor
      case Routes.doctorHomeView:
        return MaterialPageRoute(
          builder: (_) => const DoctorHomeView(),
        );
      case Routes.doctorBookingsView:
        return MaterialPageRoute(
          builder: (_) => const BookingsView(),
        );
      case Routes.doctorTodayExaminationsView:
        return MaterialPageRoute(
          builder: (_) => const DoctorTodayAppointmentsView.examinations(),
        );
      case Routes.doctorTodayFollowUpsView:
        return MaterialPageRoute(
          builder: (_) => const DoctorTodayAppointmentsView.followUps(),
        );
      case Routes.doctorWaitingListView:
        return MaterialPageRoute(
          builder: (_) => const DoctorWaitingListView(),
        );
      case Routes.doctorVideoCallView:
        final appointmentId = arguments as String;
        return MaterialPageRoute(
          builder: (_) => BlocProvider<DoctorVideoCallCubit>(
            create: (_) =>
                getIt<DoctorVideoCallCubit>()..openMeeting(appointmentId),
            child: VideoCallView(appointmentId: appointmentId),
          ),
        );
      case Routes.doctorPrescriptionView:
        final args = arguments as DoctorPrescriptionViewArgs;
        return MaterialPageRoute(
          builder: (_) => BlocProvider<DoctorPrescriptionCubit>(
            create: (_) => getIt<DoctorPrescriptionCubit>()
              ..loadPrescription(
                bookingId: args.bookingId,
                patientName: args.patientName,
              ),
            child: DoctorPrescriptionView(
              bookingId: args.bookingId,
              patientName: args.patientName,
              patientImageUrl: args.patientImageUrl,
            ),
          ),
        );
      case Routes.doctorPrescriptionPreviewView:
        return MaterialPageRoute(
          builder: (_) => DoctorPrescriptionPreviewView(
            data: arguments as PrescriptionDocumentData,
          ),
        );
      case Routes.doctorPreviousPrescriptionsView:
        final args = arguments as PreviousPrescriptionsArgs;
        return MaterialPageRoute(
          builder: (_) => BlocProvider<PreviousPrescriptionsCubit>(
            create: (_) => getIt<PreviousPrescriptionsCubit>()..load(args),
            child: DoctorPreviousPrescriptionsView(args: args),
          ),
        );
      case Routes.doctorStatisticsView:
        return MaterialPageRoute(
          builder: (_) => BlocProvider<DoctorStatisticsCubit>(
            create: (_) => getIt<DoctorStatisticsCubit>()..load(),
            child: const DoctorStatisticsView(),
          ),
        );
      case Routes.doctorAccountStatementView:
        return MaterialPageRoute(
          builder: (_) => BlocProvider<AccountStatementCubit>(
            create: (_) => getIt<AccountStatementCubit>()..load(),
            child: const AccountStatementView(),
          ),
        );
      case Routes.doctorPatientConversationsView:
        return MaterialPageRoute(
          builder: (_) => BlocProvider<ConversationsCubit>(
            create: (_) => getIt<ConversationsCubit>()..init(),
            child: const ConversationsView(),
          ),
        );
      case Routes.doctorPatientChatView:
        final chatArgs = arguments as ChatViewArgs;
        return MaterialPageRoute(
          builder: (_) => BlocProvider<ChatCubit>(
            create: (_) =>
                ChatCubit(getIt<DoctorPatientChatRepo>(), chatArgs)..init(),
            child: const ChatView(),
          ),
        );
      case Routes.doctorScheduledBookingsView:
        return MaterialPageRoute(
          builder: (_) => BlocProvider<ScheduledBookingsCubit>(
            create: (_) => getIt<ScheduledBookingsCubit>()..load(),
            child: const ScheduledBookingsView(),
          ),
        );
      case Routes.doctorPatientFilesView:
        return MaterialPageRoute(
          builder: (_) => BlocProvider<PatientFilesCubit>(
            create: (_) => getIt<PatientFilesCubit>()..init(),
            child: const DoctorPatientFilesView(),
          ),
        );
      case Routes.doctorPrescriptionCopyView:
        return MaterialPageRoute(
          builder: (_) => DoctorPrescriptionCopyView(
            images: arguments as List<String>,
          ),
        );
      case Routes.doctorBasicDataView:
        return MaterialPageRoute(
          builder: (_) => const BasicDataView(),
        );
      case Routes.doctorBasicDataFormView:
        return MaterialPageRoute(
          builder: (_) => const DoctorBasicDataFormView(),
        );
      case Routes.medicalSpecialtyFormView:
        return MaterialPageRoute(
          builder: (_) => const MedicalSpecialtyFormView(),
        );
      case Routes.bankInfoFormView:
        return MaterialPageRoute(
          builder: (_) => const BankInfoFormView(),
        );
      case Routes.certificatesFormView:
        return MaterialPageRoute(
          builder: (_) => const CertificatesFormView(),
        );
      case Routes.mediaArticlesFormView:
        return MaterialPageRoute(
          builder: (_) => const MediaArticlesFormView(),
        );
      case Routes.experienceFormView:
        return MaterialPageRoute(
          builder: (_) => const ExperienceFormView(),
        );
      case Routes.professionalLicensesFormView:
        return MaterialPageRoute(
          builder: (_) => const ProfessionalLicensesFormView(),
        );
      case Routes.researchAndPapersFormView:
        return MaterialPageRoute(
          builder: (_) => const ResearchAndPapersFormView(),
        );
      case Routes.membershipFormView:
        return MaterialPageRoute(
          builder: (_) => const MembershipFormView(),
        );
      case Routes.awardsFormView:
        return MaterialPageRoute(
          builder: (_) => const AwardsFormView(),
        );
      case Routes.servicePricesFormView:
        return MaterialPageRoute(
          builder: (_) => const ServicePricesFormView(),
        );
      case Routes.bookingSettingsFormView:
        return MaterialPageRoute(
          builder: (_) => const BookingSettingsFormView(),
        );
      case Routes.monthlyExaminationTargetFormView:
        return MaterialPageRoute(
          builder: (_) => const MonthlyExaminationTargetView(),
        );
      default:
        return MaterialPageRoute(builder: (_) => NotFoundView());
    }
  }
}

class NotFoundView extends StatelessWidget {
  const NotFoundView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Not Found'),
      ),
      body: Center(
        child: Text(
          'Page still not found',
          style: AppTextStyles.font14BlueWeight700.copyWith(
            fontSize: 24,
          ),
        ),
      ),
    );
  }
}
