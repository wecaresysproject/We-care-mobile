import 'dart:async';

import 'package:signalr_netcore/signalr_client.dart';
import 'package:we_care/core/Database/cach_helper.dart';
import 'package:we_care/core/global/Helpers/app_logger.dart';
import 'package:we_care/core/networking/auth_api_constants.dart';
import 'package:we_care/features/doctor_patient_chat/doctor_patient_chat_api_constants.dart';

/// اتصال SignalR بـ hub الشات — الملف الوحيد اللى بيستورد `signalr_netcore`.
///
/// بيستقبل 4 أحداث من السيرفر وبيعيد نشرها كـ streams. الموبايل عمره ما
/// بيبعت حاجة على الـ hub — الإرسال بيروح على REST (§4). الـ hub مجرد
/// تسريع: لو الاتصال فشل الشات بيكمل شغال على REST.
class DoctorPatientChatRealtimeClient {
  /// المهلة بتاعة طلب الـ negotiate — الافتراضى (2 ثانية) قليل على شبكة حقيقية.
  static const int _negotiateTimeoutMs = 30000;
  static const int _maxConnectRetries = 3;

  static const List<String> _events = [
    DoctorPatientChatApiConstants.messageCreatedEvent,
    DoctorPatientChatApiConstants.conversationUpdatedEvent,
    DoctorPatientChatApiConstants.messagesReadEvent,
    DoctorPatientChatApiConstants.unreadCountChangedEvent,
  ];

  HubConnection? _connection;

  /// بيمنع اتصالين فى نفس الوقت (مثلًا الهوم وشاشة الشات فاتحين مع بعض) —
  /// وإلا كل حدث هيوصل مرتين.
  Future<void>? _connecting;
  int _connectRetries = 0;
  Timer? _retryTimer;

  final _eventsController = StreamController<ChatHubEvent>.broadcast();
  final _reconnectedController = StreamController<void>.broadcast();

  /// كل الأحداث، كل واحد باسمه والـ payload بتاعه كـ JSON.
  Stream<ChatHubEvent> get events => _eventsController.stream;

  /// بيتبعت بعد ما الاتصال يرجع — الـ hub مش بيعيد الأحداث اللى فاتت،
  /// فاللى سامع لازم يعيد تحميل بياناته.
  Stream<void> get reconnected => _reconnectedController.stream;

  bool get isConnected => _connection?.state == HubConnectionState.Connected;

  Future<void> connect() {
    if (isConnected) return Future<void>.value();
    return _connecting ??= _connect().whenComplete(() => _connecting = null);
  }

  Future<void> _connect() async {
    final String token =
        await CacheHelper.getSecuredString(AuthApiConstants.userTokenKey);
    if (token.isEmpty) {
      AppLogger.warning('ChatRealtime: no auth token — staying REST-only.');
      return;
    }

    try {
      final connection = HubConnectionBuilder()
          .withUrl(
            DoctorPatientChatApiConstants.hubUrl,
            options: HttpConnectionOptions(
              requestTimeout: _negotiateTimeoutMs,
              // الطريقة القياسية لـ SignalR: التوكن فى `access_token` لأن
              // طلب الـ WebSocket upgrade مينفعش يشيل headers. بيتقرى من
              // جديد مع كل اتصال/إعادة اتصال.
              accessTokenFactory: () async {
                final String fresh = await CacheHelper.getSecuredString(
                  AuthApiConstants.userTokenKey,
                );
                return fresh;
              },
            ),
          )
          .withAutomaticReconnect()
          .build();

      for (final event in _events) {
        connection.on(event, (arguments) => _emit(event, arguments));
      }
      connection.onreconnected(({String? connectionId}) {
        AppLogger.info('ChatRealtime: reconnected.');
        if (!_reconnectedController.isClosed) _reconnectedController.add(null);
      });
      connection.onclose(({Exception? error}) {
        AppLogger.info('ChatRealtime: closed ($error).');
      });

      await connection.start();
      _connection = connection;
      _connectRetries = 0;
      _retryTimer?.cancel();
      AppLogger.info('ChatRealtime: connected.');
    } catch (e) {
      AppLogger.error('ChatRealtime: connect failed: $e');
      _connection = null;
      _scheduleRetry();
    }
  }

  /// `withAutomaticReconnect` بيغطى اتصال وقع بعد ما اشتغل بس، مش أول
  /// اتصال فشل — فبنعيد المحاولة هنا بـ 2/4/8 ثوانى وبعدين نقف.
  void _scheduleRetry() {
    if (_connectRetries >= _maxConnectRetries) return;
    _connectRetries++;
    _retryTimer?.cancel();
    _retryTimer = Timer(Duration(seconds: 1 << _connectRetries), connect);
  }

  /// كل حدث عليه argument واحد: الموديل كـ JSON. أى payload غلط بيتساب
  /// بدل ما يوقع التطبيق — REST هو المرجع.
  void _emit(String event, List<Object?>? arguments) {
    if (_eventsController.isClosed) return;
    final payload = arguments?.isNotEmpty == true ? arguments!.first : null;
    if (payload is! Map) {
      AppLogger.error('ChatRealtime: $event payload was not an object.');
      return;
    }
    _eventsController.add(
      ChatHubEvent(event, Map<String, dynamic>.from(payload)),
    );
  }

  /// بيتنادى عند تسجيل الخروج — الاتصال مينفعش يعيش بعد التوكن اللى فتحه.
  Future<void> disconnect() async {
    _retryTimer?.cancel();
    _retryTimer = null;
    _connectRetries = 0;
    final connection = _connection;
    _connection = null;
    if (connection == null) return;
    try {
      for (final event in _events) {
        connection.off(event);
      }
      await connection.stop();
    } catch (e) {
      AppLogger.info('ChatRealtime: disconnect failed: $e');
    }
  }
}

class ChatHubEvent {
  const ChatHubEvent(this.name, this.payload);

  final String name;
  final Map<String, dynamic> payload;
}
