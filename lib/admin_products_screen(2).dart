import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  // =====================================================
  // COLORS
  // =====================================================

  static const Color ivory = Color(0xFFF8F4EE);
  static const Color softIvory = Color(0xFFF1EAE1);
  static const Color burgundy = Color(0xFF5A1725);
  static const Color darkBurgundy = Color(0xFF3E0D18);
  static const Color champagneGold = Color(0xFFC6A15B);
  static const Color lightGold = Color(0xFFD8BC82);
  static const Color mutedText = Color(0xFF80766D);
  static const Color borderColor = Color(0xFFE9DED0);

  // =====================================================
  // CONTROLLERS
  // =====================================================

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _rateController = TextEditingController();
  final TextEditingController _extraChargesController =
      TextEditingController();
  final TextEditingController _imageController = TextEditingController();
  final TextEditingController _descriptionController =
      TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  // =====================================================
  // VARIABLES
  // =====================================================

  String _selectedCategory = 'Rings';
  String _selectedMetal = 'Gold';

  String _categoryFilter = 'All';
  String _metalFilter = 'All';

  bool _featured = false;
  bool _isSaving = false;
  bool _isEditing = false;

  String? _editingProductId;

  final List<String> _categories = [
    'Rings',
    'Necklaces',
    'Earrings',
    'Bracelets',
    'Bangles',
  ];

  // =====================================================
  // LIVE CALCULATIONS
  // =====================================================

  double get _weight =>
      double.tryParse(_weightController.text.trim()) ?? 0;

  double get _metalRate =>
      double.tryParse(_rateController.text.trim()) ?? 0;

  double get _extraCharges =>
      double.tryParse(_extraChargesController.text.trim()) ?? 0;

  double get _metalPrice => _weight * _metalRate;

  double get _originalPrice => _metalPrice + _extraCharges;

  double get _offerPrice => _metalPrice;

  // =====================================================
  // FIRESTORE STREAM
  // =====================================================

  Stream<QuerySnapshot<Map<String, dynamic>>> get _productsStream {
    return FirebaseFirestore.instance
        .collection('products')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // =====================================================
  // SAVE / UPDATE PRODUCT
  // =====================================================

  Future<void> _saveProduct() async {
    final String name = _nameController.text.trim();
    final String image = _imageController.text.trim();
    final String description = _descriptionController.text.trim();

    if (name.isEmpty) {
      _showMessage('Please enter product name.', isError: true);
      return;
    }

    if (_weight <= 0) {
      _showMessage('Please enter a valid weight.', isError: true);
      return;
    }

    if (_metalRate <= 0) {
      _showMessage('Please enter a valid metal rate.', isError: true);
      return;
    }

    if (image.isEmpty) {
      _showMessage(
        'Please enter product image path.',
        isError: true,
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final Map<String, dynamic> productData = {
        'name': name,
        'category': _selectedCategory,
        'metal': _selectedMetal,
        'weight': _weight,
        'metalRate': _metalRate,
        'metalPrice': _metalPrice,
        'extraCharges': _extraCharges,
        'originalPrice': _originalPrice,
        'offerPrice': _offerPrice,
        'image': image,
        'description': description,
        'featured': _featured,
      };

      if (_isEditing && _editingProductId != null) {
        await FirebaseFirestore.instance
            .collection('products')
            .doc(_editingProductId)
            .update(productData);

        if (!mounted) return;

        _clearForm();
        _showMessage('Product updated successfully ✓');
      } else {
        productData['createdAt'] = FieldValue.serverTimestamp();

        await FirebaseFirestore.instance
            .collection('products')
            .add(productData);

        if (!mounted) return;

        _clearForm();
        _showMessage('Product added successfully ✓');
      }
    } catch (e) {
      debugPrint('PRODUCT SAVE/UPDATE ERROR: $e');

      if (!mounted) return;

      _showMessage(
        'Unable to save product. Please try again.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // =====================================================
  // EDIT PRODUCT
  // =====================================================

  void _editProduct(
    String documentId,
    Map<String, dynamic> product,
  ) {
    setState(() {
      _isEditing = true;
      _editingProductId = documentId;

      _nameController.text = product['name']?.toString() ?? '';

      _selectedCategory =
          _categories.contains(product['category']?.toString())
              ? product['category'].toString()
              : 'Rings';

      _selectedMetal =
          product['metal']?.toString() == 'Silver'
              ? 'Silver'
              : 'Gold';

      _weightController.text = _numberString(product['weight']);
      _rateController.text = _numberString(product['metalRate']);
      _extraChargesController.text =
          _numberString(product['extraCharges']);

      // Image path remains the same system as before.
      _imageController.text = product['image']?.toString() ?? '';

      _descriptionController.text =
          product['description']?.toString() ?? '';

      _featured = product['featured'] == true;
    });

    _showMessage('Edit mode enabled. Update the fields and save.');
  }

  String _numberString(dynamic value) {
    if (value == null) return '';

    if (value is num) {
      return value % 1 == 0
          ? value.toInt().toString()
          : value.toString();
    }

    return value.toString();
  }

  // =====================================================
  // DELETE PRODUCT
  // =====================================================

  Future<void> _deleteProduct(
    String documentId,
    String productName,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: ivory,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Delete Product?',
            style: TextStyle(
              color: darkBurgundy,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Text(
            'Are you sure you want to delete "$productName"?\n\n'
            'This product will be removed from Firebase.',
            style: const TextStyle(
              color: mutedText,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text(
                'CANCEL',
                style: TextStyle(
                  color: mutedText,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: burgundy,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'DELETE',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await FirebaseFirestore.instance
          .collection('products')
          .doc(documentId)
          .delete();

      if (!mounted) return;

      if (_editingProductId == documentId) {
        _clearForm();
      }

      _showMessage('Product deleted successfully ✓');
    } catch (e) {
      debugPrint('PRODUCT DELETE ERROR: $e');

      if (!mounted) return;

      _showMessage(
        'Unable to delete product. Please try again.',
        isError: true,
      );
    }
  }

  // =====================================================
  // CLEAR FORM
  // =====================================================

  void _clearForm() {
    _nameController.clear();
    _weightController.clear();
    _rateController.clear();
    _extraChargesController.clear();
    _imageController.clear();
    _descriptionController.clear();

    setState(() {
      _selectedCategory = 'Rings';
      _selectedMetal = 'Gold';
      _featured = false;
      _isEditing = false;
      _editingProductId = null;
    });
  }

  // =====================================================
  // SEARCH + FILTER
  // =====================================================

  bool _matchesProduct(Map<String, dynamic> product) {
    final String search = _searchController.text.trim().toLowerCase();

    final String name =
        product['name']?.toString().toLowerCase() ?? '';

    final String category =
        product['category']?.toString() ?? '';

    final String metal =
        product['metal']?.toString() ?? '';

    final bool matchesSearch =
        search.isEmpty ||
        name.contains(search) ||
        category.toLowerCase().contains(search) ||
        metal.toLowerCase().contains(search);

    final bool matchesCategory =
        _categoryFilter == 'All' ||
        category == _categoryFilter;

    final bool matchesMetal =
        _metalFilter == 'All' ||
        metal == _metalFilter;

    return matchesSearch && matchesCategory && matchesMetal;
  }

  // =====================================================
  // MESSAGE
  // =====================================================

  void _showMessage(
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: isError ? Colors.redAccent : burgundy,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  // =====================================================
  // DISPOSE
  // =====================================================

  @override
  void dispose() {
    _nameController.dispose();
    _weightController.dispose();
    _rateController.dispose();
    _extraChargesController.dispose();
    _imageController.dispose();
    _descriptionController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // =====================================================
  // BUILD
  // =====================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ivory,
      appBar: AppBar(
        backgroundColor: darkBurgundy,
        foregroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: champagneGold.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: champagneGold.withValues(alpha: 0.35)),
              ),
              child: const Icon(Icons.diamond_outlined, color: lightGold, size: 19),
            ),
            const SizedBox(width: 11),
            Text(
              _isEditing ? 'Edit Product' : 'Product Management',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1250),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPageHeader(),
                  const SizedBox(height: 20),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final bool desktop = constraints.maxWidth >= 900;
                      final Widget addBox = _buildAddProductBox();
                      final Widget existingBox = _buildProductsSection();

                      if (!desktop) {
                        return Column(
                          children: [
                            addBox,
                            const SizedBox(height: 20),
                            existingBox,
                          ],
                        );
                      }

                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 1, child: addBox),
                          const SizedBox(width: 20),
                          Expanded(flex: 1, child: existingBox),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAddProductBox() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(icon: Icons.add_box_outlined, title: _isEditing ? 'Edit Product' : 'Add Product'),
          const SizedBox(height: 18),
          _buildProductInformationCard(),
          const SizedBox(height: 14),
          _buildPricingCard(),
          const SizedBox(height: 14),
          _buildImageDescriptionCard(),
          const SizedBox(height: 14),
          _buildFeaturedCard(),
          const SizedBox(height: 16),
          _buildFormButtons(),
        ],
      ),
    );
  }

  // =====================================================
  // HEADER
  // =====================================================

  Widget _buildPageHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [darkBurgundy, burgundy],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: darkBurgundy.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: champagneGold.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: champagneGold.withValues(alpha: 0.38),
              ),
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
              color: lightGold,
              size: 25,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isEditing ? 'Edit Product' : 'Product Management',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _isEditing
                      ? 'Update product details and save your changes.'
                      : 'Add, edit and manage your jewellery collection.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          if (_isEditing)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: champagneGold.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: champagneGold.withValues(alpha: 0.35)),
              ),
              child: const Text(
                'EDIT MODE',
                style: TextStyle(
                  color: lightGold,
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.7,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // =====================================================
  // PRODUCT INFORMATION
  // =====================================================

  Widget _buildProductInformationCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            icon: Icons.diamond_outlined,
            title: 'Product Information',
          ),
          const SizedBox(height: 18),
          _textField(
            controller: _nameController,
            label: 'Product Name',
            hint: 'e.g. Royal Gold Ring',
            icon: Icons.label_outline,
          ),
          const SizedBox(height: 14),
          _dropdownField(
            label: 'Category',
            icon: Icons.category_outlined,
            value: _selectedCategory,
            items: _categories,
            onChanged: (value) {
              if (value == null) return;
              setState(() => _selectedCategory = value);
            },
          ),
          const SizedBox(height: 14),
          _metalSelector(),
        ],
      ),
    );
  }

  Widget _metalSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Metal',
          style: TextStyle(
            color: darkBurgundy,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _metalOption(
                title: 'Gold',
                icon: Icons.circle,
                selected: _selectedMetal == 'Gold',
                onTap: () {
                  setState(() => _selectedMetal = 'Gold');
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _metalOption(
                title: 'Silver',
                icon: Icons.circle_outlined,
                selected: _selectedMetal == 'Silver',
                onTap: () {
                  setState(() => _selectedMetal = 'Silver');
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _metalOption({
    required String title,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? burgundy : softIvory,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? burgundy : borderColor,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? champagneGold : mutedText,
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                color: selected ? Colors.white : darkBurgundy,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================================
  // PRICING
  // =====================================================

  Widget _buildPricingCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            icon: Icons.calculate_outlined,
            title: 'Jewellery Pricing',
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final bool wide = constraints.maxWidth >= 620;
              final weightField = _textField(
                controller: _weightController,
                label: 'Weight',
                hint: 'e.g. 5.20',
                icon: Icons.scale_outlined,
                suffixText: 'gram',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => setState(() {}),
              );
              final rateField = _textField(
                controller: _rateController,
                label: 'Metal Rate / Gram',
                hint: 'e.g. 7000',
                icon: Icons.currency_rupee,
                prefixText: '₹ ',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => setState(() {}),
              );
              if (wide) {
                return Row(
                  children: [
                    Expanded(child: weightField),
                    const SizedBox(width: 12),
                    Expanded(child: rateField),
                  ],
                );
              }
              return Column(
                children: [weightField, const SizedBox(height: 12), rateField],
              );
            },
          ),
          const SizedBox(height: 14),
          _textField(
            controller: _extraChargesController,
            label: 'Extra Charges',
            hint: 'Making / other charges',
            icon: Icons.add_card_outlined,
            prefixText: '₹ ',
            keyboardType:
                const TextInputType.numberWithOptions(
              decimal: true,
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 20),
          _buildCalculationBox(),
        ],
      ),
    );
  }

  Widget _buildCalculationBox() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: darkBurgundy,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: champagneGold.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        children: [
          _priceRow('Metal Price', _metalPrice),
          const SizedBox(height: 10),
          _priceRow('Extra Charges', _extraCharges),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Divider(
              color: Colors.white.withValues(alpha: 0.18),
              height: 1,
            ),
          ),
          _priceRow(
            'Original Price',
            _originalPrice,
            highlight: true,
          ),
          const SizedBox(height: 10),
          _priceRow(
            'Offered Price',
            _offerPrice,
            highlight: true,
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: champagneGold.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Offer Price = Weight × Metal Rate\n'
              'Original Price = Metal Price + Extra Charges',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: lightGold,
                fontSize: 11,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _priceRow(
    String title,
    double amount, {
    bool highlight = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            color: highlight ? Colors.white : Colors.white70,
            fontSize: highlight ? 14 : 13,
            fontWeight:
                highlight ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        Text(
          '₹${amount.toStringAsFixed(2)}',
          style: TextStyle(
            color: highlight ? champagneGold : Colors.white,
            fontSize: highlight ? 17 : 14,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  // =====================================================
  // IMAGE + DESCRIPTION
  // =====================================================

  Widget _buildImageDescriptionCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            icon: Icons.image_outlined,
            title: 'Product Media',
          ),
          const SizedBox(height: 18),
          _textField(
            controller: _imageController,
            label: 'Image Path',
            hint: 'e.g. /ring1.jpg',
            icon: Icons.image_outlined,
          ),
          const SizedBox(height: 14),
          _textField(
            controller: _descriptionController,
            label: 'Description',
            hint: 'Describe the jewellery...',
            icon: Icons.description_outlined,
            maxLines: 4,
          ),
        ],
      ),
    );
  }

  // =====================================================
  // FEATURED
  // =====================================================

  Widget _buildFeaturedCard() {
    return _card(
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        activeColor: champagneGold,
        title: const Text(
          'Featured Product',
          style: TextStyle(
            color: darkBurgundy,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: const Text(
          'Show this product in the featured collection.',
          style: TextStyle(
            color: mutedText,
            fontSize: 12,
          ),
        ),
        value: _featured,
        onChanged: (value) {
          setState(() => _featured = value);
        },
      ),
    );
  }

  // =====================================================
  // FORM BUTTONS
  // =====================================================

  Widget _buildFormButtons() {
    return Row(
      children: [
        if (_isEditing) ...[
          Expanded(
            child: SizedBox(
              height: 54,
              child: OutlinedButton(
                onPressed: _isSaving ? null : _clearForm,
                style: OutlinedButton.styleFrom(
                  foregroundColor: burgundy,
                  side: const BorderSide(color: champagneGold),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'CANCEL EDIT',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          flex: _isEditing ? 2 : 1,
          child: _buildSaveButton(),
        ),
      ],
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton.icon(
        onPressed: _isSaving ? null : _saveProduct,
        style: ElevatedButton.styleFrom(
          backgroundColor: burgundy,
          disabledBackgroundColor:
              burgundy.withValues(alpha: 0.5),
          foregroundColor: Colors.white,
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        icon: _isSaving
            ? const SizedBox(
                width: 19,
                height: 19,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Icon(
                _isEditing
                    ? Icons.save_outlined
                    : Icons.cloud_upload_outlined,
              ),
        label: Text(
          _isSaving
              ? 'Saving Product...'
              : _isEditing
                  ? 'Update Product'
                  : 'Save Product',
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  // =====================================================
  // PRODUCTS LIST
  // =====================================================

  Widget _buildProductsSection() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Existing Products',
                      style: TextStyle(color: darkBurgundy, fontSize: 22, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Manage your jewellery collection',
                      style: TextStyle(color: mutedText, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: champagneGold.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.inventory_2_outlined, color: burgundy, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSearchAndFilters(),
          const SizedBox(height: 18),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _productsStream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return _stateCard(icon: Icons.error_outline, title: 'Unable to load products', subtitle: 'Check your Firestore rules and try again.');
              }
              if (snapshot.connectionState == ConnectionState.waiting) {
                return _stateCard(icon: Icons.hourglass_empty_rounded, title: 'Loading products...', subtitle: 'Getting products from Firebase.', showLoader: true);
              }

              final documents = snapshot.data?.docs ?? [];
              final filtered = documents.where((doc) => _matchesProduct(doc.data())).toList();

              if (filtered.isEmpty) {
                return _stateCard(
                  icon: Icons.inventory_2_outlined,
                  title: documents.isEmpty ? 'No products yet' : 'No matching products',
                  subtitle: documents.isEmpty ? 'Add your first jewellery product above.' : 'Try changing your search or filters.',
                );
              }

              return LayoutBuilder(
                builder: (context, constraints) {
                  final bool grid = constraints.maxWidth >= 600;
                  if (!grid) {
                    return Column(
                      children: filtered.map((doc) => Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _buildProductAdminCard(doc.id, doc.data()),
                      )).toList(),
                    );
                  }

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.72,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final doc = filtered[index];
                      return _buildProductAdminCard(doc.id, doc.data());
                    },
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  // =====================================================
  // SEARCH + FILTERS
  // =====================================================

  Widget _buildSearchAndFilters() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: burgundy.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.tune_rounded, color: burgundy, size: 18),
              ),
              const SizedBox(width: 10),
              const Text(
                'Find Products',
                style: TextStyle(
                  color: darkBurgundy,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search by product, category or metal...',
              hintStyle: const TextStyle(color: mutedText, fontSize: 12),
              prefixIcon: const Icon(Icons.search_rounded, color: champagneGold),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.close_rounded, color: mutedText),
                    ),
              filled: true,
              fillColor: softIvory,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: borderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: borderColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: champagneGold, width: 1.4),
              ),
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final bool wide = constraints.maxWidth >= 560;
              final category = _dropdownField(
                label: 'Category',
                icon: Icons.category_outlined,
                value: _categoryFilter,
                items: const ['All', 'Rings', 'Necklaces', 'Earrings', 'Bracelets', 'Bangles'],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => _categoryFilter = value);
                },
              );
              final metal = _dropdownField(
                label: 'Metal',
                icon: Icons.circle_outlined,
                value: _metalFilter,
                items: const ['All', 'Gold', 'Silver'],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => _metalFilter = value);
                },
              );
              if (wide) {
                return Row(children: [Expanded(child: category), const SizedBox(width: 12), Expanded(child: metal)]);
              }
              return Column(children: [category, const SizedBox(height: 12), metal]);
            },
          ),
        ],
      ),
    );
  }

  // =====================================================
  // PRODUCT ADMIN CARD
  // =====================================================

  Widget _buildProductAdminCard(
    String documentId,
    Map<String, dynamic> product,
  ) {
    final String name = product['name']?.toString() ?? 'Unnamed Product';
    final String category = product['category']?.toString() ?? 'Jewellery';
    final String metal = product['metal']?.toString() ?? 'Gold';
    final String description = product['description']?.toString() ?? '';
    final double original = _toDouble(product['originalPrice']);
    final double offer = _toDouble(product['offerPrice']);
    final double weight = _toDouble(product['weight']);
    final bool featured = product['featured'] == true;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(color: darkBurgundy.withValues(alpha: 0.055), blurRadius: 14, offset: const Offset(0, 5)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              SizedBox(
                width: double.infinity,
                height: 165,
                child: _productThumbnailLarge(product['image']?.toString() ?? ''),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    metal.toUpperCase(),
                    style: const TextStyle(color: burgundy, fontSize: 8, fontWeight: FontWeight.w900),
                  ),
                ),
              ),
              if (featured)
                Positioned(
                  top: 10,
                  left: 10,
                  child: _smallBadge(),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(13, 12, 13, 13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: darkBurgundy, fontSize: 15, fontWeight: FontWeight.w900)),
                const SizedBox(height: 5),
                Text('$category • ${weight.toStringAsFixed(2)} g', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: mutedText, fontSize: 10, fontWeight: FontWeight.w700)),
                const SizedBox(height: 7),
                Text(
                  description.trim().isEmpty ? 'Premium jewellery piece crafted for timeless elegance.' : description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: mutedText, fontSize: 10.5, height: 1.35),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text('₹${offer.toStringAsFixed(0)}', style: const TextStyle(color: burgundy, fontSize: 16, fontWeight: FontWeight.w900)),
                    const SizedBox(width: 8),
                    if (original > offer)
                      Text('₹${original.toStringAsFixed(0)}', style: const TextStyle(color: mutedText, fontSize: 10, decoration: TextDecoration.lineThrough)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _editProduct(documentId, product),
                        icon: const Icon(Icons.edit_outlined, size: 15),
                        label: const Text('EDIT', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: burgundy,
                          side: const BorderSide(color: champagneGold),
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _deleteProduct(documentId, name),
                        icon: const Icon(Icons.delete_outline, size: 15),
                        label: const Text('DELETE', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.redAccent,
                          side: const BorderSide(color: Colors.redAccent),
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _productThumbnailLarge(String path) {
    final String clean = path.trim();
    if (clean.isEmpty) {
      return Container(color: softIvory, child: const Center(child: Icon(Icons.diamond_outlined, color: champagneGold, size: 42)));
    }
    if (clean.startsWith('http://') || clean.startsWith('https://')) {
      return Image.network(clean, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: softIvory, child: const Center(child: Icon(Icons.diamond_outlined, color: champagneGold, size: 42))));
    }
    String assetPath = clean.startsWith('/') ? clean.substring(1) : clean;
    return Image.asset(assetPath, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: softIvory, child: const Center(child: Icon(Icons.diamond_outlined, color: champagneGold, size: 42))));
  }

  // =====================================================
  // PRODUCT THUMBNAIL
  // =====================================================

  Widget _productThumbnail(String path) {
    final String clean = path.trim();

    if (clean.isEmpty) {
      return _thumbnailPlaceholder();
    }

    if (clean.startsWith('http://') ||
        clean.startsWith('https://')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: SizedBox(
          width: 88,
          height: 88,
          child: Image.network(
            clean,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                _thumbnailPlaceholder(),
          ),
        ),
      );
    }

    String assetPath = clean;

    if (assetPath.startsWith('/')) {
      assetPath = assetPath.substring(1);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: SizedBox(
        width: 88,
        height: 88,
        child: Image.asset(
          assetPath,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              _thumbnailPlaceholder(),
        ),
      ),
    );
  }

  Widget _thumbnailPlaceholder() {
    return Container(
      width: 88,
      height: 88,
      decoration: BoxDecoration(
        color: softIvory,
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Icon(
        Icons.diamond_outlined,
        color: champagneGold,
        size: 34,
      ),
    );
  }

  Widget _smallBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 7,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: champagneGold.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(7),
      ),
      child: const Text(
        'FEATURED',
        style: TextStyle(
          color: burgundy,
          fontSize: 7,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.4,
        ),
      ),
    );
  }

  // =====================================================
  // EMPTY / LOADING / ERROR
  // =====================================================

  Widget _stateCard({
    required IconData icon,
    required String title,
    required String subtitle,
    bool showLoader = false,
  }) {
    return _card(
      child: Center(
        child: Column(
          children: [
            if (showLoader)
              const SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: champagneGold,
                ),
              )
            else
              Icon(
                icon,
                color: champagneGold,
                size: 40,
              ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: darkBurgundy,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: mutedText,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================================
  // COMMON CARD
  // =====================================================

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: darkBurgundy.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }

  // =====================================================
  // SECTION TITLE
  // =====================================================

  Widget _sectionTitle({
    required IconData icon,
    required String title,
  }) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: burgundy.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: burgundy,
            size: 20,
          ),
        ),
        const SizedBox(width: 11),
        Text(
          title,
          style: const TextStyle(
            color: darkBurgundy,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  // =====================================================
  // TEXT FIELD
  // =====================================================

  Widget _textField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? prefixText,
    String? suffixText,
    TextInputType? keyboardType,
    int maxLines = 1,
    ValueChanged<String>? onChanged,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      onChanged: onChanged,
      style: const TextStyle(
        color: darkBurgundy,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(
          icon,
          color: champagneGold,
          size: 20,
        ),
        prefixText: prefixText,
        suffixText: suffixText,
        labelStyle: const TextStyle(
          color: mutedText,
          fontSize: 13,
        ),
        hintStyle: const TextStyle(
          color: mutedText,
          fontSize: 12,
        ),
        filled: true,
        fillColor: softIvory,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: champagneGold,
            width: 1.4,
          ),
        ),
      ),
    );
  }

  // =====================================================
  // DROPDOWN
  // =====================================================

  Widget _dropdownField({
    required String label,
    required IconData icon,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    final String safeValue =
        items.contains(value) ? value : items.first;

    return DropdownButtonFormField<String>(
      initialValue: safeValue,
      onChanged: onChanged,
      style: const TextStyle(
        color: darkBurgundy,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(
          icon,
          color: champagneGold,
          size: 20,
        ),
        filled: true,
        fillColor: softIvory,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 5,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: champagneGold,
            width: 1.4,
          ),
        ),
      ),
      items: items.map((item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(item),
        );
      }).toList(),
    );
  }

  // =====================================================
  // NUMBER HELPER
  // =====================================================

  double _toDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
          value?.toString() ?? '',
        ) ??
        0;
  }
}
