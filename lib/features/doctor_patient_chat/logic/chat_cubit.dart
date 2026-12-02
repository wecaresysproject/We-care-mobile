import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:we_care/core/global/Helpers/app_enums.dart';
import 'package:we_care/core/global/Helpers/functions.dart';
import 'package:we_care/features/doctor_patient_chat/data/models/chat_models.dart';
import 'package:we_care/features/doctor_patient_chat/data/repos/doctor_patient_chat_repo.dart';
import 'package:we_care/features/doctor_patient_chat/logic/chat_unread_counter.dart';

/// اللى شاشة الشات محتاجاه عشان تفتح.
class ChatViewArgs {
  const ChatViewArgs({
    required this.peer,
    this.conversationId,
    this.doctorId,
  }) : assert(conversationId != null || doctorId != null);

  /// من صف فى قايمة المحادثات.
  ChatViewArgs.conversation(ChatConversationModel conversation)
      : peer = conversation.peer,
        conversationId = conversation.conversationId,
        doctorId = null;

  /// من كارت حجز فى "السجل السابق" — المحادثة بتتفتح أو تتعمل (§2).
  const ChatViewArgs.withDoctor({
    required String this.doctorId,
    required this.peer,
  }) : conversationId = null;

  /// بيانات الهيدر — بتظهر فورًا قبل ما السيرفر يرد.
  final ChatPeerModel peer;
  final String? conversationId;
  final String? doctorId;
}

/// شاشة الشات: التاريخ بالصفحات لورا، والإرسال بيظهر فورًا كنسخة مؤقتة
/// وبيتبدل بالرسالة المتخزنة بمطابقة `clientMessageId`. الإرسال الفاشل
/// بيفضل على الشاشة بزرار إعادة بنفس الـ `clientMessageId`.
class ChatCubit extends Cubit<ChatState> with SafeEmitMixin {
  ChatCubit(this._repo, ChatViewArgs args)
      : _doctorId = args.doctorId,
        super(ChatState(peer: args.peer, conversationId: args.conversationId));

  final DoctorPatientChatRepo _repo;
  final String? _doctorId;
  final List<StreamSubscription> _subscriptions = [];

  static const _pageSize = 30;

  Future<void> init() async {
    _subscriptions
      ..add(_repo.incomingMessages.listen(_onIncomingMessage))
      ..add(_repo.messagesRead.listen(_onMessagesRead))
      ..add(_repo.realtimeReconnected.listen((_) => _refreshNewest()));
    unawaited(_repo.connectRealtime());
    await load();
  }

  /// بيفتح المحادثة لو لسه ملهاش رقم، وبعدين يجيب أحدث صفحة.
  Future<void> load() async {
    safeEmit(state.copyWith(status: RequestStatus.loading));

    if (state.conversationId == null) {
      final opened = await _repo.openConversation(_doctorId!);
      final failed = opened.when(
        success: (conversation) {
          safeEmit(
            state.copyWith(
              conversationId: conversation.conversationId,
              // السيرفر هو المرجع للاسم والصورة لو رجعهم.
              peer: conversation.peer.name.isEmpty ? null : conversation.peer,
            ),
          );
          return false;
        },
        failure: (error) {
          safeEmit(
            state.copyWith(
              status: RequestStatus.failure,
              message: error.errors.firstOrNull,
            ),
          );
          return true;
        },
      );
      if (failed) return;
    }

    final result = await _repo.getMessages(
      conversationId: state.conversationId!,
      limit: _pageSize,
    );
    result.when(
      success: (page) {
        safeEmit(
          state.copyWith(
            status: RequestStatus.success,
            messages: page.messages,
            hasMore: page.hasMore,
          ),
        );
        _markAsRead(refreshBadge: true);
      },
      failure: (error) => safeEmit(
        state.copyWith(
          status: RequestStatus.failure,
          message: error.errors.firstOrNull,
        ),
      ),
    );
  }

  /// الصفحة الأقدم لما المستخدم يوصل لأول الشات.
  Future<void> loadOlder() async {
    if (!state.hasMore || state.isLoadingOlder) return;
    final oldest = state.messages.where((m) => !m.isPending).firstOrNull;
    if (oldest == null) return;
    safeEmit(state.copyWith(isLoadingOlder: true));
    final result = await _repo.getMessages(
      conversationId: state.conversationId!,
      before: oldest.id,
      limit: _pageSize,
    );
    result.when(
      success: (page) {
        final known = state.messages.map((m) => m.id).toSet();
        safeEmit(
          state.copyWith(
            messages: [
              ...page.messages.where((m) => !known.contains(m.id)),
              ...state.messages,
            ],
            hasMore: page.hasMore,
            isLoadingOlder: false,
          ),
        );
      },
      failure: (_) => safeEmit(state.copyWith(isLoadingOlder: false)),
    );
  }

