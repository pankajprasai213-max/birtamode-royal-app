import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../config/routes.dart';
import '../../providers/menu_provider.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/menu/menu_item_card.dart';

class MenuScreen extends StatefulWidget {
  final String? categoryId;

  const MenuScreen({super.key, this.categoryId});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.categoryId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<MenuProvider>().selectCategory(widget.categoryId);
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterSheet(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: SearchTextField(
              controller: _searchController,
              hint: 'Search dishes...',
              onChanged: (value) {
                context.read<MenuProvider>().searchItems(value);
              },
              onClear: () {
                context.read<MenuProvider>().clearSearch();
              },
            ),
          ),

          // Categories
          _buildCategoryChips(),

          // Menu Items Grid
          Expanded(
            child: Consumer<MenuProvider>(
              builder: (context, menu, child) {
                if (menu.isLoading && menu.menuItems.isEmpty) {
                  return const LoadingIndicator(message: 'Loading menu...');
                }

                final items = menu.searchQuery.isNotEmpty
                    ? menu.searchResults
                    : menu.filteredItems;

                if (items.isEmpty) {
                  return EmptyState(
                    icon: Icons.restaurant_menu,
                    title: 'No items found',
                    subtitle: menu.searchQuery.isNotEmpty
                        ? 'Try a different search term'
                        : 'Check back later for new dishes',
                    actionText: menu.searchQuery.isNotEmpty ? 'Clear Search' : null,
                    onAction: menu.searchQuery.isNotEmpty
                        ? () {
                            _searchController.clear();
                            menu.clearSearch();
                          }
                        : null,
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.7,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return MenuItemCard(
                      item: item,
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.itemDetail,
                          arguments: item.id,
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChips() {
    return Consumer<MenuProvider>(
      builder: (context, menu, child) {
        return SizedBox(
          height: 50,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              // All category
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: const Text('All'),
                  selected: menu.selectedCategoryId == null,
                  onSelected: (selected) {
                    menu.selectCategory(null);
                  },
                  selectedColor: AppTheme.primaryGold,
                  checkmarkColor: AppTheme.charcoalDark,
                ),
              ),
              // Dynamic categories
              ...menu.categories.map((category) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(category.name),
                    selected: menu.selectedCategoryId == category.id,
                    onSelected: (selected) {
                      menu.selectCategory(selected ? category.id : null);
                    },
                    selectedColor: AppTheme.primaryGold,
                    checkmarkColor: AppTheme.charcoalDark,
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.5,
          minChildSize: 0.3,
          maxChildSize: 0.8,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  const Text(
                    'Filters',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Dietary Preferences
                  const Text(
                    'Dietary Preference',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      FilterChip(
                        label: const Text('🥬 Vegetarian'),
                        selected: false,
                        onSelected: (v) {},
                      ),
                      FilterChip(
                        label: const Text('🌱 Vegan'),
                        selected: false,
                        onSelected: (v) {},
                      ),
                      FilterChip(
                        label: const Text('🍖 Non-Veg'),
                        selected: false,
                        onSelected: (v) {},
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),

                  // Spice Level
                  const Text(
                    'Spice Level',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      FilterChip(
                        label: const Text('Mild'),
                        selected: false,
                        onSelected: (v) {},
                      ),
                      FilterChip(
                        label: const Text('🌶️ Medium'),
                        selected: false,
                        onSelected: (v) {},
                      ),
                      FilterChip(
                        label: const Text('🌶️🌶️ Hot'),
                        selected: false,
                        onSelected: (v) {},
                      ),
                      FilterChip(
                        label: const Text('🌶️🌶️🌶️ Extra Hot'),
                        selected: false,
                        onSelected: (v) {},
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Sort By
                  const Text(
                    'Sort By',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Popular'),
                        selected: true,
                        onSelected: (v) {},
                        selectedColor: AppTheme.primaryGold,
                      ),
                      ChoiceChip(
                        label: const Text('Price: Low to High'),
                        selected: false,
                        onSelected: (v) {},
                      ),
                      ChoiceChip(
                        label: const Text('Price: High to Low'),
                        selected: false,
                        onSelected: (v) {},
                      ),
                      ChoiceChip(
                        label: const Text('Rating'),
                        selected: false,
                        onSelected: (v) {},
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  // Apply Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Apply Filters'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
