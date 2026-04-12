import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import 'package:mykywa_mobile/models/crop_model.dart';
import 'package:mykywa_mobile/repositories/crop_repository.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';
import 'package:mykywa_mobile/features/crops/crop_detail_screen.dart';
import 'package:mykywa_mobile/features/crops/add_crop_screen.dart';
import 'package:mykywa_mobile/services/auth_service.dart';

class CropScreen extends StatefulWidget {
  const CropScreen({super.key});

  @override
  State<CropScreen> createState() => _CropScreenState();
}

class _CropScreenState extends State<CropScreen> {
  final CropRepository _cropRepo = CropRepository();
  String? _selectedCategory;
  String _searchQuery = '';
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  Key _streamKey = UniqueKey();

  void _retry() => setState(() => _streamKey = UniqueKey());

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MykywaColors.white,
      floatingActionButton: AuthService().currentUser != null
          ? FloatingActionButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddCropScreen()),
              ),
              child: const Icon(Icons.add),
            )
          : null,
      body: StreamBuilder<List<CropModel>>(
        key: _streamKey,
        stream: _cropRepo.getCrops(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildShimmerLoading();
          }

          if (snapshot.hasError) {
            debugPrint('CropScreen error: ${snapshot.error}');
            return _buildErrorState();
          }

          final allCrops = snapshot.data ?? [];

          if (allCrops.isEmpty) {
            return _buildEmptyWithHeader();
          }

          // Extract categories
          final categories = allCrops
              .map((c) => c.category)
              .where((c) => c.isNotEmpty)
              .toSet()
              .toList()
            ..sort();

          // Filter crops
          var filteredCrops = allCrops;
          if (_selectedCategory != null) {
            filteredCrops = filteredCrops
                .where((c) => c.category == _selectedCategory)
                .toList();
          }
          if (_searchQuery.isNotEmpty) {
            final q = _searchQuery.toLowerCase();
            filteredCrops = filteredCrops
                .where((c) =>
                    c.name.toLowerCase().contains(q) ||
                    c.scientificName.toLowerCase().contains(q) ||
                    c.commonNames.any((n) => n.toLowerCase().contains(q)))
                .toList();
          }

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // ── Gradient header ─────────────────────────────
              _buildGradientHeader(),

              // ── Page title ──────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: _isSearching
                      ? _buildSearchField()
                      : Text(
                          'Cultivos',
                          style: GoogleFonts.poppins(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: MykywaColors.darkText,
                          ),
                        ),
                ),
              ),

              // ── "DE TU INTERÉS" category pills ─────────────
              if (categories.isNotEmpty && !_isSearching)
                SliverToBoxAdapter(
                  child: _buildInterestSection(categories),
                ),

              // ── "TODOS" section header ─────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                  child: Text(
                    _selectedCategory?.toUpperCase() ?? 'TODOS',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: MykywaColors.greyText,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ),

              // ── Crop grid ──────────────────────────────────
              filteredCrops.isEmpty
                  ? SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Text(
                          'No se encontraron cultivos',
                          style: GoogleFonts.inter(color: MykywaColors.greyText),
                        ),
                      ),
                    )
                  : SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          childAspectRatio: 0.82,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 16,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => _CropGridItem(
                            crop: filteredCrops[index],
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    CropDetailScreen(crop: filteredCrops[index]),
                              ),
                            ),
                          ),
                          childCount: filteredCrops.length,
                        ),
                      ),
                    ),

              const SliverToBoxAdapter(child: SizedBox(height: 80)),
            ],
          );
        },
      ),
    );
  }

  // ── Gradient header ─────────────────────────────────────────

  Widget _buildGradientHeader() {
    final topPadding = MediaQuery.of(context).padding.top;
    return SliverToBoxAdapter(
      child: Container(
        padding: EdgeInsets.only(top: topPadding),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF5C51B), Color(0xFFFFD54F)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
          boxShadow: [
            BoxShadow(
              color: Color(0x30000000),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 12, 16),
          child: Row(
            children: [
              Text(
                'Agromapp',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: Icon(
                  _isSearching ? Icons.close : Icons.search,
                  color: Colors.white,
                ),
                onPressed: () {
                  setState(() {
                    _isSearching = !_isSearching;
                    if (!_isSearching) {
                      _searchQuery = '';
                      _searchController.clear();
                    }
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      autofocus: true,
      style: GoogleFonts.inter(fontSize: 16, color: MykywaColors.darkText),
      decoration: InputDecoration(
        hintText: 'Buscar cultivo...',
        hintStyle: GoogleFonts.inter(color: MykywaColors.greyText),
        prefixIcon: const Icon(Icons.search, color: MykywaColors.greyText),
        filled: true,
        fillColor: MykywaColors.lightGrey,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      ),
      onChanged: (v) => setState(() => _searchQuery = v),
    );
  }

  // ── Interest / category pills ───────────────────────────────

  Widget _buildInterestSection(List<String> categories) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
          child: Text(
            'DE TU INTERÉS',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: MykywaColors.greyText,
              letterSpacing: 1.0,
            ),
          ),
        ),
        SizedBox(
          height: 42,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _buildPillChip('Todos', _selectedCategory == null, () {
                setState(() => _selectedCategory = null);
              }),
              ...categories.map((cat) => _buildPillChip(
                    cat,
                    _selectedCategory == cat,
                    () => setState(() => _selectedCategory = cat),
                  )),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPillChip(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? MykywaColors.primaryYellow : MykywaColors.lightGrey,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? MykywaColors.primaryYellow : Colors.grey.shade300,
              width: 0.5,
            ),
          ),
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: selected ? Colors.white : MykywaColors.darkText,
            ),
          ),
        ),
      ),
    );
  }

  // ── States ──────────────────────────────────────────────────

  Widget _buildEmptyWithHeader() {
    final topPadding = MediaQuery.of(context).padding.top;
    return Column(
      children: [
        Container(
          padding: EdgeInsets.only(top: topPadding),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFF5C51B), Color(0xFFFFD54F)],
            ),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 12, 16),
            child: Row(
              children: [
                Text('Agromapp',
                    style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
              ],
            ),
          ),
        ),
        Expanded(child: _buildEmptyState()),
      ],
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: MykywaColors.lightYellow,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.cloud_off_outlined,
                  size: 48, color: MykywaColors.primaryYellow),
            ),
            const SizedBox(height: 20),
            Text(
              'No se pudo cargar los cultivos',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: MykywaColors.greyText,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Intenta de nuevo más tarde',
              style: GoogleFonts.inter(fontSize: 13, color: MykywaColors.greyText),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _retry,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: MykywaColors.lightYellow,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.grass_outlined,
                size: 52, color: MykywaColors.primaryYellow),
          ),
          const SizedBox(height: 20),
          Text(
            'No hay cultivos aún',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: MykywaColors.greyText,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Los cultivos aparecerán aquí',
            style: GoogleFonts.inter(fontSize: 13, color: MykywaColors.greyText),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade200,
      highlightColor: Colors.grey.shade50,
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 120, 16, 16),
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          childAspectRatio: 0.82,
          crossAxisSpacing: 12,
          mainAxisSpacing: 16,
        ),
        itemCount: 9,
        itemBuilder: (context, index) => Column(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(height: 8),
            Container(width: 60, height: 12, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

class _CropGridItem extends StatelessWidget {
  final CropModel crop;
  final VoidCallback onTap;

  const _CropGridItem({required this.crop, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Hero(
            tag: 'crop_${crop.id}',
            child: Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipOval(
                child: CachedNetworkImage(
                  imageUrl: crop.imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (ctx, url) => Container(
                    color: MykywaColors.lightGrey,
                    child: const Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: MykywaColors.primaryYellow,
                        ),
                      ),
                    ),
                  ),
                  errorWidget: (ctx, url, err) => Container(
                    color: MykywaColors.lightGreen,
                    child: const Icon(Icons.grass,
                        color: MykywaColors.accentGreen, size: 32),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            crop.name,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: MykywaColors.darkText,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
