import 'package:audioplayers/audioplayers.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';
import 'package:we_care/core/Services/fcm_token_manager.dart';
import 'package:we_care/core/Services/push_notifications_services.dart';
import 'package:we_care/core/global/shared_repo.dart';
import 'package:we_care/core/global/shared_services.dart';
import 'package:we_care/features/Biometrics/biometrics_data_entry/logic/cubit/biometrics_data_entry_cubit.dart';
import 'package:we_care/features/Biometrics/biometrics_services.dart';
import 'package:we_care/features/Biometrics/biometrics_view/logic/biometrics_view_cubit.dart';
import 'package:we_care/features/Biometrics/data/repos/biometrics_data_entry_repo.dart';
import 'package:we_care/features/Biometrics/data/repos/biometrics_view_repo.dart';
import 'package:we_care/features/allergy/allergy_data_entry_view/logic/cubit/allergy_data_entry_cubit.dart';
import 'package:we_care/features/allergy/allergy_services.dart';
import 'package:we_care/features/allergy/allergy_view/logic/allergy_view_cubit.dart';
import 'package:we_care/features/allergy/data/repos/allergy_data_entry_repo.dart';
import 'package:we_care/features/allergy/data/repos/allergy_view_repo.dart';
import 'package:we_care/features/allowed_care_access/data/repositories/access_management_repository.dart';
import 'package:we_care/features/allowed_care_access/presentation/logic/access_management_cubit.dart';
import 'package:we_care/features/allowed_care_access/presentation/logic/who_care_access/who_care_access_cubit.dart';
import 'package:we_care/features/chronic_disease/chronic_disease_data_entry/logic/cubit/chronic_disease_data_entry_cubit.dart';
import 'package:we_care/features/chronic_disease/chronic_disease_services.dart';
import 'package:we_care/features/chronic_disease/chronic_disease_view/logic/chronic_disease_view_cubit.dart';
import 'package:we_care/features/chronic_disease/data/repos/chronic_disease_data_entry_repo.dart';
import 'package:we_care/features/chronic_disease/data/repos/chronic_disease_view_repo.dart';
import 'package:we_care/features/contact_support/data/repos/contact_support_repository.dart';
import 'package:we_care/features/contact_support/logic/contact_support_cubit.dart';
import 'package:we_care/features/dental_module/data/repos/dental_data_entry_repo.dart';
import 'package:we_care/features/dental_module/data/repos/dental_repo.dart';
import 'package:we_care/features/dental_module/dental_data_entry_view/logic/cubit/dental_data_entry_cubit.dart';
import 'package:we_care/features/dental_module/dental_services.dart';
import 'package:we_care/features/dental_module/dental_view/logic/dental_view_cubit.dart';
import 'package:we_care/features/doctor/awards/data/repos/awards_repo.dart';
import 'package:we_care/features/doctor/awards/logic/cubit/awards_cubit.dart';
import 'package:we_care/features/doctor/bank_info/data/repos/bank_info_repo.dart';
import 'package:we_care/features/doctor/bank_info/logic/cubit/bank_info_cubit.dart';
import 'package:we_care/features/doctor/basic_data/data/repos/doctor_basic_data_repo.dart';
import 'package:we_care/features/doctor/basic_data/logic/cubit/doctor_basic_data_cubit.dart';
import 'package:we_care/features/doctor/booking_settings/data/repos/booking_settings_repo.dart';
import 'package:we_care/features/doctor/booking_settings/logic/cubit/booking_settings_cubit.dart';
import 'package:we_care/features/doctor/bookings/data/repos/bookings_repo.dart';
import 'package:we_care/features/doctor/bookings/logic/cubit/bookings_cubit.dart';
import 'package:we_care/features/doctor/certificates/data/repos/certificates_repo.dart';
import 'package:we_care/features/doctor/certificates/logic/cubit/certificates_cubit.dart';
import 'package:we_care/features/doctor/doctor_services.dart';
import 'package:we_care/features/doctor/experience/data/repos/experience_repo.dart';
import 'package:we_care/features/doctor/experience/logic/cubit/experience_cubit.dart';
import 'package:we_care/features/doctor/home/data/repos/doctor_home_repo.dart';
import 'package:we_care/features/doctor/home/logic/cubit/doctor_home_cubit.dart';
import 'package:we_care/features/doctor/media_articles/data/repos/media_articles_repo.dart';
import 'package:we_care/features/doctor/media_articles/logic/cubit/media_articles_cubit.dart';
import 'package:we_care/features/doctor/medical_specialty/data/repos/medical_specialty_repo.dart';
import 'package:we_care/features/doctor/medical_specialty/logic/cubit/medical_specialty_cubit.dart';
import 'package:we_care/features/doctor/membership/data/repos/membership_repo.dart';
import 'package:we_care/features/doctor/membership/logic/cubit/membership_cubit.dart';
import 'package:we_care/features/doctor/monthly_examination_target/data/repos/monthly_examination_target_repo.dart';
import 'package:we_care/features/doctor/monthly_examination_target/logic/cubit/monthly_examination_target_cubit.dart';
import 'package:we_care/features/doctor/professional_licenses/data/repos/professional_licenses_repo.dart';
import 'package:we_care/features/doctor/professional_licenses/logic/cubit/professional_licenses_cubit.dart';
import 'package:we_care/features/doctor/research_and_papers/data/repos/research_and_papers_repo.dart';
import 'package:we_care/features/doctor/research_and_papers/logic/cubit/research_and_papers_cubit.dart';
import 'package:we_care/features/doctor/service_prices/data/repos/service_prices_repo.dart';
import 'package:we_care/features/doctor/service_prices/logic/cubit/service_prices_cubit.dart';
import 'package:we_care/features/doctor/patient_medical_file/data/repos/patient_medical_file_repo.dart';
import 'package:we_care/features/doctor/video_call/data/repos/video_call_repo.dart';
import 'package:we_care/features/doctor/prescription/data/repos/doctor_prescription_repo.dart';
import 'package:we_care/features/doctor/prescription/logic/cubit/doctor_prescription_cubit.dart';
import 'package:we_care/features/doctor/prescription/logic/cubit/prescription_lab_test_form_cubit.dart';
import 'package:we_care/features/doctor/prescription/logic/cubit/prescription_medicine_form_cubit.dart';
import 'package:we_care/features/doctor/prescription/logic/cubit/prescription_xray_form_cubit.dart';
import 'package:we_care/features/doctor/prescription/logic/cubit/previous_prescriptions_cubit.dart';
import 'package:we_care/features/doctor/patient_files/data/repos/patient_files_repo.dart';
import 'package:we_care/features/doctor/patient_files/logic/patient_files_cubit.dart';
import 'package:we_care/features/doctor/scheduled_bookings/data/repos/scheduled_bookings_repo.dart';
import 'package:we_care/features/doctor/scheduled_bookings/logic/scheduled_bookings_cubit.dart';
import 'package:we_care/features/doctor/account_statement/data/repos/account_statement_repo.dart';
import 'package:we_care/features/doctor/account_statement/logic/account_statement_cubit.dart';
import 'package:we_care/features/doctor/statistics/data/repos/doctor_statistics_repo.dart';
import 'package:we_care/features/doctor/statistics/logic/doctor_statistics_cubit.dart';
import 'package:we_care/features/doctor/video_call/logic/cubit/doctor_video_call_cubit.dart';
import 'package:we_care/features/emergency_complaints/data/repos/emergency_complaints_data_entry_repo.dart';
import 'package:we_care/features/emergency_complaints/data/repos/emergency_complaints_view_repo.dart';
import 'package:we_care/features/emergency_complaints/emergency_complaints_data_entry/logic/cubit/emergency_complaint_details_cubit.dart';
import 'package:we_care/features/emergency_complaints/emergency_complaints_data_entry/logic/cubit/emergency_complaints_data_entry_cubit.dart';
import 'package:we_care/features/emergency_complaints/emergency_complaints_services.dart';
import 'package:we_care/features/emergency_complaints/emergency_complaints_view/logic/emergency_complaints_view_cubit.dart';
import 'package:we_care/features/essential_info/data/repos/essential_info_data_entry_repo.dart';
import 'package:we_care/features/essential_info/data/repos/essential_info_view_repo.dart';
import 'package:we_care/features/essential_info/essential_info_data_entry/logic/cubit/essential_data_entry_cubit.dart';
import 'package:we_care/features/essential_info/essential_info_services.dart';
import 'package:we_care/features/essential_info/essential_info_view/logic/%20essential_info_view_cubit.dart';
import 'package:we_care/features/eyes/data/repos/eyes_data_entry_repo.dart';
import 'package:we_care/features/eyes/data/repos/eyes_view_repo.dart';
import 'package:we_care/features/eyes/data/repos/glasses_data_entry_repo.dart';
import 'package:we_care/features/eyes/eyes_data_entry_view/logic/cubit/eyes_data_entry_cubit.dart';
import 'package:we_care/features/eyes/eyes_data_entry_view/logic/cubit/glasses_data_entry_cubit.dart';
import 'package:we_care/features/eyes/eyes_services.dart';
import 'package:we_care/features/eyes/eyes_view/logic/eye_view_cubit.dart';
import 'package:we_care/features/genetic_diseases/data/repos/genetic_diseases_data_entry_repo.dart';
import 'package:we_care/features/genetic_diseases/data/repos/genetic_diseases_view_repo.dart';
import 'package:we_care/features/genetic_diseases/genetic_diseases_data_entry/logic/cubit/create_new_gentic_disease_cubit.dart';
import 'package:we_care/features/genetic_diseases/genetic_diseases_data_entry/logic/cubit/genetic_diseases_data_entry_cubit.dart';
import 'package:we_care/features/genetic_diseases/genetic_diseases_services.dart';
import 'package:we_care/features/genetic_diseases/genetic_diseases_view/logic/genetics_diseases_view_cubit.dart';
import 'package:we_care/features/home_tab/Presentation/views/medicines_compatibility/logic/medicines_compatibility_cubit.dart';
import 'package:we_care/features/home_tab/cubits/ai_consultation_cubit.dart';
import 'package:we_care/features/home_tab/cubits/home/home_cubit.dart';
import 'package:we_care/features/home_tab/repositories/home_repository.dart';
import 'package:we_care/features/home_tab/services/home_service.dart';
import 'package:we_care/features/medical_illnesses/data/repos/mental_illnesses_data_entry_repo.dart';
import 'package:we_care/features/medical_illnesses/data/repos/mental_illnesses_view_repo.dart';
import 'package:we_care/features/medical_illnesses/medical_illnesses_data_entry_view/logic/cubit/mental_illnesses_data_entry_cubit.dart';
import 'package:we_care/features/medical_illnesses/medical_illnesses_view/logic/mental_illness_data_view_cubit.dart';
import 'package:we_care/features/medical_illnesses/mental_illnesses_services.dart';
import 'package:we_care/features/medical_notes/data/repos/medical_notes_repository.dart';
import 'package:we_care/features/medical_notes/logic/medical_notes_cubit.dart';
import 'package:we_care/features/medical_notes/medical_notes_services.dart';
import 'package:we_care/features/medicine/data/repos/medicine_data_entry_repo.dart';
import 'package:we_care/features/medicine/data/repos/medicine_view_repo.dart';
import 'package:we_care/features/medicine/medicine_view/logic/medicine_view_cubit.dart';
import 'package:we_care/features/medicine/medicines_data_entry/logic/cubit/medication_symptoms_form_cubit.dart';
import 'package:we_care/features/medicine/medicines_data_entry/logic/cubit/medicine_scanner_cubit.dart';
import 'package:we_care/features/medicine/medicines_data_entry/logic/cubit/medicines_data_entry_cubit.dart';
import 'package:we_care/features/medicine/medicines_services.dart';
import 'package:we_care/features/my_medical_reports/data/medical_report_api_services.dart';
import 'package:we_care/features/my_medical_reports/data/repos/medical_report_repo.dart';
import 'package:we_care/features/my_medical_reports/logic/medical_report_generation_cubit.dart';
import 'package:we_care/features/nutration/data/repos/nutration_data_entry_repo.dart';
import 'package:we_care/features/nutration/data/repos/nutration_view_repo.dart';
import 'package:we_care/features/nutration/nutration_services.dart';
import 'package:we_care/features/nutration/nutration_view/logic/nutration_view_cubit.dart';
import 'package:we_care/features/notifications/data/repos/notifications_repo.dart';
import 'package:we_care/features/notifications/logic/notifications_cubit.dart';
import 'package:we_care/features/notifications/notifications_services.dart';
import 'package:we_care/features/online_doctor/data/repos/online_doctor_repo.dart';
import 'package:we_care/features/online_doctor/logic/cubit/appointment_room_cubit.dart';
import 'package:we_care/features/online_doctor/logic/cubit/participant_search_cubit.dart';
import 'package:we_care/features/online_doctor/logic/cubit/book_appointment_cubit.dart';
import 'package:we_care/features/online_doctor/logic/cubit/booking_details_cubit.dart';
import 'package:we_care/features/online_doctor/logic/cubit/bookings_history_cubit.dart';
import 'package:we_care/features/online_doctor/logic/cubit/doctor_profile_cubit.dart';
import 'package:we_care/features/online_doctor/logic/cubit/doctors_list_cubit.dart';
import 'package:we_care/features/online_doctor/logic/cubit/edit_booking_comment_cubit.dart';
import 'package:we_care/features/online_doctor/logic/cubit/edit_booking_rating_cubit.dart';
import 'package:we_care/features/online_doctor/logic/cubit/consultation_review_cubit.dart';
import 'package:we_care/features/online_doctor/logic/cubit/examination_call_cubit.dart';
import 'package:we_care/features/online_doctor/logic/cubit/reschedule_appointment_cubit.dart';
import 'package:we_care/features/online_doctor/logic/cubit/upcoming_bookings_cubit.dart';
import 'package:we_care/features/online_doctor/online_doctor_services.dart';
import 'package:we_care/features/physical_activaty/data/repos/physical_activaty_data_entry_repo.dart';
import 'package:we_care/features/physical_activaty/data/repos/physical_activaty_view_repo.dart';
import 'package:we_care/features/physical_activaty/physical_activaty_data_entry/logic/cubit/physical_activaty_data_entry_cubit.dart';
import 'package:we_care/features/physical_activaty/physical_activaty_services.dart';
import 'package:we_care/features/physical_activaty/physical_activaty_view/logic/physical_activaty_view_cubit.dart';
import 'package:we_care/features/prescription/Presentation_view/logic/prescription_view_cubit.dart';
import 'package:we_care/features/prescription/data/repos/prescription_data_entry_repo.dart';
import 'package:we_care/features/prescription/data/repos/prescription_view_repo.dart';
import 'package:we_care/features/prescription/prescription_data_entry/logic/cubit/prescription_data_entry_cubit.dart';
import 'package:we_care/features/prescription/prescription_services.dart';
import 'package:we_care/features/quality_of_life/data/repos/quality_of_life_repo.dart';
import 'package:we_care/features/quality_of_life/logic/quality_of_life_cubit.dart';
import 'package:we_care/features/quality_of_life/quality_of_life_services.dart';
import 'package:we_care/features/risky_behaviors/data/repos/risk_behaviors_data_view_repo.dart';
import 'package:we_care/features/risky_behaviors/risky_behaviors_data_entry_view/logic/cubit/risky_behaviors_data_entry_cubit.dart';
import 'package:we_care/features/risky_behaviors/risky_behaviors_view/logic/cubit/risky_behaviors_view_cubit.dart';
import 'package:we_care/features/show_data_entry_types/Data/Repository/categories_repo.dart';
import 'package:we_care/features/show_data_entry_types/Data/Service/categories_services.dart';
import 'package:we_care/features/supplements/data/repos/supplements_data_entry_repo.dart';
import 'package:we_care/features/supplements/data/repos/supplements_view_repo.dart';
import 'package:we_care/features/supplements/supplements_data_entry/logic/supplements_data_entry_cubit.dart';
import 'package:we_care/features/supplements/supplements_services.dart';
import 'package:we_care/features/supplements/supplements_view/logic/supplements_view_cubit.dart';
import 'package:we_care/features/surgeries/data/repos/surgeries_data_entry_repo.dart';
import 'package:we_care/features/surgeries/data/repos/surgeries_repo.dart';
import 'package:we_care/features/surgeries/surgeries_data_entry_view/logic/cubit/surgery_data_entry_cubit.dart';
import 'package:we_care/features/surgeries/surgeries_services.dart';
import 'package:we_care/features/surgeries/surgeries_view/logic/surgeries_view_cubit.dart';
import 'package:we_care/features/test_laboratory/analysis_view/logic/test_analysis_view_cubit.dart';
import 'package:we_care/features/test_laboratory/data/repos/test_analysis_data_entry_repo.dart';
import 'package:we_care/features/test_laboratory/data/repos/test_analysis_view_repo.dart';
import 'package:we_care/features/test_laboratory/test_analysis_data_entry/logic/cubit/test_analysis_data_entry_cubit.dart';
import 'package:we_care/features/test_laboratory/test_analysis_services.dart';
import 'package:we_care/features/vaccine/data/repos/vaccine_data_entry_repo.dart';
import 'package:we_care/features/vaccine/data/repos/vaccine_view_repo.dart';
import 'package:we_care/features/vaccine/vaccine_data_entry/logic/cubit/vaccine_data_entry_cubit.dart';
import 'package:we_care/features/vaccine/vaccine_services.dart';
import 'package:we_care/features/vaccine/vaccine_view/logic/vaccine_view_cubit.dart';
import 'package:we_care/features/x_ray/data/repos/x_ray_data_entry_repo.dart';
import 'package:we_care/features/x_ray/data/repos/x_ray_view_repo.dart';
import 'package:we_care/features/x_ray/x_ray_data_entry/logic/cubit/x_ray_data_entry_cubit.dart';
import 'package:we_care/features/x_ray/x_ray_view/logic/x_ray_view_cubit.dart';
import 'package:we_care/features/x_ray/xray_services.dart';

