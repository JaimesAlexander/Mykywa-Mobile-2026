import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import 'package:mykywa_mobile/models/crop_model.dart';
import 'package:mykywa_mobile/models/pest_model.dart';
import 'package:mykywa_mobile/repositories/pest_repository.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';
import 'package:mykywa_mobile/features/crops/pest_detail_modal.dart';
import 'package:mykywa_mobile/features/crops/add_pest_screen.dart';
import 'package:mykywa_mobile/services/auth_service.dart';

class CropDetailScreen extends StatelessWidget {
  final CropModel crop;

  const CropDetailScreen({super.key, required this.crop});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Hero header
          _buildSliverAppBar(context),
          // Content
          SliverToBoxAdapter(child: _buildBody(context)),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 280,
      pinned: true,
      stretch: true,
      backgroundColor: MykywaColors.primaryYellow,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: 'crop_${crop.id}',
              child: CachedNetworkImage(
                imageUrl: crop.imageUrl,
                fit: BoxFit.cover,
                placeholder: (ctx, url) => Container(color: MykywaColors.lightGrey),
                errorWidget: (ctx, url, err) => Container(
                  color: MykywaColors.lightGreen,
                  child: const Icon(Icons.grass, size: 80, color: MykywaColors.accentGreen),
                ),
              ),
            ),
            // Gradient overlay
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.3, 1.0],
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.7),
                  ],
                ),
              ),
            ),
            // Name + scientific name at bottom
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    crop.name,
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [Shadow(color: Colors.black54, blurRadius: 8)],
                    ),
                  ),
                  if (crop.scientificName.isNotEmpty)
                    Text(
                      crop.scientificName,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                        color: Colors.white70,
                      ),
                    ),
                  if (crop.commonNames.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Wrap(
                        spacing: 6,
                        children: crop.commonNames
                            .map((name) => Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: MykywaColors.primaryYellow.withValues(alpha: 0.85),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    name,
                                    style: GoogleFonts.inter(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white,
                                    ),
                                  ),
                                ))
                            .toList(),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),

          // Presentación section
          _SectionHeader(title: 'Presentación'),
          const SizedBox(height: 12),
          if (crop.classification.isNotEmpty)
            _InfoRow(icon: Icons.category_outlined, label: 'Clasificación provisional', value: crop.classification),
          if (crop.family.isNotEmpty)
            _InfoRow(icon: Icons.park_outlined, label: 'Familia', value: crop.family),

          const SizedBox(height: 24),

          // Descripción section
          if (_hasDescription()) ...[
            _SectionHeader(title: 'Descripción'),
            const SizedBox(height: 12),
            if (crop.description.isNotEmpty) _buildDescriptionBlock(null, crop.description),
            if (crop.morphology.isNotEmpty) _buildDescriptionBlock('Morfología', crop.morphology),
            if (crop.roots.isNotEmpty) _buildDescriptionBlock('Raíces', crop.roots),
            if (crop.stem.isNotEmpty) _buildDescriptionBlock('Tallo', crop.stem),
            if (crop.leaves.isNotEmpty) _buildDescriptionBlock('Hojas', crop.leaves),
            if (crop.flowers.isNotEmpty) _buildDescriptionBlock('Flores', crop.flowers),
            if (crop.fruits.isNotEmpty) _buildDescriptionBlock('Frutos', crop.fruits),
            const SizedBox(height: 24),
          ],

          // Plagas section
          Row(
            children: [
              Expanded(child: _SectionHeader(title: 'Plagas')),
              if (AuthService().currentUser != null)
                IconButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddPestScreen(preselectedCropId: crop.id),
                    ),
                  ),
                  icon: const Icon(Icons.add_circle_outline, color: MykywaColors.accentGreen),
                  tooltip: 'Agregar plaga',
                ),
            ],
          ),
          const SizedBox(height: 12),
          _PestGrid(cropId: crop.id),
          const SizedBox(height: 24),

          // Expandable content sections
          if (_hasCultivationInfo()) ...[
            _SectionHeader(title: 'Contenido del Cultivo'),
            const SizedBox(height: 8),
            if (crop.fertilization.isNotEmpty)
              _ExpandableSection(title: 'Fertilización del cultivo', content: crop.fertilization),
            if (crop.propagation.isNotEmpty)
              _ExpandableSection(title: 'Propagación y reproducción', content: crop.propagation),
            if (crop.watering.isNotEmpty)
              _ExpandableSection(title: 'Agua en mis plantas', content: crop.watering),
            if (crop.irrigationSystems.isNotEmpty)
              _ExpandableSection(title: 'Sistemas de riego', content: crop.irrigationSystems),
            if (crop.soil.isNotEmpty)
              _ExpandableSection(title: 'Suelos', content: crop.soil),
            if (crop.monitoring.isNotEmpty)
              _ExpandableSection(title: 'Monitoreo', content: crop.monitoring),
            if (crop.greenhouses.isNotEmpty)
              _ExpandableSection(title: 'Invernaderos y coberturas', content: crop.greenhouses),
            if (crop.machinery.isNotEmpty)
              _ExpandableSection(title: 'Maquinaria', content: crop.machinery),
            if (crop.certifications.isNotEmpty)
              _ExpandableSection(title: 'Certificaciones', content: crop.certifications),
          ],

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  bool _hasDescription() {
    return crop.description.isNotEmpty ||
        crop.morphology.isNotEmpty ||
        crop.roots.isNotEmpty ||
        crop.stem.isNotEmpty ||
        crop.leaves.isNotEmpty ||
        crop.flowers.isNotEmpty ||
        crop.fruits.isNotEmpty;
  }

  bool _hasCultivationInfo() {
    return crop.fertilization.isNotEmpty ||
        crop.propagation.isNotEmpty ||
        crop.watering.isNotEmpty ||
        crop.irrigationSystems.isNotEmpty ||
        crop.soil.isNotEmpty ||
        crop.monitoring.isNotEmpty ||
        crop.greenhouses.isNotEmpty ||
        crop.machinery.isNotEmpty ||
        crop.certifications.isNotEmpty;
  }

  Widget _buildDescriptionBlock(String? title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: MykywaColors.darkText,
                ),
              ),
            ),
          Text(
            content,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: MykywaColors.darkText,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Reusable widgets ────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
      decoration: BoxDecoration(
        gradient: MykywaColors.primaryGradient,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: MykywaColors.accentGreen),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: MykywaColors.darkText,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.inter(fontSize: 13, color: MykywaColors.greyText),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpandableSection extends StatefulWidget {
  final String title;
  final String content;
  const _ExpandableSection({required this.title, required this.content});

  @override
  State<_ExpandableSection> createState() => _ExpandableSectionState();
}

class _ExpandableSectionState extends State<_ExpandableSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: MykywaColors.darkText,
                    ),
                  ),
                ),
                AnimatedRotation(
                  turns: _expanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(Icons.keyboard_arrow_down, color: MykywaColors.greyText),
                ),
              ],
            ),
          ),
        ),
        AnimatedCrossFade(
          firstChild: const SizedBox.shrink(),
          secondChild: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              widget.content,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: MykywaColors.darkText,
                height: 1.5,
              ),
            ),
          ),
          crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 200),
        ),
        const Divider(height: 1),
      ],
    );
  }
}

