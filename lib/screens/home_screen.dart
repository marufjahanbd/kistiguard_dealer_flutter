import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import 'register_device_screen.dart';

class HomeScreen extends StatefulWidget {
  final AuthService authService;
  final Function(int) onTabChange;

  const HomeScreen({super.key, required this.authService, required this.onTabChange});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _totalDevices = 0;
  int _lockedDevices = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchSummary();
  }

  Future<void> _fetchSummary() async {
    final devices = await ApiService.getDevices();
    if (mounted) {
      setState(() {
        _totalDevices = devices.length;
        _lockedDevices = devices.where((d) => d.isLocked).length;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.authService.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _fetchSummary,
          color: const Color(0xFF0D7E6D),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 512),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. TOP HEADER HERO CARD (Gradient Teal/Blue)
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF07916A), Color(0xFF0D7E6D), Color(0xFF25508B)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF0D7E6D).withOpacity(0.25),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          // Avatar / Monogram
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.18),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white38, width: 1.5),
                            ),
                            child: const Icon(Icons.shield_rounded, color: Colors.white, size: 28),
                          ),
                          const SizedBox(width: 12),
                          // Shop Details
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'স্বাগতম কিস্তিগার্ডে',
                                  style: GoogleFonts.hindSiliguri(
                                    fontSize: 11,
                                    color: Colors.teal.shade100,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        user?.shopName ?? user?.name ?? 'Dealer Hub',
                                        style: GoogleFonts.inter(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      width: 7,
                                      height: 7,
                                      decoration: const BoxDecoration(
                                        color: Colors.greenAccent,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'আইডি #${user?.id ?? 0} • অটো-লক সক্রিয়',
                                  style: GoogleFonts.hindSiliguri(
                                    fontSize: 11,
                                    color: Colors.teal.shade100,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Search & Notification Icons
                          IconButton(
                            icon: const Icon(Icons.search, color: Colors.white, size: 20),
                            onPressed: () => widget.onTabChange(1),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white.withOpacity(0.15),
                              padding: const EdgeInsets.all(8),
                            ),
                          ),
                          const SizedBox(width: 6),
                          IconButton(
                            icon: const Icon(Icons.notifications_outlined, color: Colors.white, size: 20),
                            onPressed: () {},
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white.withOpacity(0.15),
                              padding: const EdgeInsets.all(8),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 2. 3 QUICK ACTION SERVICE BUTTONS
                    Row(
                      children: [
                        // New Device
                        Expanded(
                          child: _buildQuickActionButton(
                            icon: Icons.mobile_friendly_rounded,
                            iconColor: const Color(0xFF0D7E6D),
                            bgColor: const Color(0xFFE6F4EA),
                            title: 'নতুন ডিভাইস',
                            subtitle: 'রেজিস্ট্রেশন',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => RegisterDeviceScreen(authService: widget.authService),
                                ),
                              ).then((_) => _fetchSummary());
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        // Token Balance
                        Expanded(
                          child: _buildQuickActionButton(
                            icon: Icons.monetization_on_rounded,
                            iconColor: const Color(0xFFD97706),
                            bgColor: const Color(0xFFFEF3C7),
                            title: 'টোকেন ব্যালেন্স',
                            subtitle: '${user?.tokenBalance ?? 0}টি বাকি',
                            onTap: () => widget.onTabChange(3),
                          ),
                        ),
                        const SizedBox(width: 10),
                        // EMI Calculator
                        Expanded(
                          child: _buildQuickActionButton(
                            icon: Icons.calculate_rounded,
                            iconColor: const Color(0xFF0284C7),
                            bgColor: const Color(0xFFE0F2FE),
                            title: 'EMI টুলস',
                            subtitle: 'ক্যালকুলেটর',
                            onTap: () => widget.onTabChange(2),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // 3. BUSINESS ANALYTICS CARD
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.02),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.pie_chart_rounded, size: 18, color: Color(0xFF0D7E6D)),
                                  const SizedBox(width: 6),
                                  Text(
                                    'ব্যবসায়িক তথ্য ও পরিসংখ্যান',
                                    style: GoogleFonts.hindSiliguri(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF1E293B),
                                    ),
                                  ),
                                ],
                              ),
                              TextButton.icon(
                                onPressed: _fetchSummary,
                                icon: const Icon(Icons.refresh, size: 14, color: Color(0xFF0D7E6D)),
                                label: Text(
                                  'স্ক্যান',
                                  style: GoogleFonts.hindSiliguri(fontSize: 12, color: const Color(0xFF0D7E6D)),
                                ),
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  backgroundColor: const Color(0xFFE6F4EA),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          // Stats Grid
                          Row(
                            children: [
                              Expanded(
                                child: _buildStatTile(
                                  title: 'মোট ফোন',
                                  count: '$_totalDevices',
                                  statusText: 'নথিভুক্ত ডিভাইস',
                                  icon: Icons.phone_android,
                                  color: const Color(0xFF0284C7),
                                  bgColor: const Color(0xFFF0F9FF),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _buildStatTile(
                                  title: 'বকেয়া / LOCKED',
                                  count: '$_lockedDevices',
                                  statusText: 'লককৃত ফোন',
                                  icon: Icons.lock,
                                  color: const Color(0xFFDC2626),
                                  bgColor: const Color(0xFFFEF2F2),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: _buildStatTile(
                                  title: 'আসন্ন কিস্তি',
                                  count: '0',
                                  statusText: '৩ দিনের মধ্যে',
                                  icon: Icons.schedule,
                                  color: const Color(0xFFD97706),
                                  bgColor: const Color(0xFFFFFBEB),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _buildStatTile(
                                  title: 'টোকেন স্টক',
                                  count: '${user?.tokenBalance ?? 0}',
                                  statusText: 'ব্যবহারযোগ্য ব্যালেন্স',
                                  icon: Icons.monetization_on,
                                  color: const Color(0xFF0D7E6D),
                                  bgColor: const Color(0xFFE6F4EA),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 4. ACTION CARDS (QR Hub & Quick Device List)
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => widget.onTabChange(1),
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF6366F1), Color(0xFF4F46E5)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.qr_code_scanner, color: Colors.white, size: 26),
                                  const SizedBox(height: 8),
                                  Text(
                                    'QR হাব ও অ্যাপ',
                                    style: GoogleFonts.hindSiliguri(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Text(
                                    'ক্লায়েন্ট অ্যাপ ইনস্টল',
                                    style: GoogleFonts.hindSiliguri(
                                      fontSize: 11,
                                      color: Colors.indigo.shade100,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: InkWell(
                            onTap: () => widget.onTabChange(2),
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF07916A), Color(0xFF0D7E6D)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.calculate, color: Colors.white, size: 26),
                                  const SizedBox(height: 8),
                                  Text(
                                    'EMI ক্যালকুলেটর',
                                    style: GoogleFonts.hindSiliguri(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Text(
                                    'তাৎক্ষণিক হিসাব',
                                    style: GoogleFonts.hindSiliguri(
                                      fontSize: 11,
                                      color: Colors.teal.shade100,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionButton({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.hindSiliguri(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1E293B),
              ),
            ),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.hindSiliguri(
                fontSize: 10,
                color: iconColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatTile({
    required String title,
    required String count,
    required String statusText,
    required IconData icon,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: GoogleFonts.hindSiliguri(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
              Icon(icon, size: 16, color: color),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            count,
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0F172A),
            ),
          ),
          Text(
            statusText,
            style: GoogleFonts.hindSiliguri(
              fontSize: 10,
              color: const Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }
}
