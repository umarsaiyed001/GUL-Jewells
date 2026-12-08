import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminCustomersScreen extends StatefulWidget {
  const AdminCustomersScreen({super.key});

  @override
  State<AdminCustomersScreen> createState() => _AdminCustomersScreenState();
}

class _AdminCustomersScreenState extends State<AdminCustomersScreen> {
  static const Color ivory = Color(0xFFF8F4EE);
  static const Color softIvory = Color(0xFFF1EAE1);
  static const Color cardWhite = Color(0xFFFFFCF8);
  static const Color burgundy = Color(0xFF5A1725);
  static const Color darkBurgundy = Color(0xFF3E0D18);
  static const Color champagneGold = Color(0xFFC6A15B);
  static const Color lightGold = Color(0xFFD8BC82);
  static const Color mutedText = Color(0xFF80766D);
  static const Color borderColor = Color(0xFFE9DED0);
  static const Color textDark = Color(0xFF32171E);

  final TextEditingController _searchController = TextEditingController();
  String _search = '';

  Stream<QuerySnapshot<Map<String, dynamic>>> get _usersStream =>
      FirebaseFirestore.instance.collection('users').snapshots();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() => _search = _searchController.text.trim().toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _name(Map<String, dynamic> data) =>
      (data['name'] ?? data['displayName'] ?? 'Customer').toString().trim().isEmpty
          ? 'Customer'
          : (data['name'] ?? data['displayName'] ?? 'Customer').toString();

  String _email(Map<String, dynamic> data) => (data['email'] ?? '').toString();

  bool _isCustomer(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final role = (doc.data()['role'] ?? 'customer').toString().toLowerCase();
    return role != 'admin';
  }

  bool _matches(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    if (!_isCustomer(doc)) return false;
    if (_search.isEmpty) return true;
    final data = doc.data();
    final haystack = '${_name(data)} ${_email(data)} ${doc.id}'.toLowerCase();
    return haystack.contains(_search);
  }

  String _date(dynamic value) {
    DateTime? d;
    if (value is Timestamp) d = value.toDate();
    if (d == null) return '—';
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ivory,
      appBar: AppBar(
        backgroundColor: darkBurgundy,
        elevation: 0,
        iconTheme: const IconThemeData(color: champagneGold),
        title: const Text('CUSTOMERS', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _usersStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) return _message('Could not load customers.\n${snapshot.error}');
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: champagneGold));
          }

          final customers = (snapshot.data?.docs ?? []).where(_matches).toList();
          final totalCustomers = (snapshot.data?.docs ?? []).where(_isCustomer).length;

          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
            children: [
              _header(totalCustomers),
              const SizedBox(height: 16),
              _searchBox(),
              const SizedBox(height: 16),
              if (customers.isEmpty)
                _message(_search.isEmpty ? 'No customers registered yet.' : 'No customers found for "$_search".')
              else
                ...customers.map(_customerCard),
            ],
          );
        },
      ),
    );
  }

  Widget _header(int count) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: darkBurgundy,
          borderRadius: BorderRadius.circular(23),
          boxShadow: [BoxShadow(color: darkBurgundy.withValues(alpha: .15), blurRadius: 20, offset: const Offset(0, 8))],
        ),
        child: Row(children: [
          Container(width: 48, height: 48, decoration: BoxDecoration(color: champagneGold.withValues(alpha: .14), borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.people_alt_rounded, color: lightGold)),
          const SizedBox(width: 13),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('REGISTERED CUSTOMERS', style: TextStyle(color: lightGold, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1.3)),
            SizedBox(height: 5),
            Text('Customer Directory', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
          ])),
          Text('$count', style: const TextStyle(color: champagneGold, fontSize: 28, fontWeight: FontWeight.w900)),
        ]),
      );

  Widget _searchBox() => TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search by name, email or customer ID...',
          prefixIcon: const Icon(Icons.search_rounded, color: champagneGold),
          suffixIcon: _search.isEmpty ? null : IconButton(onPressed: _searchController.clear, icon: const Icon(Icons.close_rounded, color: mutedText)),
          filled: true,
          fillColor: cardWhite,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: borderColor)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: borderColor)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: champagneGold, width: 1.3)),
        ),
      );

  Widget _customerCard(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final name = _name(data);
    final email = _email(data);
    final initial = name.isEmpty ? 'C' : name[0].toUpperCase();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardWhite, borderRadius: BorderRadius.circular(19), border: Border.all(color: borderColor), boxShadow: [BoxShadow(color: darkBurgundy.withValues(alpha: .035), blurRadius: 12, offset: const Offset(0, 5))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(width: 48, height: 48, alignment: Alignment.center, decoration: BoxDecoration(shape: BoxShape.circle, color: champagneGold.withValues(alpha: .16), border: Border.all(color: champagneGold.withValues(alpha: .35))), child: Text(initial, style: const TextStyle(color: burgundy, fontSize: 18, fontWeight: FontWeight.w900))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(name, style: const TextStyle(color: textDark, fontSize: 15, fontWeight: FontWeight.w800)), const SizedBox(height: 4), Text(email.isEmpty ? 'Email not available' : email, style: const TextStyle(color: mutedText, fontSize: 11))])),
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5), decoration: BoxDecoration(color: const Color(0xFFEAF5EE), borderRadius: BorderRadius.circular(8)), child: const Text('CUSTOMER', style: TextStyle(color: Color(0xFF43875F), fontSize: 7, fontWeight: FontWeight.w900, letterSpacing: .6))),
        ]),
        const SizedBox(height: 14),
        _infoRow(Icons.badge_outlined, 'CUSTOMER ID', doc.id),
        const SizedBox(height: 7),
        _infoRow(Icons.email_outlined, 'LOGIN EMAIL', email.isEmpty ? 'Not available' : email),
        const SizedBox(height: 7),
        _infoRow(Icons.calendar_today_outlined, 'REGISTERED', _date(data['createdAt'])),
      ]),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 15, color: champagneGold),
        const SizedBox(width: 8),
        Text('$label: ', style: const TextStyle(color: mutedText, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: .5)),
        Expanded(child: Text(value, style: const TextStyle(color: textDark, fontSize: 10, fontWeight: FontWeight.w600))),
      ]);

  Widget _message(String text) => Container(padding: const EdgeInsets.all(28), decoration: BoxDecoration(color: cardWhite, borderRadius: BorderRadius.circular(19), border: Border.all(color: borderColor)), child: Center(child: Text(text, textAlign: TextAlign.center, style: const TextStyle(color: mutedText, fontSize: 12, height: 1.5))));
}
