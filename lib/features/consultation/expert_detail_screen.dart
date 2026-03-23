import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mykywa_mobile/models/user_model.dart';
import 'package:mykywa_mobile/models/consultation_model.dart';
import 'package:mykywa_mobile/models/review_model.dart';
import 'package:mykywa_mobile/repositories/consultation_repository.dart';
import 'package:mykywa_mobile/repositories/review_repository.dart';
import 'package:mykywa_mobile/services/auth_service.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';
import 'package:mykywa_mobile/widgets/hex_avatar.dart';

class ExpertDetailScreen extends StatelessWidget {
  final UserModel expert;

  const ExpertDetailScreen({super.key, required this.expert});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: MykywaColors.accentGreen,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                expert.displayName,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  shadows: [
                    Shadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 8),
                  ],
                ),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: MykywaColors.greenGradient,
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: HexAvatar(
                      size: 90,
                      imageUrl: expert.photoURL,
                      showBorder: true,
                      borderWidth: 3,
                    ),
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
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: MykywaColors.lightGreen,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _StatItem(icon: Icons.star, value: '4.8', label: 'Rating'),
                        Container(width: 1, height: 36, color: MykywaColors.accentGreen.withValues(alpha: 0.2)),
                        _StatItem(icon: Icons.people, value: '120+', label: 'Consultas'),
                        Container(width: 1, height: 36, color: MykywaColors.accentGreen.withValues(alpha: 0.2)),
                        _StatItem(icon: Icons.verified, value: 'Pro', label: 'Nivel'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Pricing
                  Text('Tarifas de Consulta',
                      style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  _PriceCard(
                    duration: '15 min',
                    price: 15000,
                    onBook: () => _showBookingDialog(context, 15, 15000),
                  ),
                  _PriceCard(
                    duration: '30 min',
                    price: 25000,
                    onBook: () => _showBookingDialog(context, 30, 25000),
                  ),
                  _PriceCard(
                    duration: '1 hora',
                    price: 45000,
                    onBook: () => _showBookingDialog(context, 60, 45000),
                  ),

                  const SizedBox(height: 24),

                  // Reviews
                  Text('Reseñas', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  StreamBuilder<List<ReviewModel>>(
                    stream: ReviewRepository().getReviewsForTarget(expert.uid),
                    builder: (context, snapshot) {
                      final reviews = snapshot.data ?? [];
                      if (reviews.isEmpty) {
                        return Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: MykywaColors.lightGrey,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              'Sin reseñas aún',
                              style: GoogleFonts.inter(color: MykywaColors.greyText),
                            ),
                          ),
                        );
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
        Icon(icon, color: MykywaColors.accentGreen, size: 26),
        const SizedBox(height: 4),
        Text(value, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label, style: GoogleFonts.inter(fontSize: 11, color: MykywaColors.greyText)),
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
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 1,
      shadowColor: Colors.black.withValues(alpha: 0.06),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        onTap: onBook,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: MykywaColors.lightGreen,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.access_time, color: MykywaColors.accentGreen, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(duration, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 15)),
                    Text(
                      '\$${price.toStringAsFixed(0)} COP',
                      style: GoogleFonts.inter(fontSize: 13, color: MykywaColors.greyText),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: onBook,
                style: ElevatedButton.styleFrom(
                  backgroundColor: MykywaColors.accentGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 0,
                ),
                child: Text('Reservar', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13)),
              ),
            ],
          ),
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
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 1,
      shadowColor: Colors.black.withValues(alpha: 0.06),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ...List.generate(5, (i) => Icon(
                  i < review.rating ? Icons.star_rounded : Icons.star_border_rounded,
                  color: Colors.amber.shade600,
                  size: 18,
                )),
                const Spacer(),
                Icon(Icons.more_horiz, size: 18, color: MykywaColors.greyText),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              review.comment ?? 'Sin comentario',
              style: GoogleFonts.inter(fontSize: 14, height: 1.4, color: MykywaColors.darkText),
            ),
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
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Reservar Consulta',
              style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),

          // Date selector
          _SelectorTile(
            icon: Icons.calendar_today,
            label: 'Fecha',
            value: '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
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
          const SizedBox(height: 10),

          // Time selector
          _SelectorTile(
            icon: Icons.access_time,
            label: 'Hora',
            value: _selectedTime.format(context),
            onTap: () async {
              final time = await showTimePicker(context: context, initialTime: _selectedTime);
              if (time != null) setState(() => _selectedTime = time);
            },
          ),

          const SizedBox(height: 20),

          // Summary
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: MykywaColors.lightGreen,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Duración', style: GoogleFonts.inter(fontSize: 12, color: MykywaColors.greyText)),
                    Text('${widget.duration} min', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Precio', style: GoogleFonts.inter(fontSize: 12, color: MykywaColors.greyText)),
                    Text(
                      '\$${widget.price.toStringAsFixed(0)} COP',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: MykywaColors.accentGreen),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _bookConsultation,
              style: ElevatedButton.styleFrom(
                backgroundColor: MykywaColors.accentGreen,
                foregroundColor: Colors.white,
                disabledBackgroundColor: MykywaColors.accentGreen.withValues(alpha: 0.5),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                elevation: 2,
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 22, height: 22,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                    )
                  : Text('Confirmar Reserva',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 15)),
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
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                const Text('¡Consulta reservada!'),
              ],
            ),
            backgroundColor: MykywaColors.accentGreen,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}

class _SelectorTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _SelectorTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: MykywaColors.accentGreen, size: 22),
            const SizedBox(width: 12),
            Text(label, style: GoogleFonts.inter(color: MykywaColors.greyText)),
            const Spacer(),
            Text(value, style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
            const SizedBox(width: 4),
            Icon(Icons.keyboard_arrow_down, size: 20, color: MykywaColors.greyText),
          ],
        ),
      ),
    );
  }
}