import '../../features/change_password/Presentation/view_models/cubit/change_password_cubit.dart';
import '../../features/change_password/data/repos/change_password_repo.dart';
import '../../features/create_new_password/Data/repo/create_new_password_repo.dart';
import '../../features/create_new_password/Presentation/view_models/cubit/create_new_password_cubit.dart';
import '../../features/forget_password/Data/Repostory/forget_password_repo.dart';
import '../../features/forget_password/Presentation/view_models/cubit/forget_password_cubit.dart';
import '../../features/login/Data/Repostory/login_repo.dart';
import '../../features/login/logic/cubit/login_cubit.dart';
import '../../features/otp/data/repo/otp_repository.dart';
import '../../features/otp/logic/otp_cubit.dart';
import '../../features/risky_behaviors/data/repos/risk_behaviors_data_entry_repo.dart';
import '../../features/sign_up/Data/repos/sign_up_repo.dart';
import '../../features/sign_up/logic/sign_up_cubit.dart';
import '../global/Helpers/image_quality_detector.dart';
import '../networking/access_management_service.dart';
import '../networking/auth_service.dart';
import '../networking/dio_serices.dart';
import 'package:we_care/features/doctor_patient_chat/data/realtime/doctor_patient_chat_realtime_client.dart';
import 'package:we_care/features/doctor_patient_chat/data/repos/doctor_patient_chat_repo.dart';
import 'package:we_care/features/doctor_patient_chat/doctor_patient_chat_services.dart';
import 'package:we_care/features/doctor_patient_chat/logic/conversations_cubit.dart';
import '../networking/risk_behaviors_service.dart';

