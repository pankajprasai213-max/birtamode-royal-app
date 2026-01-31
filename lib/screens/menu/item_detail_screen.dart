import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/menu_provider.dart';
import '../../providers/cart_provider.dart';
import '../../models/menu_item_model.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/custom_button.dart';

class ItemDetailScreen extends StatefulWidget {
  final String itemId;

  const ItemDetailScreen({super.key, required this.itemId});

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  MenuItem? _item;
  bool _isLoading = true;
  int _quantity = 1;
  Variant? _selectedVariant;
  final Set<Addon> _selectedAddons = {};
  final _specialInstructionsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadItem();
  }

  Future<void> _loadItem() async {
    final item = await context.read<MenuProvider>().getItemById(widget.itemId);
    if (mounted) {
      setState(() {
        _item = item;
        _isLoading = false;
        if (item != null && item.variants.isNotEmpty) {
          _selectedVariant = item.variants.first;
        }
      });
    }
  }

  double get _totalPrice {
    if (_item == null) return 0;
    double price = _selectedVariant?.price ?? _item!.effectivePrice;
    for (var addon in _selectedAddons) {
      price += addon.price;
    }
    return price * _quantity;
  }

  @override
  void dispose() {
    _specialInstructionsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: LoadingIndicator(message: 'Loading...'),
      );
    }

    if (_item == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.error_outline,
          title: 'Item not found',
          subtitle: 'This item may have been removed',
        ),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App Bar with Image
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  _item!.imageUrl != null
                      ? CachedNetworkImage(
                          imageUrl: _item!.imageUrl!,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.restaurant, size: 80),
                        ),
                  // Gradient overlay
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.5),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: Colors.white,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              transform: Matrix4.translationValues(0, -20, 0),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name & Price
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _item!.name,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Text(
                                    _item!.dietaryIndicator,
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                  if (_item!.spicyLevel > 0) ...[
                                    const SizedBox(width: 12),
                                    Text(
                                      _item!.spicyIndicator,
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                  ],
                                  if (_item!.averageRating > 0) ...[
                                    const SizedBox(width: 12),
                                    const Icon(Icons.star, size: 16, color: Colors.amber),
                                    Text(
                                      ' ${_item!.averageRating.toStringAsFixed(1)} (${_item!.totalReviews})',
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            if (_item!.hasDiscount)
                              Text(
                                'Rs. ${_item!.price.toStringAsFixed(0)}',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade500,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            Text(
                              'Rs. ${_item!.effectivePrice.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryGold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 16),

                    // Description
                    const Text(
                      'Description',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _item!.description,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                        height: 1.5,
                      ),
                    ),

                    // Variants
                    if (_item!.variants.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      const Text(
                        'Select Size/Variant',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        children: _item!.variants.map((variant) {
                          final isSelected = _selectedVariant?.id == variant.id;
                          return ChoiceChip(
                            label: Text(
                              '${variant.name} - Rs. ${variant.price.toStringAsFixed(0)}',
                            ),
                            selected: isSelected,
                            selectedColor: AppTheme.primaryGold,
                            onSelected: (selected) {
                              setState(() {
                                _selectedVariant = selected ? variant : null;
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ],

                    // Addons
                    if (_item!.addons.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      const Text(
                        'Add-ons (Optional)',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...List.generate(_item!.addons.length, (index) {
                        final addon = _item!.addons[index];
                        final isSelected = _selectedAddons.contains(addon);
                        return CheckboxListTile(
                          value: isSelected,
                          onChanged: (value) {
                            setState(() {
                              if (value == true) {
                                _selectedAddons.add(addon);
                              } else {
                                _selectedAddons.remove(addon);
                              }
                            });
                          },
                          title: Text(addon.name),
                          subtitle: Text('+ Rs. ${addon.price.toStringAsFixed(0)}'),
                          activeColor: AppTheme.primaryGold,
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                        );
                      }),
                    ],

                    // Special Instructions
                    const SizedBox(height: 24),
                    const Text(
                      'Special Instructions',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _specialInstructionsController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'E.g., No onions, extra spicy, etc.',
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomSheet: _buildBottomSheet(),
    );
  }

  Widget _buildBottomSheet() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Quantity Selector
            Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove),
                    onPressed: _quantity > 1
                        ? () => setState(() => _quantity--)
                        : null,
                  ),
                  Text(
                    _quantity.toString(),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () => setState(() => _quantity++),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 16),

            // Add to Cart Button
            Expanded(
              child: CustomButton(
                text: 'Add to Cart - Rs. ${_totalPrice.toStringAsFixed(0)}',
                onPressed: _addToCart,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addToCart() {
    if (_item == null) return;

    context.read<CartProvider>().addItem(
      menuItem: _item!,
      quantity: _quantity,
      variant: _selectedVariant,
      addons: _selectedAddons.toList(),
      specialInstructions: _specialInstructionsController.text.isNotEmpty
          ? _specialInstructionsController.text
          : null,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${_item!.name} added to cart'),
        backgroundColor: AppTheme.success,
        action: SnackBarAction(
          label: 'View Cart',
          textColor: Colors.white,
          onPressed: () {
            Navigator.pushNamed(context, '/cart');
          },
        ),
      ),
    );

    Navigator.pop(context);
  }
}
