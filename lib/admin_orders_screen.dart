
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  static const Color ivory = Color(0xFFF8F4EE);
  static const Color softIvory = Color(0xFFF1EAE1);
  static const Color burgundy = Color(0xFF5A1725);
  static const Color darkBurgundy = Color(0xFF3E0D18);
  static const Color champagneGold = Color(0xFFC6A15B);
  static const Color lightGold = Color(0xFFD8BC82);
  static const Color mutedText = Color(0xFF80766D);
  static const Color borderColor = Color(0xFFE9DED0);

  final List<String> _statuses = const [
    'pending',
    'confirmed',
    'processing',
    'shipped',
    'delivered',
    'cancelled',
  ];

  String _filter = 'all';

  Stream<QuerySnapshot<Map<String, dynamic>>> get _ordersStream {
    return FirebaseFirestore.instance
        .collection('orders')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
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

    if (rest.isNotEmpty) parts.insert(0, rest);
    return '${parts.join(',')},$lastThree';
  }

  String _price(dynamic value) =>
      '₹${_formatIndianNumber(_toDouble(value))}';

  String _date(dynamic value) {
    DateTime? date;

    if (value is Timestamp) {
      date = value.toDate();
    } else if (value is DateTime) {
      date = value;
    }

    if (date == null) return 'Just now';

    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d/$m/${date.year}  '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'delivered':
        return Colors.green.shade700;
      case 'cancelled':
        return Colors.red.shade700;
      case 'shipped':
        return Colors.indigo.shade700;
      case 'processing':
        return Colors.orange.shade800;
      case 'confirmed':
        return Colors.blue.shade700;
      default:
        return burgundy;
    }
  }

  Future<void> _updateStatus(
    String orderId,
    String status,
  ) async {
    try {
      await FirebaseFirestore.instance
          .collection('orders')
          .doc(orderId)
          .update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Order status changed to $status'),
          backgroundColor: burgundy,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not update order status.'),
          backgroundColor: darkBurgundy,
        ),
      );
    }
  }

  void _openOrder(
    String orderId,
    Map<String, dynamic> data,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _OrderDetailsSheet(
        orderId: orderId,
        data: data,
        statuses: _statuses,
        onStatusChanged: (status) =>
            _updateStatus(orderId, status),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ivory,
      appBar: AppBar(
        backgroundColor: darkBurgundy,
        elevation: 0,
        iconTheme: const IconThemeData(color: champagneGold),
        title: const Text(
          'ORDERS',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _ordersStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _message(
              'Could not load orders.\n${snapshot.error}',
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: champagneGold,
              ),
            );
          }

          final allOrders = snapshot.data?.docs ?? [];

          final orders = _filter == 'all'
              ? allOrders
              : allOrders.where((doc) {
                  final status =
                      (doc.data()['status'] ?? 'pending').toString();
                  return status == _filter;
                }).toList();

          return RefreshIndicator(
            color: burgundy,
            onRefresh: () async {
              await Future<void>.delayed(
                const Duration(milliseconds: 300),
              );
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
              children: [
                _buildHeader(allOrders),
                const SizedBox(height: 14),
                _buildFilters(),
                const SizedBox(height: 16),
                if (orders.isEmpty)
                  _message(
                    _filter == 'all'
                        ? 'No orders have been placed yet.'
                        : 'No $_filter orders found.',
                  )
                else
                  ...orders.map(
                    (doc) => _buildOrderCard(
                      doc.id,
                      doc.data(),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> orders,
  ) {
    final pending = orders.where(
      (doc) => (doc.data()['status'] ?? 'pending') == 'pending',
    ).length;

    final total = orders.fold<double>(
      0,
      (sum, doc) => sum + _toDouble(doc.data()['total']),
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: darkBurgundy,
        borderRadius: BorderRadius.circular(23),
        boxShadow: [
          BoxShadow(
            color: darkBurgundy.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Wrap(
        spacing: 35,
        runSpacing: 18,
        children: [
          _stat(
            Icons.receipt_long_outlined,
            'TOTAL ORDERS',
            '${orders.length}',
          ),
          _stat(
            Icons.pending_actions_outlined,
            'PENDING',
            '$pending',
          ),
          _stat(
            Icons.currency_rupee_rounded,
            'ORDER VALUE',
            _price(total),
          ),
        ],
      ),
    );
  }

  Widget _stat(
    IconData icon,
    String title,
    String value,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 42,
          width: 42,
          decoration: BoxDecoration(
            color: champagneGold.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: lightGold,
            size: 21,
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.52),
                fontSize: 8.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFilters() {
    return SizedBox(
      height: 43,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _filterChip('all', 'All'),
          ..._statuses.map(
            (status) => _filterChip(
              status,
              status[0].toUpperCase() + status.substring(1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String value, String label) {
    final selected = _filter == value;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => setState(() => _filter = value),
        selectedColor: burgundy,
        backgroundColor: Colors.white,
        side: BorderSide(
          color: selected ? burgundy : borderColor,
        ),
        labelStyle: TextStyle(
          color: selected ? Colors.white : mutedText,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildOrderCard(
    String orderId,
    Map<String, dynamic> data,
  ) {
    final status = (data['status'] ?? 'pending').toString();
    final items = data['items'] is List
        ? List.from(data['items'])
        : <dynamic>[];

    return InkWell(
      onTap: () => _openOrder(orderId, data),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        margin: const EdgeInsets.only(bottom: 13),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: darkBurgundy.withValues(alpha: 0.045),
              blurRadius: 13,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              height: 49,
              width: 49,
              decoration: BoxDecoration(
                color: champagneGold.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.receipt_long_outlined,
                color: champagneGold,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Order #${orderId.length > 10 ? orderId.substring(0, 10) : orderId}',
                    style: const TextStyle(
                      color: burgundy,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    data['customerName']?.toString() ??
                        'Customer',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: mutedText,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${items.length} product(s) • ${_date(data['createdAt'])}',
                    style: const TextStyle(
                      color: mutedText,
                      fontSize: 9.5,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _price(data['total']),
                  style: const TextStyle(
                    color: burgundy,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 7),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: _statusColor(status).withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: TextStyle(
                      color: _statusColor(status),
                      fontSize: 8,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _message(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(35),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: mutedText,
            fontSize: 12,
            height: 1.5,
          ),
        ),
      ),
    );
  }
}

class _OrderDetailsSheet extends StatelessWidget {
  final String orderId;
  final Map<String, dynamic> data;
  final List<String> statuses;
  final Future<void> Function(String status) onStatusChanged;

  const _OrderDetailsSheet({
    required this.orderId,
    required this.data,
    required this.statuses,
    required this.onStatusChanged,
  });

  static const Color ivory = Color(0xFFF8F4EE);
  static const Color softIvory = Color(0xFFF1EAE1);
  static const Color burgundy = Color(0xFF5A1725);
  static const Color darkBurgundy = Color(0xFF3E0D18);
  static const Color champagneGold = Color(0xFFC6A15B);
  static const Color lightGold = Color(0xFFD8BC82);
  static const Color mutedText = Color(0xFF80766D);
  static const Color borderColor = Color(0xFFE9DED0);

  double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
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

    if (rest.isNotEmpty) parts.insert(0, rest);
    return '${parts.join(',')},$lastThree';
  }

  String _price(dynamic value) =>
      '₹${_formatIndianNumber(_toDouble(value))}';

  @override
  Widget build(BuildContext context) {
    final items = data['items'] is List
        ? List<Map<String, dynamic>>.from(
            (data['items'] as List).map(
              (item) => Map<String, dynamic>.from(item as Map),
            ),
          )
        : <Map<String, dynamic>>[];

    final currentStatus = (data['status'] ?? 'pending').toString();

    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      minChildSize: 0.55,
      maxChildSize: 0.96,
      builder: (_, controller) {
        return Container(
          decoration: const BoxDecoration(
            color: ivory,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(28),
            ),
          ),
          child: ListView(
            controller: controller,
            padding: const EdgeInsets.fromLTRB(18, 13, 18, 28),
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: borderColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'ORDER DETAILS',
                      style: TextStyle(
                        color: burgundy,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  Text(
                    '#${orderId.length > 12 ? orderId.substring(0, 12) : orderId}',
                    style: const TextStyle(
                      color: mutedText,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 17),
              _infoCard(
                title: 'CUSTOMER',
                children: [
                  _infoRow(
                    Icons.person_outline,
                    data['customerName']?.toString() ?? '-',
                  ),
                  _infoRow(
                    Icons.email_outlined,
                    data['email']?.toString() ?? '-',
                  ),
                  _infoRow(
                    Icons.phone_outlined,
                    data['phone']?.toString() ?? '-',
                  ),
                  _infoRow(
                    Icons.location_on_outlined,
                    '${data['address'] ?? '-'}, '
                    '${data['city'] ?? ''} - '
                    '${data['pincode'] ?? ''}',
                  ),
                ],
              ),
              const SizedBox(height: 13),
              _infoCard(
                title: 'STATUS',
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: statuses.contains(currentStatus)
                        ? currentStatus
                        : statuses.first,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: softIvory,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(13),
                        borderSide: const BorderSide(
                          color: borderColor,
                        ),
                      ),
                    ),
                    items: statuses
                        .map(
                          (status) => DropdownMenuItem(
                            value: status,
                            child: Text(
                              status.toUpperCase(),
                              style: const TextStyle(
                                color: burgundy,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) async {
                      if (value == null || value == currentStatus) return;
                      await onStatusChanged(value);
                      if (context.mounted) Navigator.pop(context);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 13),
              _infoCard(
                title: 'ITEMS',
                children: [
                  ...items.map(
                    (item) => Container(
                      margin: const EdgeInsets.only(bottom: 9),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: softIvory,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.diamond_outlined,
                            color: champagneGold,
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['name']?.toString() ??
                                      'Jewellery',
                                  style: const TextStyle(
                                    color: burgundy,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Qty: ${item['quantity'] ?? 1}'
                                  ' • ${item['category'] ?? ''}',
                                  style: const TextStyle(
                                    color: mutedText,
                                    fontSize: 9.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            _price(item['itemTotal']),
                            style: const TextStyle(
                              color: burgundy,
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 13),
              _infoCard(
                title: 'PAYMENT / TOTALS',
                children: [
                  _totalRow('Subtotal', data['subtotal']),
                  _totalRow('Delivery', data['deliveryCharge']),
                  const Divider(color: borderColor),
                  _totalRow(
                    'Grand Total',
                    data['total'],
                    bold: true,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _infoCard({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: burgundy,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: champagneGold, size: 17),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: mutedText,
                fontSize: 10.5,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _totalRow(
    String title,
    dynamic value, {
    bool bold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              color: mutedText,
              fontSize: bold ? 12 : 10.5,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
          Text(
            _price(value),
            style: TextStyle(
              color: bold ? burgundy : mutedText,
              fontSize: bold ? 15 : 11,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}
