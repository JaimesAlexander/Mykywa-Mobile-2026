import 'package:flutter/material.dart';
import 'package:mykywa_mobile/models/schedule_model.dart';
import 'package:mykywa_mobile/models/booking_model.dart';
import 'package:mykywa_mobile/repositories/schedule_repository.dart';
import 'package:mykywa_mobile/services/auth_service.dart';
import 'package:intl/intl.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ScheduleRepository repository = ScheduleRepository();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Schedule'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add Test Class',
            onPressed: () async {
              try {
                await repository.createSchedule(
                  ScheduleModel(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    title: 'Test Class ${DateTime.now().second}',
                    startTime: DateTime.now().add(const Duration(hours: 2)),
                    instructorId: 'test_instructor',
                    capacity: 10,
                  ),
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Test class added')),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e')),
                );
              }
            },
          ),
        ],
      ),
      body: StreamBuilder<List<ScheduleModel>>(
      stream: repository.getSchedules(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final schedules = snapshot.data ?? [];

        if (schedules.isEmpty) {
          return const Center(child: Text('No classes scheduled.'));
        }

        return ListView.builder(
          itemCount: schedules.length,
          itemBuilder: (context, index) {
            final schedule = schedules[index];
            final isFull = schedule.currentBookings >= schedule.capacity;

            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ListTile(
                leading: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      DateFormat('MMM').format(schedule.startTime),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      DateFormat('d').format(schedule.startTime),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
                title: Text(schedule.title),
                subtitle: Text(
                  '${DateFormat('jm').format(schedule.startTime)} • ${schedule.currentBookings}/${schedule.capacity} booked',
                ),
                trailing: ElevatedButton(
                  onPressed: isFull ? null : () {
                    _showBookingConfirmation(context, repository, schedule);
                  },
                  child: Text(isFull ? 'Full' : 'Book'),
                ),
              ),
            );
          },
        );
      },
    ),
    );
  }

  Future<void> _showBookingConfirmation(
      BuildContext context, ScheduleRepository repository, ScheduleModel schedule) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Booking'),
        content: Text('Do you want to book ${schedule.title}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      // ignore: use_build_context_synchronously
      final scaffoldMessenger = ScaffoldMessenger.of(context);
      try {
        // Todo: Get actual user ID from Auth Provider
        // For now, we assume user is logged in if they are on this screen.
        // We need to import AuthService to get the user.
        // But for this snippet, let's just use a placeholder or injected user if possible.
        // Actually, let's use AuthService().currentUser?.uid
        
        // We need to import 'package:mykywa_mobile/services/auth_service.dart';
        // and 'package:mykywa_mobile/models/booking_model.dart';
        
        // Since I cannot easily add imports via replace_file_content if they are far away, 
        // I will assume I can add them or they are there? 
        // Wait, I need to check if imports are there.
        // I will use a separate replace call for imports.
        
        // For now, I'll put the logic here and then fix imports.
        
        final user = AuthService().currentUser;
        if (user == null) {
           throw Exception("User not logged in");
        }

        final booking = BookingModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          userId: user.uid,
          scheduleId: schedule.id,
          status: BookingStatus.confirmed,
          bookingTime: DateTime.now(),
        );

        await repository.bookClass(booking);
        
        scaffoldMessenger.showSnackBar(
          const SnackBar(content: Text('Class successfully booked!')),
        );
      } catch (e) {
        scaffoldMessenger.showSnackBar(
          SnackBar(content: Text('Booking failed: $e')),
        );
      }
    }
  }
}
