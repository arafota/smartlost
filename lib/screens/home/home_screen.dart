import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/object_provider.dart';
import '../../providers/theme_provider.dart';
import '../../models/object_model.dart';
import '../../widgets/object_card.dart';
import '../../widgets/shimmer_loading.dart';
import '../../theme/app_colors.dart';
import '../objects/add_object_screen.dart';
import '../objects/object_detail_screen.dart';
import '../objects/my_objects_screen.dart';
import '../profile/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_onTabChanged);

    // Load objects
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ObjectProvider>().loadObjects();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    final provider = context.read<ObjectProvider>();
    provider.setStatusFilter(
      _tabController.index == 0 ? ObjectStatus.lost : ObjectStatus.found,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final objectProvider = context.watch<ObjectProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    return Scaffold(
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.search, size: 24, color: Colors.white),
            ),
            const SizedBox(width: 12),
            const Text(
              'Smart Lost',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              color: Colors.white,
            ),
            onPressed: () => themeProvider.toggleTheme(),
          ),
          const SizedBox(width: 4),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 4,
          indicatorSize: TabBarIndicatorSize.label,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white.withOpacity(0.7),
          labelStyle:
              const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          tabs: const [
            Tab(text: 'Perdus'),
            Tab(text: 'Trouvés'),
          ],
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
        ),
        child: Column(
          children: [
            // Search and Filter Header
            Container(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
              child: Column(
                children: [
                  // Search Bar
                  Container(
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.surfaceDark : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Rechercher un objet...',
                        prefixIcon:
                            const Icon(Icons.search, color: AppColors.primary),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 20),
                                onPressed: () {
                                  _searchController.clear();
                                  objectProvider.setSearchQuery('');
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 15),
                      ),
                      onChanged: (value) {
                        objectProvider.setSearchQuery(value);
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Category Filters
                  SizedBox(
                    height: 45,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      children: [
                        _buildCategoryChip(
                          label: 'Tout',
                          selected: objectProvider.selectedCategory == null,
                          icon: Icons.grid_view_rounded,
                          onSelected: (_) =>
                              objectProvider.setCategoryFilter(null),
                        ),
                        ...ObjectCategory.values.map((category) {
                          return _buildCategoryChip(
                            label: category.displayName,
                            selected:
                                objectProvider.selectedCategory == category,
                            icon: _getCategoryIcon(category),
                            onSelected: (_) =>
                                objectProvider.setCategoryFilter(category),
                          );
                        }),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Objects Display
            Expanded(
              child: objectProvider.isLoading
                  ? _buildShimmerGrid()
                  : RefreshIndicator(
                      onRefresh: () => objectProvider.loadObjects(),
                      color: AppColors.primary,
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _buildObjectsGrid(objectProvider),
                          _buildObjectsGrid(objectProvider),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddObjectScreen()),
          );
        },
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Déclarer',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primary,
        elevation: 8,
      ),
      drawer: _buildDrawer(context, authProvider, isDark),
    );
  }

  Widget _buildCategoryChip({
    required String label,
    required bool selected,
    required IconData icon,
    required Function(bool) onSelected,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        child: ChoiceChip(
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? Colors.white : AppColors.primary,
              ),
              const SizedBox(width: 6),
              Text(label),
            ],
          ),
          selected: selected,
          onSelected: onSelected,
          selectedColor: AppColors.primary,
          backgroundColor: Colors.transparent,
          labelStyle: TextStyle(
            color: selected ? Colors.white : AppColors.primary,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: selected
                  ? AppColors.primary
                  : AppColors.primary.withOpacity(0.3),
              width: 1,
            ),
          ),
          showCheckmark: false,
          elevation: selected ? 4 : 0,
        ),
      ),
    );
  }

  Widget _buildShimmerGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.68,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: 6,
      itemBuilder: (context, index) => const ShimmerCard(),
    );
  }

  Widget _buildObjectsGrid(ObjectProvider provider) {
    if (provider.objects.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 80,
              color: AppColors.primary.withOpacity(0.2),
            ),
            const SizedBox(height: 16),
            Text(
              'Aucun objet trouvé',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.grey[500],
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Essayez de changer vos filtres',
              style: TextStyle(color: Colors.grey[400]),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.68,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: provider.objects.length,
      itemBuilder: (context, index) {
        final object = provider.objects[index];
        return ObjectCard(
          object: object,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ObjectDetailScreen(object: object),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDrawer(
      BuildContext context, AuthProvider authProvider, bool isDark) {
    return Drawer(
      backgroundColor:
          isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(
              gradient: AppColors.primaryGradient,
            ),
            currentAccountPicture: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                image: const DecorationImage(
                  image: AssetImage(
                      'assets/images/default_avatar.png'), // Replace with actual profile image if available
                  fit: BoxFit.cover,
                ),
                color: Colors.white.withOpacity(0.2),
              ),
              child: authProvider.user?.nom == null
                  ? const Icon(Icons.person, size: 40, color: Colors.white)
                  : null,
            ),
            accountName: Text(
              authProvider.user?.nom ?? 'Utilisateur',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            accountEmail: Text(authProvider.user?.email ?? ''),
          ),
          ListTile(
            leading: const Icon(Icons.home_rounded, color: AppColors.primary),
            title: const Text('Accueil'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading:
                const Icon(Icons.inventory_2_rounded, color: AppColors.primary),
            title: const Text('Mes objets'),
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const MyObjectsScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.person_rounded, color: AppColors.primary),
            title: const Text('Profil'),
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
          const Spacer(),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout_rounded, color: AppColors.error),
            title: const Text('Déconnexion',
                style: TextStyle(
                    color: AppColors.error, fontWeight: FontWeight.bold)),
            onTap: () async {
              await authProvider.logout();
              if (context.mounted) {
                Navigator.of(context).popUntil((route) => route.isFirst);
              }
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(ObjectCategory category) {
    switch (category) {
      case ObjectCategory.electronics:
        return Icons.phone_android_rounded;
      case ObjectCategory.documents:
        return Icons.description_rounded;
      case ObjectCategory.clothing:
        return Icons.checkroom_rounded;
      case ObjectCategory.accessories:
        return Icons.watch_rounded;
      case ObjectCategory.keys:
        return Icons.vpn_key_rounded;
      case ObjectCategory.bags:
        return Icons.backpack_rounded;
      case ObjectCategory.books:
        return Icons.auto_stories_rounded;
      case ObjectCategory.jewelry:
        return Icons.diamond_rounded;
      case ObjectCategory.sports:
        return Icons.sports_basketball_rounded;
      case ObjectCategory.other:
        return Icons.more_horiz_rounded;
    }
  }
}
