import 'package:flutter/material.dart';
import 'package:we_care/core/global/Helpers/extensions.dart';
import 'package:we_care/core/networking/models/care_context_manager_model.dart';
import 'package:we_care/core/routing/routes.dart';
import 'package:we_care/features/doctor_patient_chat/data/models/chat_models.dart';
import 'package:we_care/features/doctor_patient_chat/logic/chat_cubit.dart';
import 'package:we_care/features/online_doctor/data/models/booking_model.dart';

/// الشات بيخص صاحب الحساب بس — مش متاح وانت بتتابع ملف مريض تانى.
bool _blockedInCareMode(BuildContext context) {
  if (!CareContextManager.isCareModeActive) return false;
  context.showSnackBar(
    message: "انت غير مسموح لك بالدخول علي هذه الجزئية الآن",
    backgroundColor: Colors.red,
    context: context,
  );
  return true;
}

/// "المحادثات".
Future<void> openChatConversations(BuildContext context) async {
  if (_blockedInCareMode(context)) return;
  await Navigator.of(context, rootNavigator: true)
      .pushNamed(Routes.doctorPatientConversationsView);
}

/// "تواصل مع الطبيب عبر الرسائل" من كارت حجز — المحادثة بتتفتح أو تتعمل
/// جوه الشاشة، والهيدر بيظهر فورًا ببيانات الطبيب اللى فى الكارت.
Future<void> openChatWithDoctor(
  BuildContext context,
  BookingDoctorInfo doctor,
) async {
  if (_blockedInCareMode(context)) return;
  await Navigator.of(context, rootNavigator: true).pushNamed(
    Routes.doctorPatientChatView,
    arguments: ChatViewArgs.withDoctor(
      doctorId: doctor.id,
      peer: ChatPeerModel(
        id: doctor.id,
        type: ChatPeerType.doctor,
        name: doctor.name,
        profileImage: doctor.imageUrl.isEmpty ? null : doctor.imageUrl,
        specialty: doctor.specialization.isEmpty ? null : doctor.specialization,
      ),
    ),
  );
}
