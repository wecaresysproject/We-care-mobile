import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:we_care/core/global/Helpers/app_enums.dart';
import 'package:we_care/core/global/Helpers/debouncer.dart';
import 'package:we_care/core/global/Helpers/functions.dart';
import 'package:we_care/features/doctor_patient_chat/data/models/chat_models.dart';
import 'package:we_care/features/doctor_patient_chat/data/repos/doctor_patient_chat_repo.dart';

/// "المحادثات" — نفس الشاشة للمريض (الأطباء اللى راسلهم) وللطبيب (المرضى
/// اللى راسلوه)، والسيرفر بيفرق من التوكن. البحث بالاسم على السيرفر بعد ما
/// الكتابة تقف، و`ConversationUpdated` بيطلع الصف لفوق ويحدث الـ badge.
class ConversationsCubit extends Cubit<ConversationsState> with SafeEmitMixin {
  ConversationsCubit(this._repo) : super(const ConversationsState());

  final DoctorPatientChatRepo _repo;
  final _searchDebouncer = Debouncer(milliseconds: 500);
  final List<StreamSubscription> _subscriptions = [];

  static const _pageSize = 20;

  Future<void> init() async {
    _subscriptions
      ..add(_repo.conversationUpdates.listen(_onConversationUpdated))
      ..add(_repo.realtimeReconnected.listen((_) => load()));
    unawaited(_repo.connectRealtime());
    await load();
  }

  Future<void> load() async {
    final query = state.query;
    safeEmit(
      state.status == RequestStatus.success
          ? state.copyWith(isSearching: true)
          : state.copyWith(status: RequestStatus.loading),
    );
    final result = await _repo.getConversations(
      search: query.isEmpty ? null : query,
      page: 1,
      limit: _pageSize,
    );
    // بحث أحدث بدأ والطلب ده لسه راجع — يتساب.
    if (query != state.query) return;
    result.when(
      success: (page) => safeEmit(
        state.copyWith(
          status: RequestStatus.success,
          items: page.items,
          page: page.page,
          hasMore: page.hasMore,
          isSearching: false,
        ),
      ),
      failure: (error) => safeEmit(
        state.copyWith(
          status: RequestStatus.failure,
          message: error.errors.firstOrNull,
          isSearching: false,
        ),
      ),
    );
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state.isLoadingMore) return;
    final query = state.query;
    safeEmit(state.copyWith(isLoadingMore: true));
    final result = await _repo.getConversations(
      search: query.isEmpty ? null : query,
      page: state.page + 1,
      limit: _pageSize,
    );
    if (query != state.query) return;
    result.when(
      success: (page) {
        final known = state.items.map((c) => c.conversationId).toSet();
        safeEmit(
          state.copyWith(
            items: [
              ...state.items,
              ...page.items.where((c) => !known.contains(c.conversationId)),
            ],
            page: page.page,
            hasMore: page.hasMore,
            isLoadingMore: false,
          ),
        );
      },
      failure: (_) => safeEmit(state.copyWith(isLoadingMore: false)),
    );
  }

  /// بيتنادى مع كل حرف — الطلب بيطلع لما الكتابة تقف.
  void search(String query) {
    final trimmed = query.trim();
    if (trimmed == state.query) return;
    safeEmit(state.copyWith(query: trimmed));
    _searchDebouncer(load);
  }

  /// الصف المحدث بيطلع أول القايمة. لو فيه بحث شغال والاسم مش مطابق
  /// بيتحدث مكانه بس لو كان ظاهر أصلًا.
  void _onConversationUpdated(ChatConversationModel updated) {
    if (state.status != RequestStatus.success) return;
    final items = [...state.items];
    final index =
        items.indexWhere((c) => c.conversationId == updated.conversationId);
    final matchesQuery =
        state.query.isEmpty || updated.peer.name.contains(state.query);
    if (index >= 0) items.removeAt(index);
    if (index < 0 && !matchesQuery) return;
    // محادثة لسه ملهاش رسائل مبتظهرش فى القايمة.
    if (updated.lastMessageAt == null) return;
    items.insert(0, updated);
    safeEmit(state.copyWith(items: items));
  }

  @override
  Future<void> close() async {
    _searchDebouncer.reset();
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    return super.close();
  }
}

class ConversationsState extends Equatable {
  const ConversationsState({
    this.status = RequestStatus.initial,
    this.items = const [],
    this.query = '',
    this.page = 1,
    this.hasMore = false,
    this.isSearching = false,
    this.isLoadingMore = false,
    this.message,
  });

  final RequestStatus status;
  final List<ChatConversationModel> items;
  final String query;
  final int page;
  final bool hasMore;

  /// بحث فوق قايمة محملة — بيظهر خط تحميل رفيع بدل اللودر الكبير.
  final bool isSearching;
  final bool isLoadingMore;
  final String? message;

  ConversationsState copyWith({
    RequestStatus? status,
    List<ChatConversationModel>? items,
    String? query,
    int? page,
    bool? hasMore,
    bool? isSearching,
    bool? isLoadingMore,
    String? message,
  }) {
    return ConversationsState(
      status: status ?? this.status,
      items: items ?? this.items,
      query: query ?? this.query,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isSearching: isSearching ?? this.isSearching,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      message: message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [
        status,
        items,
        query,
        page,
        hasMore,
        isSearching,
        isLoadingMore,
        message,
      ];
}
