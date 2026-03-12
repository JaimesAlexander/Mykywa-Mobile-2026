import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mykywa_mobile/services/auth_service.dart';
import 'package:mykywa_mobile/repositories/user_repository.dart';
import 'package:mykywa_mobile/features/wallet/wallet_screen.dart';
import 'package:mykywa_mobile/features/notifications/notifications_screen.dart' as mykywa_notifications;
import 'package:mykywa_mobile/theme/mykywa_theme.dart';
import 'package:mykywa_mobile/widgets/hex_avatar.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Future<double>? _walletBalanceFuture;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    // Cache the wallet balance future so it doesn't re-fire on every build.
    final user = AuthService().currentUser;
    if (user != null) {
      _walletBalanceFuture = UserRepository().getWalletBalance(user.uid);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(user?.displayName ?? 'Perfil'),
        actions: [
          IconButton(icon: const Icon(Icons.chat_bubble_outline), onPressed: () {}),
          IconButton(
            icon: const Icon(Icons.notifications_outlined), 
            onPressed: () {
              Navigator.push(
                context, 
                MaterialPageRoute(builder: (context) => const mykywa_notifications.NotificationsScreen()),
              );
            },
          ),
          IconButton(icon: const Icon(Icons.more_vert), onPressed: () => _showProfileMenu(context)),
        ],
      ),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverToBoxAdapter(
              child: Column(
                children: [
                  const SizedBox(height: 16),

                  // Hexagonal Avatar
                  HexAvatar(
                    imageUrl: user?.photoURL,
                    size: 100,
                    placeholder: const Icon(Icons.person, size: 50, color: Colors.grey),
                  ),

                  const SizedBox(height: 16),

                  // Name & Role
                  Text(
                    user?.displayName ?? 'Usuario',
                    style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    'Agricultor (actividad principal)',
                    style: GoogleFonts.inter(color: MykywaColors.primaryYellow, fontSize: 14),
                  ),

                  const SizedBox(height: 16),

                  // Stats Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _StatItem(icon: Icons.people_outline, label: 'Amigos', value: '1.3 K'),
                      const SizedBox(width: 32),
                      _StatItem(icon: Icons.visibility_outlined, label: 'Como me ven', value: ''),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Wallet Card
                  if (_walletBalanceFuture != null)
                    FutureBuilder<double>(
                      future: _walletBalanceFuture,
                      builder: (context, snapshot) {
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 24),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [MykywaColors.primaryYellow, Color(0xFFFFD54F)],
                            ),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: InkWell(
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletScreen())),
                            child: Row(
                              children: [
                                const Icon(Icons.account_balance_wallet, color: Colors.white, size: 28),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Billetera', style: GoogleFonts.inter(color: Colors.white70, fontSize: 12)),
                                    Text(
                                      '\$${(snapshot.data ?? 0).toStringAsFixed(0)} COP',
                                      style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                                const Spacer(),
                                const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _SliverTabBarDelegate(
                TabBar(
                  controller: _tabController,
                  labelColor: MykywaColors.darkText,
                  unselectedLabelColor: MykywaColors.greyText,
                  indicatorColor: MykywaColors.primaryYellow,
                  labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w600),
                  tabs: const [
                    Tab(text: 'Muro'),
                    Tab(text: 'Productos'),
                    Tab(text: 'Galería'),
                    Tab(text: 'Info'),
                  ],
                ),
              ),
            ),
          ];
        },
        body: Column(
          children: [
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildEmptyTab('No hay publicaciones'),
                  _buildEmptyTab('No hay productos'),
                  _buildEmptyTab('No hay fotos'),
                  _buildInfoTab(),
                ],
              ),
            ),

            // Promotion Button
            Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MykywaColors.primaryYellow,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  ),
                  child: Text('Promocionar', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyTab(String message) {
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

  Widget _buildInfoTab() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _InfoRow(label: 'Email', value: AuthService().currentUser?.email ?? ''),
          _InfoRow(label: 'Rol', value: 'Agricultor'),
          _InfoRow(label: 'Ubicación', value: 'Colombia'),
        ],
      ),
    );
  }

  void _showProfileMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(leading: const Icon(Icons.edit), title: const Text('Editar perfil'), onTap: () {}),
          ListTile(leading: const Icon(Icons.settings), title: const Text('Configuración'), onTap: () {}),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Cerrar sesión', style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pop(sheetContext); // Close sheet before signing out
              AuthService().signOut();
            },
          ),
        ],
      ),
    );
  }
}

/// Delegate to pin the TabBar at the top when scrolling.
class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;

  _SliverTabBarDelegate(this._tabBar);

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Material(
      color: MykywaColors.white,
      elevation: overlapsContent ? 1 : 0,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverTabBarDelegate oldDelegate) => false;
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatItem({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: MykywaColors.greyText),
        if (value.isNotEmpty) Text(value, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        Text(label, style: GoogleFonts.inter(fontSize: 12, color: MykywaColors.greyText)),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text('$label: ', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
          Expanded(child: Text(value, style: GoogleFonts.inter(color: MykywaColors.greyText))),
        ],
      ),
    );
  }
}
