import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/device_model.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import 'register_device_screen.dart';

class DevicesScreen extends StatefulWidget {
  final AuthService authService;
  const DevicesScreen({super.key, required this.authService});

  @override
  State<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends State<DevicesScreen> {
  List<DeviceModel> _devices = [];
  bool _isLoading = true;
  String _selectedFilter = 'all'; // 'all', 'unlocked', 'locked'
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadDevices();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadDevices() async {
    setState(() => _isLoading = true);
    final list = await ApiService.getDevices(
      lockStatus: _selectedFilter == 'all' ? null : _selectedFilter,
      search: _searchController.text.trim().isEmpty ? null : _searchController.text.trim(),
    );
    if (mounted) {
      setState(() {
        _devices = list;
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleLock(DeviceModel device) async {
    final bool isLocking = !device.isLocked;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          isLocking ? 'ডিভাইস লক করতে চান?' : 'ডিভাইস আনলক করতে চান?',
          style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold),
        ),
        content: Text(
          isLocking
              ? 'লক কমান্ড পাঠানো হলে গ্রাহকের ফোন তাৎক্ষণিক Knox-style লক স্ক্রিনে চলে যাবে।'
              : 'গ্রাহকের ফোন আনলক করা হবে এবং স্বাভাবিক ব্যবহারে ফিরবে।',
          style: GoogleFonts.hindSiliguri(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('বাতিল', style: GoogleFonts.hindSiliguri()),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isLocking ? Colors.red.shade700 : const Color(0xFF0D7E6D),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              isLocking ? 'লক করুন' : 'আনলক করুন',
              style: GoogleFonts.hindSiliguri(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    if (isLocking) {
      await ApiService.lockDevice(device.id, 'কিস্তি বকেয়া থাকায় ফোন সাময়িক লক করা হয়েছে');
    } else {
      await ApiService.unlockDevice(device.id);
    }

    _loadDevices();
  }

  Future<void> _sendWarningDialog(DeviceModel device) async {
    final msgController = TextEditingController(
      text: 'সম্মানিত গ্রাহক, আপনার কিস্তি বকেয়া রয়েছে। অনুগ্রহ করে দ্রুত পরিশোধ করুন অন্যথায় ফোন লক করা হবে।',
    );

    final sent = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('সতর্কবার্তা পাঠান', style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: msgController,
          maxLines: 3,
          style: GoogleFonts.hindSiliguri(fontSize: 13),
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            hintText: 'সতর্কবার্তা লিখুন...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('বাতিল', style: GoogleFonts.hindSiliguri()),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D7E6D)),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('পাঠান', style: GoogleFonts.hindSiliguri(color: Colors.white)),
          ),
        ],
      ),
    );

    if (sent == true && msgController.text.trim().isNotEmpty) {
      final res = await ApiService.sendWarning(device.id, msgController.text.trim());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res['message'] ?? 'সতর্কবার্তা সফলভাবে পাঠানো হয়েছে'),
            backgroundColor: const Color(0xFF0D7E6D),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          'নথিভুক্ত ডিভাইস সমূহ',
          style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle, color: Color(0xFF0D7E6D)),
            tooltip: 'নতুন ডিভাইস যুক্ত করুন',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RegisterDeviceScreen(authService: widget.authService),
                ),
              ).then((_) => _loadDevices());
            },
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 512),
          child: Column(
            children: [
              // Search & Filter Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchController,
                      onSubmitted: (_) => _loadDevices(),
                      decoration: InputDecoration(
                        hintText: 'IMEI বা গ্রাহকের নাম দিয়ে খুঁজুন...',
                        hintStyle: GoogleFonts.hindSiliguri(fontSize: 13, color: const Color(0xFF94A3B8)),
                        prefixIcon: const Icon(Icons.search, size: 20, color: Color(0xFF0D7E6D)),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  _loadDevices();
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: Colors.white,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Filter Chips
                    Row(
                      children: [
                        _buildFilterChip('all', 'সকল (${_devices.length})'),
                        const SizedBox(width: 8),
                        _buildFilterChip('unlocked', 'সক্রিয়'),
                        const SizedBox(width: 8),
                        _buildFilterChip('locked', 'লককৃত'),
                      ],
                    ),
                  ],
                ),
              ),

              // Device List
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: Color(0xFF0D7E6D)),
                      )
                    : _devices.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.devices_other, size: 54, color: Colors.grey.shade300),
                                const SizedBox(height: 12),
                                Text(
                                  'কোন ডিভাইস পাওয়া যায়নি',
                                  style: GoogleFonts.hindSiliguri(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _loadDevices,
                            color: const Color(0xFF0D7E6D),
                            child: ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                              itemCount: _devices.length,
                              itemBuilder: (context, index) {
                                final d = _devices[index];
                                return _buildDeviceCard(d);
                              },
                            ),
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String value, String label) {
    final isSelected = _selectedFilter == value;
    return InkWell(
      onTap: () {
        setState(() => _selectedFilter = value);
        _loadDevices();
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0D7E6D) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF0D7E6D) : const Color(0xFFCBD5E1),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.hindSiliguri(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : const Color(0xFF334155),
          ),
        ),
      ),
    );
  }

  Widget _buildDeviceCard(DeviceModel device) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: device.isLocked ? Colors.red.shade200 : const Color(0xFFE2E8F0),
          width: device.isLocked ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Model & Lock Status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${device.brand ?? ''} ${device.model}'.trim(),
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF0F172A),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: device.isLocked ? const Color(0xFFFEF2F2) : const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: device.isLocked ? Colors.red.shade300 : Colors.green.shade300,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      device.isLocked ? Icons.lock : Icons.check_circle,
                      size: 12,
                      color: device.isLocked ? Colors.red.shade700 : Colors.green.shade700,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      device.isLocked ? 'LOCKED' : 'ACTIVE',
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: device.isLocked ? Colors.red.shade700 : Colors.green.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // IMEI & Customer
          Text(
            'IMEI: ${device.imei1}',
            style: GoogleFonts.inter(
              fontSize: 12,
              color: const Color(0xFF64748B),
              fontWeight: FontWeight.w500,
            ),
          ),
          if (device.customerName != null) ...[
            const SizedBox(height: 2),
            Text(
              'গ্রাহক: ${device.customerName} (${device.customerPhone ?? ''})',
              style: GoogleFonts.hindSiliguri(
                fontSize: 12,
                color: const Color(0xFF334155),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 10),

          // Actions
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // Warning Button
              OutlinedButton.icon(
                onPressed: () => _sendWarningDialog(device),
                icon: const Icon(Icons.warning_amber_rounded, size: 14, color: Color(0xFFD97706)),
                label: Text('সতর্কবার্তা', style: GoogleFonts.hindSiliguri(fontSize: 11, color: const Color(0xFFD97706))),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFFDE68A)),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(width: 8),

              // Lock/Unlock Button
              ElevatedButton.icon(
                onPressed: () => _toggleLock(device),
                icon: Icon(
                  device.isLocked ? Icons.lock_open : Icons.lock,
                  size: 14,
                  color: Colors.white,
                ),
                label: Text(
                  device.isLocked ? 'আনলক' : 'লক করুন',
                  style: GoogleFonts.hindSiliguri(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: device.isLocked ? const Color(0xFF0D7E6D) : const Color(0xFFDC2626),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
