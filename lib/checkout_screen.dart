import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class CheckoutScreen extends StatefulWidget {
  final List<Map<String, dynamic>> cartProducts;
  final Map<int, int> quantities;
  final double subtotal;
  final double deliveryCharge;
  final double total;

  const CheckoutScreen({
    super.key,
    required this.cartProducts,
    required this.quantities,
    required this.subtotal,
    required this.deliveryCharge,
    required this.total,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const Color ivory = Color(0xFFF8F4EE);
  static const Color softIvory = Color(0xFFF1EAE1);
  static const Color burgundy = Color(0xFF5A1725);
  static const Color darkBurgundy = Color(0xFF3E0D18);
  static const Color champagneGold = Color(0xFFC6A15B);
  static const Color lightGold = Color(0xFFD8BC82);
  static const Color mutedText = Color(0xFF80766D);
  static const Color borderColor = Color(0xFFE9DED0);

  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _pincodeController = TextEditingController();

  bool _placingOrder = false;
  String _paymentMethod = 'Cash on Delivery';

  static const double gstRate = 0.03;

  double get _gstAmount => widget.subtotal * gstRate;
  double get _grandTotal => widget.total + _gstAmount;

  @override
  void initState() {
    super.initState();

    final user = FirebaseAuth.instance.currentUser;
    _emailController.text = user?.email ?? '';
    _nameController.text = user?.displayName ?? '';
    _loadSavedCustomerDetails();
  }

  Future<void> _loadSavedCustomerDetails() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      final data = doc.data() ?? {};

      if (!mounted) return;

      setState(() {
        if (_nameController.text.trim().isEmpty) {
          _nameController.text = data['name']?.toString() ?? '';
        }

        _emailController.text =
            data['email']?.toString() ?? user.email ?? '';

        _phoneController.text = data['phone']?.toString() ?? '';
        _addressController.text = data['address']?.toString() ?? '';
        _cityController.text = data['city']?.toString() ?? '';
        _pincodeController.text = data['pincode']?.toString() ?? '';
      });
    } catch (e) {
      debugPrint('Checkout profile load error: $e');
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();

    return int.tryParse(
      value?.toString() ?? '',
    ) ??
        0;
  }

  double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();

    return double.tryParse(
      value?.toString() ?? '',
    ) ??
        0;
  }

  String _formatIndianNumber(num number) {
    final value = number.round().toString();

    if (value.length <= 3) return value;

    final lastThree = value.substring(value.length - 3);
    var rest = value.substring(0, value.length - 3);

    final parts = <String>[];

    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }

    if (rest.isNotEmpty) {
      parts.insert(0, rest);
    }

    return '${parts.join(',')},$lastThree';
  }

  String _price(dynamic value) {
    return '₹${_formatIndianNumber(_toDouble(value))}';
  }

  InputDecoration _decoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: mutedText,
        fontSize: 12,
      ),
      prefixIcon: Icon(
        icon,
        color: champagneGold,
        size: 20,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 15,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: borderColor,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: borderColor,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: champagneGold,
          width: 1.3,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.redAccent,
        ),
      ),
    );
  }

  String? _required(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter $label';
    }

    return null;
  }

  String? _validatePhone(String? value) {
    final phone = value?.trim() ?? '';

    if (phone.isEmpty) {
      return 'Please enter phone number';
    }

    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(phone)) {
      return 'Enter a valid 10-digit phone number';
    }

    return null;
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';

    if (email.isEmpty) {
      return 'Please enter email';
    }

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Enter a valid email';
    }

    return null;
  }

  String? _validatePincode(String? value) {
    final pin = value?.trim() ?? '';

    if (pin.isEmpty) {
      return 'Please enter pincode';
    }

    if (!RegExp(r'^\d{6}$').hasMatch(pin)) {
      return 'Enter a valid 6-digit pincode';
    }

    return null;
  }

  String _imagePath(Map<String, dynamic> product) {
    final raw = product['image']?.toString().trim() ?? '';

    if (raw.isEmpty) return '';

    return raw.startsWith('/')
        ? raw.substring(1)
        : raw;
  }

  Widget _smallImage(Map<String, dynamic> product) {
    final path = _imagePath(product);

    if (path.isEmpty) {
      return Container(
        color: softIvory,
        child: const Icon(
          Icons.diamond_outlined,
          color: champagneGold,
        ),
      );
    }

    final network =
        path.startsWith('http://') ||
            path.startsWith('https://');

    final image = network
        ? Image.network(
      path,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) {
        return const Icon(
          Icons.diamond_outlined,
          color: champagneGold,
        );
      },
    )
        : Image.asset(
      path,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) {
        return const Icon(
          Icons.diamond_outlined,
          color: champagneGold,
        );
      },
    );

    return image;
  }

  List<Map<String, dynamic>> _buildOrderItems() {
    return widget.cartProducts.map((product) {
      final id = _toInt(product['id']);

      final quantity =
          widget.quantities[id] ?? 1;

      final offerPrice =
      _toDouble(product['offerPrice']);

      final originalPrice =
      _toDouble(product['originalPrice']);

      return {
        'id': id,
        'firebaseId': product['firebaseId'],
        'name': product['name']?.toString() ?? '',
        'image': product['image']?.toString() ?? '',
        'category': product['category']?.toString() ?? '',
        'metal': product['metal']?.toString() ?? '',
        'weight': _toDouble(product['weight']),
        'metalRate': _toDouble(product['metalRate']),
        'metalPrice': _toDouble(product['metalPrice']),
        'extraCharges': _toDouble(product['extraCharges']),
        'price': offerPrice,
        'offerPrice': offerPrice,
        'originalPrice': originalPrice,
        'quantity': quantity,
        'itemTotal': offerPrice * quantity,
      };
    }).toList();
  }

  Future<void> _proceedToCheckout() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final user =
        FirebaseAuth.instance.currentUser;

    if (user == null) {
      _showMessage(
        'Please login before placing an order.',
        error: true,
      );
      return;
    }

    if (widget.cartProducts.isEmpty) {
      _showMessage(
        'Your cart is empty.',
        error: true,
      );
      return;
    }

    // COD directly places the order.
    if (_paymentMethod == 'Cash on Delivery') {
      await _placeOrder();
      return;
    }

    // Google Pay / Razorpay:
    // Open the QR based demo payment screen.
    final paymentSuccess =
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => DemoPaymentScreen(
          paymentMethod: _paymentMethod,
          amount: _grandTotal,
        ),
      ),
    );

    if (!mounted ||
        paymentSuccess != true) {
      return;
    }

    // Payment success -> create Firestore order.
    await _placeOrder();
  }

  Future<void> _placeOrder() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final user =
        FirebaseAuth.instance.currentUser;

    if (user == null) {
      _showMessage(
        'Please login before placing an order.',
        error: true,
      );
      return;
    }

    if (widget.cartProducts.isEmpty) {
      _showMessage(
        'Your cart is empty.',
        error: true,
      );
      return;
    }

    setState(() {
      _placingOrder = true;
    });

    try {
      final orderItems =
      _buildOrderItems();

      final doc = await FirebaseFirestore
          .instance
          .collection('orders')
          .add({
        'userId': user.uid,
        'customerName':
        _nameController.text.trim(),
        'email':
        _emailController.text.trim(),
        'phone':
        _phoneController.text.trim(),
        'address':
        _addressController.text.trim(),
        'city':
        _cityController.text.trim(),
        'pincode':
        _pincodeController.text.trim(),
        'items': orderItems,
        'subtotal': widget.subtotal,
        'deliveryCharge':
        widget.deliveryCharge,
        'gstRate': gstRate,
        'gstAmount': _gstAmount,
        'totalBeforeGst': widget.total,
        'total': _grandTotal,

        // Payment details
        'paymentMethod': _paymentMethod,

        'paymentStatus':
        _paymentMethod == 'Cash on Delivery'
            ? 'pending'
            : 'paid',

        'paymentId':
        _paymentMethod == 'Cash on Delivery'
            ? ''
            : 'GUL-DEMO-${DateTime.now().millisecondsSinceEpoch}',

        'status': 'pending',

        'createdAt':
        FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      final success =
      await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) =>
              OrderSuccessScreen(
                orderId: doc.id,
                customerName:
                _nameController.text.trim(),
                email:
                _emailController.text.trim(),
                phone:
                _phoneController.text.trim(),
                address:
                _addressController.text.trim(),
                city:
                _cityController.text.trim(),
                pincode:
                _pincodeController.text.trim(),
                items: orderItems,
                subtotal: widget.subtotal,
                deliveryCharge:
                widget.deliveryCharge,
                gstAmount: _gstAmount,
                total: _grandTotal,
                paymentMethod:
                _paymentMethod,
              ),
        ),
      );

      if (!mounted) return;

      Navigator.pop(
        context,
        success == true,
      );
    } on FirebaseException catch (e) {
      if (mounted) {
        _showMessage(
          e.message ??
              'Could not place the order.',
          error: true,
        );

        setState(() {
          _placingOrder = false;
        });
      }
    } catch (e) {
      if (mounted) {
        _showMessage(
          'Something went wrong while placing the order.',
          error: true,
        );

        setState(() {
          _placingOrder = false;
        });
      }
    }
  }

  void _showMessage(
      String message, {
        bool error = false,
      }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          backgroundColor:
          error
              ? darkBurgundy
              : burgundy,
          behavior:
          SnackBarBehavior.floating,
          shape:
          RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(14),
          ),
        ),
      );
  }

  Widget _sectionTitle(
      String number,
      String title,
      ) {
    return Row(
      children: [
        Container(
          height: 30,
          width: 30,
          decoration:
          const BoxDecoration(
            color: champagneGold,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            number,
            style: const TextStyle(
              color: darkBurgundy,
              fontSize: 11,
              fontWeight:
              FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            color: burgundy,
            fontSize: 15,
            fontWeight:
            FontWeight.w900,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildCustomerCard() {
    return _card(
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            _sectionTitle(
              '1',
              'CUSTOMER DETAILS',
            ),
            const SizedBox(height: 18),

            TextFormField(
              controller:
              _nameController,
              textCapitalization:
              TextCapitalization.words,
              decoration: _decoration(
                hint: 'Full name',
                icon:
                Icons.person_outline_rounded,
              ),
              validator: (v) =>
                  _required(
                    v,
                    'your name',
                  ),
            ),

            const SizedBox(height: 13),

            TextFormField(
              controller:
              _emailController,
              keyboardType:
              TextInputType.emailAddress,
              decoration: _decoration(
                hint: 'Email address',
                icon:
                Icons.email_outlined,
              ),
              validator:
              _validateEmail,
            ),

            const SizedBox(height: 13),

            TextFormField(
              controller:
              _phoneController,
              keyboardType:
              TextInputType.phone,
              maxLength: 10,
              decoration:
              _decoration(
                hint:
                '10-digit mobile number',
                icon:
                Icons.phone_outlined,
              ).copyWith(
                counterText: '',
              ),
              validator:
              _validatePhone,
            ),

            const SizedBox(height: 13),

            TextFormField(
              controller:
              _addressController,
              minLines: 2,
              maxLines: 4,
              textCapitalization:
              TextCapitalization.sentences,
              decoration:
              _decoration(
                hint:
                'House / Flat / Street / Area',
                icon:
                Icons.home_outlined,
              ),
              validator: (v) =>
                  _required(
                    v,
                    'delivery address',
                  ),
            ),

            const SizedBox(height: 13),

            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller:
                    _cityController,
                    textCapitalization:
                    TextCapitalization.words,
                    decoration:
                    _decoration(
                      hint: 'City',
                      icon:
                      Icons.location_city_outlined,
                    ),
                    validator: (v) =>
                        _required(
                          v,
                          'city',
                        ),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: TextFormField(
                    controller:
                    _pincodeController,
                    keyboardType:
                    TextInputType.number,
                    maxLength: 6,
                    decoration:
                    _decoration(
                      hint: 'Pincode',
                      icon:
                      Icons.pin_drop_outlined,
                    ).copyWith(
                      counterText: '',
                    ),
                    validator:
                    _validatePincode,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsCard() {
    return _card(
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            '2',
            'ORDER ITEMS',
          ),
          const SizedBox(height: 16),

          ...widget.cartProducts
              .map((product) {
            final id =
            _toInt(product['id']);

            final quantity =
                widget.quantities[id] ?? 1;

            final offer =
            _toDouble(
              product['offerPrice'],
            );

            return Padding(
              padding:
              const EdgeInsets.only(
                bottom: 12,
              ),
              child: Container(
                padding:
                const EdgeInsets.all(
                  10,
                ),
                decoration:
                BoxDecoration(
                  color: softIvory,
                  borderRadius:
                  BorderRadius.circular(
                    15,
                  ),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius:
                      BorderRadius.circular(
                        11,
                      ),
                      child: SizedBox(
                        height: 62,
                        width: 62,
                        child:
                        _smallImage(
                          product,
                        ),
                      ),
                    ),

                    const SizedBox(
                      width: 11,
                    ),

                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                        children: [
                          Text(
                            product['name']
                                ?.toString() ??
                                'Jewellery',
                            maxLines: 2,
                            overflow:
                            TextOverflow
                                .ellipsis,
                            style:
                            const TextStyle(
                              color:
                              burgundy,
                              fontSize:
                              12.5,
                              fontWeight:
                              FontWeight
                                  .w800,
                            ),
                          ),
                          const SizedBox(
                            height: 4,
                          ),
                          Text(
                            'Qty: $quantity',
                            style:
                            const TextStyle(
                              color:
                              mutedText,
                              fontSize:
                              10.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Text(
                      _price(
                        offer * quantity,
                      ),
                      style:
                      const TextStyle(
                        color: burgundy,
                        fontSize: 12,
                        fontWeight:
                        FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPaymentCard() {
    const methods = [
      'Cash on Delivery',
      'Google Pay',
      'Razorpay',
    ];

    return _card(
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            '3',
            'PAYMENT METHOD',
          ),

          const SizedBox(height: 14),

          ...methods.map((method) {
            final selected =
                _paymentMethod ==
                    method;

            final icon =
            method ==
                'Cash on Delivery'
                ? Icons
                .local_shipping_outlined
                : method ==
                'Google Pay'
                ? Icons
                .account_balance_wallet_outlined
                : Icons
                .credit_card_outlined;

            return Padding(
              padding:
              const EdgeInsets.only(
                bottom: 9,
              ),
              child: InkWell(
                onTap: () {
                  setState(() {
                    _paymentMethod =
                        method;
                  });
                },
                borderRadius:
                BorderRadius.circular(
                  14,
                ),
                child:
                AnimatedContainer(
                  duration:
                  const Duration(
                    milliseconds: 180,
                  ),
                  padding:
                  const EdgeInsets.all(
                    13,
                  ),
                  decoration:
                  BoxDecoration(
                    color: selected
                        ? champagneGold
                        .withValues(
                      alpha: 0.13,
                    )
                        : softIvory,
                    borderRadius:
                    BorderRadius.circular(
                      14,
                    ),
                    border:
                    Border.all(
                      color: selected
                          ? champagneGold
                          : borderColor,
                      width:
                      selected
                          ? 1.4
                          : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        icon,
                        color: burgundy,
                        size: 21,
                      ),
                      const SizedBox(
                        width: 11,
                      ),
                      Expanded(
                        child: Text(
                          method,
                          style:
                          const TextStyle(
                            color:
                            darkBurgundy,
                            fontSize: 12,
                            fontWeight:
                            FontWeight
                                .w800,
                          ),
                        ),
                      ),
                      Icon(
                        selected
                            ? Icons
                            .radio_button_checked
                            : Icons
                            .radio_button_off,
                        color: selected
                            ? champagneGold
                            : mutedText,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),

          if (_paymentMethod !=
              'Cash on Delivery')
            Container(
              margin:
              const EdgeInsets.only(
                top: 2,
              ),
              padding:
              const EdgeInsets.all(
                11,
              ),
              decoration:
              BoxDecoration(
                color: softIvory,
                borderRadius:
                BorderRadius.circular(
                  12,
                ),
                border:
                Border.all(
                  color: borderColor,
                ),
              ),
              child: const Text(
                'Demo payment mode: scan the QR and confirm payment manually. No payment is verified automatically.',
                style: TextStyle(
                  color: mutedText,
                  fontSize: 10,
                  height: 1.35,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    return _card(
      color: darkBurgundy,
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          _sectionTitleDark(
            '4',
            'ORDER SUMMARY',
          ),

          const SizedBox(height: 17),

          _summaryRow(
            'Subtotal',
            _price(widget.subtotal),
          ),

          const SizedBox(height: 10),

          _summaryRow(
            'Delivery',
            widget.deliveryCharge == 0
                ? 'FREE'
                : _price(
              widget.deliveryCharge,
            ),
          ),

          const SizedBox(height: 10),

          _summaryRow(
            'GST (3% demo)',
            _price(_gstAmount),
          ),

          const SizedBox(height: 14),

          Divider(
            color:
            Colors.white.withValues(
              alpha: 0.12,
            ),
          ),

          const SizedBox(height: 14),

          _summaryRow(
            'TOTAL',
            _price(_grandTotal),
            gold: true,
            large: true,
          ),

          const SizedBox(height: 18),

          Text(
            'Payment method',
            style: TextStyle(
              color:
              Colors.white.withValues(
                alpha: 0.65,
              ),
              fontSize: 10,
            ),
          ),

          const SizedBox(height: 8),

          Container(
            padding:
            const EdgeInsets.all(12),
            decoration:
            BoxDecoration(
              color:
              Colors.white.withValues(
                alpha: 0.07,
              ),
              borderRadius:
              BorderRadius.circular(
                12,
              ),
              border:
              Border.all(
                color:
                Colors.white.withValues(
                  alpha: 0.10,
                ),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.payments_outlined,
                  color: lightGold,
                  size: 19,
                ),
                const SizedBox(
                  width: 9,
                ),
                Expanded(
                  child: Text(
                    _paymentMethod,
                    style:
                    const TextStyle(
                      color:
                      Colors.white,
                      fontSize: 10.5,
                      fontWeight:
                      FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed:
              _placingOrder
                  ? null
                  : _proceedToCheckout,
              style:
              ElevatedButton.styleFrom(
                backgroundColor:
                champagneGold,
                foregroundColor:
                darkBurgundy,
                disabledBackgroundColor:
                champagneGold.withValues(
                  alpha: 0.6,
                ),
                shape:
                RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(
                    14,
                  ),
                ),
              ),
              child: _placingOrder
                  ? const SizedBox(
                height: 21,
                width: 21,
                child:
                CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color:
                  darkBurgundy,
                ),
              )
                  : const Text(
                'PLACE ORDER',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight:
                  FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({
    required Widget child,
    Color color = Colors.white,
  }) {
    return Container(
      padding:
      const EdgeInsets.all(19),
      decoration:
      BoxDecoration(
        color: color,
        borderRadius:
        BorderRadius.circular(23),
        border: color == Colors.white
            ? Border.all(
          color: borderColor,
        )
            : null,
        boxShadow: [
          BoxShadow(
            color:
            darkBurgundy.withValues(
              alpha: 0.055,
            ),
            blurRadius: 18,
            offset:
            const Offset(0, 7),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _sectionTitleDark(
      String number,
      String title,
      ) {
    return Row(
      children: [
        Container(
          height: 30,
          width: 30,
          decoration:
          const BoxDecoration(
            color: champagneGold,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            number,
            style: const TextStyle(
              color: darkBurgundy,
              fontSize: 11,
              fontWeight:
              FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            color: lightGold,
            fontSize: 15,
            fontWeight:
            FontWeight.w900,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _summaryRow(
      String title,
      String value, {
        bool gold = false,
        bool large = false,
      }) {
    return Row(
      mainAxisAlignment:
      MainAxisAlignment
          .spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            color:
            Colors.white.withValues(
              alpha: 0.68,
            ),
            fontSize:
            large ? 13 : 11.5,
            fontWeight:
            FontWeight.w600,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: gold
                ? lightGold
                : Colors.white,
            fontSize:
            large ? 18 : 12.5,
            fontWeight:
            FontWeight.w900,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ivory,
      appBar: AppBar(
        backgroundColor:
        darkBurgundy,
        elevation: 0,
        iconTheme:
        const IconThemeData(
          color: champagneGold,
        ),
        title: const Text(
          'CHECKOUT',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight:
            FontWeight.w800,
            letterSpacing: 1.5,
          ),
        ),
      ),
      body: SafeArea(
        child:
        SingleChildScrollView(
          padding:
          const EdgeInsets.fromLTRB(
            18,
            18,
            18,
            30,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints:
              const BoxConstraints(
                maxWidth: 1120,
              ),
              child: LayoutBuilder(
                builder:
                    (context,
                    constraints) {
                  final desktop =
                      constraints.maxWidth >=
                          850;

                  if (desktop) {
                    return Row(
                      crossAxisAlignment:
                      CrossAxisAlignment
                          .start,
                      children: [
                        Expanded(
                          flex: 6,
                          child:
                          Column(
                            children: [
                              _buildCustomerCard(),
                              const SizedBox(
                                height: 16,
                              ),
                              _buildPaymentCard(),
                              const SizedBox(
                                height: 16,
                              ),
                              _buildItemsCard(),
                            ],
                          ),
                        ),
                        const SizedBox(
                          width: 20,
                        ),
                        SizedBox(
                          width: 350,
                          child:
                          _buildSummaryCard(),
                        ),
                      ],
                    );
                  }

                  return Column(
                    children: [
                      _buildCustomerCard(),
                      const SizedBox(
                        height: 16,
                      ),
                      _buildPaymentCard(),
                      const SizedBox(
                        height: 16,
                      ),
                      _buildItemsCard(),
                      const SizedBox(
                        height: 16,
                      ),
                      _buildSummaryCard(),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}


// ============================================================
// QR PAYMENT SCREEN
// ============================================================

class DemoPaymentScreen
    extends StatefulWidget {
  final String paymentMethod;
  final double amount;

  const DemoPaymentScreen({
    super.key,
    required this.paymentMethod,
    required this.amount,
  });

  @override
  State<DemoPaymentScreen>
  createState() =>
      _DemoPaymentScreenState();
}

class _DemoPaymentScreenState
    extends State<DemoPaymentScreen> {
  static const Color ivory =
  Color(0xFFF8F4EE);

  static const Color softIvory =
  Color(0xFFF1EAE1);

  static const Color burgundy =
  Color(0xFF5A1725);

  static const Color darkBurgundy =
  Color(0xFF3E0D18);

  static const Color champagneGold =
  Color(0xFFC6A15B);

  static const Color lightGold =
  Color(0xFFD8BC82);

  static const Color mutedText =
  Color(0xFF80766D);

  static const Color borderColor =
  Color(0xFFE9DED0);

  bool _processing = false;
  bool _success = false;

  String get _title =>
      widget.paymentMethod ==
          'Google Pay'
          ? 'Google Pay Payment'
          : 'Razorpay Payment';

  IconData get _icon =>
      widget.paymentMethod ==
          'Google Pay'
          ? Icons
          .account_balance_wallet_rounded
          : Icons
          .credit_card_rounded;

  String _formatIndianNumber(
      num number,
      ) {
    final value =
    number.round().toString();

    if (value.length <= 3) {
      return value;
    }

    final lastThree =
    value.substring(
      value.length - 3,
    );

    var rest =
    value.substring(
      0,
      value.length - 3,
    );

    final parts =
    <String>[];

    while (rest.length > 2) {
      parts.insert(
        0,
        rest.substring(
          rest.length - 2,
        ),
      );

      rest = rest.substring(
        0,
        rest.length - 2,
      );
    }

    if (rest.isNotEmpty) {
      parts.insert(0, rest);
    }

    return '${parts.join(',')},$lastThree';
  }

  String get _amountText {
    return '₹${_formatIndianNumber(widget.amount)}';
  }

  Future<void> _confirmPayment() async {
    if (_processing ||
        _success) {
      return;
    }

    setState(() {
      _processing = true;
    });

    // Small demo delay so the UI
    // looks like a real payment confirmation.
    await Future.delayed(
      const Duration(
        milliseconds: 900,
      ),
    );

    if (!mounted) return;

    setState(() {
      _processing = false;
      _success = true;
    });
  }

  @override
  Widget build(
      BuildContext context,
      ) {
    return Scaffold(
      backgroundColor: ivory,

      appBar: AppBar(
        backgroundColor:
        darkBurgundy,
        elevation: 0,
        iconTheme:
        const IconThemeData(
          color: champagneGold,
        ),
        title: const Text(
          'SECURE PAYMENT',
          style: TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight:
            FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
      ),

      body: SafeArea(
        child: Center(
          child:
          SingleChildScrollView(
            padding:
            const EdgeInsets.all(
              20,
            ),
            child: ConstrainedBox(
              constraints:
              const BoxConstraints(
                maxWidth: 520,
              ),
              child: Container(
                padding:
                const EdgeInsets.all(
                  22,
                ),
                decoration:
                BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                  BorderRadius.circular(
                    26,
                  ),
                  border:
                  Border.all(
                    color:
                    borderColor,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color:
                      darkBurgundy
                          .withValues(
                        alpha: 0.09,
                      ),
                      blurRadius: 24,
                      offset:
                      const Offset(
                        0,
                        10,
                      ),
                    ),
                  ],
                ),

                child: Column(
                  children: [

                    // Payment icon
                    Container(
                      height: 68,
                      width: 68,
                      decoration:
                      BoxDecoration(
                        color:
                        champagneGold
                            .withValues(
                          alpha: 0.16,
                        ),
                        shape:
                        BoxShape.circle,
                      ),
                      child: Icon(
                        _icon,
                        color: burgundy,
                        size: 32,
                      ),
                    ),

                    const SizedBox(
                      height: 16,
                    ),

                    Text(
                      _title,
                      textAlign:
                      TextAlign.center,
                      style:
                      const TextStyle(
                        color:
                        darkBurgundy,
                        fontSize: 20,
                        fontWeight:
                        FontWeight.w900,
                      ),
                    ),

                    const SizedBox(
                      height: 7,
                    ),

                    const Text(
                      'Scan the QR using your phone and complete the payment.',
                      textAlign:
                      TextAlign.center,
                      style: TextStyle(
                        color:
                        mutedText,
                        fontSize: 10.5,
                        height: 1.4,
                      ),
                    ),

                    const SizedBox(
                      height: 20,
                    ),

                    // Amount
                    Container(
                      width:
                      double.infinity,
                      padding:
                      const EdgeInsets
                          .all(16),
                      decoration:
                      BoxDecoration(
                        color:
                        darkBurgundy,
                        borderRadius:
                        BorderRadius
                            .circular(
                          17,
                        ),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'PAYMENT AMOUNT',
                            style:
                            TextStyle(
                              color:
                              lightGold,
                              fontSize: 9,
                              fontWeight:
                              FontWeight
                                  .w800,
                              letterSpacing:
                              1.2,
                            ),
                          ),

                          const SizedBox(
                            height: 6,
                          ),

                          Text(
                            _amountText,
                            style:
                            const TextStyle(
                              color:
                              Colors.white,
                              fontSize: 27,
                              fontWeight:
                              FontWeight
                                  .w900,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(
                      height: 18,
                    ),

                    if (!_success) ...[

                      // =================================================
                      // ACTUAL USER QR
                      // =================================================

                      Container(
                        width:
                        double.infinity,
                        padding:
                        const EdgeInsets
                            .all(18),
                        decoration:
                        BoxDecoration(
                          color:
                          softIvory,
                          borderRadius:
                          BorderRadius
                              .circular(
                            18,
                          ),
                          border:
                          Border.all(
                            color:
                            borderColor,
                          ),
                        ),

                        child: Column(
                          children: [

                            const Text(
                              'SCAN TO PAY',
                              style:
                              TextStyle(
                                color:
                                burgundy,
                                fontSize: 12,
                                fontWeight:
                                FontWeight
                                    .w900,
                                letterSpacing:
                                1,
                              ),
                            ),

                            const SizedBox(
                              height: 12,
                            ),

                            // ------------------------------------------------
                            // YOUR QR IMAGE
                            // ------------------------------------------------
                            Container(
                              width: 345,
                              height: 320,
                              padding:
                              const EdgeInsets
                                  .all(10),
                              decoration:
                              BoxDecoration(
                                color:
                                Colors.white,
                                borderRadius:
                                BorderRadius
                                    .circular(
                                  16,
                                ),
                                border:
                                Border.all(
                                  color:
                                  borderColor,
                                ),
                              ),

                              child:
                              ClipRRect(
                                borderRadius:
                                BorderRadius
                                    .circular(
                                  8,
                                ),

                                // YOUR QR FILE
                                child:
                                Image.asset(
                                  '/payment_qr.jpeg',
                                  fit: BoxFit
                                      .contain,

                                  errorBuilder:
                                      (
                                      context,
                                      error,
                                      stackTrace,
                                      ) {
                                    return const Center(
                                      child:
                                      Column(
                                        mainAxisAlignment:
                                        MainAxisAlignment
                                            .center,
                                        children: [
                                          Icon(
                                            Icons
                                                .qr_code_2_rounded,
                                            color:
                                            burgundy,
                                            size:
                                            70,
                                          ),
                                          SizedBox(
                                            height:
                                            8,
                                          ),
                                          Text(
                                            'QR image not found',
                                            style:
                                            TextStyle(
                                              color:
                                              mutedText,
                                              fontSize:
                                              10,
                                            ),
                                          ),
                                          SizedBox(
                                            height:
                                            4,
                                          ),
                                          Text(
                                            'Add payment_qr.jpeg',
                                            style:
                                            TextStyle(
                                              color:
                                              mutedText,
                                              fontSize:
                                              9,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),

                            const SizedBox(
                              height: 13,
                            ),

                            Text(
                              widget.paymentMethod ==
                                  'Google Pay'
                                  ? 'Scan this QR with Google Pay or another UPI app.'
                                  : 'Scan this QR with your UPI app.',
                              textAlign:
                              TextAlign
                                  .center,
                              style:
                              const TextStyle(
                                color:
                                mutedText,
                                fontSize: 10,
                                height:
                                1.4,
                              ),
                            ),

                            const SizedBox(
                              height: 8,
                            ),

                            Container(
                              padding:
                              const EdgeInsets
                                  .symmetric(
                                horizontal:
                                12,
                                vertical:
                                8,
                              ),
                              decoration:
                              BoxDecoration(
                                color:
                                champagneGold
                                    .withValues(
                                  alpha: 0.12,
                                ),
                                borderRadius:
                                BorderRadius
                                    .circular(
                                  10,
                                ),
                              ),
                              child:
                              const Row(
                                mainAxisSize:
                                MainAxisSize
                                    .min,
                                children: [
                                  Icon(
                                    Icons
                                        .phone_android_rounded,
                                    color:
                                    burgundy,
                                    size:
                                    15,
                                  ),
                                  SizedBox(
                                    width:
                                    6,
                                  ),
                                  Text(
                                    'Open your phone camera / UPI scanner',
                                    style:
                                    TextStyle(
                                      color:
                                      burgundy,
                                      fontSize:
                                      9.5,
                                      fontWeight:
                                      FontWeight
                                          .w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(
                        height: 14,
                      ),

                      // =================================================
                      // MANUAL CONFIRMATION
                      // =================================================

                      Container(
                        width:
                        double.infinity,
                        padding:
                        const EdgeInsets
                            .all(13),
                        decoration:
                        BoxDecoration(
                          color:
                          Colors.amber
                              .withValues(
                            alpha: 0.08,
                          ),
                          borderRadius:
                          BorderRadius
                              .circular(
                            13,
                          ),
                          border:
                          Border.all(
                            color:
                            Colors.amber
                                .withValues(
                              alpha: 0.25,
                            ),
                          ),
                        ),
                        child:
                        const Row(
                          crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                          children: [
                            Icon(
                              Icons
                                  .info_outline_rounded,
                              color:
                              burgundy,
                              size:
                              18,
                            ),
                            SizedBox(
                              width:
                              9,
                            ),
                            Expanded(
                              child:
                              Text(
                                'After scanning and completing the payment, return here and confirm it below. This college-project demo does not automatically verify the UPI transaction.',
                                style:
                                TextStyle(
                                  color:
                                  mutedText,
                                  fontSize:
                                  9.5,
                                  height:
                                  1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(
                        height: 14,
                      ),

                      SizedBox(
                        width:
                        double.infinity,
                        height: 52,
                        child:
                        ElevatedButton(
                          onPressed:
                          _processing
                              ? null
                              : _confirmPayment,
                          style:
                          ElevatedButton
                              .styleFrom(
                            backgroundColor:
                            champagneGold,
                            foregroundColor:
                            darkBurgundy,
                            disabledBackgroundColor:
                            champagneGold
                                .withValues(
                              alpha:
                              0.55,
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
                          child:
                          _processing
                              ? const SizedBox(
                            height:
                            21,
                            width:
                            21,
                            child:
                            CircularProgressIndicator(
                              strokeWidth:
                              2.2,
                              color:
                              darkBurgundy,
                            ),
                          )
                              : const Text(
                            'I HAVE COMPLETED PAYMENT',
                            textAlign:
                            TextAlign
                                .center,
                            style:
                            TextStyle(
                              fontSize:
                              11.5,
                              fontWeight:
                              FontWeight
                                  .w900,
                              letterSpacing:
                              0.7,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(
                        height: 9,
                      ),

                      SizedBox(
                        width:
                        double.infinity,
                        height: 47,
                        child:
                        OutlinedButton(
                          onPressed:
                          _processing
                              ? null
                              : () =>
                              Navigator.pop(
                                context,
                                false,
                              ),
                          style:
                          OutlinedButton
                              .styleFrom(
                            foregroundColor:
                            burgundy,
                            side:
                            const BorderSide(
                              color:
                              borderColor,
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
                          child:
                          const Text(
                            'CANCEL',
                            style:
                            TextStyle(
                              fontSize:
                              11,
                              fontWeight:
                              FontWeight
                                  .w800,
                            ),
                          ),
                        ),
                      ),
                    ] else ...[

                      // =================================================
                      // SUCCESS
                      // =================================================

                      Container(
                        width:
                        double.infinity,
                        padding:
                        const EdgeInsets
                            .all(17),
                        decoration:
                        BoxDecoration(
                          color:
                          Colors.green
                              .withValues(
                            alpha: 0.08,
                          ),
                          borderRadius:
                          BorderRadius
                              .circular(
                            16,
                          ),
                          border:
                          Border.all(
                            color:
                            Colors.green
                                .withValues(
                              alpha: 0.25,
                            ),
                          ),
                        ),
                        child:
                        const Column(
                          children: [
                            Icon(
                              Icons
                                  .check_circle_rounded,
                              color:
                              Colors.green,
                              size:
                              43,
                            ),
                            SizedBox(
                              height: 8,
                            ),
                            Text(
                              'PAYMENT SUCCESSFUL',
                              textAlign:
                              TextAlign
                                  .center,
                              style:
                              TextStyle(
                                color:
                                darkBurgundy,
                                fontSize:
                                13,
                                fontWeight:
                                FontWeight
                                    .w900,
                              ),
                            ),
                            SizedBox(
                              height: 5,
                            ),
                            Text(
                              'Payment confirmed for this college-project demo.',
                              textAlign:
                              TextAlign
                                  .center,
                              style:
                              TextStyle(
                                color:
                                mutedText,
                                fontSize:
                                10,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(
                        height: 14,
                      ),

                      SizedBox(
                        width:
                        double.infinity,
                        height: 51,
                        child:
                        ElevatedButton(
                          onPressed:
                              () =>
                              Navigator.pop(
                                context,
                                true,
                              ),
                          style:
                          ElevatedButton
                              .styleFrom(
                            backgroundColor:
                            champagneGold,
                            foregroundColor:
                            darkBurgundy,
                            shape:
                            RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius
                                  .circular(
                                14,
                              ),
                            ),
                          ),
                          child:
                          const Text(
                            'CONTINUE TO ORDER',
                            style:
                            TextStyle(
                              fontSize:
                              11.5,
                              fontWeight:
                              FontWeight
                                  .w900,
                              letterSpacing:
                              0.8,
                            ),
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(
                      height: 15,
                    ),

                    const Text(
                      'Demo payment screen for the college project. Real payment verification requires the official payment gateway SDK/backend.',
                      textAlign:
                      TextAlign.center,
                      style:
                      TextStyle(
                        color:
                        mutedText,
                        fontSize: 8.8,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}


// ============================================================
// ORDER SUCCESS SCREEN
// ============================================================

class OrderSuccessScreen
    extends StatelessWidget {
  final String orderId;
  final String customerName;
  final String email;
  final String phone;
  final String address;
  final String city;
  final String pincode;
  final List<Map<String, dynamic>> items;
  final double subtotal;
  final double deliveryCharge;
  final double gstAmount;
  final double total;
  final String paymentMethod;

  const OrderSuccessScreen({
    super.key,
    required this.orderId,
    required this.customerName,
    required this.email,
    required this.phone,
    required this.address,
    required this.city,
    required this.pincode,
    required this.items,
    required this.subtotal,
    required this.deliveryCharge,
    required this.gstAmount,
    required this.total,
    required this.paymentMethod,
  });

  static const Color ivory =
  Color(0xFFF8F4EE);

  static const Color burgundy =
  Color(0xFF5A1725);

  static const Color darkBurgundy =
  Color(0xFF3E0D18);

  static const Color champagneGold =
  Color(0xFFC6A15B);

  static const Color lightGold =
  Color(0xFFD8BC82);

  static const Color mutedText =
  Color(0xFF80766D);

  String _formatIndianNumber(
      num number,
      ) {
    final value =
    number.round().toString();

    if (value.length <= 3) {
      return value;
    }

    final lastThree =
    value.substring(
      value.length - 3,
    );

    var rest =
    value.substring(
      0,
      value.length - 3,
    );

    final parts =
    <String>[];

    while (rest.length > 2) {
      parts.insert(
        0,
        rest.substring(
          rest.length - 2,
        ),
      );

      rest = rest.substring(
        0,
        rest.length - 2,
      );
    }

    if (rest.isNotEmpty) {
      parts.insert(0, rest);
    }

    return '${parts.join(',')},$lastThree';
  }

  String _price(num value) {
    return '₹${_formatIndianNumber(value)}';
  }

  Future<void> _downloadBill(
      BuildContext context,
      ) async {
    final pdf = pw.Document();

    final invoiceNumber =
        'GJ-${orderId.substring(
      0,
      orderId.length > 8
          ? 8
          : orderId.length,
    ).toUpperCase()}';

    final now = DateTime.now();

    final date =
        '${now.day.toString().padLeft(2, '0')}/'
        '${now.month.toString().padLeft(2, '0')}/'
        '${now.year}';

    pdf.addPage(
      pw.MultiPage(
        pageFormat:
        PdfPageFormat.a4,
        margin:
        const pw.EdgeInsets.all(
          32,
        ),
        build: (context) => [
          pw.Container(
            padding:
            const pw.EdgeInsets.all(
              18,
            ),
            decoration:
            pw.BoxDecoration(
              color:
              PdfColor.fromHex(
                '#3E0D18',
              ),
              borderRadius:
              const pw.BorderRadius
                  .all(
                pw.Radius.circular(
                  12,
                ),
              ),
            ),
            child: pw.Column(
              crossAxisAlignment:
              pw.CrossAxisAlignment
                  .start,
              children: [
                pw.Text(
                  'GUL JEWELS',
                  style:
                  pw.TextStyle(
                    color:
                    PdfColor.fromHex(
                      '#D8BC82',
                    ),
                    fontSize:
                    22,
                    fontWeight:
                    pw.FontWeight
                        .bold,
                  ),
                ),
                pw.SizedBox(
                  height: 4,
                ),
                pw.Text(
                  'PREMIUM JEWELLERY',
                  style:
                  pw.TextStyle(
                    color:
                    PdfColors.white,
                    fontSize: 9,
                    letterSpacing:
                    1.5,
                  ),
                ),
              ],
            ),
          ),

          pw.SizedBox(
            height: 18,
          ),

          pw.Row(
            mainAxisAlignment:
            pw.MainAxisAlignment
                .spaceBetween,
            crossAxisAlignment:
            pw.CrossAxisAlignment
                .start,
            children: [
              pw.Column(
                crossAxisAlignment:
                pw.CrossAxisAlignment
                    .start,
                children: [
                  pw.Text(
                    'TAX INVOICE',
                    style:
                    pw.TextStyle(
                      fontSize: 18,
                      fontWeight:
                      pw.FontWeight
                          .bold,
                    ),
                  ),
                  pw.SizedBox(
                    height: 5,
                  ),
                  pw.Text(
                    'Invoice No: $invoiceNumber',
                  ),
                  pw.Text(
                    'Order ID: $orderId',
                  ),
                  pw.Text(
                    'Date: $date',
                  ),
                ],
              ),
              pw.Column(
                crossAxisAlignment:
                pw.CrossAxisAlignment
                    .end,
                children: [
                  pw.Text(
                    'Payment',
                    style:
                    pw.TextStyle(
                      fontWeight:
                      pw.FontWeight
                          .bold,
                    ),
                  ),
                  pw.Text(
                    paymentMethod,
                  ),
                ],
              ),
            ],
          ),

          pw.SizedBox(
            height: 18,
          ),

          pw.Container(
            padding:
            const pw.EdgeInsets.all(
              12,
            ),
            decoration:
            pw.BoxDecoration(
              border:
              pw.Border.all(
                color:
                PdfColor.fromHex(
                  '#E9DED0',
                ),
              ),
              borderRadius:
              const pw.BorderRadius
                  .all(
                pw.Radius.circular(
                  8,
                ),
              ),
            ),
            child: pw.Column(
              crossAxisAlignment:
              pw.CrossAxisAlignment
                  .start,
              children: [
                pw.Text(
                  'CUSTOMER',
                  style:
                  pw.TextStyle(
                    fontWeight:
                    pw.FontWeight
                        .bold,
                    color:
                    PdfColor.fromHex(
                      '#5A1725',
                    ),
                  ),
                ),
                pw.SizedBox(
                  height: 6,
                ),
                pw.Text(
                  customerName,
                ),
                pw.Text(email),
                pw.Text(phone),
                pw.SizedBox(
                  height: 5,
                ),
                pw.Text(
                  '$address, $city - $pincode',
                ),
              ],
            ),
          ),

          pw.SizedBox(
            height: 18,
          ),

          pw.Table.fromTextArray(
            headers: [
              'Product',
              'Qty',
              'Rate',
              'Amount',
            ],
            data:
            items.map((item) {
              final qty =
                  (item['quantity']
                  as num?)
                      ?.toInt() ??
                      1;

              final rate =
                  (item['offerPrice']
                  as num?)
                      ?.toDouble() ??
                      0;

              final amount =
                  (item['itemTotal']
                  as num?)
                      ?.toDouble() ??
                      rate * qty;

              return [
                item['name']
                    ?.toString() ??
                    'Jewellery',
                '$qty',
                _price(rate),
                _price(amount),
              ];
            }).toList(),
            headerStyle:
            pw.TextStyle(
              fontWeight:
              pw.FontWeight
                  .bold,
              color:
              PdfColors.white,
            ),
            headerDecoration:
            pw.BoxDecoration(
              color:
              PdfColor.fromHex(
                '#5A1725',
              ),
            ),
            cellPadding:
            const pw.EdgeInsets
                .all(7),
            border:
            pw.TableBorder.all(
              color:
              PdfColor.fromHex(
                '#E9DED0',
              ),
            ),
          ),

          pw.SizedBox(
            height: 18,
          ),

          pw.Align(
            alignment:
            pw.Alignment
                .centerRight,
            child: pw.Container(
              width: 250,
              child: pw.Column(
                children: [
                  _pdfRow(
                    'Subtotal',
                    _price(subtotal),
                  ),
                  _pdfRow(
                    'Delivery',
                    deliveryCharge == 0
                        ? 'FREE'
                        : _price(
                      deliveryCharge,
                    ),
                  ),
                  _pdfRow(
                    'GST @ 3%',
                    _price(gstAmount),
                  ),
                  pw.Divider(
                    color:
                    PdfColor.fromHex(
                      '#E9DED0',
                    ),
                  ),
                  _pdfRow(
                    'GRAND TOTAL',
                    _price(total),
                    bold: true,
                  ),
                ],
              ),
            ),
          ),

          pw.SizedBox(
            height: 30,
          ),

          pw.Center(
            child: pw.Text(
              'Thank you for shopping with GUL JEWELS.',
              style:
              pw.TextStyle(
                color:
                PdfColor.fromHex(
                  '#5A1725',
                ),
                fontWeight:
                pw.FontWeight
                    .bold,
              ),
            ),
          ),

          pw.SizedBox(
            height: 5,
          ),

          pw.Center(
            child: pw.Text(
              'This is a computer-generated demo invoice for the college project.',
              style:
              const pw.TextStyle(
                fontSize: 8,
                color:
                PdfColors.grey,
              ),
            ),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (_) async =>
          pdf.save(),
      name:
      'GUL_JEWELS_$invoiceNumber.pdf',
    );

    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        const SnackBar(
          content: Text(
            'Invoice ready — save/download it from the PDF screen.',
          ),
        ),
      );
    }
  }

  pw.Widget _pdfRow(
      String title,
      String value, {
        bool bold = false,
      }) {
    return pw.Padding(
      padding:
      const pw.EdgeInsets.symmetric(
        vertical: 4,
      ),
      child: pw.Row(
        mainAxisAlignment:
        pw.MainAxisAlignment
            .spaceBetween,
        children: [
          pw.Text(
            title,
            style:
            pw.TextStyle(
              fontWeight: bold
                  ? pw.FontWeight.bold
                  : pw.FontWeight.normal,
            ),
          ),
          pw.Text(
            value,
            style:
            pw.TextStyle(
              fontWeight: bold
                  ? pw.FontWeight.bold
                  : pw.FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(
      BuildContext context,
      ) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: ivory,
        body: SafeArea(
          child: Center(
            child:
            SingleChildScrollView(
              padding:
              const EdgeInsets.all(
                25,
              ),
              child: Container(
                constraints:
                const BoxConstraints(
                  maxWidth: 620,
                ),
                padding:
                const EdgeInsets.all(
                  30,
                ),
                decoration:
                BoxDecoration(
                  color:
                  darkBurgundy,
                  borderRadius:
                  BorderRadius.circular(
                    30,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color:
                      darkBurgundy
                          .withValues(
                        alpha: 0.20,
                      ),
                      blurRadius: 28,
                      offset:
                      const Offset(
                        0,
                        12,
                      ),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      height: 86,
                      width: 86,
                      decoration:
                      BoxDecoration(
                        color:
                        champagneGold,
                        shape:
                        BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color:
                            champagneGold
                                .withValues(
                              alpha:
                              0.25,
                            ),
                            blurRadius:
                            20,
                          ),
                        ],
                      ),
                      child:
                      const Icon(
                        Icons.check_rounded,
                        color:
                        darkBurgundy,
                        size: 48,
                      ),
                    ),

                    const SizedBox(
                      height: 22,
                    ),

                    const Text(
                      'ORDER PLACED',
                      style:
                      TextStyle(
                        color:
                        lightGold,
                        fontSize: 22,
                        fontWeight:
                        FontWeight
                            .w900,
                        letterSpacing:
                        2,
                      ),
                    ),

                    const SizedBox(
                      height: 9,
                    ),

                    Text(
                      'Thank you for shopping with GUL JEWELS.',
                      textAlign:
                      TextAlign.center,
                      style:
                      TextStyle(
                        color:
                        Colors.white
                            .withValues(
                          alpha: 0.72,
                        ),
                        fontSize: 12,
                      ),
                    ),

                    const SizedBox(
                      height: 22,
                    ),

                    Container(
                      width:
                      double.infinity,
                      padding:
                      const EdgeInsets
                          .all(17),
                      decoration:
                      BoxDecoration(
                        color: Colors.white
                            .withValues(
                          alpha: 0.07,
                        ),
                        borderRadius:
                        BorderRadius
                            .circular(
                          17,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'ORDER ID',
                            style:
                            TextStyle(
                              color: Colors
                                  .white
                                  .withValues(
                                alpha:
                                0.55,
                              ),
                              fontSize: 9,
                              fontWeight:
                              FontWeight
                                  .w700,
                              letterSpacing:
                              1.2,
                            ),
                          ),

                          const SizedBox(
                            height: 7,
                          ),

                          SelectableText(
                            orderId,
                            textAlign:
                            TextAlign
                                .center,
                            style:
                            const TextStyle(
                              color:
                              Colors.white,
                              fontSize: 12,
                              fontWeight:
                              FontWeight
                                  .w800,
                            ),
                          ),

                          const SizedBox(
                            height: 13,
                          ),

                          Text(
                            'GRAND TOTAL  •  ${_price(total)}',
                            style:
                            const TextStyle(
                              color:
                              lightGold,
                              fontSize: 14,
                              fontWeight:
                              FontWeight
                                  .w900,
                            ),
                          ),

                          const SizedBox(
                            height: 7,
                          ),

                          Text(
                            'Payment: $paymentMethod',
                            style:
                            TextStyle(
                              color: Colors
                                  .white
                                  .withValues(
                                alpha:
                                0.70,
                              ),
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(
                      height: 18,
                    ),

                    SizedBox(
                      width:
                      double.infinity,
                      height: 50,
                      child:
                      ElevatedButton
                          .icon(
                        onPressed: () =>
                            _downloadBill(
                              context,
                            ),
                        icon:
                        const Icon(
                          Icons
                              .picture_as_pdf_outlined,
                          size: 19,
                        ),
                        label:
                        const Text(
                          'DOWNLOAD / SAVE BILL',
                          style:
                          TextStyle(
                            fontSize:
                            11,
                            fontWeight:
                            FontWeight
                                .w900,
                            letterSpacing:
                            0.7,
                          ),
                        ),
                        style:
                        ElevatedButton
                            .styleFrom(
                          backgroundColor:
                          champagneGold,
                          foregroundColor:
                          darkBurgundy,
                          shape:
                          RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius
                                .circular(
                              14,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 10,
                    ),

                    SizedBox(
                      width:
                      double.infinity,
                      height: 48,
                      child:
                      OutlinedButton(
                        onPressed: () =>
                            Navigator.pop(
                              context,
                              true,
                            ),
                        style:
                        OutlinedButton
                            .styleFrom(
                          foregroundColor:
                          lightGold,
                          side:
                          const BorderSide(
                            color:
                            lightGold,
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
                        child:
                        const Text(
                          'BACK TO CART',
                          style:
                          TextStyle(
                            fontSize:
                            11,
                            fontWeight:
                            FontWeight
                                .w900,
                            letterSpacing:
                            1,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 10,
                    ),

                    Text(
                      'Your order and invoice details are saved with the store order.',
                      textAlign:
                      TextAlign.center,
                      style:
                      TextStyle(
                        color:
                        Colors.white
                            .withValues(
                          alpha: 0.50,
                        ),
                        fontSize: 9.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}