// ─── Pest grid ──────────────────────────────────────────────────

class _PestGrid extends StatelessWidget {
  final String cropId;
  const _PestGrid({required this.cropId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<PestModel>>(
      stream: PestRepository().getPestsForCrop(cropId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return SizedBox(
            height: 120,
            child: Shimmer.fromColors(
              baseColor: Colors.grey.shade200,
              highlightColor: Colors.grey.shade50,
              child: Row(
                children: List.generate(
                  3,
                  (_) => Expanded(
                    child: Container(
                      margin: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        final pests = snapshot.data ?? [];
        if (pests.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'No hay plagas registradas para este cultivo.',
              style: GoogleFonts.inter(fontSize: 13, color: MykywaColors.greyText),
            ),
          );
        }

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 1.3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemCount: pests.length,
          itemBuilder: (context, index) {
            final pest = pests[index];
            return _PestCard(
              pest: pest,
              onTap: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => PestDetailModal(pest: pest),
              ),
            );
          },
        );
      },
    );
  }
}

class _PestCard extends StatelessWidget {
  final PestModel pest;
  final VoidCallback onTap;
  const _PestCard({required this.pest, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl: pest.imageUrl,
              fit: BoxFit.cover,
              placeholder: (ctx, url) => Container(color: MykywaColors.lightGrey),
              errorWidget: (ctx, url, err) => Container(
                color: MykywaColors.lightGrey,
                child: const Icon(Icons.bug_report, color: MykywaColors.greyText),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.4, 1.0],
                  colors: [Colors.transparent, Colors.black.withValues(alpha: 0.7)],
                ),
              ),
            ),
            Positioned(
              bottom: 8,
              left: 8,
              right: 8,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pest.name,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (pest.scientificName.isNotEmpty)
                    Text(
                      pest.scientificName,
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        fontStyle: FontStyle.italic,
                        color: Colors.white70,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
