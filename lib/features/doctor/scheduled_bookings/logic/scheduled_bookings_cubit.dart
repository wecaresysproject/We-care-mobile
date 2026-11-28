import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:we_care/core/global/Helpers/app_enums.dart';
import 'package:we_care/core/global/Helpers/debouncer.dart';
import 'package:we_care/core/global/Helpers/functions.dart';
import 'package:we_care/features/doctor/bookings/data/models/appointment_type.dart';
import 'package:we_care/features/doctor/scheduled_bookings/data/models/scheduled_booking_model.dart';
import 'package:we_care/features/doctor/scheduled_bookings/data/repos/scheduled_bookings_repo.dart';

/// "الحجوزات المجدولة": the doctor's upcoming bookings, grouped by day. The
/// name search runs on the server, debounced while the doctor types; the
/// "نوع الكشف" filter runs on the loaded list.
class ScheduledBookingsCubit extends Cubit<ScheduledBookingsState>
    with SafeEmitMixin {
  ScheduledBookingsCubit(this._repo) : super(const ScheduledBookingsState());

  final ScheduledBookingsRepo _repo;
  final _searchDebouncer = Debouncer(milliseconds: 500);

  Future<void> load() => _load();

  /// Called on every keystroke; the request goes out once typing pauses.
  void search(String query) {
    final trimmed = query.trim();
    if (trimmed == state.query) return;
    safeEmit(state.copyWith(query: trimmed));
    _searchDebouncer(_load);
  }

  void filterType(AppointmentType? type) =>
      safeEmit(state.copyWith(typeFilter: () => type));

  Future<void> _load() async {
    final query = state.query;
    // A search over a loaded list keeps it on screen with a thin progress
    // bar instead of the full-screen loader.
    safeEmit(
      state.status == RequestStatus.success
          ? state.copyWith(isSearching: true)
          : state.copyWith(status: RequestStatus.loading),
    );
    final result =
        await _repo.getScheduledBookings(search: query.isEmpty ? null : query);
    // A newer search started while this one was in flight — drop it.
    if (query != state.query) return;
    result.when(
      success: (bookings) => safeEmit(
        state.copyWith(
          status: RequestStatus.success,
          bookings: [...bookings]
            ..sort((a, b) => a.startsAt.compareTo(b.startsAt)),
          isSearching: false,
        ),
      ),
      failure: (error) => safeEmit(
        state.copyWith(
          status: RequestStatus.failure,
          message: () => error.errors.firstOrNull,
          isSearching: false,
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    _searchDebouncer.reset();
    return super.close();
  }
}

/// The bookings of one calendar day, in time order.
class ScheduledBookingsDay {
  const ScheduledBookingsDay(this.date, this.bookings);

  final DateTime date;
  final List<ScheduledBookingModel> bookings;
}

@immutable
class ScheduledBookingsState extends Equatable {
  const ScheduledBookingsState({
    this.status = RequestStatus.initial,
    this.bookings = const [],
    this.message,
    this.isSearching = false,
    this.query = '',
    this.typeFilter,
  });

  final RequestStatus status;

  /// Sorted by start time.
  final List<ScheduledBookingModel> bookings;
  final String? message;

  /// A search request is running over the loaded list.
  final bool isSearching;
  final String query;

  /// "نوع الكشف"; null = الكل.
  final AppointmentType? typeFilter;

  /// The filtered bookings, grouped by day.
  List<ScheduledBookingsDay> get visibleDays {
    final days = <ScheduledBookingsDay>[];
    for (final booking in bookings) {
      if (typeFilter != null && booking.type != typeFilter) continue;
      final t = booking.startsAt;
      final date = DateTime(t.year, t.month, t.day);
      if (days.isEmpty || days.last.date != date) {
        days.add(ScheduledBookingsDay(date, []));
      }
      days.last.bookings.add(booking);
    }
    return days;
  }

  ScheduledBookingsState copyWith({
    RequestStatus? status,
    List<ScheduledBookingModel>? bookings,
    String? Function()? message,
    bool? isSearching,
    String? query,
    AppointmentType? Function()? typeFilter,
  }) =>
      ScheduledBookingsState(
        status: status ?? this.status,
        bookings: bookings ?? this.bookings,
        message: message != null ? message() : this.message,
        isSearching: isSearching ?? this.isSearching,
        query: query ?? this.query,
        typeFilter: typeFilter != null ? typeFilter() : this.typeFilter,
      );

  @override
  List<Object?> get props =>
      [status, bookings, message, isSearching, query, typeFilter];
}
