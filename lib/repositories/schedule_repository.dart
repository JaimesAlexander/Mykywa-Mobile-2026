import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mykywa_mobile/models/schedule_model.dart';
import 'package:mykywa_mobile/models/booking_model.dart';

class ScheduleRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<ScheduleModel> get _schedules =>
      _firestore.collection('schedules').withConverter<ScheduleModel>(
            fromFirestore: (snapshot, _) =>
                ScheduleModel.fromJson(snapshot.data()!..['id'] = snapshot.id),
            toFirestore: (s, _) => s.toJson()..remove('id'),
          );

  CollectionReference<BookingModel> get _bookings =>
      _firestore.collection('bookings').withConverter<BookingModel>(
            fromFirestore: (snapshot, _) =>
                BookingModel.fromJson(snapshot.data()!..['id'] = snapshot.id),
            toFirestore: (b, _) => b.toJson()..remove('id'),
          );

  /// Stream all schedules ordered by start time.
  Stream<List<ScheduleModel>> getSchedules() {
    return _schedules
        .orderBy('startTime')
        .snapshots()
        .map((s) => s.docs.map((d) => d.data()).toList());
  }

  /// Create a new schedule entry.
  Future<void> createSchedule(ScheduleModel schedule) async {
    await _schedules.add(schedule);
  }

  /// Book a class — saves booking and increments currentBookings.
  Future<void> bookClass(BookingModel booking) async {
    await _firestore.runTransaction((txn) async {
      final scheduleRef = _schedules.doc(booking.scheduleId);
      final scheduleSnap = await txn.get(scheduleRef);

      if (!scheduleSnap.exists) throw Exception('Schedule not found');

      final schedule = scheduleSnap.data()!;
      if (schedule.currentBookings >= schedule.capacity) {
        throw Exception('Class is full');
      }

      txn.update(scheduleRef, {
        'currentBookings': schedule.currentBookings + 1,
      });

      final bookingRef = _bookings.doc();
      txn.set(bookingRef, booking);
    });
  }
}