final getIt = GetIt.instance;
Future<void> setUpDependencyInjection() async {
  // getIt.registerSingleton<HiveServices>(
  //   await HiveServices.create(),
  // ); //! recheck this later

  setupAppServices();
  setupAppRepos();
  setupAppCubits();
}

void setupAppCubits() {
  getIt.registerFactory<SignUpCubit>(
    () => SignUpCubit(
      getIt<SignUpRepo>(),
    ),
  );
  getIt.registerFactory<LoginCubit>(
    () => LoginCubit(
      getIt<LoginRepo>(),
    ),
  );
  getIt.registerFactory<ForgetPasswordCubit>(
    () => ForgetPasswordCubit(
      getIt<ForgetPasswordRepo>(),
    ),
  );
  getIt.registerFactory<CreateNewPasswordCubit>(
    () => CreateNewPasswordCubit(
      getIt<CreateNewPasswordRepo>(),
    ),
  );
  getIt.registerFactory<ChangePasswordCubit>(
    () => ChangePasswordCubit(
      getIt<ChangePasswordRepo>(),
    ),
  );
  getIt.registerFactory<XRayDataEntryCubit>(
    () => XRayDataEntryCubit(
      getIt<XRayDataEntryRepo>(),
      getIt<AppSharedRepo>(),
    ),
  );

  getIt.registerFactory<OtpCubit>(
    () => OtpCubit(
      getIt<OtpRepository>(),
    ),
  );

  getIt.registerFactory<PrescriptionDataEntryCubit>(
    () => PrescriptionDataEntryCubit(
      getIt<PrescriptionDataEntryRepo>(),
      getIt<AppSharedRepo>(),
    ),
  );

  getIt.registerFactory<XRayViewCubit>(
    () => XRayViewCubit(
      getIt<XRayViewRepo>(),
      getIt<AppSharedRepo>(),
    ),
  );
  getIt.registerFactory<SurgeryDataEntryCubit>(
    () => SurgeryDataEntryCubit(
      getIt<SurgeriesDataEntryRepo>(),
      getIt<AppSharedRepo>(),
    ),
  );
  getIt.registerFactory<TestAnalysisDataEntryCubit>(
    () => TestAnalysisDataEntryCubit(
      getIt<TestAnalysisDataEntryRepo>(),
      getIt<AppSharedRepo>(),
    ),
  );

  getIt.registerFactory<TestAnalysisViewCubit>(
    () => TestAnalysisViewCubit(
      getIt<TestAnalysisViewRepo>(),
      getIt<AppSharedRepo>(),
    ),
  );

  getIt.registerFactory<VaccineDataEntryCubit>(
    () => VaccineDataEntryCubit(
      getIt<VaccineDataEntryRepo>(),
      getIt<AppSharedRepo>(),
    ),
  );

  getIt.registerFactory<PrescriptionViewCubit>(
    () => PrescriptionViewCubit(
      getIt<PrescriptionViewRepo>(),
      getIt<AppSharedRepo>(),
    ),
  );
  getIt.registerFactory<EmergencyComplaintsDataEntryCubit>(
    () => EmergencyComplaintsDataEntryCubit(
      getIt<EmergencyComplaintsDataEntryRepo>(),
      getIt<AppSharedRepo>(),
    ),
  );
  getIt.registerFactory<EmergencyComplaintsViewCubit>(
    () => EmergencyComplaintsViewCubit(
      getIt<EmergencyComplaintsViewRepo>(),
      getIt<AppSharedRepo>(),
    ),
  );

  getIt.registerFactory<EmergencyComplaintDataEntryDetailsCubit>(
    () => EmergencyComplaintDataEntryDetailsCubit(
      getIt<EmergencyComplaintsDataEntryRepo>(),
    ),
  );

  getIt.registerFactory<VaccineViewCubit>(
    () => VaccineViewCubit(
      getIt<VaccineViewRepo>(),
      getIt<AppSharedRepo>(),
    ),
  );
  getIt.registerFactory<MedicinesDataEntryCubit>(
    () => MedicinesDataEntryCubit(
      getIt<MedicinesDataEntryRepo>(),
      getIt<AppSharedRepo>(),
    ),
  );
  getIt.registerFactory<SurgeriesViewCubit>(
    () => SurgeriesViewCubit(
      getIt<SurgeriesViewRepo>(),
      getIt<AppSharedRepo>(),
    ),
  );
  getIt.registerFactory<MedicationSymptomsFormCubit>(
    () => MedicationSymptomsFormCubit(
      getIt<MedicinesDataEntryRepo>(),
    ),
  );

  getIt.registerFactory<MedicineViewCubit>(
    () => MedicineViewCubit(
      getIt<MedicinesViewRepo>(),
      getIt<AppSharedRepo>(),
    ),
  );
  getIt.registerFactory<MedicineScannerCubit>(
    () => MedicineScannerCubit(
      getIt<MedicinesDataEntryRepo>(),
    ),
  );
  getIt.registerFactory<DentalDataEntryCubit>(
    () => DentalDataEntryCubit(
      getIt<DentalDataEntryRepo>(),
      getIt<AppSharedRepo>(),
    ),
  );

  getIt.registerFactory<DentalViewCubit>(
    () => DentalViewCubit(
      dentalRepository: getIt<DentalRepo>(),
      sharedRepo: getIt<AppSharedRepo>(),
    ),
  );
  getIt.registerFactory<GeneticDiseasesDataEntryCubit>(
    () => GeneticDiseasesDataEntryCubit(
      getIt<GeneticDiseasesDataEntryRepo>(),
      getIt<AppSharedRepo>(),
    ),
  );

  getIt.registerFactory<CreateNewGenticDiseaseCubit>(
    () => CreateNewGenticDiseaseCubit(
      getIt<GeneticDiseasesDataEntryRepo>(),
      getIt<AppSharedRepo>(),
    ),
  );

  getIt.registerFactory<GeneticsDiseasesViewCubit>(
    () => GeneticsDiseasesViewCubit(
      geneticDiseasesViewRepo: getIt<GeneticDiseasesViewRepo>(),
      sharedRepo: getIt<AppSharedRepo>(),
    ),
  );
  getIt.registerFactory<BiometricsDataEntryCubit>(
    () => BiometricsDataEntryCubit(
      getIt<BiometricsDataEntryRepo>(),
      getIt<AppSharedRepo>(),
    ),
  );

  getIt.registerFactory<BiometricsViewCubit>(
    () => BiometricsViewCubit(
      getIt<BiometricsViewRepo>(),
      getIt<AppSharedRepo>(),
    ),
  );
  getIt.registerFactory<EyesDataEntryCubit>(
    () => EyesDataEntryCubit(
      getIt<EyesDataEntryRepo>(),
      getIt<AppSharedRepo>(),
    ),
  );
  getIt.registerFactory<GlassesDataEntryCubit>(() => GlassesDataEntryCubit(
        getIt<GlassesDataEntryRepo>(),
        getIt<AppSharedRepo>(),
      ));

  getIt.registerFactory<EyeViewCubit>(
    () => EyeViewCubit(
      getIt<EyesViewRepo>(),
      getIt<AppSharedRepo>(),
    ),
  );
  getIt.registerFactory<MedicalIllnessesDataEntryCubit>(
    () => MedicalIllnessesDataEntryCubit(
      getIt<MentalIllnessesDataEntryRepo>(),
      getIt<FcmTokenManager>(),
      getIt<AppSharedRepo>(),
    ),
  );
  getIt.registerFactory<MentalIllnessDataViewCubit>(
    () => MentalIllnessDataViewCubit(
      getIt<MentalIllnessesViewRepo>(),
      getIt<AppSharedRepo>(),
    ),
  );
  getIt.registerFactory<ChronicDiseaseDataEntryCubit>(
    () => ChronicDiseaseDataEntryCubit(
      getIt<ChronicDiseaseDataEntryRepo>(),
      getIt<AppSharedRepo>(),
    ),
  );
  getIt.registerFactory<ChronicDiseaseViewCubit>(
    () => ChronicDiseaseViewCubit(
      getIt<ChronicDiseaseViewRepo>(),
      getIt<AppSharedRepo>(),
    ),
  );
  getIt.registerFactory<AllergyDataEntryCubit>(
    () => AllergyDataEntryCubit(
      getIt<AllergyDataEntryRepo>(),
      getIt<AppSharedRepo>(),
    ),
  );
  getIt.registerFactory<AllergyViewCubit>(
    () => AllergyViewCubit(
      getIt<AllergyViewRepo>(),
      getIt<AppSharedRepo>(),
    ),
  );
  getIt.registerFactory<DoctorsListCubit>(
    () => DoctorsListCubit(getIt<OnlineDoctorRepo>()),
  );
  getIt.registerFactory<DoctorProfileCubit>(
    () => DoctorProfileCubit(getIt<OnlineDoctorRepo>()),
  );
  getIt.registerFactory<BookAppointmentCubit>(
    () => BookAppointmentCubit(getIt<OnlineDoctorRepo>()),
  );
  getIt.registerFactory<UpcomingBookingsCubit>(
    () => UpcomingBookingsCubit(getIt<OnlineDoctorRepo>()),
  );
  getIt.registerFactory<BookingsHistoryCubit>(
    () => BookingsHistoryCubit(getIt<OnlineDoctorRepo>()),
  );
  getIt.registerFactory<BookingDetailsCubit>(
    () => BookingDetailsCubit(getIt<OnlineDoctorRepo>()),
  );
  getIt.registerFactory<RescheduleAppointmentCubit>(
    () => RescheduleAppointmentCubit(getIt<OnlineDoctorRepo>()),
  );
  getIt.registerFactory<EditBookingRatingCubit>(
    () => EditBookingRatingCubit(getIt<OnlineDoctorRepo>()),
  );
  getIt.registerFactory<EditBookingCommentCubit>(
    () => EditBookingCommentCubit(getIt<OnlineDoctorRepo>()),
  );
  getIt.registerFactory<ConsultationReviewCubit>(
    () => ConsultationReviewCubit(getIt<OnlineDoctorRepo>()),
  );
  getIt.registerFactory<ExaminationCallCubit>(
    () => ExaminationCallCubit(getIt<OnlineDoctorRepo>()),
  );
  getIt.registerFactory<AppointmentRoomCubit>(
    () => AppointmentRoomCubit(getIt<OnlineDoctorRepo>()),
  );
  getIt.registerFactory<ParticipantSearchCubit>(
    () => ParticipantSearchCubit(getIt<AccessManagementRepository>()),
  );
  getIt.registerFactory<NotificationsCubit>(
    () => NotificationsCubit(getIt<NotificationsRepo>()),
  );
  getIt.registerFactory<NutrationViewCubit>(
    () => NutrationViewCubit(
      getIt<NutrationViewRepo>(),
      getIt<AppSharedRepo>(),
    ),
  );
  getIt.registerFactory<PhysicalActivatyDataEntryCubit>(
    () => PhysicalActivatyDataEntryCubit(
      getIt<PhysicalActivatyDataEntryRepo>(),
      getIt<AppSharedRepo>(),
    ),
  );
  getIt.registerFactory<PhysicalActivityViewCubit>(
    () => PhysicalActivityViewCubit(
      getIt<PhysicalActivatyViewRepo>(),
      getIt<AppSharedRepo>(),
    ),
  );
  getIt.registerFactory<EssentialInfoViewCubit>(
    () => EssentialInfoViewCubit(
      getIt<EssentialInfoViewRepo>(),
      getIt<AppSharedRepo>(),
    ),
  );

  getIt.registerFactory<EssentialDataEntryCubit>(
    () => EssentialDataEntryCubit(
      getIt<AppSharedRepo>(),
      getIt<EssentialInfoDataEntryRepo>(),
    ),
  );

  getIt.registerFactory<MedicalNotesCubit>(
    () => MedicalNotesCubit(
      getIt<MedicalNotesRepository>(),
      getIt<AppSharedRepo>(),
    ),
  );

  getIt.registerFactory<HomeCubit>(
    () => HomeCubit(
      getIt<HomeRepository>(),
      getIt<AppSharedRepo>(),
      getIt<FcmTokenManager>(),
    ),
  );
  getIt.registerFactory<AIConsultationCubit>(
    () => AIConsultationCubit(
      getIt<AppSharedRepo>(),
      getIt<MedicalReportRepo>(),
    ),
  );
  getIt.registerFactory<ContactSupportCubit>(
    () => ContactSupportCubit(
      getIt<ContactSupportRepository>(),
    ),
  );
  getIt.registerFactory<SupplementsViewCubit>(
    () => SupplementsViewCubit(
      getIt<SupplementsViewRepo>(),
      getIt<AppSharedRepo>(),
    ),
  );
  getIt.registerFactory<SupplementsDataEntryCubit>(
    () => SupplementsDataEntryCubit(
      getIt<SupplementsDataEntryRepo>(),
      getIt<AppSharedRepo>(),
    ),
  );
  getIt.registerFactory<MedicalReportGenerationCubit>(
    () => MedicalReportGenerationCubit(
      getIt<MedicalReportRepo>(),
      getIt<AppSharedRepo>(),
    ),
  );
  getIt.registerFactory<MedicinesCompatibilityCubit>(
    () => MedicinesCompatibilityCubit(
      getIt<MedicalReportRepo>(),
      getIt<AppSharedRepo>(),
    ),
  );

  //! recheck this later if there is an error due to registeration type
  getIt.registerFactory<QualityOfLifeCubit>(
    () => QualityOfLifeCubit(
      getIt<AppSharedRepo>(),
      getIt<QualityOfLifeRepo>(),
    ),
  );
  getIt.registerFactory<RiskyBehaviorsDataEntryCubit>(
    () => RiskyBehaviorsDataEntryCubit(
      getIt<AppSharedRepo>(),
      getIt<RiskBehaviorDataEntryRepo>(),
    ),
  );
  getIt.registerFactory<RiskyBehaviorsViewCubit>(
    () => RiskyBehaviorsViewCubit(
      getIt<AppSharedRepo>(),
      getIt<RiskBehaviorsDataViewRepo>(),
    ),
  );
  getIt.registerFactory<AccessManagementCubit>(
    () => AccessManagementCubit(
      getIt<AccessManagementRepository>(),
    ),
  );
  getIt.registerFactory<WhoCareAccessCubit>(
    () => WhoCareAccessCubit(
      getIt<AccessManagementRepository>(),
    ),
  );
  //! Doctor
  getIt.registerFactory<DoctorHomeCubit>(
    () => DoctorHomeCubit(
      getIt<DoctorHomeRepo>(),
    ),
  );
  getIt.registerFactory<BookingsCubit>(
    () => BookingsCubit(
      getIt<BookingsRepo>(),
    ),
  );
  getIt.registerFactory<DoctorVideoCallCubit>(
    () => DoctorVideoCallCubit(
      getIt<VideoCallRepo>(),
    ),
  );
  getIt.registerFactory<DoctorPrescriptionCubit>(
    () => DoctorPrescriptionCubit(
      getIt<DoctorPrescriptionRepo>(),
    ),
  );
  getIt.registerFactory<DoctorStatisticsCubit>(
    () => DoctorStatisticsCubit(getIt<DoctorStatisticsRepo>()),
  );
  getIt.registerFactory<AccountStatementCubit>(
    () => AccountStatementCubit(getIt<AccountStatementRepo>()),
  );
  getIt.registerFactory<ConversationsCubit>(
    () => ConversationsCubit(getIt<DoctorPatientChatRepo>()),
  );
  getIt.registerFactory<ScheduledBookingsCubit>(
    () => ScheduledBookingsCubit(getIt<ScheduledBookingsRepo>()),
  );
  getIt.registerFactory<PatientFilesCubit>(
    () => PatientFilesCubit(getIt<PatientFilesRepo>()),
  );
  getIt.registerFactory<PreviousPrescriptionsCubit>(
    () => PreviousPrescriptionsCubit(getIt<DoctorPrescriptionRepo>()),
  );
  getIt.registerFactory<PrescriptionMedicineFormCubit>(
    () => PrescriptionMedicineFormCubit(
      getIt<MedicinesDataEntryRepo>(),
    ),
  );
  getIt.registerFactory<PrescriptionXRayFormCubit>(
    () => PrescriptionXRayFormCubit(
      getIt<XRayDataEntryRepo>(),
    ),
  );
  getIt.registerFactory<PrescriptionLabTestFormCubit>(
    () => PrescriptionLabTestFormCubit(
      getIt<TestAnalysisDataEntryRepo>(),
    ),
  );
  getIt.registerFactory<DoctorBasicDataCubit>(
    () => DoctorBasicDataCubit(
      getIt<AppSharedRepo>(),
      getIt<DoctorBasicDataRepo>(),
    ),
  );
  getIt.registerFactory<BankInfoCubit>(
    () => BankInfoCubit(
      getIt<AppSharedRepo>(),
      getIt<BankInfoRepo>(),
    ),
  );
  getIt.registerFactory<CertificatesCubit>(
    () => CertificatesCubit(
      getIt<AppSharedRepo>(),
      getIt<CertificatesRepo>(),
    ),
  );
  getIt.registerFactory<MediaArticlesCubit>(
    () => MediaArticlesCubit(
      getIt<MediaArticlesRepo>(),
    ),
  );
  getIt.registerFactory<ExperienceCubit>(
    () => ExperienceCubit(
      getIt<AppSharedRepo>(),
      getIt<ExperienceRepo>(),
    ),
  );
  getIt.registerFactory<ProfessionalLicensesCubit>(
    () => ProfessionalLicensesCubit(
      getIt<AppSharedRepo>(),
      getIt<ProfessionalLicensesRepo>(),
    ),
  );
  getIt.registerFactory<ResearchAndPapersCubit>(
    () => ResearchAndPapersCubit(
      getIt<ResearchAndPapersRepo>(),
    ),
  );
  getIt.registerFactory<MembershipCubit>(
    () => MembershipCubit(
      getIt<AppSharedRepo>(),
      getIt<MembershipRepo>(),
    ),
  );
  getIt.registerFactory<AwardsCubit>(
    () => AwardsCubit(
      getIt<AppSharedRepo>(),
      getIt<AwardsRepo>(),
    ),
  );
  getIt.registerFactory<MedicalSpecialtyCubit>(
    () => MedicalSpecialtyCubit(
      getIt<AppSharedRepo>(),
      getIt<MedicalSpecialtyRepo>(),
    ),
  );
  getIt.registerFactory<ServicePricesCubit>(
    () => ServicePricesCubit(
      getIt<ServicePricesRepo>(),
    ),
  );
  getIt.registerFactory<BookingSettingsCubit>(
    () => BookingSettingsCubit(
      getIt<BookingSettingsRepo>(),
    ),
  );
  getIt.registerFactory<MonthlyExaminationTargetCubit>(
    () => MonthlyExaminationTargetCubit(
      getIt<MonthlyExaminationTargetRepo>(),
    ),
  );
}

