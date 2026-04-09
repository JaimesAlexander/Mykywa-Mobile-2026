import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:mykywa_mobile/models/pest_model.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';

class PestDetailModal extends StatelessWidget {
  final PestModel pest;

  const PestDetailModal({super.key, required this.pest});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Drag handle
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 4),
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              // Content
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(0),
                  children: [
                    // Hero image
                    Stack(
                      children: [
                        AspectRatio(
                          aspectRatio: 16 / 10,
                          child: CachedNetworkImage(
                            imageUrl: pest.imageUrl,
                            fit: BoxFit.cover,
                            placeholder: (ctx, url) => Container(color: MykywaColors.lightGrey),
                            errorWidget: (ctx, url, err) => Container(
                              color: MykywaColors.lightGrey,
                              child: const Icon(Icons.bug_report, size: 60, color: MykywaColors.greyText),
                            ),
                          ),
                        ),
                        // Gradient overlay at bottom
                        Positioned.fill(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                stops: const [0.5, 1.0],
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.6),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Name overlay
                        Positioned(
                          bottom: 16,
                          left: 16,
                          right: 16,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                pest.name,
                                style: GoogleFonts.poppins(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              if (pest.scientificName.isNotEmpty)
                                Text(
                                  pest.scientificName,
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    fontStyle: FontStyle.italic,
                                    color: Colors.white70,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    // Description
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (pest.description.isNotEmpty) ...[
                            Text(
                              pest.description,
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                color: MykywaColors.darkText,
                                height: 1.6,
                              ),
                            ),
                            const SizedBox(height: 20),
                          ],

                          if (pest.symptoms.isNotEmpty)
                            _DetailSection(
                              icon: Icons.warning_amber_outlined,
                              title: 'Síntomas',
                              content: pest.symptoms,
                              color: Colors.orange,
                            ),

                          if (pest.treatment.isNotEmpty)
                            _DetailSection(
                              icon: Icons.healing_outlined,
                              title: 'Tratamiento',
                              content: pest.treatment,
                              color: MykywaColors.accentGreen,
                            ),

                          if (pest.prevention.isNotEmpty)
                            _DetailSection(
                              icon: Icons.shield_outlined,
                              title: 'Prevención',
                              content: pest.prevention,
                              color: Colors.blue,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DetailSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final String content;
  final Color color;

  const _DetailSection({
    required this.icon,
    required this.title,
    required this.content,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: MykywaColors.darkText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(10),
              border: Border(left: BorderSide(color: color, width: 3)),
            ),
            child: Text(
              content,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: MykywaColors.darkText,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
