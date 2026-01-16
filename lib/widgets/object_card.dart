import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/object_model.dart';
import '../providers/auth_provider.dart';
import '../providers/object_provider.dart';
import '../theme/app_colors.dart';

class ObjectCard extends StatefulWidget {
  final ObjectModel object;
  final VoidCallback onTap;

  const ObjectCard({
    super.key,
    required this.object,
    required this.onTap,
  });

  @override
  State<ObjectCard> createState() => _ObjectCardState();
}

class _ObjectCardState extends State<ObjectCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy', 'fr_FR');

    return MouseRegion(
      onEnter: (_) {
        setState(() => _isHovered = true);
        _controller.forward();
      },
      onExit: (_) {
        setState(() => _isHovered = false);
        _controller.reverse();
      },
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Card(
          elevation: _isHovered ? 8 : 2,
          margin: const EdgeInsets.all(4),
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: InkWell(
            onTap: widget.onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image avec overlay gradient
                Stack(
                  children: [
                    if (widget.object.imageUrl != null)
                      Hero(
                        tag: 'object-${widget.object.id}',
                        child: CachedNetworkImage(
                          imageUrl: widget.object.imageUrl!,
                          height: 90,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            height: 90,
                            color: Colors.grey[300],
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          ),
                          errorWidget: (context, url, error) => Container(
                            height: 90,
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                            ),
                            child: const Icon(
                              Icons.image_not_supported,
                              size: 40,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      )
                    else
                      Container(
                        height: 90,
                        decoration: BoxDecoration(
                          gradient: widget.object.status == ObjectStatus.lost
                              ? AppColors.lostGradient
                              : AppColors.foundGradient,
                        ),
                        child: Center(
                          child: Icon(
                            _getCategoryIcon(),
                            size: 50,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ),
                    // Deletion Button for Owners
                    _buildDeleteButton(context),
                    // Gradient overlay
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 80,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.7),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Status Badge
                    Positioned(
                      top: 12,
                      right: 12,
                      child: _buildStatusBadge(),
                    ),
                  ],
                ),

                // Content
                Padding(
                  padding: const EdgeInsets.all(6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        widget.object.titre,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),

                      // Category
                      _buildInfoRow(
                        icon: _getCategoryIcon(),
                        text: widget.object.category.displayName,
                        color: AppColors.primary,
                      ),
                      const SizedBox(height: 2),

                      // Location
                      _buildInfoRow(
                        icon: Icons.location_on,
                        text: widget.object.location,
                        color: AppColors.secondary,
                      ),
                      const SizedBox(height: 2),

                      // Date
                      _buildInfoRow(
                        icon: Icons.calendar_today,
                        text: dateFormat.format(widget.object.date),
                        color: AppColors.accent,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(
            icon,
            size: 12,
            color: color,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 10,
                ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge() {
    final isLost = widget.object.status == ObjectStatus.lost;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        gradient: isLost ? AppColors.lostGradient : AppColors.foundGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (isLost ? AppColors.lostColor : AppColors.foundColor)
                .withOpacity(0.4),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isLost ? Icons.search_off : Icons.check_circle,
            size: 12,
            color: Colors.white,
          ),
          const SizedBox(width: 4),
          Text(
            widget.object.status.displayName,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon() {
    switch (widget.object.category) {
      case ObjectCategory.electronics:
        return Icons.phone_android;
      case ObjectCategory.documents:
        return Icons.description;
      case ObjectCategory.clothing:
        return Icons.checkroom;
      case ObjectCategory.accessories:
        return Icons.watch;
      case ObjectCategory.keys:
        return Icons.key;
      case ObjectCategory.bags:
        return Icons.backpack;
      case ObjectCategory.books:
        return Icons.menu_book;
      case ObjectCategory.jewelry:
        return Icons.diamond;
      case ObjectCategory.sports:
        return Icons.sports_basketball;
      case ObjectCategory.other:
        return Icons.category;
    }
  }

  Widget _buildDeleteButton(BuildContext context) {
    final user = context.read<AuthProvider>().user;
    if (user == null || user.id != widget.object.userId)
      return const SizedBox();

    return Positioned(
      top: 8,
      left: 8,
      child: GestureDetector(
        onTap: () => _confirmDelete(context),
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.6),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.delete_outline_rounded,
            color: Colors.white,
            size: 16,
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer l\'annonce ?'),
        content: const Text(
            'Cette action est irréversible. Voulez-vous vraiment supprimer cette annonce ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('ANNULER'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('SUPPRIMER'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final success = await Provider.of<ObjectProvider>(context, listen: false)
          .deleteObject(widget.object.id!);

      if (success && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Annonce supprimée avec succès'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}
