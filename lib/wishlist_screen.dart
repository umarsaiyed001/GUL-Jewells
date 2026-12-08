import 'package:flutter/material.dart';

class WishlistScreen extends StatefulWidget {
  final List<Map<String, dynamic>> wishlistProducts;

  final void Function(int productId)? onRemove;
  final void Function(Map<String, dynamic> product)? onProductTap;
  final void Function(Map<String, dynamic> product)? onAddToCart;

  const WishlistScreen({
    super.key,
    required this.wishlistProducts,
    this.onRemove,
    this.onProductTap,
    this.onAddToCart,
  });

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  // =========================================================
  // PREMIUM GUL JEWELS COLORS
  // =========================================================

  static const Color ivory = Color(0xFFF8F4EE);
  static const Color softIvory = Color(0xFFF1EAE1);
  static const Color burgundy = Color(0xFF5A1725);
  static const Color darkBurgundy = Color(0xFF3E0D18);
  static const Color champagneGold = Color(0xFFC6A15B);
  static const Color lightGold = Color(0xFFD8BC82);
  static const Color mutedText = Color(0xFF80766D);
  static const Color borderColor = Color(0xFFE9DED0);

  // =========================================================
  // STATE
  // =========================================================

  late List<Map<String, dynamic>> _wishlistProducts;

  final TextEditingController _searchController =
  TextEditingController();

  final FocusNode _searchFocusNode = FocusNode();

  final ScrollController _scrollController =
  ScrollController();

  String _searchText = '';

  bool _isSearchOpen = false;

  bool _isGridView = true;

  String _sortOption = 'Default';

  bool _showBackButton = false;

  // =========================================================
  // INIT
  // =========================================================

  @override
  void initState() {
    super.initState();

    _wishlistProducts =
    List<Map<String, dynamic>>.from(
      widget.wishlistProducts,
    );

    _scrollController.addListener(_handleScroll);

    _searchController.addListener(() {
      if (!mounted) return;

      setState(() {
        _searchText =
            _searchController.text.trim().toLowerCase();
      });
    });
  }

  // =========================================================
  // SCROLL LISTENER
  // =========================================================

  void _handleScroll() {
    final bool shouldShow =
        _scrollController.hasClients &&
            _scrollController.offset > 280;

    if (shouldShow != _showBackButton && mounted) {
      setState(() {
        _showBackButton = shouldShow;
      });
    }
  }

  // =========================================================
  // DISPOSE
  // =========================================================

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();

