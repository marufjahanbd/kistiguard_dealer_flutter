import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class TokensScreen extends StatefulWidget {
  final AuthService authService;
  const TokensScreen({super.key, required this.authService});

  @override
  State<TokensScreen> createState() => _TokensScreenState();
}

class _TokensScreenState extends State<TokensScreen> {
  List<dynamic> _packages = [];
  bool _isLoading = true;

  final _trxIdCtrl = TextEditingController();
  final _senderPhoneCtrl = TextEditingController();
  String _selectedMethod = 'bkash';
  int? _selectedPackageId;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _fetchPackages();
  }

  @override
  void dispose() {
    _trxIdCtrl.dispose();
    _senderPhoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchPackages() async {
    final pkgs = await ApiService.getTokenPackages();
    if (mounted) {
      setState(() {
        _packages = pkgs;
        if (pkgs.isNotEmpty) {
          _selectedPackageId = pkgs[0]['id'];
        }
        _isLoading = false;
      });
    }
  }

  Future<void> _submitTokenPurchase() async {
    if (_trxIdCtrl.text.trim().isEmpty || _senderPhoneCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('অনুগ্রহ করে মোবাইল নম্বর এবং TrxID দিন')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final res = await ApiService.buyTokens({
      'package_id': _selectedPackageId,
      'payment_method': _selectedMethod,
      'sender_phone': _senderPhoneCtrl.text.trim(),
      'transaction_id': _trxIdCtrl.text.trim(),
    });
    setState(() => _isSubmitting = false);

    if (!mounted) return;

    if (res['status'] == 'success') {
      _trxIdCtrl.clear();
      _senderPhoneCtrl.clear();
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('অর্ডার সফল!', style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold)),
          content: Text(
            'আপনার টোকেন রিচার্জ রিকোয়েস্ট অ্যাডমিনের কাছে পাঠানো হয়েছে। ভেরিফাই হওয়ার সাথে সাথেই ব্যালেন্স যোগ হবে।',
            style: GoogleFonts.hindSiliguri(fontSize: 13),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D7E6D)),
              onPressed: () => Navigator.pop(ctx),
              child: Text('ঠিক আছে', style: GoogleFonts.hindSiliguri(color: Colors.white)),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res['message'] ?? 'রিকোয়েস্ট ব্যর্থ হয়েছে'), backgroundColor: Colors.red.shade700),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.authService.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          'টোকেন রিচার্জ ও ব্যালেন্স',
          style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 512),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Current Balance Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFD97706), Color(0xFFB45309)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.amber.shade900.withOpacity(0.25),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.monetization_on, color: Colors.white, size: 32),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'বর্তমান টোকেন ব্যালেন্স',
                              style: GoogleFonts.hindSiliguri(fontSize: 12, color: Colors.amber.shade100),
                            ),
                            Text(
                              '${user?.tokenBalance ?? 0} টি টোকেন',
                              style: GoogleFonts.hindSiliguri(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              '* প্রতি ১টি ডিভাইস রেজিস্ট্রেশনে ১টি টোকেন খরচ হয়',
                              style: GoogleFonts.hindSiliguri(fontSize: 10, color: Colors.amber.shade100),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // 2. Select Token Package
                Text(
                  'প্যাকেজ নির্বাচন করুন',
                  style: GoogleFonts.hindSiliguri(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B)),
                ),
                const SizedBox(height: 10),

                if (_isLoading)
                  const Center(child: CircularProgressIndicator(color: Color(0xFF0D7E6D)))
                else if (_packages.isEmpty)
                  _buildDefaultPackages()
                else
                  ..._packages.map((pkg) => _buildPackageRadio(pkg)),

                const SizedBox(height: 18),

                // 3. Payment Details & TrxID Submission
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'টাকা পাঠানোর মাধ্যম ও TrxID',
                        style: GoogleFonts.hindSiliguri(fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      // Payment Numbers
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Column(
                          children: [
                            _buildCopyableNumber('bKash (Personal)', '01811111111'),
                            const Divider(height: 16),
                            _buildCopyableNumber('Nagad (Personal)', '01811111111'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Method Selector
                      Row(
                        children: [
                          Expanded(
                            child: _buildMethodRadio('bkash', 'বিকাশ', Colors.pink.shade700),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildMethodRadio('nagad', 'নগদ', Colors.orange.shade800),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Sender phone
                      Text('যে নম্বর থেকে টাকা পাঠিয়েছেন *', style: GoogleFonts.hindSiliguri(fontSize: 12, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      TextField(
                        controller: _senderPhoneCtrl,
                        keyboardType: TextInputType.phone,
                        style: GoogleFonts.inter(fontSize: 13),
                        decoration: InputDecoration(
                          hintText: '01XXXXXXXXX',
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // TrxID
                      Text('Transaction ID (TrxID) *', style: GoogleFonts.hindSiliguri(fontSize: 12, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      TextField(
                        controller: _trxIdCtrl,
                        style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold),
                        decoration: InputDecoration(
                          hintText: 'e.g. 9J28DAK1',
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Submit Button
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton(
                          onPressed: _isSubmitting ? null : _submitTokenPurchase,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0D7E6D),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: _isSubmitting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white)),
                                )
                              : Text(
                                  'রিচার্জ নিশ্চিত করুন',
                                  style: GoogleFonts.hindSiliguri(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDefaultPackages() {
    final list = [
      {'id': 1, 'name': 'স্টার্টার প্যাক', 'tokens': 5, 'price': 500},
      {'id': 2, 'name': 'ব্যবসায়িক প্যাক', 'tokens': 15, 'price': 1350},
      {'id': 3, 'name': 'প্রো ডিলার প্যাক', 'tokens': 30, 'price': 2500},
    ];
    return Column(children: list.map((p) => _buildPackageRadio(p)).toList());
  }

  Widget _buildPackageRadio(Map<String, dynamic> pkg) {
    final isSelected = _selectedPackageId == pkg['id'];
    return InkWell(
      onTap: () => setState(() => _selectedPackageId = pkg['id']),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? const Color(0xFF0D7E6D) : const Color(0xFFE2E8F0),
            width: isSelected ? 1.8 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: isSelected ? const Color(0xFF0D7E6D) : const Color(0xFF94A3B8),
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pkg['name'] ?? '${pkg['tokens']} Tokens',
                    style: GoogleFonts.hindSiliguri(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${pkg['tokens']} টি ডিভাইস অ্যাক্টিভেশন',
                    style: GoogleFonts.hindSiliguri(fontSize: 11, color: const Color(0xFF64748B)),
                  ),
                ],
              ),
            ),
            Text(
              '৳ ${pkg['price']}',
              style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w800, color: const Color(0xFF0D7E6D)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMethodRadio(String key, String label, Color color) {
    final isSelected = _selectedMethod == key;
    return InkWell(
      onTap: () => setState(() => _selectedMethod = key),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isSelected ? color : const Color(0xFFCBD5E1)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(isSelected ? Icons.check_circle : Icons.circle_outlined, size: 16, color: color),
            const SizedBox(width: 6),
            Text(label, style: GoogleFonts.hindSiliguri(fontSize: 13, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }

  Widget _buildCopyableNumber(String label, String number) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF64748B))),
            Text(number, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold)),
          ],
        ),
        IconButton(
          icon: const Icon(Icons.copy, size: 16, color: Color(0xFF0D7E6D)),
          tooltip: 'কপি করুন',
          onPressed: () {
            Clipboard.setData(ClipboardData(text: number));
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('$number কপি করা হয়েছে'), duration: const Duration(seconds: 1)),
            );
          },
        ),
      ],
    );
  }
}
