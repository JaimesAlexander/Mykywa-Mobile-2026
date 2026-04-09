import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mykywa_mobile/models/consultation_model.dart';
import 'package:mykywa_mobile/repositories/consultation_repository.dart';
import 'package:mykywa_mobile/services/auth_service.dart';
import 'package:intl/intl.dart';

class MyConsultationsScreen extends StatelessWidget {
  const MyConsultationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;
    if (user == null) {
      return const Scaffold(body: Center(child: Text('Please log in')));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('My Consultations', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
      ),
      body: StreamBuilder<List<ConsultationModel>>(
        stream: ConsultationRepository().getFarmerConsultations(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final consultations = snapshot.data ?? [];
          if (consultations.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.calendar_today, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text('No consultations yet', style: GoogleFonts.poppins(color: Colors.grey)),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: consultations.length,
            itemBuilder: (context, index) {
              return _ConsultationCard(consultation: consultations[index]);
            },
          );
        },
      ),
    );
  }
}

class _ConsultationCard extends StatelessWidget {
  final ConsultationModel consultation;

  const _ConsultationCard({required this.consultation});

  Color get _statusColor {
    switch (consultation.status) {
      case ConsultationStatus.pending: return Colors.orange;
      case ConsultationStatus.confirmed: return Colors.blue;
      case ConsultationStatus.inProgress: return Colors.green;
      case ConsultationStatus.completed: return Colors.grey;
      case ConsultationStatus.cancelled: return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('MMM d, yyyy').format(consultation.scheduledAt),
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                ),
                Chip(
                  label: Text(consultation.status.name.toUpperCase(), style: const TextStyle(fontSize: 10)),
                  backgroundColor: _statusColor.withValues(alpha: 0.2),
                  labelStyle: TextStyle(color: _statusColor),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(DateFormat('h:mm a').format(consultation.scheduledAt), style: GoogleFonts.inter()),
                const SizedBox(width: 16),
                Icon(Icons.timer, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text('${consultation.durationMinutes} min', style: GoogleFonts.inter()),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('\$${consultation.price.toStringAsFixed(0)} COP', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
                if (consultation.status == ConsultationStatus.pending)
                  TextButton(
                    onPressed: () => ConsultationRepository().cancelConsultation(consultation.id),
                    child: const Text('Cancel', style: TextStyle(color: Colors.red)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