  Future<void> send(String text) async {
    final trimmed = text.trim();
    final conversationId = state.conversationId;
    if (trimmed.isEmpty || conversationId == null) return;
    final pending = ChatMessageModel.pending(
      clientMessageId: _repo.newClientMessageId(),
      conversationId: conversationId,
      text: trimmed,
    );
    safeEmit(state.copyWith(messages: [...state.messages, pending]));
    await _dispatch(pending);
  }

  /// إعادة رسالة فشلت بنفس الـ `clientMessageId` — السيرفر مش هيكررها.
  Future<void> retry(ChatMessageModel failed) async {
    _replaceLocal(failed.id, failed.copyWith(isFailed: false, isPending: true));
    await _dispatch(failed);
  }

  Future<void> _dispatch(ChatMessageModel pending) async {
    final result = await _repo.sendMessage(
      conversationId: pending.conversationId,
      clientMessageId: pending.clientMessageId!,
      text: pending.text,
    );
    result.when(
      success: _mergeStored,
      failure: (_) => _replaceLocal(
        pending.id,
        pending.copyWith(isPending: false, isFailed: true),
      ),
    );
  }

  /// رسالة متخزنة جت من REST أو من الـ hub — بتبدل نسختها المؤقتة لو
  /// موجودة، ومش بتتكرر لو كانت وصلت قبل كده.
  void _mergeStored(ChatMessageModel stored) {
    final messages = [...state.messages];
    if (messages.any((m) => m.id == stored.id)) return;
    final pendingIndex = stored.clientMessageId == null
        ? -1
        : messages.indexWhere(
            (m) => m.isMine && m.clientMessageId == stored.clientMessageId,
          );
    if (pendingIndex >= 0) {
      final local = messages[pendingIndex];
      messages[pendingIndex] =
          stored.copyWith(isRead: stored.isRead || local.isRead);
    } else {
      messages.add(stored);
    }
    safeEmit(state.copyWith(messages: messages));
  }

  void _onIncomingMessage(ChatMessageModel message) {
    if (message.conversationId != state.conversationId) return;
    _mergeStored(message);
    if (!message.isMine) _markAsRead();
  }

  /// الطرف التانى قرا — كل رسايلى المتخزنة لحد [ChatMessagesReadEvent.readAt]
  /// بقت ✓✓.
  void _onMessagesRead(ChatMessagesReadEvent event) {
    if (event.conversationId != state.conversationId) return;
    final messages = [
      for (final m in state.messages)
        m.isMine && !m.isPending && !m.isFailed && !m.isRead &&
                !m.createdAt.isAfter(event.readAt)
            ? m.copyWith(isRead: true)
            : m,
    ];
    safeEmit(state.copyWith(messages: messages));
  }

  /// بعد ما الاتصال يرجع — الـ hub مش بيعيد اللى فات.
  Future<void> _refreshNewest() async {
    final conversationId = state.conversationId;
    if (conversationId == null || state.status != RequestStatus.success) {
      return;
    }
    final result = await _repo.getMessages(
      conversationId: conversationId,
      limit: _pageSize,
    );
    result.when(
      success: (page) {
        for (final message in page.messages) {
          _mergeStored(message);
        }
        _markAsRead();
      },
      failure: (_) {},
    );
  }

  Future<void> _markAsRead({bool refreshBadge = false}) async {
    final conversationId = state.conversationId;
    if (conversationId == null) return;
    final result = await _repo.markAsRead(conversationId);
    // لو الـ hub واقع `UnreadCountChanged` مش هيوصل — نحدث بنفسنا مرة.
    final succeeded = result.when(success: (_) => true, failure: (_) => false);
    if (refreshBadge && succeeded) unawaited(ChatUnreadCounter.refresh());
  }

  void _replaceLocal(String id, ChatMessageModel replacement) {
    safeEmit(
      state.copyWith(
        messages: [
          for (final m in state.messages) m.id == id ? replacement : m,
        ],
      ),
    );
  }

  @override
  Future<void> close() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    return super.close();
  }
}

class ChatState extends Equatable {
  const ChatState({
    required this.peer,
    this.conversationId,
    this.status = RequestStatus.initial,
    this.messages = const [],
    this.hasMore = false,
    this.isLoadingOlder = false,
    this.message,
  });

  final ChatPeerModel peer;
  final String? conversationId;
  final RequestStatus status;

  /// الأقدم الأول.
  final List<ChatMessageModel> messages;
  final bool hasMore;
  final bool isLoadingOlder;
  final String? message;

  ChatState copyWith({
    ChatPeerModel? peer,
    String? conversationId,
    RequestStatus? status,
    List<ChatMessageModel>? messages,
    bool? hasMore,
    bool? isLoadingOlder,
    String? message,
  }) {
    return ChatState(
      peer: peer ?? this.peer,
      conversationId: conversationId ?? this.conversationId,
      status: status ?? this.status,
      messages: messages ?? this.messages,
      hasMore: hasMore ?? this.hasMore,
      isLoadingOlder: isLoadingOlder ?? this.isLoadingOlder,
      message: message ?? this.message,
    );
  }

  @override
  List<Object?> get props =>
      [peer, conversationId, status, messages, hasMore, isLoadingOlder, message];
}
