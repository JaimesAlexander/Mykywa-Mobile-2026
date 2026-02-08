import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mykywa_mobile/models/user_model.dart';
import 'package:mykywa_mobile/models/consultation_model.dart';
import 'package:mykywa_mobile/models/review_model.dart';
import 'package:mykywa_mobile/repositories/consultation_repository.dart';
import 'package:mykywa_mobile/repositories/review_repository.dart';
import 'package:mykywa_mobile/services/auth_service.dart';

class ExpertDetailScreen extends StatelessWidget {
  final UserModel expert;

  const ExpertDetailScreen({super.key, required this.expert});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(expert.displayName, style: GoogleFonts.poppins()),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [const Color(0xFF4CAF50), const Color(0xFF81C784)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: CircleAvatar(
                    radius: 50,
                    backgroundImage: expert.photoURL != null ? NetworkImage(expert.photoURL!) : null,
                    child: expert.photoURL == null ? const Icon(Icons.person, size: 50) : null,
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _StatItem(icon: Icons.star, value: '4.8', label: 'Rating'),
                      _StatItem(icon: Icons.people, value: '120+', label: 'Consultations'),
                      _StatItem(icon: Icons.verified, value: 'Pro', label: 'Level'),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Pricing
                  Text('Consultation Rates', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  _PriceCard(duration: '15 min', price: 15000, onBook: () => _showBookingDialog(context, 15, 15000)),
                  _PriceCard(duration: '30 min', price: 25000, onBook: () => _showBookingDialog(context, 30, 25000)),
                  _PriceCard(duration: '1 hour', price: 45000, onBook: () => _showBookingDialog(context, 60, 45000)),
                  
                  const SizedBox(height: 24),
                  
                  // Reviews
                  Text('Reviews', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  StreamBuilder<List<ReviewModel>>(
                    stream: ReviewRepository().getReviewsForTarget(expert.uid),
                    builder: (context, snapshot) {
                      final reviews = snapshot.data ?? [];
                      if (reviews.isEmpty) {
                        return const Text('No reviews yet.');
                      }
                      return Column(
                        children: reviews.take(3).map((r) => _ReviewCard(review: r)).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showBookingDialog(BuildContext context, int duration, double price) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => _BookingSheet(expert: expert, duration: duration, price: price),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatItem({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF4CAF50), size: 28),
        const SizedBox(height: 4),
        Text(value, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label, style: GoogleFonts.inter(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}

class _PriceCard extends StatelessWidget {
  final String duration;
  final double price;
  final VoidCallback onBook;

  const _PriceCard({required this.duration, required this.price, required this.onBook});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.access_time, color: Color(0xFF4CAF50)),
        title: Text(duration, style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
        subtitle: Text('\$${price.toStringAsFixed(0)} COP'),
        trailing: ElevatedButton(
          onPressed: onBook,
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4CAF50)),
          child: const Text('Book'),
        ),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final ReviewModel review;

  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: List.generate(5, (i) => Icon(
                i < review.rating ? Icons.star : Icons.star_border,
                color: Colors.amber,
                size: 16,
              )),
            ),
            const SizedBox(height: 8),
            Text(review.comment ?? 'No comment', style: GoogleFonts.inter(fontSize: 14)),
          ],
        ),
      ),
    );
  }
}

class _BookingSheet extends StatefulWidget {
  final UserModel expert;
  final int duration;
  final double price;

  const _BookingSheet({required this.expert, required this.duration, required this.price});

  @override
  State<_BookingSheet> createState() => _BookingSheetState();
}

class _BookingSheetState extends State<_BookingSheet> {
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 10, minute: 0);
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24, right: 24, top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Book Consultation', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.calendar_today),
            title: Text('Date: ${_selectedDate.toString().split(' ')[0]}'),
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: _selectedDate,
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 30)),
              );
              if (date != null) setState(() => _selectedDate = date);
            },
          ),
          ListTile(
            leading: const Icon(Icons.access_time),
            title: Text('Time: ${_selectedTime.format(context)}'),
            onTap: () async {
              final time = await showTimePicker(context: context, initialTime: _selectedTime);
              if (time != null) setState(() => _selectedTime = time);
            },
          ),
          const SizedBox(height: 16),
          Text('Duration: ${widget.duration} min', style: GoogleFonts.inter()),
          Text('Price: \$${widget.price.toStringAsFixed(0)} COP', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _bookConsultation,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Confirm Booking'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _bookConsultation() async {
    setState(() => _isLoading = true);
    try {
      final user = AuthService().currentUser;
      if (user == null) throw Exception('Not logged in');
      
      final scheduledAt = DateTime(
        _selectedDate.year, _selectedDate.month, _selectedDate.day,
        _selectedTime.hour, _selectedTime.minute,
      );
      
      final consultation = ConsultationModel(
        id: '',
        expertId: widget.expert.uid,
        farmerId: user.uid,
        durationMinutes: widget.duration,
        price: widget.price,
        scheduledAt: scheduledAt,
        createdAt: DateTime.now(),
      );
      
      await ConsultationRepository().bookConsultation(consultation);
      
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Consultation booked!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