    super.dispose();
  }

  // =========================================================
  // PRICE HELPERS
  // =========================================================

  String _formatPrice(dynamic price) {
    final double value = price is num
        ? price.toDouble()
        : double.tryParse(price.toString()) ?? 0;

    return '₹${value.toStringAsFixed(0)}';
  }

  int _offerPrice(Map<String, dynamic> product) {
    return (product['offerPrice'] as num?)?.toInt() ?? 0;
  }

  int _originalPrice(Map<String, dynamic> product) {
    return (product['originalPrice'] as num?)?.toInt() ?? 0;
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
  // VISIBLE PRODUCTS
  // =========================================================

  List<Map<String, dynamic>> get _visibleProducts {
    List<Map<String, dynamic>> products =
    List<Map<String, dynamic>>.from(
      _wishlistProducts,
    );

    if (_searchText.isNotEmpty) {
      products = products.where((product) {
        final String name =
            product['name']?.toString().toLowerCase() ?? '';

        final String category =
            product['category']?.toString().toLowerCase() ?? '';

        return name.contains(_searchText) ||
            category.contains(_searchText);
      }).toList();
    }

    if (_sortOption == 'Price: Low to High') {
      products.sort(
            (a, b) =>
            _offerPrice(a).compareTo(_offerPrice(b)),
      );
    }

    if (_sortOption == 'Price: High to Low') {
      products.sort(
            (a, b) =>
            _offerPrice(b).compareTo(_offerPrice(a)),
      );
    }

    if (_sortOption == 'Discount') {
      products.sort(
            (a, b) =>
            _discount(b).compareTo(_discount(a)),
      );
    }

    return products;
  }

  // =========================================================
  // OPEN SEARCH
  // =========================================================

  void _openSearch() {
    setState(() {
      _isSearchOpen = true;
    });

    Future.delayed(
      const Duration(milliseconds: 120),
          () {
        if (mounted) {
          _searchFocusNode.requestFocus();
        }
      },
    );
  }

  // =========================================================
  // CLOSE SEARCH
  // =========================================================

  void _closeSearch() {
    setState(() {
      _isSearchOpen = false;
      _searchText = '';
      _searchController.clear();
    });

    _searchFocusNode.unfocus();
  }

  // =========================================================
  // SCROLL TOP
  // =========================================================

  void _scrollToTop() {
    if (!_scrollController.hasClients) {
      return;
    }

    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
    );
  }

  // =========================================================
  // BACK TO HOME
  // =========================================================

  void _goBack() {
    Navigator.pop(context);
  }

  // =========================================================
  // REMOVE PRODUCT
  // =========================================================

  void _removeProduct(
      Map<String, dynamic> product,
      ) {
    final int id = product['id'] as int;

    setState(() {
      _wishlistProducts.removeWhere(
            (item) => item['id'] == id,
      );
    });

    widget.onRemove?.call(id);

    _showMessage(
      'Removed from wishlist',
      icon: Icons.favorite_border_rounded,
    );
  }

  // =========================================================
  // ADD TO CART
  // =========================================================

  void _addToCart(
      Map<String, dynamic> product,
      ) {
    if (widget.onAddToCart != null) {
      widget.onAddToCart!.call(product);

      _showMessage(
        'Added to cart',
        icon: Icons.shopping_bag_outlined,
      );

      return;
    }

    _showMessage(
      'Cart connection is not configured',
      icon: Icons.info_outline_rounded,
    );
  }

  // =========================================================
  // OPEN PRODUCT
  // =========================================================

  void _openProduct(
      Map<String, dynamic> product,
      ) {
    widget.onProductTap?.call(product);
  }

  // =========================================================
  // CLEAR WISHLIST
  // =========================================================

  Future<void> _clearWishlist() async {
    if (_wishlistProducts.isEmpty) {
      return;
    }

    final bool? confirmed =
    await showDialog<bool>(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding:
          const EdgeInsets.symmetric(
            horizontal: 24,
          ),
          child: Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: ivory,
              borderRadius:
              BorderRadius.circular(28),
              border: Border.all(
                color: borderColor,
              ),
              boxShadow: [
                BoxShadow(
                  color: darkBurgundy.withValues(
                    alpha: 0.18,
                  ),
                  blurRadius: 30,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 65,
                  height: 65,
                  decoration: BoxDecoration(
                    color: softIvory,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: borderColor,
                    ),
                  ),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    color: burgundy,
                    size: 30,
                  ),
                ),

                const SizedBox(height: 18),

                const Text(
                  'Clear Wishlist?',
                  style: TextStyle(
                    color: darkBurgundy,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                  ),
                ),

                const SizedBox(height: 9),

                const Text(
                  'All saved jewellery pieces will be removed from your wishlist.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: mutedText,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 24),

                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 47,
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.pop(
                              context,
                              false,
                            );
                          },
                          style:
                          OutlinedButton.styleFrom(
                            foregroundColor:
                            burgundy,
                            side:
                            const BorderSide(
                              color:
                              champagneGold,
                            ),
                            shape:
                            RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius
                                  .circular(
                                14,
                              ),
                            ),
                          ),
                          child: const Text(
                            'CANCEL',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight:
                              FontWeight.w900,
                              letterSpacing: 0.7,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: SizedBox(
                        height: 47,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(
                              context,
                              true,
                            );
                          },
                          style:
                          ElevatedButton.styleFrom(
                            backgroundColor:
                            burgundy,
                            foregroundColor:
                            Colors.white,
                            elevation: 0,
                            shape:
                            RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius
                                  .circular(
                                14,
                              ),
                            ),
                          ),
                          child: const Text(
                            'CLEAR ALL',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight:
                              FontWeight.w900,
                              letterSpacing: 0.7,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    final List<int> ids =
    _wishlistProducts
        .map(
          (product) =>
      product['id'] as int,
    )
        .toList();

    setState(() {
      _wishlistProducts.clear();
    });

    for (final int id in ids) {
      widget.onRemove?.call(id);
    }

    _showMessage(
      'Wishlist cleared',
      icon: Icons.delete_sweep_outlined,
    );
  }

  // =========================================================
  // MESSAGE
  // =========================================================

  void _showMessage(
      String message, {
        IconData icon =
            Icons.check_circle_outline_rounded,
      }) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              icon,
              color: lightGold,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: darkBurgundy,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        duration:
        const Duration(seconds: 2),
        shape: RoundedRectangleBorder(
          borderRadius:
          BorderRadius.circular(16),
        ),
      ),
    );
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    final double width =
        MediaQuery.of(context).size.width;

    final bool isDesktop =
        width >= 850;

    return Scaffold(
      backgroundColor: ivory,

      body: SafeArea(
        child: CustomScrollView(
          controller: _scrollController,
          physics:
          const BouncingScrollPhysics(),
          slivers: [
            _buildHeader(),

            if (_wishlistProducts.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _buildEmptyWishlist(),
              )
            else ...[
              _buildHeroSection(),
              _buildToolbar(),
              _buildProductSection(
                isDesktop,
              ),
              _buildFeatureBanner(),
              _buildTrustSection(),
              _buildFooter(),
            ],

            const SliverToBoxAdapter(
              child: SizedBox(height: 40),
            ),
          ],
        ),
      ),

      // =====================================================
      // BACK TO TOP
      // =====================================================

      floatingActionButton:
      AnimatedScale(
        scale: _showBackButton ? 1 : 0,
        duration:
        const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        child: FloatingActionButton(
          mini: true,
          backgroundColor: burgundy,
          elevation: 8,
          onPressed: _scrollToTop,
          child: const Icon(
            Icons.keyboard_arrow_up_rounded,
            color: Colors.white,
            size: 22,
          ),
        ),
      ),
    );
  }

  // =========================================================
  // HEADER
  // HOME PAGE STYLE
  // =========================================================

  Widget _buildHeader() {
    return SliverPersistentHeader(
      pinned: true,
      delegate: _WishlistHeaderDelegate(
        minHeight: _isSearchOpen ? 122 : 76,
        maxHeight: _isSearchOpen ? 122 : 76,
        child: Container(
          color: ivory,
          padding:
          const EdgeInsets.fromLTRB(
            18,
            9,
            18,
            8,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  // LOGO
                  Container(
                    width: 48,
                    height: 48,
                    padding:
                    const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                      BorderRadius.circular(15),
                      border: Border.all(
                        color: lightGold
                            .withValues(
                          alpha: 0.55,
                        ),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: burgundy
                              .withValues(
                            alpha: 0.07,
                          ),
                          blurRadius: 15,
                          offset:
                          const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Image.asset(
                      'assets/jewells_logo.png',
                      fit: BoxFit.contain,
                      errorBuilder:
                          (_, __, ___) {
                        return const Icon(
                          Icons.diamond_outlined,
                          color:
                          champagneGold,
                          size: 25,
                        );
                      },
                    ),
                  ),

                  const SizedBox(width: 10),

                  // BRAND
                  const Expanded(
                    child: Column(
                      mainAxisAlignment:
                      MainAxisAlignment.center,
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          'GUL JEWELS',
                          style: TextStyle(
                            color: burgundy,
                            fontSize: 16,
                            fontWeight:
                            FontWeight.w900,
                            letterSpacing: 2,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'YOUR WISHLIST',
                          style: TextStyle(
                            color: mutedText,
                            fontSize: 9.5,
                            fontWeight:
                            FontWeight.w600,
                            letterSpacing: 0.7,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // SEARCH
                  AnimatedContainer(
                    duration:
                    const Duration(
                      milliseconds: 230,
                    ),
                    curve: Curves.easeOutCubic,
                    width: _isSearchOpen
                        ? 190
                        : 40,
                    height: 40,
                    child: _isSearchOpen
                        ? _buildExpandedSearch()
                        : _headerAction(
                      icon:
                      Icons.search_rounded,
                      onTap: _openSearch,
                    ),
                  ),

                  const SizedBox(width: 7),

                  // WISHLIST COUNT
                  _headerAction(
                    icon:
                    Icons.favorite_rounded,
                    onTap: () {},
                    filled: true,
                    badge:
                    '${_wishlistProducts.length}',
                  ),

                  const SizedBox(width: 7),

                  // BACK
                  _headerAction(
                    icon:
                    Icons.arrow_back_rounded,
                    onTap: _goBack,
                  ),
                ],
              ),

              if (_isSearchOpen)
                const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // EXPANDED SEARCH
  // =========================================================

  Widget _buildExpandedSearch() {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
        BorderRadius.circular(21),
        border: Border.all(
          color: borderColor,
        ),
        boxShadow: [
          BoxShadow(
            color:
            burgundy.withValues(
              alpha: 0.06,
            ),
            blurRadius: 12,
            offset:
            const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        focusNode: _searchFocusNode,
        style: const TextStyle(
          color: darkBurgundy,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
        textInputAction:
        TextInputAction.search,
        decoration: InputDecoration(
          hintText:
          'Search jewellery...',
          hintStyle:
          const TextStyle(
            color: mutedText,
            fontSize: 10,
          ),
          prefixIcon:
          const Icon(
            Icons.search_rounded,
            color: burgundy,
            size: 18,
          ),
          suffixIcon:
          GestureDetector(
            onTap: _closeSearch,
            child: const Icon(
              Icons.close_rounded,
              color: mutedText,
              size: 18,
            ),
          ),
          border: InputBorder.none,
          contentPadding:
          const EdgeInsets.symmetric(
            horizontal: 4,
            vertical: 11,
          ),
        ),
      ),
    );
  }

  // =========================================================
  // HEADER ACTION
  // =========================================================

  Widget _headerAction({
    required IconData icon,
    required VoidCallback onTap,
    String? badge,
    bool filled = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: filled
                  ? burgundy
                  : Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: filled
                    ? burgundy
                    : borderColor,
              ),
              boxShadow: [
                BoxShadow(
                  color: burgundy
                      .withValues(
                    alpha: 0.055,
                  ),
                  blurRadius: 10,
                  offset:
                  const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              icon,
              color: filled
                  ? Colors.white
                  : burgundy,
              size: 18,
            ),
          ),

          if (badge != null)
            Positioned(
              right: -3,
              top: -4,
              child: Container(
                constraints:
                const BoxConstraints(
                  minWidth: 17,
                  minHeight: 17,
                ),
                padding:
                const EdgeInsets.symmetric(
                  horizontal: 4,
                ),
                decoration:
                const BoxDecoration(
                  color: champagneGold,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    badge,
                    style:
                    const TextStyle(
                      color: darkBurgundy,
                      fontSize: 7,
                      fontWeight:
                      FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // =========================================================
  // HERO SECTION
  // =========================================================

  Widget _buildHeroSection() {
    return SliverToBoxAdapter(
      child: Padding(
        padding:
        const EdgeInsets.fromLTRB(
          18,
          18,
          18,
          8,
        ),
        child: Container(
          width: double.infinity,
          padding:
          const EdgeInsets.fromLTRB(
            24,
            25,
            24,
            25,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                darkBurgundy,
                burgundy,
              ],
              begin:
              Alignment.topLeft,
              end:
              Alignment.bottomRight,
            ),
            borderRadius:
            BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color:
                darkBurgundy.withValues(
                  alpha: 0.17,
                ),
                blurRadius: 22,
                offset:
                const Offset(0, 9),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'YOUR COLLECTION',
                      style: TextStyle(
                        color: lightGold,
                        fontSize: 10,
                        fontWeight:
                        FontWeight.w900,
                        letterSpacing: 1.8,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Pieces You Love',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight:
                        FontWeight.w900,
                        height: 1.1,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      '${_wishlistProducts.length} '
                          '${_wishlistProducts.length == 1 ? 'jewellery piece' : 'jewellery pieces'} '
                          'saved for you.',
                      style:
                      const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 15),

              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: Colors.white
                      .withValues(
                    alpha: 0.09,
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: lightGold
                        .withValues(
                      alpha: 0.40,
                    ),
                  ),
                ),
                child: const Icon(
                  Icons.favorite_rounded,
                  color: lightGold,
                  size: 34,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // TOOLBAR
  // =========================================================

  Widget _buildToolbar() {
    final int count =
        _visibleProducts.length;

    return SliverToBoxAdapter(
      child: Padding(
        padding:
        const EdgeInsets.fromLTRB(
          18,
          16,
          18,
          4,
        ),
        child: Container(
          padding:
          const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius:
            BorderRadius.circular(18),
            border: Border.all(
              color: borderColor,
            ),
            boxShadow: [
              BoxShadow(
                color:
                darkBurgundy.withValues(
                  alpha: 0.035,
                ),
                blurRadius: 14,
                offset:
                const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(
                Icons.favorite_border_rounded,
                color: champagneGold,
                size: 18,
              ),

              const SizedBox(width: 8),

              Text(
                '$count '
                    '${count == 1 ? 'piece' : 'pieces'}',
                style: const TextStyle(
                  color: darkBurgundy,
                  fontSize: 12,
                  fontWeight:
                  FontWeight.w800,
                ),
              ),

              const Spacer(),

              // CLEAR
              if (_wishlistProducts.isNotEmpty)
                TextButton(
                  onPressed:
                  _clearWishlist,
                  style:
                  TextButton.styleFrom(
                    foregroundColor:
                    burgundy,
                    padding:
                    const EdgeInsets
                        .symmetric(
                      horizontal: 8,
                    ),
                  ),
                  child: const Text(
                    'CLEAR',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight:
                      FontWeight.w900,
                      letterSpacing:
                      0.5,
                    ),
                  ),
                ),

              const SizedBox(width: 3),

              // SORT
              PopupMenuButton<String>(
                initialValue:
                _sortOption,
                onSelected: (value) {
                  setState(() {
                    _sortOption = value;
                  });
                },
                color: ivory,
                shape:
                RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(
                    16,
                  ),
                ),
                itemBuilder: (context) {
                  return const [
                    PopupMenuItem(
                      value: 'Default',
                      child:
                      Text('Default'),
                    ),
                    PopupMenuItem(
                      value:
                      'Price: Low to High',
                      child: Text(
                          'Price: Low to High'),
                    ),
                    PopupMenuItem(
                      value:
                      'Price: High to Low',
                      child: Text(
                          'Price: High to Low'),
                    ),
                    PopupMenuItem(
                      value: 'Discount',
                      child: Text(
                          'Highest Discount'),
                    ),
                  ];
                },
                child: Container(
                  padding:
                  const EdgeInsets
                      .symmetric(
                    horizontal: 9,
                    vertical: 8,
                  ),
                  decoration:
                  BoxDecoration(
                    color: softIvory,
                    borderRadius:
                    BorderRadius.circular(
                      11,
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.sort_rounded,
                        color: burgundy,
                        size: 16,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'SORT',
                        style:
                        TextStyle(
                          color: burgundy,
                          fontSize: 9,
                          fontWeight:
                          FontWeight.w900,
                          letterSpacing:
                          0.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 6),

              // VIEW
              Container(
                padding:
                const EdgeInsets.all(3),
                decoration:
                BoxDecoration(
                  color: softIvory,
                  borderRadius:
                  BorderRadius.circular(
                    12,
                  ),
                ),
                child: Row(
                  children: [
                    _viewButton(
                      Icons.grid_view_rounded,
                      _isGridView,
                          () {
                        setState(() {
                          _isGridView = true;
                        });
                      },
                    ),
                    _viewButton(
                      Icons.view_list_rounded,
                      !_isGridView,
                          () {
                        setState(() {
                          _isGridView = false;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // VIEW BUTTON
  // =========================================================

  Widget _viewButton(
      IconData icon,
      bool selected,
      VoidCallback onTap,
      ) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration:
        const Duration(milliseconds: 180),
        width: 34,
        height: 31,
        decoration: BoxDecoration(
          color: selected
              ? Colors.white
              : Colors.transparent,
          borderRadius:
          BorderRadius.circular(9),
          boxShadow: selected
              ? [
            BoxShadow(
              color:
              darkBurgundy
                  .withValues(
                alpha: 0.07,
              ),
              blurRadius: 7,
            ),
          ]
              : null,
        ),
        child: Icon(
          icon,
          color: selected
              ? burgundy
              : mutedText,
          size: 17,
        ),
      ),
    );
  }

  // =========================================================
  // PRODUCT SECTION
  // =========================================================

  Widget _buildProductSection(
      bool isDesktop,
      ) {
    final List<Map<String, dynamic>>
    products = _visibleProducts;

    if (products.isEmpty) {
      return SliverToBoxAdapter(
        child: _buildNoSearchResult(),
      );
    }

    if (_isGridView) {
      return SliverPadding(
        padding:
        const EdgeInsets.fromLTRB(
          18,
          18,
          18,
          20,
        ),
        sliver: SliverGrid(
          delegate:
          SliverChildBuilderDelegate(
                (context, index) {
              return _buildWishlistCard(
                products[index],
              );
            },
            childCount:
            products.length,
          ),
          gridDelegate:
          SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent:
            isDesktop ? 350 : 430,
            mainAxisExtent: 465,
            crossAxisSpacing: 17,
            mainAxisSpacing: 17,
          ),
        ),
      );
    }

    return SliverPadding(
      padding:
      const EdgeInsets.fromLTRB(
        18,
        18,
        18,
        20,
      ),
      sliver: SliverList(
        delegate:
        SliverChildBuilderDelegate(
              (context, index) {
            return Padding(
              padding:
              const EdgeInsets.only(
                bottom: 15,
              ),
              child:
              _buildListCard(
                products[index],
              ),
            );
          },
          childCount:
          products.length,
        ),
      ),
    );
  }

  // =========================================================
  // GRID CARD
  // =========================================================

  Widget _buildWishlistCard(
      Map<String, dynamic> product,
      ) {
    final String name =
        product['name']?.toString() ??
            'Jewellery';

    final String category =
        product['category']?.toString() ??
            'Jewellery';

    final String image =
        product['image']?.toString() ?? '';

    final int original =
    _originalPrice(product);

    final int offer =
    _offerPrice(product);

    final int discount =
    _discount(product);

    return GestureDetector(
      onTap: () {
        _openProduct(product);
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
          BorderRadius.circular(27),
          border: Border.all(
            color: borderColor,
          ),
          boxShadow: [
            BoxShadow(
              color:
              darkBurgundy.withValues(
                alpha: 0.055,
              ),
              blurRadius: 22,
              offset:
              const Offset(0, 9),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            // IMAGE
            SizedBox(
              height: 265,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius:
                      const BorderRadius
                          .vertical(
                        top:
                        Radius.circular(
                          27,
                        ),
                      ),
                      child: Container(
                        color: softIvory,
                        child: image.isEmpty
                            ? const Center(
                          child: Icon(
                            Icons
                                .diamond_outlined,
                            color:
                            champagneGold,
                            size: 55,
                          ),
                        )
                            : Image.asset(
                          image,
                          fit:
                          BoxFit.cover,
                          errorBuilder:
                              (
                              context,
                              error,
                              stackTrace,
                              ) {
                            return const Center(
                              child:
                              Icon(
                                Icons
                                    .diamond_outlined,
                                color:
                                champagneGold,
                                size: 55,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),

                  // DISCOUNT
                  if (discount > 0)
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding:
                        const EdgeInsets
                            .symmetric(
                          horizontal: 9,
                          vertical: 6,
                        ),
                        decoration:
                        BoxDecoration(
                          color: burgundy,
                          borderRadius:
                          BorderRadius
                              .circular(
                            10,
                          ),
                        ),
                        child: Text(
                          '$discount% OFF',
                          style:
                          const TextStyle(
                            color:
                            Colors.white,
                            fontSize: 9,
                            fontWeight:
                            FontWeight.w900,
                            letterSpacing:
                            0.3,
                          ),
                        ),
                      ),
                    ),

                  // REMOVE
                  Positioned(
                    top: 12,
                    right: 12,
                    child: GestureDetector(
                      onTap: () {
                        _removeProduct(
                          product,
                        );
                      },
                      child: Container(
                        width: 43,
                        height: 43,
                        decoration:
                        BoxDecoration(
                          color: Colors.white
                              .withValues(
                            alpha: 0.94,
                          ),
                          shape:
                          BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color:
                              darkBurgundy
                                  .withValues(
                                alpha: 0.12,
                              ),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child:
                        const Icon(
                          Icons
                              .favorite_rounded,
                          color: burgundy,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // INFO
            Expanded(
              child: Padding(
                padding:
                const EdgeInsets
                    .fromLTRB(
                  15,
                  13,
                  15,
                  14,
                ),
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      category
                          .toUpperCase(),
                      style:
                      const TextStyle(
                        color:
                        champagneGold,
                        fontSize: 9,
                        fontWeight:
                        FontWeight.w900,
                        letterSpacing: 1.1,
                      ),
                    ),

                    const SizedBox(
                        height: 5),

                    Text(
                      name,
                      maxLines: 1,
                      overflow:
                      TextOverflow
                          .ellipsis,
                      style:
                      const TextStyle(
                        color:
                        darkBurgundy,
                        fontSize: 17,
                        fontWeight:
                        FontWeight.w900,
                      ),
                    ),

                    const SizedBox(
                        height: 8),

                    Row(
                      children: [
                        Text(
                          _formatPrice(
                            offer,
                          ),
                          style:
                          const TextStyle(
                            color: burgundy,
                            fontSize: 17,
                            fontWeight:
                            FontWeight
                                .w900,
                          ),
                        ),
                        const SizedBox(
                            width: 8),
                        if (original >
                            offer)
                          Text(
                            _formatPrice(
                              original,
                            ),
                            style:
                            const TextStyle(
                              color:
                              mutedText,
                              fontSize: 11,
                              decoration:
                              TextDecoration
                                  .lineThrough,
                            ),
                          ),
                      ],
                    ),

                    const Spacer(),

                    // ACTION BUTTONS
                    Row(
                      children: [
                        Expanded(
                          child:
                          SizedBox(
                            height: 41,
                            child:
                            OutlinedButton(
                              onPressed:
                                  () {
                                _openProduct(
                                  product,
                                );
                              },
                              style:
                              OutlinedButton
                                  .styleFrom(
                                foregroundColor:
                                burgundy,
                                side:
                                const BorderSide(
                                  color:
                                  champagneGold,
                                ),
                                shape:
                                RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius
                                      .circular(
                                    13,
                                  ),
                                ),
                                padding:
                                EdgeInsets
                                    .zero,
                              ),
                              child:
                              const Row(
                                mainAxisAlignment:
                                MainAxisAlignment
                                    .center,
                                children: [
                                  Icon(
                                    Icons
                                        .visibility_outlined,
                                    size: 16,
                                  ),
                                  SizedBox(
                                      width: 5),
                                  Text(
                                    'VIEW',
                                    style:
                                    TextStyle(
                                      fontSize:
                                      9,
                                      fontWeight:
                                      FontWeight
                                          .w900,
                                      letterSpacing:
                                      0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(
                            width: 8),

                        Expanded(
                          child:
                          SizedBox(
                            height: 41,
                            child:
                            ElevatedButton(
                              onPressed:
                                  () {
                                _addToCart(
                                  product,
                                );
                              },
                              style:
                              ElevatedButton
                                  .styleFrom(
                                backgroundColor:
                                burgundy,
                                foregroundColor:
                                Colors
                                    .white,
                                elevation: 0,
                                shape:
                                RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius
                                      .circular(
                                    13,
                                  ),
                                ),
                                padding:
                                EdgeInsets
                                    .zero,
                              ),
                              child:
                              const Row(
                                mainAxisAlignment:
                                MainAxisAlignment
                                    .center,
                                children: [
                                  Icon(
                                    Icons
                                        .shopping_bag_outlined,
                                    size: 16,
                                  ),
                                  SizedBox(
                                      width: 5),
                                  Text(
                                    'CART',
                                    style:
                                    TextStyle(
                                      fontSize:
                                      9,
                                      fontWeight:
                                      FontWeight
                                          .w900,
                                      letterSpacing:
                                      0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // LIST CARD
  // =========================================================

  Widget _buildListCard(
      Map<String, dynamic> product,
      ) {
    final String name =
        product['name']?.toString() ??
            'Jewellery';

    final String category =
        product['category']?.toString() ??
            'Jewellery';

    final String image =
        product['image']?.toString() ?? '';

    final int original =
    _originalPrice(product);

    final int offer =
    _offerPrice(product);

    final int discount =
    _discount(product);

    return GestureDetector(
      onTap: () {
        _openProduct(product);
      },
      child: Container(
        padding:
        const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
          BorderRadius.circular(23),
          border: Border.all(
            color: borderColor,
          ),
          boxShadow: [
            BoxShadow(
              color:
              darkBurgundy.withValues(
                alpha: 0.045,
              ),
              blurRadius: 17,
              offset:
              const Offset(0, 7),
            ),
          ],
        ),
        child: Row(
          children: [
            SizedBox(
              width: 125,
              height: 125,
              child: ClipRRect(
                borderRadius:
                BorderRadius.circular(
                  18,
                ),
                child: Container(
                  color: softIvory,
                  child: image.isEmpty
                      ? const Icon(
                    Icons
                        .diamond_outlined,
                    color:
                    champagneGold,
                    size: 45,
                  )
                      : Image.asset(
                    image,
                    fit: BoxFit.cover,
                    errorBuilder:
                        (
                        context,
                        error,
                        stackTrace,
                        ) {
                      return const Icon(
                        Icons
                            .diamond_outlined,
                        color:
                        champagneGold,
                        size: 45,
                      );
                    },
                  ),
                ),
              ),
            ),

            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    category
                        .toUpperCase(),
                    style:
                    const TextStyle(
                      color:
                      champagneGold,
                      fontSize: 9,
                      fontWeight:
                      FontWeight.w900,
                      letterSpacing: 1.1,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    name,
                    maxLines: 2,
                    overflow:
                    TextOverflow.ellipsis,
                    style:
                    const TextStyle(
                      color:
                      darkBurgundy,
                      fontSize: 18,
                      fontWeight:
                      FontWeight.w900,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Row(
                    children: [
                      Text(
                        _formatPrice(
                          offer,
                        ),
                        style:
                        const TextStyle(
                          color: burgundy,
                          fontSize: 17,
                          fontWeight:
                          FontWeight.w900,
                        ),
                      ),
                      const SizedBox(
                          width: 8),
                      if (original >
                          offer)
                        Text(
                          _formatPrice(
                            original,
                          ),
                          style:
                          const TextStyle(
                            color:
                            mutedText,
                            fontSize: 11,
                            decoration:
                            TextDecoration
                                .lineThrough,
                          ),
                        ),
                    ],
                  ),

                  if (discount > 0)
                    Padding(
                      padding:
                      const EdgeInsets
                          .only(
                        top: 6,
                      ),
                      child: Text(
                        'SAVE $discount%',
                        style:
                        const TextStyle(
                          color:
                          champagneGold,
                          fontSize: 9,
                          fontWeight:
                          FontWeight.w900,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(width: 10),

            Column(
              children: [
                _smallActionButton(
                  Icons.favorite_rounded,
                  burgundy,
                      () {
                    _removeProduct(
                      product,
                    );
                  },
                ),
                const SizedBox(height: 8),
                _smallActionButton(
                  Icons
                      .shopping_bag_outlined,
                  burgundy,
                      () {
                    _addToCart(
                      product,
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // SMALL ACTION
  // =========================================================

  Widget _smallActionButton(
      IconData icon,
      Color color,
      VoidCallback onTap,
      ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 43,
        height: 43,
        decoration: BoxDecoration(
          color: softIvory,
          borderRadius:
          BorderRadius.circular(
            14,
          ),
          border: Border.all(
            color: borderColor,
          ),
        ),
        child: Icon(
          icon,
          color: color,
          size: 19,
        ),
      ),
    );
  }

  // =========================================================
  // NO SEARCH RESULT
  // =========================================================

  Widget _buildNoSearchResult() {
    return SliverToBoxAdapter(
      child: Padding(
        padding:
        const EdgeInsets.fromLTRB(
          18,
          20,
          18,
          35,
        ),
        child: Container(
          width: double.infinity,
          padding:
          const EdgeInsets.symmetric(
            horizontal: 25,
            vertical: 65,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius:
            BorderRadius.circular(28),
            border: Border.all(
              color: borderColor,
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 88,
                height: 88,
                decoration:
                const BoxDecoration(
                  color: softIvory,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.search_off_rounded,
                  color: champagneGold,
                  size: 38,
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'No Jewellery Found',
                style: TextStyle(
                  color: darkBurgundy,
                  fontSize: 21,
                  fontWeight:
                  FontWeight.w900,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Nothing in your wishlist matches\n'
                    '"$_searchText".',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: mutedText,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 20),

              OutlinedButton(
                onPressed: _closeSearch,
                style:
                OutlinedButton.styleFrom(
                  foregroundColor:
                  burgundy,
                  side:
                  const BorderSide(
                    color:
                    champagneGold,
                  ),
                  shape:
                  RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius.circular(
                      14,
                    ),
                  ),
                ),
                child: const Text(
                  'CLEAR SEARCH',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight:
                    FontWeight.w900,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // FEATURE BANNER
  // =========================================================

  Widget _buildFeatureBanner() {
    return SliverToBoxAdapter(
      child: Padding(
        padding:
        const EdgeInsets.fromLTRB(
          18,
          8,
          18,
          22,
        ),
        child: Container(
          padding:
          const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: softIvory,
            borderRadius:
            BorderRadius.circular(25),
            border: Border.all(
              color: borderColor,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color:
                    champagneGold,
                  ),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: champagneGold,
                  size: 24,
                ),
              ),

              const SizedBox(width: 14),

              const Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your Style, Your Collection',
                      style: TextStyle(
                        color:
                        darkBurgundy,
                        fontSize: 15,
                        fontWeight:
                        FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Keep your favourite pieces close and discover timeless elegance whenever you want.',
                      style: TextStyle(
                        color: mutedText,
                        fontSize: 11,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // TRUST SECTION
  // =========================================================

  Widget _buildTrustSection() {
    return SliverToBoxAdapter(
      child: Padding(
        padding:
        const EdgeInsets.fromLTRB(
          18,
          0,
          18,
          25,
        ),
        child: Container(
          padding:
          const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 19,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius:
            BorderRadius.circular(24),
            border: Border.all(
              color: borderColor,
            ),
          ),
          child: Wrap(
            alignment:
            WrapAlignment.spaceAround,
            runSpacing: 18,
            spacing: 20,
            children: [
              _trustItem(
                Icons.verified_outlined,
                'Certified',
              ),
              _trustItem(
                Icons.local_shipping_outlined,
                'Secure Delivery',
              ),
              _trustItem(
                Icons.lock_outline_rounded,
                'Safe Shopping',
              ),
              _trustItem(
                Icons.workspace_premium_outlined,
                'Premium Quality',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _trustItem(
      IconData icon,
      String title,
      ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          color: champagneGold,
          size: 21,
        ),
        const SizedBox(width: 7),
        Text(
          title,
          style: const TextStyle(
            color: darkBurgundy,
            fontSize: 10,
            fontWeight:
            FontWeight.w800,
          ),
        ),
      ],
    );
  }

  // =========================================================
  // FOOTER
  // =========================================================

  Widget _buildFooter() {
    return SliverToBoxAdapter(
      child: Container(
        width: double.infinity,
        margin:
        const EdgeInsets.only(
          top: 4,
        ),
        padding:
        const EdgeInsets.fromLTRB(
          22,
          30,
          22,
          24,
        ),
        decoration: const BoxDecoration(
          color: darkBurgundy,
          borderRadius:
          BorderRadius.vertical(
            top: Radius.circular(34),
          ),
        ),
        child: Column(
          children: [
            // BRAND
            const Text(
              'GUL JEWELS',
              style: TextStyle(
                color: lightGold,
                fontSize: 22,
                fontWeight:
                FontWeight.w900,
                letterSpacing: 3,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'TIMELESS ELEGANCE • MADE FOR YOU',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white60,
                fontSize: 9,
                fontWeight:
                FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),

            const SizedBox(height: 18),

            Container(
              width: 55,
              height: 1,
              color: lightGold
                  .withValues(
                alpha: 0.45,
              ),
            ),

            const SizedBox(height: 18),

            const Text(
              'Discover jewellery designed to celebrate '
                  'your special moments with timeless beauty.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 11,
                height: 1.6,
              ),
            ),

            const SizedBox(height: 20),

            // SOCIAL ICONS
            Row(
              mainAxisAlignment:
              MainAxisAlignment.center,
              children: [
                _footerSocial(
                  Icons.camera_alt_outlined,
                ),
                const SizedBox(width: 10),
                _footerSocial(
                  Icons.facebook_rounded,
                ),
                const SizedBox(width: 10),
                _footerSocial(
                  Icons.mail_outline_rounded,
                ),
                const SizedBox(width: 10),
                _footerSocial(
                  Icons.phone_outlined,
                ),
              ],
            ),

            const SizedBox(height: 22),

            Container(
              height: 1,
              color: Colors.white
                  .withValues(
                alpha: 0.10,
              ),
            ),

            const SizedBox(height: 17),

            const Text(
              '© 2026 GUL JEWELS',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 9,
                fontWeight:
                FontWeight.w600,
                letterSpacing: 0.8,
              ),
            ),

            const SizedBox(height: 5),

            const Text(
              'Crafted with elegance & trust',
              style: TextStyle(
                color: lightGold,
                fontSize: 9,
                fontWeight:
                FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _footerSocial(
      IconData icon,
      ) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: Colors.white
            .withValues(
          alpha: 0.08,
        ),
        shape: BoxShape.circle,
        border: Border.all(
          color: lightGold
              .withValues(
            alpha: 0.25,
          ),
        ),
      ),
      child: Icon(
        icon,
        color: lightGold,
        size: 17,
      ),
    );
  }

  // =========================================================
  // EMPTY WISHLIST
  // =========================================================

  Widget _buildEmptyWishlist() {
    return Center(
      child: SingleChildScrollView(
        padding:
        const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,
          children: [
            Container(
              width: 145,
              height: 145,
              decoration: BoxDecoration(
                color: softIvory,
                shape: BoxShape.circle,
                border: Border.all(
                  color: borderColor,
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color:
                    darkBurgundy
                        .withValues(
                      alpha: 0.06,
                    ),
                    blurRadius: 22,
                  ),
                ],
              ),
              child: const Icon(
                Icons
                    .favorite_border_rounded,
                color: champagneGold,
                size: 58,
              ),
            ),

            const SizedBox(height: 27),

            const Text(
              'Your Wishlist is Empty',
              textAlign:
              TextAlign.center,
              style: TextStyle(
                color: darkBurgundy,
                fontSize: 26,
                fontWeight:
                FontWeight.w900,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'Save your favourite jewellery pieces here\n'
                  'and find them whenever you want.',
              textAlign:
              TextAlign.center,
              style: TextStyle(
                color: mutedText,
                fontSize: 13,
                height: 1.6,
              ),
            ),

            const SizedBox(height: 26),

            SizedBox(
              height: 51,
              child:
              ElevatedButton.icon(
                onPressed: _goBack,
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  size: 18,
                ),
                label: const Text(
                  'CONTINUE SHOPPING',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight:
                    FontWeight.w900,
                    letterSpacing: 0.7,
                  ),
                ),
                style:
                ElevatedButton.styleFrom(
                  backgroundColor:
                  burgundy,
                  foregroundColor:
                  Colors.white,
                  elevation: 0,
                  padding:
                  const EdgeInsets
                      .symmetric(
                    horizontal: 25,
                  ),
                  shape:
                  RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius.circular(
                      16,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================
// STICKY HEADER DELEGATE
// =============================================================

class _WishlistHeaderDelegate
    extends SliverPersistentHeaderDelegate {
  final double minHeight;
  final double maxHeight;
  final Widget child;

  _WishlistHeaderDelegate({
    required this.minHeight,
    required this.maxHeight,
    required this.child,
  });

  @override
  double get minExtent => minHeight;

  @override
  double get maxExtent => maxHeight;

  @override
  Widget build(
      BuildContext context,
      double shrinkOffset,
      bool overlapsContent,
      ) {
    return child;
  }

  @override
  bool shouldRebuild(
      covariant _WishlistHeaderDelegate oldDelegate,
      ) {
    return minHeight !=
        oldDelegate.minHeight ||
        maxHeight !=
            oldDelegate.maxHeight ||
        child != oldDelegate.child;
  }
}