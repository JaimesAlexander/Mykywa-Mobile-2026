import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:mykywa_mobile/models/user_model.dart';
import 'package:mykywa_mobile/repositories/profile_repository.dart';
import 'package:mykywa_mobile/services/auth_service.dart';
import 'package:mykywa_mobile/services/seed_service.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';

/// Full-screen drawer menu matching Menú – 2.png mockup.
/// Sections: user header, quick-links, crop categories, fauna, solutions, settings.
class MykywaDrawer extends StatelessWidget {
  final VoidCallback? onNavigateToProfile;

  const MykywaDrawer({super.key, this.onNavigateToProfile});

  @override
  Widget build(BuildContext context) {
    final uid = AuthService().currentUser?.uid;

    return Drawer(
      backgroundColor: MykywaColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(left: Radius.circular(24)),
      ),
      child: SafeArea(
        child: uid == null
            ? _buildSignedOutState(context)
            : StreamBuilder<UserModel?>(
                stream: ProfileRepository().getUserStream(uid),
                builder: (context, snap) {
                  final user = snap.data;
                  return ListView(
                    padding: EdgeInsets.zero,
                    physics: const BouncingScrollPhysics(),
                    children: [
                      _buildUserHeader(context, user),
                      const SizedBox(height: 8),
                      _buildQuickLinks(context),
                      const Divider(height: 24, indent: 20, endIndent: 20),
                      _buildCropCategories(context),
                      const SizedBox(height: 16),
                      _buildFaunaCategories(context),
                      const Divider(height: 24, indent: 20, endIndent: 20),
                      _buildSolutions(context),
                      const Divider(height: 24, indent: 20, endIndent: 20),
                      _buildSettings(context),
                      const SizedBox(height: 16),
                      Center(
                        child: Text(
                          'v0.2.0 (build 2)',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: MykywaColors.greyText.withValues(alpha: 0.6),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  );
                },
              ),
      ),
    );
  }

  // ─── User Header ────────────────────────────────────────────

  Widget _buildUserHeader(BuildContext context, UserModel? user) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 16, 8),
      child: Row(
        children: [
          // Avatar
          CircleAvatar(
            radius: 26,
            backgroundColor: MykywaColors.lightGrey,
            backgroundImage: user?.photoURL != null && user!.photoURL!.isNotEmpty
                ? CachedNetworkImageProvider(user.photoURL!)
                : null,
            child: user?.photoURL == null || user!.photoURL!.isEmpty
                ? const Icon(Icons.person, color: MykywaColors.greyText, size: 28)
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.displayName ?? 'Usuario',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: MykywaColors.darkText,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                    onNavigateToProfile?.call();
                  },
                  child: Text(
                    'ver perfil',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: MykywaColors.greyText,
                    ),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: MykywaColors.greyText),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  // ─── Quick Links ────────────────────────────────────────────

  Widget _buildQuickLinks(BuildContext context) {
    return Column(
      children: [
        _DrawerMenuItem(
          icon: Icons.storefront_outlined,
          iconColor: MykywaColors.primaryYellow,
          label: 'Tienda',
          onTap: () => Navigator.pop(context),
        ),
        _DrawerMenuItem(
          icon: Icons.people_outline,
          iconColor: const Color(0xFF7E57C2),
          label: 'Seguidores',
          onTap: () => Navigator.pop(context),
        ),
        _DrawerMenuItem(
          icon: Icons.library_books_outlined,
          iconColor: const Color(0xFF42A5F5),
          label: 'Mi Biblioteca',
          badge: '12',
          onTap: () => Navigator.pop(context),
        ),
        _DrawerMenuItem(
          icon: Icons.flag_outlined,
          iconColor: const Color(0xFFEF5350),
          label: 'Páginas',
          onTap: () => Navigator.pop(context),
        ),
        _DrawerMenuItem(
          icon: Icons.headset_mic_outlined,
          iconColor: const Color(0xFF66BB6A),
          label: 'Asesoría',
          onTap: () => Navigator.pop(context),
        ),
      ],
    );
  }

  // ─── Crop Categories ───────────────────────────────────────

  Widget _buildCropCategories(BuildContext context) {
    final categories = [
      _CategoryItem('Frutales', '🍎'),
      _CategoryItem('Aromáticas', '🌿'),
      _CategoryItem('Cereales', '🌾'),
      _CategoryItem('Hongos', '🍄'),
      _CategoryItem('Algas', '🌱'),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'CULTIVOS',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: MykywaColors.greyText,
                  letterSpacing: 1.0,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Text(
                  'Ver todos',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: MykywaColors.primaryYellow,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 70,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (context, index) => const SizedBox(width: 16),
              itemBuilder: (_, i) => _buildCategoryPill(categories[i]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryPill(_CategoryItem item) {
    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: MykywaColors.lightGrey,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(item.emoji, style: const TextStyle(fontSize: 24)),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          item.label,
          style: GoogleFonts.inter(fontSize: 10, color: MykywaColors.darkText),
        ),
      ],
    );
  }

  // ─── Fauna Categories ──────────────────────────────────────

  Widget _buildFaunaCategories(BuildContext context) {
    final fauna = [
      _CategoryItem('Equinos', '🐴'),
      _CategoryItem('Porcinos', '🐷'),
      _CategoryItem('Aves', '🐔'),
      _CategoryItem('Bovinos', '🐄'),
      _CategoryItem('Insectos', '🐝'),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'FAUNA',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: MykywaColors.greyText,
                  letterSpacing: 1.0,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Text(
                  'Ver todos',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: MykywaColors.primaryYellow,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 70,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: fauna.length,
              separatorBuilder: (context, index) => const SizedBox(width: 16),
              itemBuilder: (_, i) => _buildCategoryPill(fauna[i]),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Solutions ─────────────────────────────────────────────

  Widget _buildSolutions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'SOLUCIONES',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: MykywaColors.greyText,
              letterSpacing: 1.0,
            ),
          ),
        ),
        const SizedBox(height: 4),
        _DrawerMenuItem(
          icon: Icons.eco_outlined,
          iconColor: MykywaColors.accentGreen,
          label: 'Cultivos',
          onTap: () => Navigator.pop(context),
        ),
        _DrawerMenuItem(
          icon: Icons.pets_outlined,
          iconColor: const Color(0xFF8D6E63),
          label: 'Animales',
          onTap: () => Navigator.pop(context),
        ),
        _DrawerMenuItem(
          icon: Icons.business_outlined,
          iconColor: const Color(0xFF42A5F5),
          label: 'Organizaciones',
          onTap: () => Navigator.pop(context),
        ),
      ],
    );
  }

