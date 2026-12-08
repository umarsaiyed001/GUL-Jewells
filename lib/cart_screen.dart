import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'product_details_screen.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  final List<Map<String, dynamic>> cartProducts;

  final void Function(int productId)? onRemove;

  final void Function(
      int productId,
      int quantity,
      )? onQuantityChanged;

  // UNDO ke time parent/Home cart mein product restore karega.
  final void Function(
      Map<String, dynamic> product,
      int quantity,
      )? onRestore;

  const CartScreen({
    super.key,
    required this.cartProducts,
    this.onRemove,
    this.onQuantityChanged,
    this.onRestore,
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  Timer? _removeMessageTimer;

  // =========================================================
  // COLORS
  // =========================================================

  static const Color ivory = Color(0xFFF8F4EE);
  static const Color softIvory = Color(0xFFF1EAE1);
  static const Color burgundy = Color(0xFF5A1725);
  static const Color darkBurgundy = Color(0xFF3E0D18);
  static const Color champagneGold = Color(0xFFC6A15B);
  static const Color lightGold = Color(0xFFD8BC82);
  static const Color mutedText = Color(0xFF80766D);
  static const Color borderColor = Color(0xFFE9DED0);

  static const int freeDeliveryThreshold = 25000;

  // =========================================================
  // LOCAL CART
  // =========================================================

  late List<Map<String, dynamic>> _cartProducts;

  final Map<int, int> _quantities = {};

  // =========================================================
  // SEARCH
  // =========================================================

  final TextEditingController _searchController =
  TextEditingController();

  final FocusNode _searchFocusNode = FocusNode();

  bool _isSearchOpen = false;
  String _searchText = '';

  // =========================================================
  // INIT
  // =========================================================

  @override
  void initState() {
    super.initState();

    _cartProducts =
    List<Map<String, dynamic>>.from(widget.cartProducts);

    for (final product in _cartProducts) {
      final dynamic rawId = product['id'];

      final int? id = rawId is int
          ? rawId
          : int.tryParse(rawId?.toString() ?? '');

      if (id != null) {
        _quantities[id] = 1;
      }
    }

    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _removeMessageTimer?.cancel();

    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _searchFocusNode.dispose();

    super.dispose();
  }

  // =========================================================
  // SEARCH
  // =========================================================

  void _onSearchChanged() {
    if (!mounted) return;

    setState(() {
      _searchText =
          _searchController.text.trim().toLowerCase();
    });
  }

  void _toggleSearch() {
    setState(() {
      _isSearchOpen = !_isSearchOpen;
    });

    if (_isSearchOpen) {
      Future.delayed(
        const Duration(milliseconds: 120),
            () {
          if (mounted) {
            _searchFocusNode.requestFocus();
          }
        },
      );
    } else {
      _searchController.clear();
      _searchFocusNode.unfocus();
    }
  }

  void _clearSearch() {
    _searchController.clear();
    _searchFocusNode.unfocus();

    setState(() {
      _searchText = '';
      _isSearchOpen = false;
    });
  }

  List<Map<String, dynamic>> get _filteredProducts {
    if (_searchText.isEmpty) {
      return _cartProducts;
    }

    return _cartProducts.where((product) {
      final String name =
          product['name']?.toString().toLowerCase() ?? '';

      final String category =
          product['category']?.toString().toLowerCase() ?? '';

      final String description =
          product['description']?.toString().toLowerCase() ?? '';

      return name.contains(_searchText) ||
          category.contains(_searchText) ||
          description.contains(_searchText);
    }).toList();
  }

  // =========================================================
  // PRICE
  // =========================================================

  String _formatPrice(dynamic price) {
    final double value = price is num
        ? price.toDouble()
        : double.tryParse(price.toString()) ?? 0;

    return '₹${value.toStringAsFixed(0)}';
  }

  int _offerPrice(Map<String, dynamic> product) {
    final dynamic value = product['offerPrice'];

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  int _originalPrice(Map<String, dynamic> product) {
    final dynamic value = product['originalPrice'];

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  int _discount(Map<String, dynamic> product) {
    final int original = _originalPrice(product);
    final int offer = _offerPrice(product);

    if (original <= 0 || offer >= original) {
      return 0;
    }

    return (((original - offer) / original) * 100).round();
  }

  // =========================================================
  // TOTALS
  // =========================================================

  int get _totalItems {
    int total = 0;

    for (final product in _cartProducts) {
      final dynamic rawId = product['id'];

      final int? id = rawId is int
          ? rawId
          : int.tryParse(rawId?.toString() ?? '');

      if (id != null) {
        total += _quantities[id] ?? 1;
      }
    }

    return total;
  }

  int get _originalTotal {
    int total = 0;

    for (final product in _cartProducts) {
      final dynamic rawId = product['id'];

      final int? id = rawId is int
          ? rawId
          : int.tryParse(rawId?.toString() ?? '');

      if (id == null) continue;

      final int quantity = _quantities[id] ?? 1;

      total += _originalPrice(product) * quantity;
    }

    return total;
  }

  int get _subtotal {
    int total = 0;

    for (final product in _cartProducts) {
      final dynamic rawId = product['id'];

      final int? id = rawId is int
          ? rawId
          : int.tryParse(rawId?.toString() ?? '');

      if (id == null) continue;

      final int quantity = _quantities[id] ?? 1;

      total += _offerPrice(product) * quantity;
    }

    return total;
  }

  int get _savings {
    final int saving = _originalTotal - _subtotal;

    return saving < 0 ? 0 : saving;
  }

  int get _deliveryCharge {
    if (_subtotal <= 0) return 0;

    if (_subtotal >= freeDeliveryThreshold) {
      return 0;
    }

    return 199;
  }

  int get _grandTotal {
    return _subtotal + _deliveryCharge;
  }

  int get _remainingForFreeDelivery {
    final int remaining =
        freeDeliveryThreshold - _subtotal;

    return remaining < 0 ? 0 : remaining;
  }

  double get _deliveryProgress {
    if (_subtotal >= freeDeliveryThreshold) {
      return 1;
    }

    return (_subtotal / freeDeliveryThreshold)
        .clamp(0.0, 1.0);
  }

  // =========================================================
  // QUANTITY
  // =========================================================

  void _changeQuantity(
      Map<String, dynamic> product,
      int change,
      ) {
    final dynamic rawId = product['id'];

    final int? id = rawId is int
        ? rawId
        : int.tryParse(rawId?.toString() ?? '');

    if (id == null) return;

    final int current = _quantities[id] ?? 1;

    final int updated =
    (current + change).clamp(1, 99);

    setState(() {
      _quantities[id] = updated;
    });

    widget.onQuantityChanged?.call(
      id,
      updated,
    );
  }

  // =========================================================
  // OPEN PRODUCT DETAILS
  // =========================================================

  void _openProduct(
      Map<String, dynamic> product,
      ) {
    final dynamic rawId = product['id'];

    final int? id = rawId is int
        ? rawId
        : int.tryParse(rawId?.toString() ?? '');

    if (id == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailsScreen(
          product: product,
          initiallyLiked: false,
          onWishlistChanged: (bool liked) async {
            final SharedPreferences prefs =
            await SharedPreferences.getInstance();

            final List<String> wishlistIds =
                prefs.getStringList('wishlist_ids') ?? [];

            if (liked) {
              if (!wishlistIds.contains(id.toString())) {
                wishlistIds.add(id.toString());
              }
            } else {
              wishlistIds.remove(id.toString());
            }

            await prefs.setStringList(
              'wishlist_ids',
              wishlistIds,
            );
          },
          onAddToCart: () {
            _showMessage(
              'This product is already in your cart.',
            );
          },
        ),
      ),
    );
  }

  // =========================================================
  // MOVE TO WISHLIST
  // =========================================================

  Future<void> _moveToWishlist(
      Map<String, dynamic> product,
      ) async {
    try {
      final dynamic rawId = product['id'];

      final int? id = rawId is int
          ? rawId
          : int.tryParse(
        rawId?.toString() ?? '',
      );

      if (id == null) {
        _showMessage('Invalid product ID');
        return;
      }

      final SharedPreferences prefs =
      await SharedPreferences.getInstance();

      final List<String> wishlistIds =
          prefs.getStringList('wishlist_ids') ?? [];

      final String idString = id.toString();

      if (!wishlistIds.contains(idString)) {
        wishlistIds.add(idString);

        await prefs.setStringList(
          'wishlist_ids',
          wishlistIds,
        );

        _showMessage('Added to Wishlist');
      } else {
        _showMessage('Already in Wishlist');
      }
    } catch (e) {
      debugPrint(
        'Wishlist error: $e',
      );

      _showMessage(
        'Could not add product to Wishlist',
      );
    }
  }

  // =========================================================
  // REMOVE PRODUCT
  // =========================================================

  void _removeProduct(
      Map<String, dynamic> product, {
        String message = 'Product removed from cart',
      }) {
    final dynamic rawId = product['id'];

    final int? id = rawId is int
        ? rawId
        : int.tryParse(rawId?.toString() ?? '');

    if (id == null) return;

    final int oldQuantity =
        _quantities[id] ?? 1;

    final int oldIndex =
    _cartProducts.indexOf(product);

    setState(() {
      _cartProducts.removeWhere(
            (item) {
          final dynamic itemRawId = item['id'];

          final int? itemId = itemRawId is int
              ? itemRawId
              : int.tryParse(
            itemRawId?.toString() ?? '',
          );

          return itemId == id;
        },
      );

      _quantities.remove(id);
    });

    // Parent/Home cart se bhi remove karo.
    widget.onRemove?.call(id);

    // 4-second undo message.
    _showUndoMessage(
      message: message,
      product: product,
      oldQuantity: oldQuantity,
      oldIndex: oldIndex,
    );
  }

  // =========================================================
  // RESTORE REMOVED PRODUCT
  // =========================================================

  void _restoreProduct(
      Map<String, dynamic> product,
      int quantity,
      int oldIndex,
      ) {
    if (!mounted) return;

    final dynamic rawId = product['id'];

    final int? id = rawId is int
        ? rawId
        : int.tryParse(
      rawId?.toString() ?? '',
    );

    if (id == null) return;

    // Duplicate product mat add karo.
    final bool alreadyExists =
    _cartProducts.any(
          (item) {
        final dynamic itemRawId = item['id'];

        final int? itemId = itemRawId is int
            ? itemRawId
            : int.tryParse(
          itemRawId?.toString() ?? '',
        );

        return itemId == id;
      },
    );

    if (alreadyExists) {
      return;
    }

    setState(() {
      final int safeIndex =
      oldIndex.clamp(
        0,
        _cartProducts.length,
      );

      _cartProducts.insert(
        safeIndex,
        product,
      );

      _quantities[id] = quantity;
    });

    // Parent/Home cart mein bhi restore karo.
    widget.onRestore?.call(
      product,
      quantity,
    );
  }

  // =========================================================
  // UNDO REMOVE MESSAGE
  // =========================================================

  void _showUndoMessage({
    required String message,
    required Map<String, dynamic> product,
    required int oldQuantity,
    required int oldIndex,
  }) {
    if (!mounted) return;

    // Previous timer cancel karo.
    _removeMessageTimer?.cancel();

    final ScaffoldMessengerState messenger =
    ScaffoldMessenger.of(context);

    // Current SnackBar immediately remove karo.
    messenger.removeCurrentSnackBar();

    final SnackBar snackBar = SnackBar(
      content: Row(
        children: [
          const Icon(
            Icons.check_circle_outline_rounded,
            color: lightGold,
            size: 20,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      backgroundColor: darkBurgundy,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      action: SnackBarAction(
        label: 'UNDO',
        textColor: lightGold,
        onPressed: () {
          _removeMessageTimer?.cancel();

          _restoreProduct(
            product,
            oldQuantity,
            oldIndex,
          );

          messenger.removeCurrentSnackBar();
        },
      ),
    );

    messenger.showSnackBar(snackBar);

    // Force hide after exactly 4 seconds.
    _removeMessageTimer = Timer(
      const Duration(seconds: 4),
          () {
        if (!mounted) return;

        ScaffoldMessenger.of(context)
            .removeCurrentSnackBar();
      },
    );
  }

  // =========================================================
  // CLEAR CART
  // =========================================================

  void _clearCart() {
    if (_cartProducts.isEmpty) return;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: ivory,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text(
            'Clear Cart?',
            style: TextStyle(
              color: darkBurgundy,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: const Text(
            'Are you sure you want to remove all items from your cart?',
            style: TextStyle(
              color: mutedText,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(
                'CANCEL',
                style: TextStyle(
                  color: mutedText,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                final List<int> ids = _cartProducts
                    .map(
                      (e) {
                    final dynamic rawId = e['id'];

                    return rawId is int
                        ? rawId
                        : int.tryParse(
                      rawId?.toString() ?? '',
                    ) ??
                        0;
                  },
                )
                    .where((id) => id != 0)
                    .toList();

                setState(() {
                  _cartProducts.clear();
                  _quantities.clear();
                });

                for (final id in ids) {
                  widget.onRemove?.call(id);
                }

                Navigator.pop(context);

                _showMessage(
                  'Cart cleared successfully',
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: burgundy,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'CLEAR CART',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // =========================================================
  // MESSAGE
  // =========================================================

  void _showMessage(String message) {
    if (!mounted) return;

    _removeMessageTimer?.cancel();

    final ScaffoldMessengerState messenger =
    ScaffoldMessenger.of(context);

    messenger.removeCurrentSnackBar();

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: darkBurgundy,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    final bool isDesktop =
        MediaQuery.of(context).size.width >= 850;

    return Scaffold(
      backgroundColor: ivory,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: _cartProducts.isEmpty
                  ? _buildEmptyCart()
                  : isDesktop
                  ? _buildDesktopCart()
                  : _buildMobileCart(),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // HEADER
  // =========================================================

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        18,
        15,
        18,
        18,
      ),
      decoration: BoxDecoration(
        color: darkBurgundy,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: darkBurgundy.withValues(
              alpha: 0.20,
            ),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              _headerIcon(
                Icons.arrow_back_ios_new_rounded,
                    () {
                  Navigator.pop(context);
                },
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'GUL JEWELS',
                      style: TextStyle(
                        color: lightGold,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'YOUR SHOPPING BAG',
                      style: TextStyle(
                        color: Colors.white.withValues(
                          alpha: 0.62,
                        ),
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.7,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: _toggleSearch,
                child: Container(
                  width: 43,
                  height: 43,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(
                      alpha: 0.09,
                    ),
                    borderRadius:
                    BorderRadius.circular(15),
                    border: Border.all(
                      color: Colors.white.withValues(
                        alpha: 0.16,
                      ),
                    ),
                  ),
                  child: Icon(
                    _isSearchOpen
                        ? Icons.close_rounded
                        : Icons.search_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(
                    alpha: 0.09,
                  ),
                  borderRadius:
                  BorderRadius.circular(30),
                  border: Border.all(
                    color: lightGold.withValues(
                      alpha: 0.30,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.shopping_bag_outlined,
                      color: lightGold,
                      size: 17,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$_totalItems',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          AnimatedSize(
            duration:
            const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            child: _isSearchOpen
                ? Padding(
              padding:
              const EdgeInsets.only(top: 14),
              child: _buildSearchField(),
            )
                : const SizedBox.shrink(),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration:
                      const BoxDecoration(
                        color: champagneGold,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _cartProducts.length == 1
                          ? '1 jewellery piece'
                          : '${_cartProducts.length} jewellery pieces',
                      style: TextStyle(
                        color:
                        Colors.white.withValues(
                          alpha: 0.70,
                        ),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (_cartProducts.isNotEmpty)
                GestureDetector(
                  onTap: _clearCart,
                  child: Container(
                    padding:
                    const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(
                        alpha: 0.07,
                      ),
                      borderRadius:
                      BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'CLEAR CART',
                      style: TextStyle(
                        color: lightGold,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // =========================================================
  // SEARCH FIELD
  // =========================================================

  Widget _buildSearchField() {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: TextField(
        controller: _searchController,
        focusNode: _searchFocusNode,
        textInputAction: TextInputAction.search,
        style: const TextStyle(
          color: darkBurgundy,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText:
          'Search products in your cart...',
          hintStyle: const TextStyle(
            color: mutedText,
            fontSize: 12,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: burgundy,
            size: 20,
          ),
          suffixIcon: _searchText.isNotEmpty
              ? IconButton(
            onPressed: () {
              _searchController.clear();
            },
            icon: const Icon(
              Icons.close_rounded,
              color: mutedText,
              size: 18,
            ),
          )
              : null,
          contentPadding:
          const EdgeInsets.symmetric(
            vertical: 13,
          ),
        ),
      ),
    );
  }

  // =========================================================
  // HEADER ICON
  // =========================================================

  Widget _headerIcon(
      IconData icon,
      VoidCallback onTap,
      ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 43,
        height: 43,
        decoration: BoxDecoration(
          color: Colors.white.withValues(
            alpha: 0.10,
          ),
          borderRadius:
          BorderRadius.circular(15),
          border: Border.all(
            color: Colors.white.withValues(
              alpha: 0.18,
            ),
          ),
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: 18,
        ),
      ),
    );
  }

  // =========================================================
  // DESKTOP CART
  // =========================================================

  Widget _buildDesktopCart() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        24,
        25,
        24,
        10,
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 7,
                child: _buildProductsSection(),
              ),
              const SizedBox(width: 25),
              SizedBox(
                width: 370,
                child: _buildSummaryCard(),
              ),
            ],
          ),
          const SizedBox(height: 25),
          _buildFooter(),
        ],
      ),
    );
  }

  // =========================================================
  // MOBILE CART
  // =========================================================

  Widget _buildMobileCart() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        16,
        20,
        16,
        10,
      ),
      child: Column(
        children: [
          _buildProductsSection(),
          const SizedBox(height: 20),
          _buildSummaryCard(),
          const SizedBox(height: 25),
          _buildFooter(),
        ],
      ),
    );
  }

  // =========================================================
  // PRODUCTS SECTION
  // =========================================================

  Widget _buildProductsSection() {
    final products = _filteredProducts;

    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Your Selection',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: darkBurgundy,
                ),
              ),
            ),
            Text(
              '$_totalItems items',
              style: const TextStyle(
                fontSize: 12,
                color: mutedText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Beautiful pieces selected for you',
                style: TextStyle(
                  fontSize: 12,
                  color: mutedText,
                ),
              ),
            ),
            if (_searchText.isNotEmpty)
              Text(
                '${products.length} found',
                style: const TextStyle(
                  color: burgundy,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
          ],
        ),
        const SizedBox(height: 17),
        if (products.isEmpty)
          _buildNoSearchResults()
        else
          ...products.map(
                (product) => Padding(
              padding:
              const EdgeInsets.only(bottom: 14),
              child: _buildProductCard(product),
            ),
          ),
      ],
    );
  }

  // =========================================================
  // NO SEARCH RESULTS
  // =========================================================

  Widget _buildNoSearchResults() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 38,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
        BorderRadius.circular(24),
        border: Border.all(
          color: borderColor,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: const BoxDecoration(
              color: softIvory,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.search_off_rounded,
              color: champagneGold,
              size: 29,
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            'No matching product',
            style: TextStyle(
              color: darkBurgundy,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Try another product name or category.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: mutedText,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: _clearSearch,
            child: const Text(
              'CLEAR SEARCH',
              style: TextStyle(
                color: burgundy,
                fontWeight: FontWeight.w900,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // PRODUCT CARD
  // =========================================================

  Widget _buildProductCard(
      Map<String, dynamic> product,
      ) {
    final dynamic rawId = product['id'];

    final int? id = rawId is int
        ? rawId
        : int.tryParse(
      rawId?.toString() ?? '',
    );

    if (id == null) {
      return const SizedBox.shrink();
    }

    final int quantity =
        _quantities[id] ?? 1;

    final String name =
        product['name']?.toString() ??
            'Jewellery';

    final String category =
        product['category']?.toString() ??
            'Jewellery';

    final String image =
        product['image']?.toString() ?? '';

    final int offer =
    _offerPrice(product);

    final int original =
    _originalPrice(product);

    final int discount =
    _discount(product);

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
        BorderRadius.circular(25),
        border: Border.all(
          color: borderColor,
        ),
        boxShadow: [
          BoxShadow(
            color: darkBurgundy.withValues(
              alpha: 0.045,
            ),
            blurRadius: 20,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          // IMAGE
          GestureDetector(
            onTap: () => _openProduct(product),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius:
                  BorderRadius.circular(19),
                  child: Container(
                    width: 112,
                    height: 112,
                    color: softIvory,
                    child: image.isEmpty
                        ? const Icon(
                      Icons.diamond_outlined,
                      size: 38,
                      color: champagneGold,
                    )
                        : Image.asset(
                      image,
                      fit: BoxFit.cover,
                      errorBuilder:
                          (_, __, ___) {
                        return const Icon(
                          Icons
                              .diamond_outlined,
                          size: 38,
                          color:
                          champagneGold,
                        );
                      },
                    ),
                  ),
                ),
                if (discount > 0)
                  Positioned(
                    left: 7,
                    top: 7,
                    child: Container(
                      padding:
                      const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 5,
                      ),
                      decoration:
                      BoxDecoration(
                        color: burgundy,
                        borderRadius:
                        BorderRadius.circular(9),
                      ),
                      child: Text(
                        '$discount% OFF',
                        style:
                        const TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight:
                          FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(width: 14),

          // INFO
          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        category.toUpperCase(),
                        style:
                        const TextStyle(
                          fontSize: 9,
                          fontWeight:
                          FontWeight.w900,
                          letterSpacing: 1.2,
                          color: champagneGold,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        _removeProduct(product);
                      },
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration:
                        const BoxDecoration(
                          color: softIvory,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons
                              .delete_outline_rounded,
                          size: 17,
                          color: burgundy,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 5),

                GestureDetector(
                  onTap: () =>
                      _openProduct(product),
                  child: Text(
                    name,
                    maxLines: 2,
                    overflow:
                    TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.2,
                      fontWeight:
                      FontWeight.w900,
                      color: darkBurgundy,
                    ),
                  ),
                ),

                const SizedBox(height: 9),

                Row(
                  children: [
                    Text(
                      _formatPrice(offer),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight:
                        FontWeight.w900,
                        color: burgundy,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (original > offer)
                      Text(
                        _formatPrice(original),
                        style:
                        const TextStyle(
                          fontSize: 11,
                          color: mutedText,
                          decoration:
                          TextDecoration
                              .lineThrough,
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 11),

                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment:
                  WrapCrossAlignment.center,
                  children: [
                    const Text(
                      'Qty',
                      style: TextStyle(
                        fontSize: 11,
                        color: mutedText,
                        fontWeight:
                        FontWeight.w600,
                      ),
                    ),
                    _quantityButton(
                      icon: Icons.remove,
                      enabled: quantity > 1,
                      onTap: () {
                        if (quantity > 1) {
                          _changeQuantity(
                            product,
                            -1,
                          );
                        }
                      },
                    ),
                    SizedBox(
                      width: 27,
                      child: Center(
                        child: Text(
                          '$quantity',
                          style:
                          const TextStyle(
                            fontSize: 13,
                            fontWeight:
                            FontWeight.w900,
                            color: darkBurgundy,
                          ),
                        ),
                      ),
                    ),
                    _quantityButton(
                      icon: Icons.add,
                      enabled: quantity < 99,
                      onTap: () {
                        if (quantity < 99) {
                          _changeQuantity(
                            product,
                            1,
                          );
                        }
                      },
                    ),

                    // WISHLIST
                    GestureDetector(
                      onTap: () {
                        _moveToWishlist(product);
                      },
                      child: Container(
                        padding:
                        const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: softIvory,
                          borderRadius:
                          BorderRadius.circular(
                            10,
                          ),
                          border: Border.all(
                            color: borderColor,
                          ),
                        ),
                        child: const Row(
                          mainAxisSize:
                          MainAxisSize.min,
                          children: [
                            Icon(
                              Icons
                                  .favorite_border_rounded,
                              size: 14,
                              color: burgundy,
                            ),
                            SizedBox(width: 5),
                            Text(
                              'Wishlist',
                              style: TextStyle(
                                color: burgundy,
                                fontSize: 9,
                                fontWeight:
                                FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 9),

                GestureDetector(
                  onTap: () =>
                      _openProduct(product),
                  child: const Row(
                    mainAxisSize:
                    MainAxisSize.min,
                    children: [
                      Text(
                        'VIEW PRODUCT',
                        style: TextStyle(
                          color: burgundy,
                          fontSize: 9,
                          fontWeight:
                          FontWeight.w900,
                          letterSpacing: 0.7,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons
                            .arrow_forward_rounded,
                        color: burgundy,
                        size: 14,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // QUANTITY BUTTON
  // =========================================================

  Widget _quantityButton({
    required IconData icon,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration:
        const Duration(milliseconds: 180),
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: enabled
              ? softIvory
              : softIvory.withValues(
            alpha: 0.5,
          ),
          borderRadius:
          BorderRadius.circular(9),
          border: Border.all(
            color: enabled
                ? borderColor
                : borderColor.withValues(
              alpha: 0.5,
            ),
          ),
        ),
        child: Icon(
          icon,
          size: 14,
          color: enabled
              ? burgundy
              : mutedText.withValues(
            alpha: 0.4,
          ),
        ),
      ),
    );
  }

  // =========================================================
  // FREE DELIVERY PROGRESS
  // =========================================================

  Widget _buildDeliveryProgress() {
    final bool unlocked =
        _subtotal >= freeDeliveryThreshold;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: unlocked
            ? champagneGold.withValues(
          alpha: 0.13,
        )
            : Colors.white.withValues(
          alpha: 0.065,
        ),
        borderRadius:
        BorderRadius.circular(16),
        border: Border.all(
          color: unlocked
              ? champagneGold.withValues(
            alpha: 0.35,
          )
              : Colors.white.withValues(
            alpha: 0.10,
          ),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                unlocked
                    ? Icons.local_shipping_rounded
                    : Icons.local_shipping_outlined,
                color: lightGold,
                size: 19,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  unlocked
                      ? 'You unlocked FREE delivery!'
                      : 'Add ${_formatPrice(_remainingForFreeDelivery)} for FREE delivery',
                  style: TextStyle(
                    color: Colors.white.withValues(
                      alpha: 0.86,
                    ),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (unlocked)
                const Icon(
                  Icons.check_circle_rounded,
                  color: lightGold,
                  size: 17,
                ),
            ],
          ),
          if (!unlocked) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius:
              BorderRadius.circular(20),
              child: LinearProgressIndicator(
                value: _deliveryProgress,
                minHeight: 5,
                backgroundColor:
                Colors.white.withValues(
                  alpha: 0.12,
                ),
                valueColor:
                const AlwaysStoppedAnimation(
                  lightGold,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // =========================================================
  // SUMMARY CARD
  // =========================================================

  Widget _buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        color: darkBurgundy,
        borderRadius:
        BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: darkBurgundy.withValues(
              alpha: 0.17,
            ),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: champagneGold.withValues(
                    alpha: 0.13,
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.receipt_long_outlined,
                  color: lightGold,
                  size: 19,
                ),
              ),
              const SizedBox(width: 11),
              const Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    'ORDER SUMMARY',
                    style: TextStyle(
                      color: lightGold,
                      fontSize: 10,
                      fontWeight:
                      FontWeight.w900,
                      letterSpacing: 1.6,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Your Jewellery Bag',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight:
                      FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 22),

          _buildDeliveryProgress(),

          const SizedBox(height: 22),

          _summaryRow(
            'Original Price',
            _formatPrice(_originalTotal),
          ),

          const SizedBox(height: 13),

          _summaryRow(
            'You Save',
            '- ${_formatPrice(_savings)}',
            valueColor: lightGold,
          ),

          const SizedBox(height: 13),

          _summaryRow(
            'Delivery',
            _deliveryCharge == 0
                ? 'FREE'
                : _formatPrice(_deliveryCharge),
            valueColor: lightGold,
          ),

          const SizedBox(height: 19),

          Container(
            height: 1,
            color: Colors.white.withValues(
              alpha: 0.14,
            ),
          ),

          const SizedBox(height: 19),

          Row(
            mainAxisAlignment:
            MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'TOTAL',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
              Text(
                _formatPrice(_grandTotal),
                style: const TextStyle(
                  color: lightGold,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),

          const SizedBox(height: 19),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: Colors.white.withValues(
                alpha: 0.065,
              ),
              borderRadius:
              BorderRadius.circular(15),
              border: Border.all(
                color: Colors.white.withValues(
                  alpha: 0.10,
                ),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.auto_awesome_rounded,
                  color: lightGold,
                  size: 18,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    'You are saving ${_formatPrice(_savings)} on this order.',
                    style: TextStyle(
                      color: Colors.white.withValues(
                        alpha: 0.82,
                      ),
                      fontSize: 11,
                      height: 1.35,
                      fontWeight:
                      FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 19),

          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: () {
                if (_cartProducts.isEmpty) {
                  _showMessage(
                    'Your cart is empty.',
                  );
                  return;
                }

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        CheckoutScreen(
                          cartProducts:
                          _cartProducts,
                          quantities:
                          _quantities,
                          subtotal:
                          _subtotal.toDouble(),
                          deliveryCharge:
                          _deliveryCharge
                              .toDouble(),
                          total:
                          _grandTotal.toDouble(),
                        ),
                  ),
                );
              },
              style:
              ElevatedButton.styleFrom(
                backgroundColor: lightGold,
                foregroundColor: darkBurgundy,
                elevation: 0,
                shape:
                RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(17),
                ),
              ),
              child: const Row(
                mainAxisAlignment:
                MainAxisAlignment.center,
                children: [
                  Text(
                    'PROCEED TO CHECKOUT',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight:
                      FontWeight.w900,
                      letterSpacing: 0.7,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          Row(
            mainAxisAlignment:
            MainAxisAlignment.center,
            children: [
              Icon(
                Icons.lock_outline_rounded,
                color: Colors.white.withValues(
                  alpha: 0.55,
                ),
                size: 14,
              ),
              const SizedBox(width: 6),
              Text(
                'Secure & protected checkout',
                style: TextStyle(
                  color: Colors.white.withValues(
                    alpha: 0.55,
                  ),
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =========================================================
  // SUMMARY ROW
  // =========================================================

  Widget _summaryRow(
      String title,
      String value, {
        Color? valueColor,
      }) {
    return Row(
      mainAxisAlignment:
      MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Colors.white.withValues(
              alpha: 0.68,
            ),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color:
            valueColor ?? Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  // =========================================================
  // FOOTER
  // =========================================================

  Widget _buildFooter() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        22,
        25,
        22,
        22,
      ),
      decoration: BoxDecoration(
        color: darkBurgundy,
        borderRadius:
        BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: darkBurgundy.withValues(
              alpha: 0.10,
            ),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            'GUL JEWELS',
            style: TextStyle(
              color: lightGold,
              fontSize: 20,
              fontWeight: FontWeight.w900,
              letterSpacing: 2.5,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Timeless elegance, made for every moment.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(
                alpha: 0.65,
              ),
              fontSize: 11,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            height: 1,
            color: Colors.white.withValues(
              alpha: 0.10,
            ),
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final bool compact =
                  constraints.maxWidth < 520;

              if (compact) {
                return Column(
                  children: [
                    _footerTrustItem(
                      Icons.verified_outlined,
                      'Premium Collection',
                    ),
                    const SizedBox(height: 11),
                    _footerTrustItem(
                      Icons.lock_outline_rounded,
                      'Secure Shopping',
                    ),
                    const SizedBox(height: 11),
                    _footerTrustItem(
                      Icons.support_agent_rounded,
                      'Easy Support',
                    ),
                  ],
                );
              }

              return Row(
                mainAxisAlignment:
                MainAxisAlignment.spaceEvenly,
                children: [
                  _footerTrustItem(
                    Icons.verified_outlined,
                    'Premium Collection',
                  ),
                  _footerTrustItem(
                    Icons.lock_outline_rounded,
                    'Secure Shopping',
                  ),
                  _footerTrustItem(
                    Icons.support_agent_rounded,
                    'Easy Support',
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          Container(
            height: 1,
            color: Colors.white.withValues(
              alpha: 0.10,
            ),
          ),
          const SizedBox(height: 17),
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
            },
            child: Container(
              padding:
              const EdgeInsets.symmetric(
                horizontal: 17,
                vertical: 11,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(
                  alpha: 0.07,
                ),
                borderRadius:
                BorderRadius.circular(14),
                border: Border.all(
                  color: lightGold.withValues(
                    alpha: 0.25,
                  ),
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.arrow_back_rounded,
                    color: lightGold,
                    size: 16,
                  ),
                  SizedBox(width: 7),
                  Text(
                    'CONTINUE SHOPPING',
                    style: TextStyle(
                      color: lightGold,
                      fontSize: 10,
                      fontWeight:
                      FontWeight.w900,
                      letterSpacing: 0.7,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 17),
          Text(
            '© 2026 GUL JEWELS • Crafted with elegance',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(
                alpha: 0.38,
              ),
              fontSize: 9,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // FOOTER TRUST ITEM
  // =========================================================

  Widget _footerTrustItem(
      IconData icon,
      String title,
      ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: champagneGold.withValues(
              alpha: 0.10,
            ),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: lightGold,
            size: 15,
          ),
        ),
        const SizedBox(width: 7),
        Text(
          title,
          style: TextStyle(
            color: Colors.white.withValues(
              alpha: 0.68,
            ),
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // =========================================================
  // EMPTY CART
  // =========================================================

  Widget _buildEmptyCart() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        20,
        35,
        20,
        15,
      ),
      child: Column(
        children: [
          const SizedBox(height: 15),
          Container(
            width: 135,
            height: 135,
            decoration: BoxDecoration(
              color: softIvory,
              shape: BoxShape.circle,
              border: Border.all(
                color: borderColor,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: darkBurgundy.withValues(
                    alpha: 0.06,
                  ),
                  blurRadius: 20,
                ),
              ],
            ),
            child: const Icon(
              Icons.shopping_bag_outlined,
              size: 53,
              color: champagneGold,
            ),
          ),
          const SizedBox(height: 27),
          const Text(
            'Your Cart is Empty',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: darkBurgundy,
              fontSize: 26,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 9),
          const Text(
            'Your perfect piece is waiting.\n'
                'Explore our collection and find something beautiful.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: mutedText,
              fontSize: 13,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 25),
          SizedBox(
            height: 51,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(
                Icons.arrow_back_rounded,
                size: 18,
              ),
              label: const Text(
                'CONTINUE SHOPPING',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.7,
                ),
              ),
              style:
              ElevatedButton.styleFrom(
                backgroundColor: burgundy,
                foregroundColor: Colors.white,
                elevation: 0,
                padding:
                const EdgeInsets.symmetric(
                  horizontal: 25,
                ),
                shape:
                RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          const SizedBox(height: 35),
          _buildFooter(),
        ],
      ),
    );
  }
}