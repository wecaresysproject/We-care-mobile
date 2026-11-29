import 'package:we_care/features/doctor/bookings/data/models/appointment_type.dart';
import 'package:we_care/features/doctor/patient_files/data/models/patient_file_models.dart';

/// One row of "الحجوزات المجدولة": an upcoming booking of the doctor.
class ScheduledBookingModel {
  const ScheduledBookingModel({
    required this.bookingId,
    required this.patient,
    required this.startsAt,
    required this.type,
  });

  final String bookingId;

  /// Name, photo, age and country.
  final PatientFilePatientModel patient;

  /// "توقيت الحجز", in device time.
  final DateTime startsAt;

  /// "كشف" or "استشارة".
  final AppointmentType type;

  static ScheduledBookingModel? fromJson(Map<String, dynamic> json) {
    final id = json['bookingId']?.toString() ?? '';
    final startsAt = parseBookingsInstant(json['startsAt']);
    if (id.isEmpty || startsAt == null) return null;
    return ScheduledBookingModel(
      bookingId: id,
      patient: PatientFilePatientModel.fromJson(json['patient']),
      startsAt: startsAt,
      type: AppointmentType.fromApi(json['type']?.toString()),
    );
  }

  static List<ScheduledBookingModel> listFromJson(Object? value) =>
      (value is List ? value : const [])
          .whereType<Map>()
          .map((e) => fromJson(Map<String, dynamic>.from(e)))
          .whereType<ScheduledBookingModel>()
          .toList();
}
