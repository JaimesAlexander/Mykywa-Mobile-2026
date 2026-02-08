import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mykywa_mobile/models/schedule_model.dart';
import 'package:mykywa_mobile/models/booking_model.dart';

class ScheduleRepository {
  final FirebaseFirestore _firestore;

  ScheduleRepository({FirebaseFirestore? firestore}) 
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<ScheduleModel> get _schedulesRef => 
      _firestore.collection('schedules').withConverter<ScheduleModel>(
        fromFirestore: (snapshot, _) => ScheduleModel.fromJson(snapshot.data()!),
        toFirestore: (schedule, _) => schedule.toJson(),
      );

  CollectionReference<BookingModel> get _bookingsRef => 
      _firestore.collection('bookings').withConverter<BookingModel>(
        fromFirestore: (snapshot, _) => BookingModel.fromJson(snapshot.data()!),
        toFirestore: (booking, _) => booking.toJson(),
      );

  // Get schedules (e.g., for a date range or instructor)
  Stream<List<ScheduleModel>> getSchedules() {
    return _schedulesRef.orderBy('startTime').snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => doc.data()).toList()
    );
  }

  // Create a schedule
  Future<void> createSchedule(ScheduleModel schedule) async {
    await _schedulesRef.doc(schedule.id).set(schedule);
  }

  // Book a class
  Future<void> bookClass(BookingModel booking) async {
    // Basic implementation: Create booking record.
    // In a real app, use a transaction to check capacity and increment count.
    await _firestore.runTransaction((transaction) async {
        final scheduleRef = _schedulesRef.doc(booking.scheduleId);
        final scheduleSnapshot = await transaction.get(scheduleRef);
        
        if (!scheduleSnapshot.exists) {
            throw Exception("Schedule not found");
        }

        final schedule = scheduleSnapshot.data()!;
        if (schedule.currentBookings >= schedule.capacity) {
            throw Exception("Class is full");
        }

        // Create booking
        transaction.set(_bookingsRef.doc(booking.id), booking);
        
        // Update schedule count
        transaction.update(scheduleRef, {
            'currentBookings': FieldValue.increment(1)
        });
    });
  }
}
