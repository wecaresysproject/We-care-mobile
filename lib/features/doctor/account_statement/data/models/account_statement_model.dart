/// One month of "كشوف الحساب" (`GET /DoctorHome/account-statement`).
class AccountStatementModel {
  const AccountStatementModel({
    required this.doctorName,
    required this.currency,
    required this.bookingsCount,
    required this.bookingsValue,
    required this.transferredAmount,
    required this.dueAmount,
    required this.bookings,
  });

  /// Without the "د." prefix — the screen adds it.
  final String doctorName;

  /// "EGP" unless the API says otherwise; shown as "ج.م".
  final String currency;

  /// عدد الحجوزات.
  final int bookingsCount;

  /// قيمة الحجوزات.
  final num bookingsValue;

  /// المحول على الحساب — already transferred to the doctor.
  final num transferredAmount;

  /// المستحق — still owed to the doctor.
  final num dueAmount;

  /// تفاصيل الحجوزات, newest first.
  final List<AccountStatementBookingModel> bookings;

  /// "د. أحمد محمود", or empty when the API sent no name.
  String get displayDoctorName {
    final name = doctorName.trim();
    if (name.isEmpty) return '';
    return name.startsWith('د/') || name.startsWith('د.') ? name : 'د. $name';
  }

  factory AccountStatementModel.fromJson(Map<String, dynamic> json) {
    final currency = json['currency']?.toString().trim() ?? '';
    final bookings = json['bookings'];
    return AccountStatementModel(
      doctorName: json['doctorName']?.toString() ?? '',
      currency: currency.isEmpty ? 'EGP' : currency,
      bookingsCount: _num(json['bookingsCount']).toInt(),
      bookingsValue: _num(json['bookingsValue']),
      transferredAmount: _num(json['transferredAmount']),
      dueAmount: _num(json['dueAmount']),
      bookings: [
        if (bookings is List)
          for (final item in bookings)
            if (item is Map)
              AccountStatementBookingModel.fromJson(
                Map<String, dynamic>.from(item),
              ),
      ],
    );
  }
}

/// One row of "تفاصيل الحجوزات".
class AccountStatementBookingModel {
  const AccountStatementBookingModel({
    required this.bookingId,
    required this.date,
    required this.patientName,
    required this.consultationFee,
    required this.transferredAmount,
    required this.dueAmount,
    required this.paymentMethod,
  });

  final String bookingId;

  /// The booking's start time; null when the API sent something unreadable.
  final DateTime? date;
  final String patientName;

  /// قيمة الكشف.
  final num consultationFee;

  /// المحول على الحساب.
  final num transferredAmount;

  /// المستحق.
  final num dueAmount;

  /// وسيلة السداد.
  final StatementPaymentMethod paymentMethod;

  /// "18/11", like the design.
  String get shortDateLabel =>
      date == null ? '-' : '${date!.day}/${date!.month}';

  factory AccountStatementBookingModel.fromJson(Map<String, dynamic> json) =>
      AccountStatementBookingModel(
        bookingId: json['bookingId']?.toString() ?? '',
        date: DateTime.tryParse(json['date']?.toString() ?? '')?.toLocal(),
        patientName: json['patientName']?.toString() ?? '',
        consultationFee: _num(json['consultationFee']),
        transferredAmount: _num(json['transferredAmount']),
        dueAmount: _num(json['dueAmount']),
        paymentMethod:
            StatementPaymentMethod.fromApi(json['paymentMethod']?.toString()),
      );
}

/// How the patient paid — the chip in the "وسيلة السداد" column.
enum StatementPaymentMethod {
  bank,
  instapay,
  wallet,
  unknown;

  static StatementPaymentMethod fromApi(String? value) =>
      switch (value?.trim().toLowerCase()) {
        'bank' || 'bankcard' || 'card' => bank,
        'instapay' => instapay,
        'wallet' || 'ewallet' => wallet,
        _ => unknown,
      };

  String get label => switch (this) {
        bank => "بنك",
        instapay => "إنستا",
        wallet => "محفظة",
        unknown => "-",
      };
}

num _num(Object? value) =>
    value is num ? value : num.tryParse(value?.toString() ?? '') ?? 0;

/// "ج.م" for EGP, otherwise the code as sent.
String currencyLabel(String currency) =>
    currency.toUpperCase() == 'EGP' ? "ج.م" : currency;
