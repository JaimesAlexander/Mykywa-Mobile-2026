import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mykywa_mobile/models/user_model.dart';
import 'package:mykywa_mobile/repositories/user_repository.dart';
import 'package:mykywa_mobile/features/consultation/expert_detail_screen.dart';

class ExpertListScreen extends StatelessWidget {
  const ExpertListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Find Experts', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
      ),
      body: StreamBuilder<List<UserModel>>(
        stream: UserRepository().getExperts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final experts = snapshot.data ?? [];
          if (experts.isEmpty) {
            return const Center(child: Text('No experts available yet.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: experts.length,
            itemBuilder: (context, index) {
              final expert = experts[index];
              return _ExpertCard(expert: expert);
            },
          );
        },
      ),
    );
  }
}

class _ExpertCard extends StatelessWidget {
  final UserModel expert;

  const _ExpertCard({required this.expert});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ExpertDetailScreen(expert: expert)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundImage: expert.photoURL != null ? NetworkImage(expert.photoURL!) : null,
                child: expert.photoURL == null ? const Icon(Icons.person, size: 30) : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      expert.displayName,
                      style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.star, color: Colors.amber, size: 16),
                        const SizedBox(width: 4),
                        Text('4.8', style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[600])),
                        const SizedBox(width: 12),
                        Icon(Icons.verified, color: Colors.green, size: 16),
                        const SizedBox(width: 4),
                        Text('Expert', style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[600])),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}
