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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: GoogleFonts.inter(color: Colors.white, fontSize: 16),
                decoration: InputDecoration(
                  hintText: 'Buscar cultivo...',
                  hintStyle: GoogleFonts.inter(color: Colors.white70),
                  border: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
                onChanged: (v) => setState(() => _searchQuery = v),
              )
            : Text('Cultivos', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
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
        stream: _cropRepo.getCrops(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildShimmerLoading();
          }

          final allCrops = snapshot.data ?? [];

          if (allCrops.isEmpty) {
            return _buildEmptyState();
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
            filteredCrops = filteredCrops.where((c) => c.category == _selectedCategory).toList();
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

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Category chips
              if (categories.isNotEmpty) _buildCategoryChips(categories),
              // Section header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Text(
                  _selectedCategory ?? 'TODOS',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: MykywaColors.greyText,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              // Crops grid
              Expanded(
                child: filteredCrops.isEmpty
                    ? Center(
                        child: Text(
                          'No se encontraron cultivos',
                          style: GoogleFonts.inter(color: MykywaColors.greyText),
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.all(16),
                        physics: const BouncingScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          childAspectRatio: 0.82,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 16,
                        ),
                        itemCount: filteredCrops.length,
                        itemBuilder: (context, index) {
                          return _CropGridItem(
                            crop: filteredCrops[index],
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CropDetailScreen(crop: filteredCrops[index]),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCategoryChips(List<String> categories) {
    return SizedBox(
      height: 50,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          _buildChip('Todos', _selectedCategory == null, () {
            setState(() => _selectedCategory = null);
          }),
          ...categories.map((cat) => _buildChip(cat, _selectedCategory == cat, () {
                setState(() => _selectedCategory = cat);
              })),
        ],
      ),
    );
  }

  Widget _buildChip(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? MykywaColors.primaryYellow : MykywaColors.lightGrey,
            borderRadius: BorderRadius.circular(20),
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
            child: Icon(Icons.grass_outlined, size: 52, color: MykywaColors.primaryYellow),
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
        padding: const EdgeInsets.all(16),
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
          // Circular image like the mockup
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
                    child: const Icon(Icons.grass, color: MykywaColors.accentGreen, size: 32),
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
