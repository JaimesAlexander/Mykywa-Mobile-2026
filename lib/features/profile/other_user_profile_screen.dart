import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:mykywa_mobile/models/user_model.dart';
import 'package:mykywa_mobile/models/post_model.dart';
import 'package:mykywa_mobile/models/product_model.dart';
import 'package:mykywa_mobile/repositories/profile_repository.dart';
import 'package:mykywa_mobile/repositories/follow_repository.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';
import 'package:mykywa_mobile/features/profile/widgets/profile_post_card.dart';

/// Profile screen for viewing another user or company profile.
/// Supports both personal and company/business accounts.
class OtherUserProfileScreen extends StatefulWidget {
  final String userId;

  const OtherUserProfileScreen({super.key, required this.userId});

  @override
  State<OtherUserProfileScreen> createState() => _OtherUserProfileScreenState();
}

class _OtherUserProfileScreenState extends State<OtherUserProfileScreen>
    with SingleTickerProviderStateMixin {
  final _profileRepo = ProfileRepository();
  final _followRepo = FollowRepository();
  late TabController _tabController;
  bool _followLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _toggleFollow(bool isFollowing) async {
    setState(() => _followLoading = true);
    try {
      if (isFollowing) {
        await _followRepo.unfollow(widget.userId);
      } else {
        await _followRepo.follow(widget.userId);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _followLoading = false);
    }
  }

  void _showOptionsMenu(BuildContext context, bool isFollowing) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(
            width: 40, height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.block_outlined),
            title: const Text('Bloquear'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.flag_outlined),
            title: const Text('Reportar'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.share_outlined),
            title: const Text('Compartir perfil'),
            onTap: () => Navigator.pop(context),
          ),
          if (isFollowing)
            ListTile(
              leading: const Icon(Icons.volume_off_outlined),
              title: const Text('Silenciar'),
              onTap: () {
                Navigator.pop(context);
                _toggleFollow(true);
              },
            ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UserModel?>(
      stream: _profileRepo.getUserStream(widget.userId),
      builder: (context, userSnap) {
        final user = userSnap.data;

        return Scaffold(
          backgroundColor: MykywaColors.white,
          body: user == null
              ? const Center(
                  child: CircularProgressIndicator(
                      color: MykywaColors.primaryYellow))
              : NestedScrollView(
                  physics: const BouncingScrollPhysics(),
                  headerSliverBuilder: (context, innerBoxIsScrolled) {
                    return [
                      SliverToBoxAdapter(
                        child: _buildProfileHeader(user),
                      ),
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: _OtherProfileTabDelegate(
                          tabController: _tabController,
                        ),
                      ),
                    ];
                  },
                  body: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildPublicacionesTab(user),
                      _buildProductosTab(),
                      _buildInfoTab(user),
                    ],
                  ),
                ),
        );
      },
    );
  }

  Widget _buildProfileHeader(UserModel user) {
    final topPadding = MediaQuery.of(context).padding.top;
    final hasCover = user.coverURL != null && user.coverURL!.isNotEmpty;

    return Column(
      children: [
        // ── Yellow header bar ─────────────────────────────
        Container(
          padding: EdgeInsets.only(top: topPadding),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFF5C51B), Color(0xFFFFD54F)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 4, 8, 0),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                Expanded(
                  child: Text(
                    user.displayName,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                StreamBuilder<bool>(
                  stream: _profileRepo.isFollowing(widget.userId),
                  builder: (context, followSnap) {
                    return IconButton(
                      icon: const Icon(Icons.more_vert, color: Colors.white),
                      onPressed: () =>
                          _showOptionsMenu(context, followSnap.data ?? false),
                    );
                  },
                ),
              ],
            ),
          ),
        ),

        // ── Cover image or wave background + avatar ──────
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            if (hasCover)
              CachedNetworkImage(
                imageUrl: user.coverURL!,
                width: double.infinity,
                height: 120,
                fit: BoxFit.cover,
                placeholder: (ctx, url) =>
                    Container(height: 120, color: MykywaColors.lightGrey),
                errorWidget: (ctx, url, err) => CustomPaint(
                  size: const Size(double.infinity, 120),
                  painter: _WavePainter(),
                ),
              )
            else
              CustomPaint(
                size: const Size(double.infinity, 100),
                painter: _WavePainter(),
              ),
            // Avatar
            Positioned(
              bottom: -40,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 4),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: CircleAvatar(
                  radius: 46,
                  backgroundColor: MykywaColors.lightGrey,
                  backgroundImage: user.photoURL != null &&
                          user.photoURL!.isNotEmpty
                      ? CachedNetworkImageProvider(user.photoURL!)
                      : null,
                  child: user.photoURL == null || user.photoURL!.isEmpty
                      ? const Icon(Icons.person,
                          size: 46, color: MykywaColors.greyText)
                      : null,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 48),

        // ── Name + activity ──────────────────────────────
        Text(
          user.displayName,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: MykywaColors.darkText,
          ),
        ),
        if (user.activityTitle.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              user.activityTitle,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: MykywaColors.greyText,
              ),
            ),
          ),
        if (user.location.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.location_on_outlined,
                    size: 14, color: MykywaColors.greyText),
                const SizedBox(width: 2),
                Text(user.location,
                    style: GoogleFonts.inter(
                        fontSize: 12, color: MykywaColors.greyText)),
              ],
            ),
          ),

        const SizedBox(height: 16),

        // ── Follow + Stats + Message row ──────────────────
        StreamBuilder<bool>(
          stream: _profileRepo.isFollowing(widget.userId),
          builder: (context, followSnap) {
            final isFollowing = followSnap.data ?? false;
            return StreamBuilder<int>(
              stream: _profileRepo.getFollowersCount(widget.userId),
              builder: (context, followersSnap) {
                final followers = followersSnap.data ?? 0;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _ActionStat(
                        icon: isFollowing
                            ? Icons.thumb_up
                            : Icons.person_add_outlined,
                        label: isFollowing ? 'Seguido' : 'Seguir',
                        isActive: isFollowing,
                        onTap: _followLoading
                            ? null
                            : () => _toggleFollow(isFollowing),
                      ),
                      _StatColumn(
                        count: _formatCount(followers),
                        label: 'Amigos',
                      ),
                      _ActionStat(
                        icon: Icons.chat_outlined,
                        label: 'Mensaje',
                        onTap: () {},
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),

        const SizedBox(height: 16),
      ],
    );
  }

  // ─── Tab content ────────────────────────────────────────────

  Widget _buildPublicacionesTab(UserModel user) {
    return StreamBuilder<List<PostModel>>(
      stream: _profileRepo.getUserPosts(widget.userId),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(
                  color: MykywaColors.primaryYellow));
        }
        final posts = snap.data ?? [];
        if (posts.isEmpty) return _emptyTab('No hay publicaciones');
        return ListView.builder(
          padding: const EdgeInsets.only(top: 8),
          itemCount: posts.length,
          itemBuilder: (_, i) => ProfilePostCard(post: posts[i], author: user),
        );
      },
    );
  }

  Widget _buildProductosTab() {
    return StreamBuilder<List<ProductModel>>(
      stream: _profileRepo.getUserProducts(widget.userId),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(
                  color: MykywaColors.primaryYellow));
        }
        final products = snap.data ?? [];
        if (products.isEmpty) return _emptyTab('No hay productos');
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.8,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: products.length,
          itemBuilder: (_, i) => _ProductCard(product: products[i]),
        );
      },
    );
  }

  Widget _buildInfoTab(UserModel user) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (user.bio.isNotEmpty) ...[
            Text('Acerca de',
                style: GoogleFonts.poppins(
                    fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(user.bio,
                style: GoogleFonts.inter(
                    fontSize: 14,
                    color: MykywaColors.darkText,
                    height: 1.5)),
            const SizedBox(height: 16),
          ],
          _InfoRow(
              icon: Icons.email_outlined, label: 'Email', value: user.email),
          if (user.activityTitle.isNotEmpty)
            _InfoRow(
                icon: Icons.work_outline,
                label: 'Actividad',
                value: user.activityTitle),
          if (user.location.isNotEmpty)
            _InfoRow(
                icon: Icons.location_on_outlined,
                label: 'Ubicación',
                value: user.location),
          _InfoRow(
            icon: Icons.calendar_today_outlined,
            label: 'Miembro desde',
            value: user.createdAt != null
                ? '${user.createdAt!.day}/${user.createdAt!.month}/${user.createdAt!.year}'
                : 'N/A',
          ),
        ],
      ),
    );
  }

  Widget _emptyTab(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_outlined, size: 48, color: MykywaColors.greyText),
          const SizedBox(height: 8),
          Text(message,
              style: GoogleFonts.inter(color: MykywaColors.greyText)),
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