void setupAppRepos() {
  getIt.registerLazySingleton<SignUpRepo>(
    () => SignUpRepo(
      getIt<AuthApiServices>(),
    ),
  );
  getIt.registerLazySingleton<AppSharedRepo>(
    () => AppSharedRepo(
      getIt<SharedServices>(),
    ),
  );

  getIt.registerLazySingleton<OtpRepository>(
    () => OtpRepository(
      getIt<AuthApiServices>(),
    ),
  );
  getIt.registerLazySingleton<LoginRepo>(
    () => LoginRepo(
      getIt<AuthApiServices>(),
    ),
  );
  getIt.registerLazySingleton<ForgetPasswordRepo>(
    () => ForgetPasswordRepo(
      getIt<AuthApiServices>(),
    ),
  );

  getIt.registerLazySingleton<CreateNewPasswordRepo>(
    () => CreateNewPasswordRepo(
      getIt<AuthApiServices>(),
    ),
  );
  getIt.registerLazySingleton<ChangePasswordRepo>(
    () => ChangePasswordRepo(
      getIt<AuthApiServices>(),
    ),
  );

  getIt.registerLazySingleton<XRayViewRepo>(
    () => XRayViewRepo(
      getIt<XRayApiServices>(),
    ),
  );
  getIt.registerLazySingleton<XRayDataEntryRepo>(
    () => XRayDataEntryRepo(
      getIt<XRayApiServices>(),
    ),
  );
  getIt.registerLazySingleton<TestAnalysisDataEntryRepo>(
    () => TestAnalysisDataEntryRepo(
      getIt<TestAnalysisSerices>(),
    ),
  );
  getIt.registerLazySingleton<TestAnalysisViewRepo>(
    () => TestAnalysisViewRepo(
      getIt<TestAnalysisSerices>(),
    ),
  );

  getIt.registerLazySingleton<PrescriptionDataEntryRepo>(
    () => PrescriptionDataEntryRepo(
      getIt<PrescriptionServices>(),
    ),
  );
  getIt.registerLazySingleton<VaccineDataEntryRepo>(
    () => VaccineDataEntryRepo(
      vaccineApiServices: getIt<VaccineApiServices>(),
    ),
  );

  getIt.registerLazySingleton<PrescriptionViewRepo>(
    () => PrescriptionViewRepo(
      prescriptionServices: getIt<PrescriptionServices>(),
    ),
  );
  getIt.registerLazySingleton<EmergencyComplaintsDataEntryRepo>(
    () => EmergencyComplaintsDataEntryRepo(
      getIt<EmergencyComplaintsServices>(),
    ),
  );

  getIt.registerLazySingleton<EmergencyComplaintsViewRepo>(
    () => EmergencyComplaintsViewRepo(
      getIt<EmergencyComplaintsServices>(),
    ),
  );

  getIt.registerLazySingleton<VaccineViewRepo>(
    () => VaccineViewRepo(
      getIt<VaccineApiServices>(),
    ),
  );
  getIt.registerLazySingleton<MedicinesDataEntryRepo>(
    () => MedicinesDataEntryRepo(
      getIt<MedicinesServices>(),
    ),
  );

  getIt.registerLazySingleton<SurgeriesViewRepo>(
    () => SurgeriesViewRepo(
      surgeriesService: getIt<SurgeriesService>(),
    ),
  );
  getIt.registerLazySingleton<SurgeriesDataEntryRepo>(
    () => SurgeriesDataEntryRepo(
      getIt<SurgeriesService>(),
    ),
  );

  getIt.registerLazySingleton<MedicinesViewRepo>(
    () => MedicinesViewRepo(
      getIt<MedicinesServices>(),
    ),
  );

  getIt.registerLazySingleton(
    () => CategoriesRepository(
      getIt<CategoriesServices>(),
    ),
  );
  getIt.registerLazySingleton(
    () => DentalDataEntryRepo(
      dentalService: getIt<DentalService>(),
    ),
  );

  getIt.registerLazySingleton(
    () => DentalRepo(
      dentalService: getIt<DentalService>(),
    ),
  );
  getIt.registerLazySingleton<GeneticDiseasesDataEntryRepo>(
    () => GeneticDiseasesDataEntryRepo(
      getIt<GeneticDiseasesServices>(),
    ),
  );
  getIt.registerLazySingleton<GeneticDiseasesViewRepo>(
    () => GeneticDiseasesViewRepo(
      getIt<GeneticDiseasesServices>(),
    ),
  );
  getIt.registerLazySingleton<BiometricsDataEntryRepo>(
    () => BiometricsDataEntryRepo(
      getIt<BiometricsServices>(),
    ),
  );

  getIt.registerLazySingleton<BiometricsViewRepo>(
    () => BiometricsViewRepo(
      biometricsServices: getIt<BiometricsServices>(),
    ),
  );
  getIt.registerLazySingleton<EyesDataEntryRepo>(
    () => EyesDataEntryRepo(
      eyesService: getIt<EyesModuleServices>(),
    ),
  );
  getIt.registerLazySingleton<GlassesDataEntryRepo>(
    () => GlassesDataEntryRepo(
      eyesModuleServices: getIt<EyesModuleServices>(),
    ),
  );

  getIt.registerLazySingleton<EyesViewRepo>(() => EyesViewRepo(
        eyesService: getIt<EyesModuleServices>(),
      ));
  getIt.registerLazySingleton<MentalIllnessesDataEntryRepo>(
    () => MentalIllnessesDataEntryRepo(
      illnessesServices: getIt<MentalIllnessesServices>(),
    ),
  );
  getIt.registerLazySingleton<MentalIllnessesViewRepo>(
    () => MentalIllnessesViewRepo(
      mentalIllnessesServices: getIt<MentalIllnessesServices>(),
    ),
  );
  getIt.registerLazySingleton<ChronicDiseaseDataEntryRepo>(
    () => ChronicDiseaseDataEntryRepo(
      getIt<ChronicDiseaseServices>(),
    ),
  );
  getIt.registerLazySingleton<ChronicDiseaseViewRepo>(
    () => ChronicDiseaseViewRepo(
      diseaseServices: getIt<ChronicDiseaseServices>(),
    ),
  );
  getIt.registerLazySingleton<AllergyDataEntryRepo>(
    () => AllergyDataEntryRepo(
      allergyServices: getIt<AllergyServices>(),
    ),
  );
  getIt.registerLazySingleton<AllergyViewRepo>(
    () => AllergyViewRepo(
      allergyServices: getIt<AllergyServices>(),
    ),
  );
  getIt.registerLazySingleton<OnlineDoctorRepo>(
    () => OnlineDoctorRepo(
      onlineDoctorServices: getIt<OnlineDoctorServices>(),
    ),
  );
  getIt.registerLazySingleton<NotificationsRepo>(
    () => NotificationsRepo(getIt<NotificationsServices>()),
  );
  getIt.registerLazySingleton<NutrationDataEntryRepo>(
    () => NutrationDataEntryRepo(
      getIt<NutrationServices>(),
    ),
  );
  getIt.registerLazySingleton<NutrationViewRepo>(
    () => NutrationViewRepo(
      nutrationServices: getIt<NutrationServices>(),
    ),
  );
  getIt.registerLazySingleton<PhysicalActivatyDataEntryRepo>(
    () => PhysicalActivatyDataEntryRepo(
      getIt<PhysicalActivityServices>(),
    ),
  );
  getIt.registerLazySingleton<PhysicalActivatyViewRepo>(
    () => PhysicalActivatyViewRepo(
      physicalActivityServices: getIt<PhysicalActivityServices>(),
    ),
  );

  getIt.registerLazySingleton<EssentialInfoViewRepo>(
    () => EssentialInfoViewRepo(
      essentialInfoServices: getIt<EssentialInfoServices>(),
    ),
  );
  getIt.registerLazySingleton<EssentialInfoDataEntryRepo>(
    () => EssentialInfoDataEntryRepo(
      getIt<EssentialInfoServices>(),
      getIt<SharedServices>(),
    ),
  );

  getIt.registerLazySingleton<MedicalNotesRepository>(
    () => MedicalNotesRepository(
      medicalNotesServices: getIt<MedicalNotesServices>(),
    ),
  );

  getIt.registerLazySingleton<HomeRepository>(
    () => HomeRepository(
      getIt<HomeService>(),
      getIt<AuthApiServices>(),
    ),
  );
  getIt.registerFactory<ContactSupportRepository>(
    () => ContactSupportRepository(),
  );
  getIt.registerLazySingleton<SupplementsViewRepo>(
    () => SupplementsViewRepo(
      services: getIt<SupplementsServices>(),
    ),
  );
  getIt.registerLazySingleton<SupplementsDataEntryRepo>(
    () => SupplementsDataEntryRepo(
      services: getIt<SupplementsServices>(),
    ),
  );
  getIt.registerLazySingleton<MedicalReportRepo>(
    () => MedicalReportRepo(
      getIt<MedicalReportApiServices>(),
    ),
  );
  getIt.registerLazySingleton<QualityOfLifeRepo>(
    () => QualityOfLifeRepo(
      getIt<QualityOfLifeServices>(),
    ),
  );
  getIt.registerLazySingleton<RiskBehaviorDataEntryRepo>(
    () => RiskBehaviorDataEntryRepo(
      getIt<RiskBehaviorsServices>(),
    ),
  );
  getIt.registerLazySingleton<RiskBehaviorsDataViewRepo>(
    () => RiskBehaviorsDataViewRepo(
      getIt<RiskBehaviorsServices>(),
    ),
  );
  getIt.registerLazySingleton<AccessManagementRepository>(
    () => AccessManagementRepository(
      getIt<AccessManagementService>(),
    ),
  );
  //! Doctor
  getIt.registerLazySingleton<DoctorHomeRepo>(
    () => DoctorHomeRepo(
      getIt<AuthApiServices>(),
      getIt<DoctorServices>(),
    ),
  );
  getIt.registerLazySingleton<BookingsRepo>(
    () => BookingsRepo(
      getIt<DoctorServices>(),
    ),
  );
  getIt.registerLazySingleton<VideoCallRepo>(
    () => VideoCallRepo(
      getIt<DoctorServices>(),
    ),
  );
  getIt.registerLazySingleton<PatientMedicalFileRepo>(
    () => PatientMedicalFileRepo(
      getIt<DoctorServices>(),
    ),
  );
  getIt.registerLazySingleton<DoctorStatisticsRepo>(
    () => DoctorStatisticsRepo(getIt<DoctorServices>()),
  );
  getIt.registerLazySingleton<AccountStatementRepo>(
    () => AccountStatementRepo(getIt<DoctorServices>()),
  );
  // ChatCubit بيتعمل فى AppRouter لأنه محتاج ChatViewArgs.
  getIt.registerLazySingleton<DoctorPatientChatRepo>(
    () => RemoteDoctorPatientChatRepo(
      getIt<DoctorPatientChatServices>(),
      getIt<DoctorPatientChatRealtimeClient>(),
    ),
  );
  getIt.registerLazySingleton<ScheduledBookingsRepo>(
    () => ScheduledBookingsRepo(getIt<DoctorServices>()),
  );
  getIt.registerLazySingleton<PatientFilesRepo>(
    () => PatientFilesRepo(getIt<DoctorServices>()),
  );
  getIt.registerLazySingleton<DoctorPrescriptionRepo>(
    () => DoctorPrescriptionRepo(
      getIt<DoctorServices>(),
      getIt<AppSharedRepo>(),
    ),
  );
  getIt.registerLazySingleton<DoctorBasicDataRepo>(
    () => DoctorBasicDataRepo(
      getIt<DoctorServices>(),
    ),
  );
  getIt.registerLazySingleton<BankInfoRepo>(
    () => BankInfoRepo(
      getIt<DoctorServices>(),
    ),
  );
  getIt.registerLazySingleton<CertificatesRepo>(
    () => CertificatesRepo(
      getIt<DoctorServices>(),
    ),
  );
  getIt.registerLazySingleton<MediaArticlesRepo>(
    () => MediaArticlesRepo(
      getIt<DoctorServices>(),
    ),
  );
  getIt.registerLazySingleton<ExperienceRepo>(
    () => ExperienceRepo(
      getIt<DoctorServices>(),
    ),
  );
  getIt.registerLazySingleton<ProfessionalLicensesRepo>(
    () => ProfessionalLicensesRepo(
      getIt<DoctorServices>(),
    ),
  );
  getIt.registerLazySingleton<ResearchAndPapersRepo>(
    () => ResearchAndPapersRepo(
      getIt<DoctorServices>(),
    ),
  );
  getIt.registerLazySingleton<MembershipRepo>(
    () => MembershipRepo(
      getIt<DoctorServices>(),
    ),
  );
  getIt.registerLazySingleton<AwardsRepo>(
    () => AwardsRepo(
      getIt<DoctorServices>(),
    ),
  );
  getIt.registerLazySingleton<MedicalSpecialtyRepo>(
    () => MedicalSpecialtyRepo(
      getIt<DoctorServices>(),
    ),
  );
  getIt.registerLazySingleton<ServicePricesRepo>(
    () => ServicePricesRepo(
      getIt<DoctorServices>(),
    ),
  );
  getIt.registerLazySingleton<BookingSettingsRepo>(
    () => BookingSettingsRepo(
      getIt<DoctorServices>(),
    ),
  );
  getIt.registerLazySingleton<MonthlyExaminationTargetRepo>(
    () => MonthlyExaminationTargetRepo(
      getIt<DoctorServices>(),
    ),
  );
}

