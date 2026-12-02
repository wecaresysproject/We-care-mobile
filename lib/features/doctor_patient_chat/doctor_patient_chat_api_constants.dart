/// شات الطبيب ⇄ المريض — العقد كامل فى
/// `docs/doctor_patient_chat_backend.md`.
class DoctorPatientChatApiConstants {
  DoctorPatientChatApiConstants._();

  static const baseUrl = "http://147.93.57.70/api";

  /// الـ hub بتاع الشات — منفصل عن hub الدعم الفنى (`/hubs/chat`).
  /// `http` مش `ws`: SignalR بيبدأ بـ negotiate عادى وبعدين يعمل upgrade.
  static const hubUrl = "http://147.93.57.70/hubs/doctor-patient-chat";

  /// §1 قايمة المحادثات (`GET`) و§2 فتح/إنشاء محادثة (`POST`).
  static const conversations = "/DoctorPatientChat/conversations";

  /// §3 تاريخ الرسائل (`GET`) و§4 إرسال رسالة (`POST`).
  static const conversationMessages =
      "/DoctorPatientChat/conversations/{id}/messages";

  /// §5 تعليم رسائل الطرف التانى كمقروءة.
  static const markConversationRead =
      "/DoctorPatientChat/conversations/{id}/read";

  /// §6 إجمالى الرسائل غير المقروءة.
  static const unreadCount = "/DoctorPatientChat/unread-count";

  /// أحداث الـ hub (server → client).
  static const messageCreatedEvent = "MessageCreated";
  static const conversationUpdatedEvent = "ConversationUpdated";
  static const messagesReadEvent = "MessagesRead";
  static const unreadCountChangedEvent = "UnreadCountChanged";

  /// أقصى طول للرسالة — نفس حد السيرفر.
  static const maxMessageLength = 2000;
}