// ─── Wave Background Painter ────────────────────────────────

class _WavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFF5C51B), Color(0xFFFFD54F)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path();
    path.lineTo(0, size.height * 0.55);
    path.quadraticBezierTo(
      size.width * 0.25, size.height * 0.85,
      size.width * 0.5, size.height * 0.65,
    );
    path.quadraticBezierTo(
      size.width * 0.75, size.height * 0.45,
      size.width, size.height * 0.7,
    );
    path.lineTo(size.width, 0);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─── Tab Delegate ───────────────────────────────────────────

class _OtherProfileTabDelegate extends SliverPersistentHeaderDelegate {
  final TabController tabController;

  _OtherProfileTabDelegate({required this.tabController});

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: MykywaColors.white,
      alignment: Alignment.center,
      child: TabBar(
        controller: tabController,
        isScrollable: true,
        tabAlignment: TabAlignment.center,
        indicatorColor: MykywaColors.primaryYellow,
        indicatorWeight: 3,
        labelColor: MykywaColors.primaryYellow,
        unselectedLabelColor: MykywaColors.greyText,
        labelStyle:
            GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
        unselectedLabelStyle:
            GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w400),
        tabs: const [
          Tab(text: 'Publicaciones'),
          Tab(text: 'Productos'),
          Tab(text: 'Información'),
        ],
      ),
    );
  }

  @override
  double get maxExtent => 48;
  @override
  double get minExtent => 48;
  @override
  bool shouldRebuild(covariant _OtherProfileTabDelegate oldDelegate) => true;
}