  // ─── Settings ──────────────────────────────────────────────

  Widget _buildSettings(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'VER MÁS',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: MykywaColors.greyText,
              letterSpacing: 1.0,
            ),
          ),
        ),
        const SizedBox(height: 4),
        _DrawerMenuItem(
          icon: Icons.settings_outlined,
          iconColor: MykywaColors.greyText,
          label: 'Configuración',
          onTap: () => Navigator.pop(context),
        ),
        _DrawerMenuItem(
          icon: Icons.help_outline,
          iconColor: MykywaColors.greyText,
          label: 'Ayuda y soporte',
          onTap: () => Navigator.pop(context),
        ),
        _DrawerMenuItem(
          icon: Icons.description_outlined,
          iconColor: MykywaColors.greyText,
          label: 'Términos y condiciones',
          onTap: () => Navigator.pop(context),
        ),
        _DrawerMenuItem(
          icon: Icons.grass_outlined,
          iconColor: MykywaColors.accentGreen,
          label: 'Seed Demo Data',
          onTap: () {
            Navigator.pop(context);
            _runSeed(context);
          },
        ),
        _DrawerMenuItem(
          icon: Icons.logout,
          iconColor: Colors.red.shade400,
          label: 'Cerrar sesión',
          labelColor: Colors.red.shade400,
          onTap: () {
            Navigator.pop(context);
            AuthService().signOut();
          },
        ),
      ],
    );
  }

  void _runSeed(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      const SnackBar(content: Text('Seeding demo data...')),
    );
    try {
      await SeedService().seedDemoData();
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Data Seeded Successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('Seed failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildSignedOutState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_off_outlined, size: 48, color: MykywaColors.greyText),
          const SizedBox(height: 16),
          Text(
            'No has iniciado sesión',
            style: GoogleFonts.poppins(fontSize: 16, color: MykywaColors.greyText),
          ),
        ],
      ),
    );
  }
}

// ─── Helpers ──────────────────────────────────────────────────

class _DrawerMenuItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final Color? labelColor;
  final String? badge;
  final VoidCallback onTap;

  const _DrawerMenuItem({
    required this.icon,
    required this.iconColor,
    required this.label,
    this.labelColor,
    this.badge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          children: [
            Icon(icon, size: 22, color: iconColor),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: labelColor ?? MykywaColors.darkText,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            if (badge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: MykywaColors.primaryYellow,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badge!,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CategoryItem {
  final String label;
  final String emoji;
  _CategoryItem(this.label, this.emoji);
}
