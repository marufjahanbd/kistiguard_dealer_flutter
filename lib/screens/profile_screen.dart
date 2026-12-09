import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  final AuthService authService;
  const ProfileScreen({super.key, required this.authService});

  @override
  Widget build(BuildContext context) {
    final user = authService.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          'ডিলার প্রোফাইল ও সেটিংস',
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Profile Header Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF07916A), Color(0xFF25508B)],
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.storefront_rounded, color: Colors.white, size: 36),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        user?.shopName ?? user?.name ?? 'Dealer Shop',
                        style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'ডিলার আইডি: #${user?.id ?? 0}',
                        style: GoogleFonts.hindSiliguri(fontSize: 12, color: const Color(0xFF0D7E6D), fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE6F4EA),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'টোকেন ব্যালেন্স: ${user?.tokenBalance ?? 0} টি',
                          style: GoogleFonts.hindSiliguri(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF0D7E6D)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Details List
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      _buildInfoTile(Icons.person_outline, 'স্বত্বাধিকারী', user?.name ?? '-'),
                      const Divider(height: 1),
                      _buildInfoTile(Icons.phone_outlined, 'মোবাইল', user?.phone ?? '-'),
                      const Divider(height: 1),
                      _buildInfoTile(Icons.email_outlined, 'ইমেইল', user?.email ?? '-'),
                      const Divider(height: 1),
                      _buildInfoTile(Icons.security, 'নিরাপত্তা ইঞ্জিন', 'Knox / FCM v2.4 Active'),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Logout Button
                OutlinedButton.icon(
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text('লগআউট করতে চান?', style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold)),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('না')),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700),
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('লগআউট', style: TextStyle(color: Colors.white)),
                          ),
                        ],
                      ),
                    );

                    if (confirm == true) {
                      await authService.logout();
                      if (context.mounted) {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (_) => LoginScreen(authService: authService)),
                          (route) => false,
                        );
                      }
                    }
                  },
                  icon: const Icon(Icons.logout, color: Colors.red),
                  label: Text('লগআউট করুন', style: GoogleFonts.hindSiliguri(color: Colors.red, fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.red.shade300),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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

  Widget _buildInfoTile(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: const Color(0xFF64748B)),
          const SizedBox(width: 14),
          Expanded(
            child: Text(label, style: GoogleFonts.hindSiliguri(fontSize: 13, color: const Color(0xFF64748B))),
          ),
          Text(value, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A))),
        ],
      ),
    );
  }
}