// ─── Helper widgets ─────────────────────────────────────────

class _StatColumn extends StatelessWidget {
  final String count;
  final String label;

  const _StatColumn({required this.count, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          count,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: MykywaColors.darkText,
          ),
        ),
        Text(label,
            style:
                GoogleFonts.inter(fontSize: 12, color: MykywaColors.greyText)),
      ],
    );
  }
}

class _ActionStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback? onTap;

  const _ActionStat({
    required this.icon,
    required this.label,
    this.isActive = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isActive
                  ? MykywaColors.primaryYellow
                  : MykywaColors.lightYellow,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 22,
              color: isActive ? Colors.white : MykywaColors.primaryYellow,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: MykywaColors.greyText,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: MykywaColors.primaryYellow),
          const SizedBox(width: 10),
          Text('$label: ',
              style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600, fontSize: 13)),
          Expanded(
            child: Text(value,
                style: GoogleFonts.inter(
                    fontSize: 13, color: MykywaColors.greyText)),
          ),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final ProductModel product;

  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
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
              placeholder: (context, url) =>
                  Container(color: MykywaColors.lightGrey),
              errorWidget: (context, err, trace) => Container(
                color: MykywaColors.lightGrey,
                child: const Icon(Icons.inventory_2,
                    color: MykywaColors.greyText),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name,
                    style: GoogleFonts.poppins(
                        fontSize: 13, fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                Text(
                  '\$${product.price.toStringAsFixed(0)}',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: MykywaColors.accentGreen,
                    fontWeight: FontWeight.w600,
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
