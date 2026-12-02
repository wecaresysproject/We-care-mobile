import 'package:uuid/uuid.dart';
import 'package:we_care/core/networking/api_error_handler.dart';
import 'package:we_care/core/networking/api_error_model.dart';
import 'package:we_care/core/networking/api_result.dart';
import 'package:we_care/features/doctor_patient_chat/data/models/chat_models.dart';
import 'package:we_care/features/doctor_patient_chat/data/realtime/doctor_patient_chat_realtime_client.dart';
import 'package:we_care/features/doctor_patient_chat/doctor_patient_chat_api_constants.dart';
import 'package:we_care/features/doctor_patient_chat/doctor_patient_chat_services.dart';

/// حدود الشات اللى الـ cubits بتتعامل معاها — مش بتلمس الـ services ولا
/// الـ hub مباشرة. التنفيذ الوحيد [RemoteDoctorPatientChatRepo].
abstract class DoctorPatientChatRepo {
  // ---------------- Realtime ----------------

  /// رسائل جديدة فى أى محادثة (منى أو من الطرف التانى).
  Stream<ChatMessageModel> get incomingMessages;

  /// صف محادثة اتغير (آخر رسالة أو عدد غير المقروء).
  Stream<ChatConversationModel> get conversationUpdates;

  /// الطرف التانى قرا رسايلى.
  Stream<ChatMessagesReadEvent> get messagesRead;

  /// إجمالى غير المقروء اتغير.
  Stream<int> get unreadCountChanges;

  /// الاتصال رجع بعد ما وقع — اعمل refetch.
  Stream<void> get realtimeReconnected;

  /// مبيرميش exception أبدًا — لو فشل الشات بيكمل على REST.
  Future<void> connectRealtime();
  Future<void> disconnectRealtime();

  // ---------------- REST ----------------

  Future<ApiResult<ChatConversationsPage>> getConversations({
    String? search,
    int page = 1,
    int limit = 20,
  });

  /// للمريض بس — [doctorId] رقم الطبيب.
  Future<ApiResult<ChatConversationModel>> openConversation(String doctorId);

  /// [before] رقم أقدم رسالة معايا — `null` يجيب أحدث صفحة.
  Future<ApiResult<ChatMessagesPage>> getMessages({
    required String conversationId,
    String? before,
    int limit = 30,
  });

  /// [clientMessageId] لازم يكون نفس رقم النسخة المؤقتة، ونفسه فى إعادة
  /// المحاولة عشان السيرفر ميكررش الرسالة.
  Future<ApiResult<ChatMessageModel>> sendMessage({
    required String conversationId,
    required String clientMessageId,
    required String text,
  });

  Future<ApiResult<bool>> markAsRead(String conversationId);

  Future<ApiResult<int>> getUnreadCount();

  String newClientMessageId() => const Uuid().v4();
}

class RemoteDoctorPatientChatRepo extends DoctorPatientChatRepo {
  RemoteDoctorPatientChatRepo(this._services, this._realtime);

  final DoctorPatientChatServices _services;
  final DoctorPatientChatRealtimeClient _realtime;

  // ---------------- Realtime ----------------

  Stream<T> _eventsOf<T>(
    String name,
    T Function(Map<String, dynamic>) parse,
  ) =>
      _realtime.events
          .where((event) => event.name == name)
          .map((event) {
            try {
              return parse(event.payload);
            } catch (_) {
              // payload غلط بيتساب — REST هو المرجع.
              return null;
            }
          })
          .where((value) => value != null)
          .cast<T>();

  @override
  Stream<ChatMessageModel> get incomingMessages => _eventsOf(
        DoctorPatientChatApiConstants.messageCreatedEvent,
        ChatMessageModel.fromJson,
      );

  @override
  Stream<ChatConversationModel> get conversationUpdates => _eventsOf(
        DoctorPatientChatApiConstants.conversationUpdatedEvent,
        ChatConversationModel.fromJson,
      );

  @override
  Stream<ChatMessagesReadEvent> get messagesRead => _eventsOf(
        DoctorPatientChatApiConstants.messagesReadEvent,
        ChatMessagesReadEvent.fromJson,
      );

  @override
  Stream<int> get unreadCountChanges => _eventsOf(
        DoctorPatientChatApiConstants.unreadCountChangedEvent,
        (json) => (json['totalUnreadCount'] as num).toInt(),
      );

  @override
  Stream<void> get realtimeReconnected => _realtime.reconnected;

  @override
  Future<void> connectRealtime() => _realtime.connect();

  @override
  Future<void> disconnectRealtime() => _realtime.disconnect();

  // ---------------- REST ----------------

  @override
  Future<ApiResult<ChatConversationsPage>> getConversations({
    String? search,
    int page = 1,
    int limit = 20,
  }) =>
      _guard(() async {
        final response = await _services.getConversations(search, page, limit);
        return ChatConversationsPage.fromJson(_data(response));
      });

  @override
  Future<ApiResult<ChatConversationModel>> openConversation(String doctorId) =>
      _guard(() async {
        final response =
            await _services.openConversation({"participantId": doctorId});
        return ChatConversationModel.fromJson(_data(response));
      });

  @override
  Future<ApiResult<ChatMessagesPage>> getMessages({
    required String conversationId,
    String? before,
    int limit = 30,
  }) =>
      _guard(() async {
        final response =
            await _services.getMessages(conversationId, before, limit);
        return ChatMessagesPage.fromJson(_data(response));
      });

  @override
  Future<ApiResult<ChatMessageModel>> sendMessage({
    required String conversationId,
    required String clientMessageId,
    required String text,
  }) =>
      _guard(() async {
        final response = await _services.sendMessage(conversationId, {
          "clientMessageId": clientMessageId,
          "text": text,
        });
        return ChatMessageModel.fromJson(_data(response));
      });

  @override
  Future<ApiResult<bool>> markAsRead(String conversationId) => _guard(() async {
        await _services.markConversationRead(conversationId);
        return true;
      });

  @override
  Future<ApiResult<int>> getUnreadCount() => _guard(() async {
        final response = await _services.getUnreadCount();
        return (_data(response)['totalUnreadCount'] as num?)?.toInt() ?? 0;
      });

  /// `data` من الـ envelope — 2xx من غير `data` يبقى مخالفة للعقد.
  static Map<String, dynamic> _data(dynamic response) {
    final data = response is Map ? response['data'] : null;
    if (data is Map<String, dynamic>) return data;
    throw const FormatException("Missing data in chat response");
  }

  static Future<ApiResult<T>> _guard<T>(Future<T> Function() body) async {
    try {
      return ApiResult.success(await body());
    } on FormatException {
      return ApiResult.failure(
        ApiErrorModel(errors: ["حدث خطأ غير متوقع، حاول مرة أخرى"]),
      );
    } catch (error) {
      return ApiResult.failure(ApiErrorHandler.handle(error));
    }
  }
}
