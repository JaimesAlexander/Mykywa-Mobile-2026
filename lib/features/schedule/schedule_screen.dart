import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:mykywa_mobile/models/schedule_model.dart';
import 'package:mykywa_mobile/models/booking_model.dart';
import 'package:mykywa_mobile/repositories/schedule_repository.dart';
import 'package:mykywa_mobile/services/auth_service.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';
import 'package:mykywa_mobile/widgets/hex_avatar.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ScheduleRepository repository = ScheduleRepository();

    return Scaffold(
      backgroundColor: MykywaColors.lightGrey,
      appBar: AppBar(
        title: Text(
          'Asesorías',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'Add Test Class',
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              try {
                await repository.createSchedule(
                  ScheduleModel(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    title: 'Asesoría de Café Especial ${DateTime.now().second}',
                    startTime: DateTime.now().add(const Duration(hours: 48)),
                    instructorId: 'test_instructor',
                    capacity: 10,
                  ),
                );
                messenger.showSnackBar(
                  const SnackBar(content: Text('Test class added')),
                );
              } catch (e) {
                messenger.showSnackBar(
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
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 48, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text('Error cargando los horarios', style: GoogleFonts.poppins(color: MykywaColors.greyText)),
                ],
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildLoadingSkeleton();
          }

          final schedules = snapshot.data ?? [];

          if (schedules.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.event_available, size: 64, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text(
                    'No hay asesorías programadas.',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: MykywaColors.greyText,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            itemCount: schedules.length,
            itemBuilder: (context, index) {
              return _ScheduleCard(schedule: schedules[index], repository: repository);
            },
          );
        },
      ),
    );
  }

  Widget _buildLoadingSkeleton() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 4,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          height: 120,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 80,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    bottomLeft: Radius.circular(16),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(height: 16, width: 150, color: Colors.grey.shade100),
                      const SizedBox(height: 8),
                      Container(height: 12, width: 100, color: Colors.grey.shade100),
                      const Spacer(),
                      Container(height: 8, width: double.infinity, color: Colors.grey.shade100),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  final ScheduleModel schedule;
  final ScheduleRepository repository;

  const _ScheduleCard({required this.schedule, required this.repository});

  @override
  Widget build(BuildContext context) {
    final isFull = schedule.currentBookings >= schedule.capacity;
    final fillPercentage = schedule.currentBookings / schedule.capacity;
    
    Color capacityColor = Colors.green;
    if (fillPercentage >= 1.0) {
      capacityColor = Colors.red;
    } else if (fillPercentage >= 0.75) {
      capacityColor = Colors.orange;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: isFull ? null : () => _showBookingBottomSheet(context),
          child: Row(
            children: [
              // Left side: Date & Time in a highlighted column
              Container(
                width: 85,
                padding: const EdgeInsets.symmetric(vertical: 20),
                decoration: BoxDecoration(
                  color: MykywaColors.lightYellow,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    bottomLeft: Radius.circular(16),
                  ),
                  border: Border(
                    right: BorderSide(color: MykywaColors.primaryYellow.withValues(alpha: 0.2), width: 1),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      DateFormat('MMM').format(schedule.startTime).toUpperCase(),
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        color: MykywaColors.primaryYellow,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      DateFormat('dd').format(schedule.startTime),
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        color: MykywaColors.darkText,
                        fontSize: 28,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('hh:mm a').format(schedule.startTime),
                      style: GoogleFonts.inter(
                        color: MykywaColors.greyText,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Right side: Details
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              schedule.title,
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                                color: MykywaColors.darkText,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isFull)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.red.shade100),
                              ),
                              child: Text(
                                'Lleno',
                                style: GoogleFonts.inter(
                                  color: Colors.red,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            )
                        ],
                      ),
                      
                      const SizedBox(height: 12),
                      
                      // Capacity Indicator
                      Row(
                        children: [
                          Icon(Icons.people_outline, size: 14, color: MykywaColors.greyText),
                          const SizedBox(width: 4),
                          Text(
                            'Cupos: ${schedule.currentBookings}/${schedule.capacity}',
                            style: GoogleFonts.inter(fontSize: 12, color: MykywaColors.greyText),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: fillPercentage,
                          backgroundColor: Colors.grey.shade200,
                          valueColor: AlwaysStoppedAnimation<Color>(capacityColor),
                          minHeight: 6,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showBookingBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bump
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              
              // Header
              Text(
                'Confirmar Reserva',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: MykywaColors.darkText,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '¿Deseas reservar un cupo para esta asesoría?',
                style: GoogleFonts.inter(
                  color: MykywaColors.greyText,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 32),
              
              // Class Info Box
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: MykywaColors.lightGrey,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    const HexAvatar(size: 60),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            schedule.title,
                            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.calendar_today, size: 14, color: MykywaColors.primaryYellow),
                              const SizedBox(width: 4),
                              Text(
                                DateFormat('dd MMM, yyyy').format(schedule.startTime),
                                style: GoogleFonts.inter(fontSize: 12, color: MykywaColors.greyText),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Icon(Icons.access_time, size: 14, color: MykywaColors.primaryYellow),
                              const SizedBox(width: 4),
                              Text(
                                DateFormat('hh:mm a').format(schedule.startTime),
                                style: GoogleFonts.inter(fontSize: 12, color: MykywaColors.greyText),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Actions
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: BorderSide(color: Colors.grey.shade300),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      ),
                      onPressed: () => Navigator.pop(bottomSheetContext),
                      child: Text('Cancelar', style: GoogleFonts.poppins(color: MykywaColors.darkText, fontWeight: FontWeight.w500)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        elevation: 0,
                      ),
                      onPressed: () async {
                        Navigator.pop(bottomSheetContext); // Close sheet immediately
                        await _processBooking(context);
                      },
                      child: Text('Confirmar', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Future<void> _processBooking(BuildContext context) async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    try {
      final user = AuthService().currentUser;
      if (user == null) {
         throw Exception("Debes iniciar sesión para reservar.");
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
        const SnackBar(
          content: Text('¡Asesoría reservada con éxito!'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Text('Error al reservar: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}
