import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:mykywa_mobile/models/user_model.dart';
import 'package:mykywa_mobile/models/post_model.dart';
import 'package:mykywa_mobile/models/product_model.dart';
import 'package:mykywa_mobile/repositories/profile_repository.dart';
import 'package:mykywa_mobile/repositories/follow_repository.dart';
import 'package:mykywa_mobile/services/auth_service.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';
import 'package:mykywa_mobile/features/profile/widgets/profile_header_widget.dart';
import 'package:mykywa_mobile/features/profile/widgets/profile_stats_widget.dart';
import 'package:mykywa_mobile/features/profile/widgets/profile_tab_bar.dart';
import 'package:mykywa_mobile/features/profile/widgets/profile_post_card.dart';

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
    _tabController = TabController(length: 4, vsync: this);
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
            width: 40,
            height: 4,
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
              title: const Text('Silenciar / Siguiendo'),
              onTap: () {
                Navigator.pop(context);
                _toggleFollow(true);
              },
            ),
          ListTile(
            leading: const Icon(Icons.delete_outline, color: Colors.red),
            title: const Text('Eliminar', style: TextStyle(color: Colors.red)),
            onTap: () => Navigator.pop(context),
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
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              user?.displayName ?? '',
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            ),
            actions: [
              // Message count badge
              _BadgeIcon(icon: Icons.chat_bubble_outline, count: 14),
              // Notification count badge
              _BadgeIcon(icon: Icons.notifications_outlined, count: 14),
              // More menu
              StreamBuilder<bool>(
                stream: _profileRepo.isFollowing(widget.userId),
                builder: (context, followSnap) {
                  return IconButton(
                    icon: const Icon(Icons.more_vert),
                    onPressed: () => _showOptionsMenu(context, followSnap.data ?? false),
                  );
                },
              ),
            ],
          ),
          body: user == null
              ? const Center(child: CircularProgressIndicator(color: MykywaColors.primaryYellow))
              : NestedScrollView(
                  headerSliverBuilder: (context, innerBoxIsScrolled) {
                    return [
                      SliverToBoxAdapter(
                        child: _buildProfileHeader(user),
                      ),
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: ProfileTabBarDelegate(
                          ProfileTabBar(controller: _tabController),
                        ),
                      ),
                    ];
                  },
                  body: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildPublicacionesTab(user),
                      _buildProductosTab(),
                      _buildGaleriaTab(),
                      _buildInformacionTab(user),
                    ],
                  ),
                ),
        );
      },
    );
  }

  Widget _buildProfileHeader(UserModel user) {
    return Column(
      children: [
        // Header with honeycomb + avatar
        ProfileHeaderWidget(user: user),

        const SizedBox(height: 8),

        // Stats row: Follow/Unfollow + Friends count + Send message
        StreamBuilder<bool>(
          stream: _profileRepo.isFollowing(widget.userId),
          builder: (context, followSnap) {
            final isFollowing = followSnap.data ?? false;
            return StreamBuilder<int>(
              stream: _profileRepo.getFollowersCount(widget.userId),
              builder: (context, followersSnap) {
                final followers = followersSnap.data ?? 0;
                return ProfileStatsRow(
                  items: [
                    ProfileStatItem(
                      icon: isFollowing ? Icons.thumb_up : Icons.person_add_outlined,
                      value: '',
                      label: isFollowing ? 'Seguido' : 'Agregar\nUsuario',
                      onTap: _followLoading ? null : () => _toggleFollow(isFollowing),
                    ),
                    ProfileStatItem(
                      icon: Icons.people_outline,
                      value: formatCount(followers),
                      label: 'Amigos',
                    ),
                    ProfileStatItem(
                      icon: Icons.chat_outlined,
                      value: '',
                      label: 'Enviar\nMensaje',
                      onTap: () {
                        // TODO: navigate to chat
                      },
                    ),
                  ],
                );
              },
            );
          },
        ),

        const SizedBox(height: 16),
      ],
    );
  }

  // ─── Tab content ────────────────────────────────────────────────

  Widget _buildPublicacionesTab(UserModel user) {
    return StreamBuilder<List<PostModel>>(
      stream: _profileRepo.getUserPosts(widget.userId),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: MykywaColors.primaryYellow));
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
          return const Center(child: CircularProgressIndicator(color: MykywaColors.primaryYellow));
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

  Widget _buildGaleriaTab() {
    return StreamBuilder<List<PostModel>>(
      stream: _profileRepo.getUserPosts(widget.userId),
      builder: (context, snap) {
        final posts = (snap.data ?? [])
            .where((p) => p.imageUrl != null && p.imageUrl!.isNotEmpty)
            .toList();
        if (posts.isEmpty) return _emptyTab('No hay fotos');
        return GridView.builder(
          padding: const EdgeInsets.all(4),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 2,
            mainAxisSpacing: 2,
          ),
          itemCount: posts.length,
          itemBuilder: (_, i) => CachedNetworkImage(
            imageUrl: posts[i].imageUrl!,
            fit: BoxFit.cover,
            placeholder: (_, __) => Container(color: MykywaColors.lightGrey),
            errorWidget: (_, __, ___) => Container(
              color: MykywaColors.lightGrey,
              child: const Icon(Icons.image, color: MykywaColors.greyText),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInformacionTab(UserModel user) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (user.bio.isNotEmpty) ...[
            Text(
              'Acerca de',
              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              user.bio,
              style: GoogleFonts.inter(fontSize: 14, color: MykywaColors.darkText, height: 1.5),
            ),
            const SizedBox(height: 16),
          ],
          _InfoRow(icon: Icons.email_outlined, label: 'Email', value: user.email),
          if (user.activityTitle.isNotEmpty)
            _InfoRow(icon: Icons.work_outline, label: 'Actividad', value: user.activityTitle),
          if (user.location.isNotEmpty)
            _InfoRow(icon: Icons.location_on_outlined, label: 'Ubicación', value: user.location),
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
          Text(message, style: GoogleFonts.inter(color: MykywaColors.greyText)),
        ],
      ),
    );
  }
}

// ─── Helper widgets ──────────────────────────────────────────────

class _BadgeIcon extends StatelessWidget {
  final IconData icon;
  final int count;

  const _BadgeIcon({required this.icon, required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Badge(
        label: Text('$count', style: const TextStyle(fontSize: 9)),
        backgroundColor: MykywaColors.primaryYellow,
        child: IconButton(icon: Icon(icon), onPressed: () {}),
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
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: MykywaColors.primaryYellow),
          const SizedBox(width: 10),
          Text('$label: ',
              style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13)),
          Expanded(
            child: Text(value,
                style: GoogleFonts.inter(fontSize: 13, color: MykywaColors.greyText)),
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
              placeholder: (_, __) => Container(color: MykywaColors.lightGrey),
              errorWidget: (_, __, ___) => Container(
                color: MykywaColors.lightGrey,
                child: const Icon(Icons.inventory_2, color: MykywaColors.greyText),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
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