void setupAppServices() {
  Dio dio = DioServices.getDio();
  getIt.registerLazySingleton<SharedServices>(
    () => SharedServices(
      dio,
    ),
  );
  getIt.registerLazySingleton<AuthApiServices>(() => AuthApiServices(dio));
  getIt.registerLazySingleton<ImagePicker>(
    () => ImagePicker(),
  );
  getIt.registerLazySingleton<AudioPlayer>(() => AudioPlayer());

  getIt.registerLazySingleton<ImagePickerService>(
    () => ImagePickerService(),
  );

  getIt.registerLazySingleton<XRayApiServices>(
    () => XRayApiServices(dio),
  );
  getIt.registerLazySingleton<TestAnalysisSerices>(
    () => TestAnalysisSerices(dio),
  );

  getIt.registerLazySingleton<PrescriptionServices>(
    () => PrescriptionServices(dio),
  );
  getIt.registerLazySingleton<VaccineApiServices>(
    () => VaccineApiServices(dio),
  );
  getIt.registerLazySingleton<EmergencyComplaintsServices>(
    () => EmergencyComplaintsServices(dio),
  );
  getIt.registerLazySingleton<MedicinesServices>(
    () => MedicinesServices(dio),
  );
  getIt.registerLazySingleton<SurgeriesService>(
    () => SurgeriesService(dio),
  );
  getIt.registerLazySingleton<CategoriesServices>(
    () => CategoriesServices(dio),
  );
  getIt.registerLazySingleton<DentalService>(
    () => DentalService(dio),
  );
  getIt.registerLazySingleton<GeneticDiseasesServices>(
    () => GeneticDiseasesServices(dio),
  );
  getIt.registerLazySingleton<BiometricsServices>(
    () => BiometricsServices(dio),
  );

  getIt.registerLazySingleton<EyesModuleServices>(
    () => EyesModuleServices(dio),
  );
  getIt.registerLazySingleton<MentalIllnessesServices>(
    () => MentalIllnessesServices(dio),
  );
  getIt.registerLazySingleton<ChronicDiseaseServices>(
    () => ChronicDiseaseServices(dio),
  );
  getIt.registerLazySingleton<PushNotificationsService>(
    () => PushNotificationsService(),
  );
  getIt.registerLazySingleton<FcmTokenManager>(
    () => FcmTokenManager(getIt<AuthApiServices>()),
  );
  getIt.registerLazySingleton<AllergyServices>(
    () => AllergyServices(
      dio,
    ),
  );
  getIt.registerLazySingleton<DoctorServices>(
    () => DoctorServices(dio),
  );
  getIt.registerLazySingleton<DoctorPatientChatServices>(
    () => DoctorPatientChatServices(dio),
  );
  // اتصال واحد بالـ hub للتطبيق كله.
  getIt.registerLazySingleton<DoctorPatientChatRealtimeClient>(
    () => DoctorPatientChatRealtimeClient(),
  );
  getIt.registerLazySingleton<OnlineDoctorServices>(
    () => OnlineDoctorServices(
      dio,
    ),
  );
  getIt.registerLazySingleton<NotificationsServices>(
    () => NotificationsServices(dio),
  );
  getIt.registerLazySingleton<NutrationServices>(
    () => NutrationServices(
      dio,
    ),
  );
  getIt.registerLazySingleton<PhysicalActivityServices>(
    () => PhysicalActivityServices(
      dio,
    ),
  );

  getIt.registerLazySingleton<EssentialInfoServices>(
    () => EssentialInfoServices(
      dio,
    ),
  );

  getIt.registerLazySingleton<HomeService>(
    () => HomeService(dio),
  );
  getIt.registerLazySingleton<MedicalNotesServices>(
    () => MedicalNotesServices(dio),
  );
  getIt.registerLazySingleton<SupplementsServices>(
    () => SupplementsServices(dio),
  );
  getIt.registerLazySingleton<MedicalReportApiServices>(
    () => MedicalReportApiServices(dio),
  );
  getIt.registerLazySingleton<QualityOfLifeServices>(
    () => QualityOfLifeServices(dio),
  );
  getIt.registerLazySingleton<RiskBehaviorsServices>(
    () => RiskBehaviorsServices(dio),
  );
  getIt.registerLazySingleton<AccessManagementService>(
    () => AccessManagementService(dio),
  );
}
