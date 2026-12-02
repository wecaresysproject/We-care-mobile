import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:we_care/core/di/dependency_injection.dart';
import 'package:we_care/features/doctor_patient_chat/data/repos/doctor_patient_chat_repo.dart';

/// إجمالى رسائل الشات غير المقروءة — الـ badge اللى على أيقونة الرسائل فى
/// هوم المريض وعلى "رسائل المرضى" فى هوم الطبيب.
///
/// [start] بيفتح اتصال الـ hub ويسمع لـ `UnreadCountChanged`، فالعدد بيتحدث
/// لحظيًا طول ما التطبيق مفتوح. [stop] بيتنادى عند تسجيل الخروج.
class ChatUnreadCounter {
  ChatUnreadCounter._();

  static final ValueNotifier<int> count = ValueNotifier<int>(0);

  static StreamSubscription<int>? _countSubscription;
  static StreamSubscription<void>? _reconnectSubscription;

  static DoctorPatientChatRepo get _repo => getIt<DoctorPatientChatRepo>();

  static Future<void> start() async {
    _countSubscription ??=
        _repo.unreadCountChanges.listen((total) => count.value = total);
    // الـ hub مش بيعيد الأحداث اللى فاتت وقت ما الاتصال كان واقع.
    _reconnectSubscription ??= _repo.realtimeReconnected.listen((_) {
      refresh();
    });
    unawaited(_repo.connectRealtime());
    await refresh();
  }

  static Future<void> refresh() async {
    final result = await _repo.getUnreadCount();
    result.when(
      success: (total) => count.value = total,
      // الـ badge بيفضل على آخر عدد معروف لو الطلب فشل.
      failure: (_) {},
    );
  }

  static Future<void> stop() async {
    await _countSubscription?.cancel();
    await _reconnectSubscription?.cancel();
    _countSubscription = null;
    _reconnectSubscription = null;
    count.value = 0;
    await _repo.disconnectRealtime();
  }
}
