import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class RegisterDeviceScreen extends StatefulWidget {
  final AuthService authService;
  const RegisterDeviceScreen({super.key, required this.authService});

  @override
  State<RegisterDeviceScreen> createState() => _RegisterDeviceScreenState();
}

class _RegisterDeviceScreenState extends State<RegisterDeviceScreen> {
  final _formKey = GlobalKey<FormState>();

  // Customer
  final _customerNameCtrl = TextEditingController();
  final _customerPhoneCtrl = TextEditingController();
  final _customerNidCtrl = TextEditingController();

  // Device
  final _brandCtrl = TextEditingController();
  final _modelCtrl = TextEditingController();
  final _imei1Ctrl = TextEditingController();
  final _imei2Ctrl = TextEditingController();

  // Financials
  final _totalPriceCtrl = TextEditingController(text: '20000');
  final _downPaymentCtrl = TextEditingController(text: '5000');
  int _installmentMonths = 6;

  bool _isSubmitting = false;

  @override
  void dispose() {
    _customerNameCtrl.dispose();
    _customerPhoneCtrl.dispose();
    _customerNidCtrl.dispose();
    _brandCtrl.dispose();
    _modelCtrl.dispose();
    _imei1Ctrl.dispose();
    _imei2Ctrl.dispose();
    _totalPriceCtrl.dispose();
    _downPaymentCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitRegistration() async {
    if (!_formKey.currentState!.validate()) return;

    final tokenBalance = widget.authService.currentUser?.tokenBalance ?? 0;
    if (tokenBalance < 1) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('পর্যাপ্ত টোকেন নেই!', style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold)),
          content: Text(
            'নতুন ডিভাইস যুক্ত করতে ন্যূনতম ১টি টোকেন প্রয়োজন। অনুগ্রহ করে টোকেন রিচার্জ করুন।',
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
      return;
    }

    setState(() => _isSubmitting = true);

    final payload = {
      'customer_name': _customerNameCtrl.text.trim(),
      'customer_phone': _customerPhoneCtrl.text.trim(),
      'customer_nid': _customerNidCtrl.text.trim(),
      'brand': _brandCtrl.text.trim(),
      'model': _modelCtrl.text.trim(),
      'imei_1': _imei1Ctrl.text.trim(),
      'imei_2': _imei2Ctrl.text.trim().isEmpty ? null : _imei2Ctrl.text.trim(),
      'total_price': double.tryParse(_totalPriceCtrl.text) ?? 0.0,
      'down_payment': double.tryParse(_downPaymentCtrl.text) ?? 0.0,
      'installment_months': _installmentMonths,
    };

    final result = await ApiService.registerDevice(payload);
    setState(() => _isSubmitting = false);

    if (!mounted) return;

    if (result['status'] == 'success') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ডিভাইস সফলভাবে নথিভুক্ত করা হয়েছে! ১টি টোকেন কর্তন করা হয়েছে।'),
          backgroundColor: Color(0xFF0D7E6D),
        ),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'নিবন্ধন ব্যর্থ হয়েছে'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          'নতুন ডিভাইস রেজিস্ট্রেশন',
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
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Customer Information Card
                  _buildSectionCard(
                    title: '১. গ্রাহকের তথ্য',
                    icon: Icons.person_rounded,
                    children: [
                      _buildTextField(
                        controller: _customerNameCtrl,
                        label: 'গ্রাহকের পুরো নাম *',
                        hint: 'e.g. মোঃ রফিকুল ইসলাম',
                        validator: (v) => v!.trim().isEmpty ? 'গ্রাহকের নাম দিন' : null,
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: _customerPhoneCtrl,
                        label: 'মোবাইল নম্বর *',
                        hint: '01XXXXXXXXX',
                        keyboardType: TextInputType.phone,
                        validator: (v) => v!.trim().isEmpty ? 'মোবাইল নম্বর দিন' : null,
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: _customerNidCtrl,
                        label: 'জাতীয় পরিচয়পত্র (NID) নম্বর',
                        hint: 'ঐচ্ছিক',
                        keyboardType: TextInputType.number,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 2. Device Hardware Specs
                  _buildSectionCard(
                    title: '২. ফোন ও হার্ডওয়্যার তথ্য',
                    icon: Icons.smartphone_rounded,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              controller: _brandCtrl,
                              label: 'ব্র্যান্ড *',
                              hint: 'Samsung, Vivo...',
                              validator: (v) => v!.trim().isEmpty ? 'ব্র্যান্ড দিন' : null,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildTextField(
                              controller: _modelCtrl,
                              label: 'মডেল *',
                              hint: 'Galaxy A15',
                              validator: (v) => v!.trim().isEmpty ? 'মডেল দিন' : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: _imei1Ctrl,
                        label: 'IMEI 1 (১৫ ডিজিট) *',
                        hint: '358901234567890',
                        keyboardType: TextInputType.number,
                        validator: (v) => (v!.trim().length < 14) ? 'সঠিক ১৫ ডিজিটের IMEI দিন' : null,
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: _imei2Ctrl,
                        label: 'IMEI 2 (যদি থাকে)',
                        hint: 'ঐচ্ছিক',
                        keyboardType: TextInputType.number,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 3. EMI & Pricing
                  _buildSectionCard(
                    title: '৩. কিস্তির হিসাব ও সময়সীমা',
                    icon: Icons.monetization_on_rounded,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              controller: _totalPriceCtrl,
                              label: 'মোট মূল্য (৳) *',
                              hint: '20000',
                              keyboardType: TextInputType.number,
                              validator: (v) => v!.trim().isEmpty ? 'মূল্য দিন' : null,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildTextField(
                              controller: _downPaymentCtrl,
                              label: 'ডাউন পেমেন্ট (৳) *',
                              hint: '5000',
                              keyboardType: TextInputType.number,
                              validator: (v) => v!.trim().isEmpty ? 'ডাউন পেমেন্ট দিন' : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'কিস্তির মেয়াদ',
                        style: GoogleFonts.hindSiliguri(fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            value: _installmentMonths,
                            isExpanded: true,
                            items: [3, 6, 9, 12, 18, 24]
                                .map((m) => DropdownMenuItem(
                                      value: m,
                                      child: Text('$m মাস ($m কিস্তি)', style: GoogleFonts.hindSiliguri(fontSize: 13)),
                                    ))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _installmentMonths = v);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Submit Button
                  Container(
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF07916A), Color(0xFF0D7E6D), Color(0xFF25508B)],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _submitRegistration,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.check_circle_outline, color: Colors.white, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  'ডিভাইস রেজিস্টার সম্পন্ন করুন (১ টোকেন)',
                                  style: GoogleFonts.hindSiliguri(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: const Color(0xFF0D7E6D)),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.hindSiliguri(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.hindSiliguri(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF334155)),
        ),
        const SizedBox(height: 5),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          style: GoogleFonts.inter(fontSize: 13),
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF94A3B8)),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
            ),
          ),
        ),
      ],
    );
  }
}
