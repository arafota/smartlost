import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/object_provider.dart';
import '../../widgets/object_card.dart';
import '../../widgets/shimmer_loading.dart';
import '../../theme/app_colors.dart';
import 'object_detail_screen.dart';

class MyObjectsScreen extends StatefulWidget {
  const MyObjectsScreen({super.key});

  @override
  State<MyObjectsScreen> createState() => _MyObjectsScreenState();
}

class _MyObjectsScreenState extends State<MyObjectsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthProvider>().user?.id;
      if (userId != null) {
        context.read<ObjectProvider>().loadUserObjects(userId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final objectProvider = context.watch<ObjectProvider>();

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.primaryGradient,
          ),
        ),
        title: const Text(
          'Mes objets',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: objectProvider.isLoading
          ? _buildShimmerGrid()
          : objectProvider.objects.isEmpty
              ? _buildEmptyState()
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 0.68,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: objectProvider.objects.length,
                  itemBuilder: (context, index) {
                    final object = objectProvider.objects[index];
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
                ),
    );
  }

  Widget _buildShimmerGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.7,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: 4,
      itemBuilder: (context, index) => const ShimmerCard(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inventory_2_rounded,
            size: 80,
            color: AppColors.primary.withOpacity(0.2),
          ),
          const SizedBox(height: 16),
          Text(
            'Aucun objet déclaré',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Les objets que vous déclarez apparaîtront ici',
            style: TextStyle(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}
