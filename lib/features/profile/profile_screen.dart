import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import 'package:mykywa_mobile/models/user_model.dart';
import 'package:mykywa_mobile/models/post_model.dart';
import 'package:mykywa_mobile/models/product_model.dart';
import 'package:mykywa_mobile/repositories/profile_repository.dart';
import 'package:mykywa_mobile/services/auth_service.dart';
import 'package:mykywa_mobile/features/wallet/wallet_screen.dart';
import 'package:mykywa_mobile/features/community/post_card.dart';
import 'package:mykywa_mobile/features/community/post_detail_screen.dart';
import 'package:mykywa_mobile/features/community/comment_sheet.dart';
import 'package:mykywa_mobile/features/profile/edit_profile_screen.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with TickerProviderStateMixin {
  final _profileRepo = ProfileRepository();
  late TabController _tabController;

  String? get _currentUid => AuthService().currentUser?.uid;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final uid = _currentUid;
    if (uid == null) {
      return const Scaffold(
        body: Center(child: Text('No has iniciado sesión')),
      );
    }

    return StreamBuilder<UserModel?>(
      stream: _profileRepo.getUserStream(uid),
      builder: (context, userSnap) {
        final user = userSnap.data;

        return Scaffold(
          backgroundColor: const Color(0xFFFAFAFA),
          body: user == null
              ? const Center(
                  child: CircularProgressIndicator(
                      color: MykywaColors.primaryYellow))
              : NestedScrollView(
                  physics: const BouncingScrollPhysics(),
                  headerSliverBuilder: (context, innerBoxIsScrolled) {
                    return [
                      // ── Collapsible cover + avatar header ─────
                      SliverToBoxAdapter(
                        child: _ProfileHeader(
                          user: user,
                          profileRepo: _profileRepo,
                          onEdit: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EditProfileScreen(user: user),
                            ),
                          ),
                          onMenu: () => _showProfileMenu(context, user),
                        ),
                      ),
                      // ── Pinned tab bar ────────────────────────
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: _PremiumTabDelegate(
                            tabController: _tabController),
                      ),
                    ];
                  },
                  body: TabBarView(
                    controller: _tabController,
                    children: [
                      _PublicacionesTab(uid: uid, user: user),
                      _GaleriaTab(uid: uid),
                      _ProductosTab(uid: uid),
                      _InfoTab(user: user),
                    ],
                  ),
                ),
        );
      },
    );
  }

  void _showProfileMenu(BuildContext context, UserModel user) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 12),
          _MenuTile(
            icon: Icons.edit_outlined,
            label: 'Editar perfil',
            onTap: () {
              Navigator.pop(sheetCtx);
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => EditProfileScreen(user: user)),
              );
            },
          ),
          _MenuTile(
            icon: Icons.account_balance_wallet_outlined,
            label: 'Billetera',
            onTap: () {
              Navigator.pop(sheetCtx);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const WalletScreen()),
              );
            },
          ),
          _MenuTile(
            icon: Icons.bookmark_outline,
            label: 'Publicaciones guardadas',
            onTap: () => Navigator.pop(sheetCtx),
          ),
          _MenuTile(
            icon: Icons.settings_outlined,
            label: 'Configuración',
            onTap: () => Navigator.pop(sheetCtx),
          ),
          const Divider(indent: 16, endIndent: 16),
          _MenuTile(
            icon: Icons.logout,
            label: 'Cerrar sesión',
            color: Colors.red,
            onTap: () {
              Navigator.pop(sheetCtx);
              AuthService().signOut();
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// ── Profile Header ─────────────────────────────────────────────
// ═══════════════════════════════════════════════════════════════

class _ProfileHeader extends StatelessWidget {
  final UserModel user;
  final ProfileRepository profileRepo;
  final VoidCallback onEdit;
  final VoidCallback onMenu;

  const _ProfileHeader({
    required this.user,
    required this.profileRepo,
    required this.onEdit,
    required this.onMenu,
  });

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final hasCover = user.coverURL != null && user.coverURL!.isNotEmpty;

    return Column(
      children: [
        // ── Cover + Avatar ──────────────────────────────────
        Stack(
          clipBehavior: Clip.none,
          children: [
            // Cover image or gradient
            Container(
              height: 180 + topPadding,
              width: double.infinity,
              decoration: hasCover
                  ? null
                  : const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFFF5C51B), Color(0xFFFFD54F)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
              child: hasCover
                  ? CachedNetworkImage(
                      imageUrl: user.coverURL!,
                      fit: BoxFit.cover,
                      placeholder: (_, _) => Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFFF5C51B), Color(0xFFFFD54F)],
                          ),
                        ),
                      ),
                    )
                  : null,
            ),

            // Top bar icons
            Positioned(
              top: topPadding + 8,
              left: 8,
              right: 8,
              child: Row(
                children: [
                  Text(
                    'Mi Perfil',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  _HeaderIconButton(
                    icon: Icons.edit_outlined,
                    onTap: onEdit,
                  ),
                  const SizedBox(width: 4),
                  _HeaderIconButton(
                    icon: Icons.more_vert,
                    onTap: onMenu,
                  ),
                ],
              ),
            ),

            // Avatar
            Positioned(
              bottom: -50,
              left: 0,
              right: 0,
              child: Center(
                child: Hero(
                  tag: 'profile_avatar_${user.uid}',
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                      boxShadow: [
                        BoxShadow(
                          color: MykywaColors.primaryYellow
                              .withValues(alpha: 0.3),
                          blurRadius: 16,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 52,
                          backgroundColor: MykywaColors.lightGrey,
                          backgroundImage: user.photoURL != null &&
                                  user.photoURL!.isNotEmpty
                              ? CachedNetworkImageProvider(user.photoURL!)
                              : null,
                          child: user.photoURL == null ||
                                  user.photoURL!.isEmpty
                              ? const Icon(Icons.person,
                                  size: 52, color: MykywaColors.greyText)
                              : null,
                        ),
                        // Camera badge
                        Positioned(
                          bottom: 2,
                          right: 2,
                          child: GestureDetector(
                            onTap: onEdit,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: MykywaColors.primaryYellow,
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: Colors.white, width: 2),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black
                                        .withValues(alpha: 0.15),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Icon(Icons.camera_alt,
                                  size: 14, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 58),

        // ── Name + Identity ─────────────────────────────────
        Text(
          user.displayName,
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: MykywaColors.darkText,
            letterSpacing: -0.3,
          ),
        ),
        if (user.activityTitle.isNotEmpty) ...[
          const SizedBox(height: 2),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
            decoration: BoxDecoration(
              color: MykywaColors.primaryYellow.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              user.activityTitle,
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: MykywaColors.primaryYellow,
              ),
            ),
          ),
        ],
        if (user.location.isNotEmpty) ...[
          const SizedBox(height: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.location_on,
                  size: 14, color: MykywaColors.greyText),
              const SizedBox(width: 3),
              Text(
                user.location,
                style: GoogleFonts.inter(
                    fontSize: 12, color: MykywaColors.greyText),
              ),
            ],
          ),
        ],
        if (user.bio.isNotEmpty) ...[
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              user.bio,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: MykywaColors.greyText,
                height: 1.5,
              ),
            ),
          ),
        ],

        const SizedBox(height: 20),

        // ── Stats Row (animated) ────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: StreamBuilder<int>(
                    stream: profileRepo.getUserPostCount(user.uid),
                    builder: (_, snap) => _AnimatedStat(
                      value: snap.data ?? 0,
                      label: 'Publicaciones',
                      icon: Icons.article_outlined,
                    ),
                  ),
                ),
                Container(width: 1, height: 36, color: Colors.grey.shade200),
                Expanded(
                  child: StreamBuilder<int>(
                    stream: profileRepo.getFollowersCount(user.uid),
                    builder: (_, snap) => _AnimatedStat(
                      value: snap.data ?? 0,
                      label: 'Seguidores',
                      icon: Icons.people_outline,
                    ),
                  ),
                ),
                Container(width: 1, height: 36, color: Colors.grey.shade200),
                Expanded(
                  child: StreamBuilder<int>(
                    stream: profileRepo.getUserProductCount(user.uid),
                    builder: (_, snap) => _AnimatedStat(
                      value: snap.data ?? 0,
                      label: 'Productos',
                      icon: Icons.storefront_outlined,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // ── Wallet card ─────────────────────────────────────
        _WalletCard(uid: user.uid),

        const SizedBox(height: 16),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// ── Animated Stat Counter ──────────────────────────────────────
// ═══════════════════════════════════════════════════════════════

class _AnimatedStat extends StatelessWidget {
  final int value;
  final String label;
  final IconData icon;

  const _AnimatedStat({
    required this.value,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 18, color: MykywaColors.primaryYellow),
        const SizedBox(height: 4),
        TweenAnimationBuilder<int>(
          tween: IntTween(begin: 0, end: value),
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeOutCubic,
          builder: (_, val, _) => Text(
            _formatCount(val),
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: MykywaColors.darkText,
            ),
          ),
        ),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11,
            color: MykywaColors.greyText,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  String _formatCount(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

// ═══════════════════════════════════════════════════════════════
// ── Publicaciones Tab (full PostCards) ──────────────────────────
// ═══════════════════════════════════════════════════════════════

class _PublicacionesTab extends StatelessWidget {
  final String uid;
  final UserModel user;

  const _PublicacionesTab({required this.uid, required this.user});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<PostModel>>(
      stream: ProfileRepository().getUserPosts(uid),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
                color: MykywaColors.primaryYellow, strokeWidth: 2),
          );
        }
        final posts = snap.data ?? [];
        if (posts.isEmpty) return _emptyState('No hay publicaciones aún');
        return ListView.builder(
          padding: const EdgeInsets.only(top: 8, bottom: 80),
          itemCount: posts.length,
          itemBuilder: (_, i) {
            final post = posts[i];
            return PostCard(
              post: post,
              author: user,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      PostDetailScreen(post: post, author: user),
                ),
              ),
              onCommentTap: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => CommentSheet(post: post),
              ),
            );
          },
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// ── Galería Tab (Hive Grid) ────────────────────────────────────
// ═══════════════════════════════════════════════════════════════

class _GaleriaTab extends StatelessWidget {
  final String uid;

  const _GaleriaTab({required this.uid});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<PostModel>>(
      stream: ProfileRepository().getUserPosts(uid),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
                color: MykywaColors.primaryYellow, strokeWidth: 2),
          );
        }
        final posts = (snap.data ?? [])
            .where((p) => p.imageUrl != null && p.imageUrl!.isNotEmpty)
            .toList();
        if (posts.isEmpty) {
          return _emptyState('No hay fotos aún');
        }

        // Staggered masonry grid
        return GridView.builder(
          padding: const EdgeInsets.all(8),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 4,
            mainAxisSpacing: 4,
          ),
          itemCount: posts.length,
          itemBuilder: (context, index) {
            final post = posts[index];
            return GestureDetector(
              onTap: () => _openMediaViewer(context, posts, index),
              child: Hero(
                tag: 'gallery_${post.id}',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(
                    // Alternate rounded corners for visual variety
                    index % 5 == 0 ? 16 : 4,
                  ),
                  child: CachedNetworkImage(
                    imageUrl: post.imageUrl!,
                    fit: BoxFit.cover,
                    placeholder: (_, _) => Shimmer.fromColors(
                      baseColor: Colors.grey.shade200,
                      highlightColor: Colors.grey.shade50,
                      child: Container(color: Colors.white),
                    ),
                    errorWidget: (_, _, _) => Container(
                      color: MykywaColors.lightGrey,
                      child: const Icon(Icons.broken_image,
                          color: MykywaColors.greyText),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _openMediaViewer(
      BuildContext context, List<PostModel> posts, int initial) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _FullScreenGallery(posts: posts, initial: initial),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// ── Full Screen Gallery Viewer ─────────────────────────────────
// ═══════════════════════════════════════════════════════════════

class _FullScreenGallery extends StatefulWidget {
  final List<PostModel> posts;
  final int initial;

  const _FullScreenGallery({required this.posts, required this.initial});

  @override
  State<_FullScreenGallery> createState() => _FullScreenGalleryState();
}

class _FullScreenGalleryState extends State<_FullScreenGallery> {
  late PageController _pageCtrl;
  late int _current;

  @override
  void initState() {
    super.initState();
    _current = widget.initial;
    _pageCtrl = PageController(initialPage: _current);
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          '${_current + 1} / ${widget.posts.length}',
          style: GoogleFonts.inter(fontSize: 14),
        ),
        centerTitle: true,
      ),
      body: PageView.builder(
        controller: _pageCtrl,
        itemCount: widget.posts.length,
        onPageChanged: (i) => setState(() => _current = i),
        itemBuilder: (_, i) {
          final post = widget.posts[i];
          return InteractiveViewer(
            child: Center(
              child: Hero(
                tag: 'gallery_${post.id}',
                child: CachedNetworkImage(
                  imageUrl: post.imageUrl!,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// ── Productos Tab ──────────────────────────────────────────────
// ═══════════════════════════════════════════════════════════════

class _ProductosTab extends StatelessWidget {
  final String uid;

  const _ProductosTab({required this.uid});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ProductModel>>(
      stream: ProfileRepository().getUserProducts(uid),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
                color: MykywaColors.primaryYellow, strokeWidth: 2),
          );
        }
        final products = snap.data ?? [];
        if (products.isEmpty) return _emptyState('No hay productos');
        return GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.75,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: products.length,
          itemBuilder: (_, i) => _ProductCard(product: products[i]),
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// ── Info Tab ───────────────────────────────────────────────────
// ═══════════════════════════════════════════════════════════════

class _InfoTab extends StatelessWidget {
  final UserModel user;

  const _InfoTab({required this.user});

  String _roleLabel(UserRole role) {
    switch (role) {
      case UserRole.farmer:
        return 'Agricultor';
      case UserRole.expert:
        return 'Experto';
      case UserRole.admin:
        return 'Administrador';
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (user.bio.isNotEmpty) ...[
            Text(
              'Acerca de',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: MykywaColors.darkText,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                user.bio,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: MykywaColors.darkText,
                  height: 1.6,
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
          Text(
            'Detalles',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: MykywaColors.darkText,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                _PremiumInfoRow(
                    icon: Icons.email_outlined,
                    label: 'Email',
                    value: user.email),
                if (user.activityTitle.isNotEmpty)
                  _PremiumInfoRow(
                      icon: Icons.work_outline,
                      label: 'Actividad',
                      value: user.activityTitle),
                _PremiumInfoRow(
                    icon: Icons.badge_outlined,
                    label: 'Rol',
                    value: _roleLabel(user.role)),
                if (user.location.isNotEmpty)
                  _PremiumInfoRow(
                      icon: Icons.location_on_outlined,
                      label: 'Ubicación',
                      value: user.location),
                _PremiumInfoRow(
                  icon: Icons.calendar_today_outlined,
                  label: 'Miembro desde',
                  value: user.createdAt != null
                      ? '${user.createdAt!.day}/${user.createdAt!.month}/${user.createdAt!.year}'
                      : 'N/A',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// ── Shared Widgets ─────────────────────────────────────────────
// ═══════════════════════════════════════════════════════════════

Widget _emptyState(String message) {
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.inbox_outlined, size: 56, color: Colors.grey.shade300),
        const SizedBox(height: 12),
        Text(
          message,
          style: GoogleFonts.inter(
            fontSize: 14,
            color: MykywaColors.greyText,
          ),
        ),
      ],
    ),
  );
}

// ── Header Icon Button ──────────────────────────────────────

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.2),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}

// ── Premium Tab Delegate ────────────────────────────────────

class _PremiumTabDelegate extends SliverPersistentHeaderDelegate {
  final TabController tabController;

  _PremiumTabDelegate({required this.tabController});

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: overlaps
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: TabBar(
        controller: tabController,
        isScrollable: true,
        tabAlignment: TabAlignment.center,
        indicatorColor: MykywaColors.primaryYellow,
        indicatorWeight: 3,
        indicatorSize: TabBarIndicatorSize.label,
        labelColor: MykywaColors.primaryYellow,
        unselectedLabelColor: MykywaColors.greyText,
        labelStyle:
            GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
        unselectedLabelStyle:
            GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w400),
        tabs: const [
          Tab(text: 'Publicaciones'),
          Tab(text: 'Galería'),
          Tab(text: 'Productos'),
          Tab(text: 'Info'),
        ],
      ),
    );
  }

  @override
  double get maxExtent => 48;
  @override
  double get minExtent => 48;
  @override
  bool shouldRebuild(covariant _PremiumTabDelegate old) => true;
}

// ── Menu Tile ───────────────────────────────────────────────

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const _MenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: (color ?? MykywaColors.greyText).withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20, color: color ?? MykywaColors.darkText),
      ),
      title: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: color ?? MykywaColors.darkText,
        ),
      ),
      trailing: Icon(Icons.chevron_right,
          size: 20, color: color ?? MykywaColors.greyText),
      onTap: onTap,
    );
  }
}

// ── Wallet Card ─────────────────────────────────────────────

class _WalletCard extends StatelessWidget {
  final String uid;

  const _WalletCard({required this.uid});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UserModel?>(
      stream: ProfileRepository().getUserStream(uid),
      builder: (context, snap) {
        final balance = snap.data?.walletBalance ?? 0.0;
        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const WalletScreen()),
          ),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFF5C51B), Color(0xFFE8A800)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: MykywaColors.primaryYellow.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.account_balance_wallet,
                      color: Colors.white, size: 24),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Billetera',
                        style: GoogleFonts.inter(
                            color: Colors.white70, fontSize: 12)),
                    Text(
                      '\$${balance.toStringAsFixed(0)} COP',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.arrow_forward_ios,
                      color: Colors.white, size: 14),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── Premium Info Row ────────────────────────────────────────

class _PremiumInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _PremiumInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: MykywaColors.primaryYellow.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child:
                Icon(icon, size: 18, color: MykywaColors.primaryYellow),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: MykywaColors.greyText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  value,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: MykywaColors.darkText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Product Card ────────────────────────────────────────────

class _ProductCard extends StatelessWidget {
  final ProductModel product;

  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: CachedNetworkImage(
              imageUrl: product.imageUrl,
              width: double.infinity,
              fit: BoxFit.cover,
              placeholder: (_, _) => Shimmer.fromColors(
                baseColor: Colors.grey.shade200,
                highlightColor: Colors.grey.shade50,
                child: Container(color: Colors.white),
              ),
              errorWidget: (_, _, _) => Container(
                color: MykywaColors.lightGrey,
                child: const Icon(Icons.inventory_2,
                    color: MykywaColors.greyText),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: GoogleFonts.poppins(
                      fontSize: 13, fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: MykywaColors.accentGreen.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '\$${product.price.toStringAsFixed(0)} COP',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: MykywaColors.accentGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
