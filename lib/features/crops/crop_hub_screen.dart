import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import 'package:mykywa_mobile/models/crop_model.dart';
import 'package:mykywa_mobile/models/post_model.dart';
import 'package:mykywa_mobile/models/product_model.dart';
import 'package:mykywa_mobile/models/library_category_model.dart';
import 'package:mykywa_mobile/repositories/crop_repository.dart';
import 'package:mykywa_mobile/features/community/post_card.dart';
import 'package:mykywa_mobile/features/community/post_detail_screen.dart';
import 'package:mykywa_mobile/features/community/comment_sheet.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';

class CropHubScreen extends StatefulWidget {
  final CropModel crop;

  const CropHubScreen({super.key, required this.crop});

  @override
  State<CropHubScreen> createState() => _CropHubScreenState();
}

class _CropHubScreenState extends State<CropHubScreen>
    with TickerProviderStateMixin {
  final _cropRepo = CropRepository();
  late final TabController _feedTabCtrl;
  late final ScrollController _scrollCtrl;
  double _headerOpacity = 1.0;

  @override
  void initState() {
    super.initState();
    _feedTabCtrl = TabController(length: 3, vsync: this);
    _scrollCtrl = ScrollController()..addListener(_onScroll);
  }

  @override
  void dispose() {
    _feedTabCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    final offset = _scrollCtrl.offset;
    final newOpacity = (1.0 - (offset / 200)).clamp(0.0, 1.0);
    if ((newOpacity - _headerOpacity).abs() > 0.01) {
      setState(() => _headerOpacity = newOpacity);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: NestedScrollView(
        controller: _scrollCtrl,
        physics: const BouncingScrollPhysics(),
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          // ── Premium crop header ─────────────────────────────
          SliverToBoxAdapter(
            child: _CropHeroHeader(
              crop: widget.crop,
              cropRepo: _cropRepo,
              opacity: _headerOpacity,
              onBack: () => Navigator.pop(context),
            ),
          ),

          // ── Biblioteca categories ───────────────────────────
          SliverToBoxAdapter(
            child: _BibliotecaSection(
              cropId: widget.crop.id,
              cropRepo: _cropRepo,
            ),
          ),

          // ── Contextual composer ─────────────────────────────
          SliverToBoxAdapter(
            child: _CropPostComposer(cropName: widget.crop.name),
          ),

          // ── Sticky feed tab bar ─────────────────────────────
          SliverPersistentHeader(
            pinned: true,
            delegate: _FeedTabDelegate(tabController: _feedTabCtrl),
          ),
        ],
        body: TabBarView(
          controller: _feedTabCtrl,
          children: [
            _RecientesTab(cropId: widget.crop.id, cropRepo: _cropRepo),
            _DestacadosTab(cropId: widget.crop.id, cropRepo: _cropRepo),
            _ComprarTab(cropId: widget.crop.id, cropRepo: _cropRepo),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// ── CROP HERO HEADER ───────────────────────────────────────────
// ═══════════════════════════════════════════════════════════════

class _CropHeroHeader extends StatelessWidget {
  final CropModel crop;
  final CropRepository cropRepo;
  final double opacity;
  final VoidCallback onBack;

  const _CropHeroHeader({
    required this.crop,
    required this.cropRepo,
    required this.opacity,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final heroUrl = crop.heroImageUrl ?? crop.imageUrl;

    return Stack(
      children: [
        // ── Hero image with fade ──
        Opacity(
          opacity: opacity,
          child: SizedBox(
            height: 300 + topPadding,
            width: double.infinity,
            child: Hero(
              tag: 'crop_${crop.id}',
              child: CachedNetworkImage(
                imageUrl: heroUrl,
                fit: BoxFit.cover,
                placeholder: (_, _) => Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF2E7D32), Color(0xFF66BB6A)],
                    ),
                  ),
                ),
                errorWidget: (_, _, _) => Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF2E7D32), Color(0xFF66BB6A)],
                    ),
                  ),
                  child: const Icon(Icons.grass, size: 80, color: Colors.white38),
                ),
              ),
            ),
          ),
        ),

        // ── Gradient overlays ──
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.4),
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.65),
                ],
                stops: const [0, 0.35, 1],
              ),
            ),
          ),
        ),

        // ── Back button ──
        Positioned(
          top: topPadding + 8,
          left: 12,
          child: GestureDetector(
            onTap: onBack,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.3),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
            ),
          ),
        ),

        // ── Crop info at bottom ──
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Crop name
                Text(
                  crop.name,
                  style: GoogleFonts.poppins(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.1,
                    shadows: [
                      Shadow(
                        color: Colors.black.withValues(alpha: 0.4),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
                if (crop.scientificName.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      crop.scientificName,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                        color: Colors.white70,
                      ),
                    ),
                  ),
                const SizedBox(height: 14),

                // Stats row
                _StatRow(crop: crop, cropRepo: cropRepo),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  final CropModel crop;
  final CropRepository cropRepo;

  const _StatRow({required this.crop, required this.cropRepo});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Post count (live)
        StreamBuilder<int>(
          stream: cropRepo.getCropPostCount(crop.id),
          builder: (_, snap) => _StatChip(
            icon: Icons.article_outlined,
            value: snap.data ?? 0,
            label: 'Posts',
          ),
        ),
        const SizedBox(width: 12),
        _StatChip(
          icon: Icons.favorite_outline,
          value: crop.likesCount,
          label: 'Likes',
        ),
        const SizedBox(width: 12),
        _StatChip(
          icon: Icons.people_outline,
          value: crop.followers,
          label: 'Seguidores',
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final int value;
  final String label;

  const _StatChip({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            _formatCount(value),
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  String _formatCount(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

// ═══════════════════════════════════════════════════════════════
// ── BIBLIOTECA SECTION ─────────────────────────────────────────
// ═══════════════════════════════════════════════════════════════

class _BibliotecaSection extends StatelessWidget {
  final String cropId;
  final CropRepository cropRepo;

  const _BibliotecaSection({required this.cropId, required this.cropRepo});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: MykywaColors.accentGreen,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Biblioteca',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: MykywaColors.darkText,
                ),
              ),
              const Spacer(),
              Text(
                'Ver todo',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: MykywaColors.accentGreen,
                ),
              ),
            ],
          ),
        ),

        // Primary category row
        StreamBuilder<List<LibraryCategoryModel>>(
          stream: cropRepo.getRootCategories(cropId),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return _buildCategoryShimmer();
            }

            final categories = snap.data ?? [];
            if (categories.isEmpty) return _buildDefaultCategories(context);

            return SizedBox(
              height: 110,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: categories.length,
                itemBuilder: (ctx, i) => _CategoryTile(
                  category: categories[i],
                  onTap: () => _openSubcategories(
                    ctx,
                    categories[i],
                    cropId,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  /// Default library categories when Firestore has none yet.
  Widget _buildDefaultCategories(BuildContext context) {
    final defaults = [
      _DefaultCat('Planta', Icons.eco, const Color(0xFF4CAF50)),
      _DefaultCat('Nutrición', Icons.science, const Color(0xFF2196F3)),
      _DefaultCat('Plagas', Icons.bug_report, const Color(0xFFF44336)),
      _DefaultCat('Agua', Icons.water_drop, const Color(0xFF03A9F4)),
      _DefaultCat('Suelos', Icons.terrain, const Color(0xFF795548)),
      _DefaultCat('Cosecha', Icons.agriculture, const Color(0xFFFF9800)),
    ];

    return SizedBox(
      height: 110,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: defaults.length,
        itemBuilder: (ctx, i) => _DefaultCategoryTile(cat: defaults[i]),
      ),
    );
  }

  Widget _buildCategoryShimmer() {
    return SizedBox(
      height: 110,
      child: Shimmer.fromColors(
        baseColor: Colors.grey.shade200,
        highlightColor: Colors.grey.shade50,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: 5,
          itemBuilder: (_, _) => Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                const SizedBox(height: 8),
                Container(width: 50, height: 10, color: Colors.white),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openSubcategories(
    BuildContext context,
    LibraryCategoryModel category,
    String cropId,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _SubCategoryScreen(
          parentCategory: category,
          cropId: cropId,
          cropRepo: cropRepo,
        ),
      ),
    );
  }
}

class _DefaultCat {
  final String title;
  final IconData icon;
  final Color color;
  _DefaultCat(this.title, this.icon, this.color);
}

class _CategoryTile extends StatelessWidget {
  final LibraryCategoryModel category;
  final VoidCallback onTap;

  const _CategoryTile({required this.category, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(right: 16),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    MykywaColors.accentGreen.withValues(alpha: 0.12),
                    MykywaColors.accentGreen.withValues(alpha: 0.06),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: MykywaColors.accentGreen.withValues(alpha: 0.2),
                ),
                boxShadow: [
                  BoxShadow(
                    color: MykywaColors.accentGreen.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: category.iconUrl != null && category.iconUrl!.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: CachedNetworkImage(
                        imageUrl: category.iconUrl!,
                        fit: BoxFit.cover,
                        placeholder: (_, _) => const Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: MykywaColors.accentGreen,
                            ),
                          ),
                        ),
                      ),
                    )
                  : Center(
                      child: Text(
                        category.iconEmoji ?? '📚',
                        style: const TextStyle(fontSize: 28),
                      ),
                    ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: 72,
              child: Text(
                category.title,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: MykywaColors.darkText,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DefaultCategoryTile extends StatelessWidget {
  final _DefaultCat cat;
  const _DefaultCategoryTile({required this.cat});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  cat.color.withValues(alpha: 0.15),
                  cat.color.withValues(alpha: 0.06),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: cat.color.withValues(alpha: 0.2)),
              boxShadow: [
                BoxShadow(
                  color: cat.color.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(cat.icon, size: 28, color: cat.color),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: 72,
            child: Text(
              cat.title,
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: MykywaColors.darkText,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// ── SUBCATEGORY SCREEN (Rabbit Hole) ───────────────────────────
// ═══════════════════════════════════════════════════════════════

class _SubCategoryScreen extends StatelessWidget {
  final LibraryCategoryModel parentCategory;
  final String cropId;
  final CropRepository cropRepo;

  const _SubCategoryScreen({
    required this.parentCategory,
    required this.cropId,
    required this.cropRepo,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        title: Text(parentCategory.title,
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: MykywaColors.accentGreen,
      ),
      body: StreamBuilder<List<LibraryCategoryModel>>(
        stream: cropRepo.getChildCategories(parentCategory.id),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return _buildGridShimmer();
          }

          final children = snap.data ?? [];

          if (children.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: MykywaColors.accentGreen.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.folder_open_outlined,
                      size: 48,
                      color: MykywaColors.accentGreen.withValues(alpha: 0.5),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Contenido próximamente',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: MykywaColors.greyText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Los subtemas para ${parentCategory.title}\naparecerán aquí',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: MykywaColors.greyText,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return GridView.builder(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 0.85,
              crossAxisSpacing: 12,
              mainAxisSpacing: 16,
            ),
            itemCount: children.length,
            itemBuilder: (ctx, i) {
              final child = children[i];
              return _SubCategoryCard(
                category: child,
                onTap: () {
                  // Recursive drill-down
                  Navigator.push(
                    ctx,
                    MaterialPageRoute(
                      builder: (_) => _SubCategoryScreen(
                        parentCategory: child,
                        cropId: cropId,
                        cropRepo: cropRepo,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildGridShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade200,
      highlightColor: Colors.grey.shade50,
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          childAspectRatio: 0.85,
          crossAxisSpacing: 12,
          mainAxisSpacing: 16,
        ),
        itemCount: 9,
        itemBuilder: (_, _) => Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}

class _SubCategoryCard extends StatelessWidget {
  final LibraryCategoryModel category;
  final VoidCallback onTap;

  const _SubCategoryCard({required this.category, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(
            color: MykywaColors.accentGreen.withValues(alpha: 0.12),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon or emoji
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    MykywaColors.accentGreen.withValues(alpha: 0.15),
                    MykywaColors.accentGreen.withValues(alpha: 0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: category.iconUrl != null && category.iconUrl!.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: CachedNetworkImage(
                        imageUrl: category.iconUrl!,
                        fit: BoxFit.cover,
                      ),
                    )
                  : Center(
                      child: Text(
                        category.iconEmoji ?? '📄',
                        style: const TextStyle(fontSize: 22),
                      ),
                    ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                category.title,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: MykywaColors.darkText,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// ── CROP POST COMPOSER ─────────────────────────────────────────
// ═══════════════════════════════════════════════════════════════

class _CropPostComposer extends StatelessWidget {
  final String cropName;
  const _CropPostComposer({required this.cropName});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: MykywaColors.accentGreen.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.edit_outlined,
                size: 18, color: MykywaColors.accentGreen),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '¿Quieres compartir algo de $cropName?',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: MykywaColors.greyText,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: MykywaColors.primaryYellow,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.camera_alt, size: 18, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// ── FEED TAB DELEGATE ──────────────────────────────────────────
// ═══════════════════════════════════════════════════════════════

class _FeedTabDelegate extends SliverPersistentHeaderDelegate {
  final TabController tabController;

  _FeedTabDelegate({required this.tabController});

  @override
  double get minExtent => 52;
  @override
  double get maxExtent => 52;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: overlapsContent
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: TabBar(
        controller: tabController,
        indicatorColor: MykywaColors.accentGreen,
        indicatorWeight: 3,
        labelColor: MykywaColors.accentGreen,
        unselectedLabelColor: MykywaColors.greyText,
        labelStyle: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        tabs: const [
          Tab(text: 'Recientes'),
          Tab(text: 'Destacados'),
          Tab(text: 'Comprar'),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _FeedTabDelegate oldDelegate) => false;
}

// ═══════════════════════════════════════════════════════════════
// ── FEED TABS ──────────────────────────────────────────────────
// ═══════════════════════════════════════════════════════════════

class _RecientesTab extends StatelessWidget {
  final String cropId;
  final CropRepository cropRepo;

  const _RecientesTab({required this.cropId, required this.cropRepo});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<PostModel>>(
      stream: cropRepo.getCropPosts(cropId),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return _buildFeedShimmer();
        }

        final posts = snap.data ?? [];
        if (posts.isEmpty) return _buildEmptyFeed('No hay publicaciones aún');

        return ListView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(top: 8, bottom: 80),
          itemCount: posts.length,
          itemBuilder: (ctx, i) => PostCard(
            post: posts[i],
            onTap: () => Navigator.push(
              ctx,
              MaterialPageRoute(
                builder: (_) => PostDetailScreen(post: posts[i]),
              ),
            ),
            onCommentTap: () => showModalBottomSheet(
              context: ctx,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => CommentSheet(post: posts[i]),
            ),
          ),
        );
      },
    );
  }
}

class _DestacadosTab extends StatelessWidget {
  final String cropId;
  final CropRepository cropRepo;

  const _DestacadosTab({required this.cropId, required this.cropRepo});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<PostModel>>(
      stream: cropRepo.getCropTopPosts(cropId),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return _buildFeedShimmer();
        }

        final posts = snap.data ?? [];
        if (posts.isEmpty) {
          return _buildEmptyFeed('No hay publicaciones destacadas');
        }

        return ListView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(top: 8, bottom: 80),
          itemCount: posts.length,
          itemBuilder: (ctx, i) => PostCard(
            post: posts[i],
            onTap: () => Navigator.push(
              ctx,
              MaterialPageRoute(
                builder: (_) => PostDetailScreen(post: posts[i]),
              ),
            ),
            onCommentTap: () => showModalBottomSheet(
              context: ctx,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => CommentSheet(post: posts[i]),
            ),
          ),
        );
      },
    );
  }
}

class _ComprarTab extends StatelessWidget {
  final String cropId;
  final CropRepository cropRepo;

  const _ComprarTab({required this.cropId, required this.cropRepo});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ProductModel>>(
      stream: cropRepo.getCropProducts(cropId),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return _buildFeedShimmer();
        }

        final products = snap.data ?? [];
        if (products.isEmpty) {
          return _buildEmptyFeed('No hay productos disponibles');
        }

        return GridView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.72,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: products.length,
          itemBuilder: (ctx, i) => _ProductCard(product: products[i]),
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// ── PRODUCT CARD (Marketplace) ─────────────────────────────────
// ═══════════════════════════════════════════════════════════════

class _ProductCard extends StatelessWidget {
  final ProductModel product;
  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product image
          Expanded(
            flex: 3,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CachedNetworkImage(
                  imageUrl: product.imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (_, _) => Shimmer.fromColors(
                    baseColor: Colors.grey.shade200,
                    highlightColor: Colors.grey.shade50,
                    child: Container(color: Colors.white),
                  ),
                  errorWidget: (_, _, _) => Container(
                    color: MykywaColors.lightGrey,
                    child: const Icon(Icons.image_outlined,
                        color: MykywaColors.greyText),
                  ),
                ),
                // Price badge
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: MykywaColors.accentGreen,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: MykywaColors.accentGreen.withValues(alpha: 0.3),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    child: Text(
                      '\$${product.price.toStringAsFixed(0)}',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Product info
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: MykywaColors.darkText,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: product.type == ProductType.service
                              ? const Color(0xFFE3F2FD)
                              : MykywaColors.lightGreen,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          product.type == ProductType.service
                              ? 'Servicio'
                              : 'Producto',
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: product.type == ProductType.service
                                ? const Color(0xFF1565C0)
                                : MykywaColors.accentGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// ── SHARED HELPERS ─────────────────────────────────────────────
// ═══════════════════════════════════════════════════════════════

Widget _buildFeedShimmer() {
  return Shimmer.fromColors(
    baseColor: Colors.grey.shade200,
    highlightColor: Colors.grey.shade50,
    child: ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: 3,
      itemBuilder: (_, _) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Container(
          height: 180,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    ),
  );
}

Widget _buildEmptyFeed(String message) {
  return Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: MykywaColors.lightGreen,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.eco_outlined,
            size: 44,
            color: MykywaColors.accentGreen.withValues(alpha: 0.5),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          message,
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: MykywaColors.greyText,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Sé el primero en publicar',
          style: GoogleFonts.inter(fontSize: 13, color: MykywaColors.greyText),
        ),
      ],
    ),
  );
}
