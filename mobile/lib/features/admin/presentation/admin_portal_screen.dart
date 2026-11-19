import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bloodlink_mobile/core/storage/token_storage.dart';
import 'package:bloodlink_mobile/core/theme/app_colors.dart';
import 'package:bloodlink_mobile/core/theme/app_text_styles.dart';
import 'package:bloodlink_mobile/core/widgets/custom_button.dart';

class PendingBankApproval {
  final String id;
  final String bankName;
  final String facilityType;
  final String mohLicenseNumber;
  final String district;
  final String contactPhone;
  final String directorName;

  const PendingBankApproval({
    required this.id,
    required this.bankName,
    required this.facilityType,
    required this.mohLicenseNumber,
    required this.district,
    required this.contactPhone,
    required this.directorName,
  });
}

class AdminPortalScreen extends ConsumerStatefulWidget {
  const AdminPortalScreen({super.key});

  @override
  ConsumerState<AdminPortalScreen> createState() => _AdminPortalScreenState();
}

class _AdminPortalScreenState extends ConsumerState<AdminPortalScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<PendingBankApproval> _pendingApprovals = [
    const PendingBankApproval(
      id: 'f2000001-0000-0000-0000-000000000001',
      bankName: 'Asiri Central Hospital Blood Center',
      facilityType: 'Private Tertiary Hospital Blood Bank',
      mohLicenseNumber: 'PVT-HOSP-2026-081',
      district: 'Colombo',
      contactPhone: '011 452 4400',
      directorName: 'Dr. Manjula Karunaratne',
    ),
    const PendingBankApproval(
      id: 'f2000001-0000-0000-0000-000000000002',
      bankName: 'Lanka Hospitals Blood Transfusion Unit',
      facilityType: 'Private Multi-Specialty Blood Center',
      mohLicenseNumber: 'PVT-HOSP-2026-094',
      district: 'Colombo',
      contactPhone: '011 543 0000',
      directorName: 'Dr. Deepthi Perera',
    ),
    const PendingBankApproval(
      id: 'f2000001-0000-0000-0000-000000000003',
      bankName: 'Nawaloka Hospital Blood Bank',
      facilityType: 'Private Teaching Hospital Blood Bank',
      mohLicenseNumber: 'PVT-HOSP-2026-112',
      district: 'Colombo',
      contactPhone: '011 254 4444',
      directorName: 'Dr. Jayantha Dharmadasa',
    ),
  ];

  final List<Map<String, dynamic>> _fraudFlags = [
    {
      'id': 'ff-1',
      'user': 'Sunil Jayasuriya',
      'role': 'REQUESTER',
      'reason': 'High frequency requests (3 requests in 1 hour from unverified IP)',
      'status': 'REVIEW_REQUIRED',
      'severity': 'MEDIUM',
      'time': '25m ago',
    },
    {
      'id': 'ff-2',
      'user': 'Pradeep Kumara',
      'role': 'DONOR',
      'reason': 'Repeated no-show for emergency dispatch mission (Reliability drop to 0.42)',
      'status': 'WARNING_ISSUED',
      'severity': 'LOW',
      'time': '2h ago',
    },
  ];

  final List<Map<String, String>> _recentAlerts = [
    {
      'title': 'URGENT: Western Province O- Blood Reserve Deficit',
      'district': 'Colombo & Gampaha',
      'target': 'O- Negative Donors',
      'urgency': 'CRITICAL RED',
      'time': '2 hours ago',
    },
    {
      'title': 'National Platelet Drive: Seasonal Dengue Surge',
      'district': 'Islandwide',
      'target': 'A+ & Whole Blood',
      'urgency': 'HIGH AMBER',
      'time': '1 day ago',
    },
  ];

  final _broadcastController = TextEditingController();
  String _selectedDistrict = 'Islandwide (All 25 Districts)';
  String _selectedUrgency = 'CRITICAL RED ALERT';
  String _selectedTargetGroup = 'All Blood Groups';
  bool _isBroadcasting = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _broadcastController.dispose();
    super.dispose();
  }

  void _dispatchBroadcast() {
    final msg = _broadcastController.text.trim();
    if (msg.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter alert broadcast message.')),
      );
      return;
    }

    setState(() => _isBroadcasting = true);
    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) {
        setState(() {
          _isBroadcasting = false;
          _recentAlerts.insert(0, {
            'title': msg,
            'district': _selectedDistrict,
            'target': _selectedTargetGroup,
            'urgency': _selectedUrgency,
            'time': 'Just now',
          });
          _broadcastController.clear();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('National alert [$_selectedUrgency] broadcasted to $_selectedDistrict via FCM push!'),
            backgroundColor: AppColors.accentCrimson,
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.primaryNavy,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.shield_rounded, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'NBTS Central Admin Portal',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.textHeadline),
                ),
                Text(
                  'Sri Lanka National Blood Transfusion Authority',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
              ],
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.accentCrimson),
            onPressed: () => _confirmSignOut(context),
            tooltip: 'Sign Out',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primaryNavy,
          unselectedLabelColor: Colors.grey.shade600,
          indicatorColor: AppColors.primaryNavy,
          indicatorWeight: 3,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: [
            const Tab(icon: Icon(Icons.analytics_outlined), text: 'Platform KPIs'),
            Tab(
              icon: Badge(
                label: Text('${_pendingApprovals.length}'),
                child: const Icon(Icons.local_hospital_outlined),
              ),
              text: 'Hospital Approvals',
            ),
            Tab(
              icon: Badge(
                label: Text('${_fraudFlags.length}'),
                backgroundColor: Colors.amber.shade800,
                child: const Icon(Icons.gavel_outlined),
              ),
              text: 'Moderation & Fraud',
            ),
            const Tab(icon: Icon(Icons.cell_tower), text: 'Emergency Alerts'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAnalyticsTab(),
          _buildApprovalsTab(),
          _buildModerationTab(),
          _buildBroadcastTab(),
        ],
      ),
    );
  }

  // TAB 1: Analytics & Platform KPIs
  Widget _buildAnalyticsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // KPI Grid
        Row(
          children: [
            Expanded(child: _buildKpiCard('Registered Donors', '6', '+2 today', Icons.people_alt, Colors.blue)),
            const SizedBox(width: 12),
            Expanded(child: _buildKpiCard('Regional Banks', '23', '20 NBTS Active', Icons.domain, Colors.indigo)),
          ],
        ),
        const SizedBox(width: 12),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildKpiCard('Emergency Appeals', '5', '80% Fulfilled', Icons.emergency, Colors.red)),
            const SizedBox(width: 12),
            Expanded(child: _buildKpiCard('Stock Units', '83', 'Optimal Reserves', Icons.bloodtype, Colors.green)),
          ],
        ),
        const SizedBox(height: 20),

        // National Blood Reserve Status Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.pie_chart_outline, size: 20, color: AppColors.primaryNavy),
                  SizedBox(width: 8),
                  Text('National Blood Reserves by Group', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
              const Divider(height: 24),
              _buildReserveProgress('O+ Positive (Universal Emergency Target)', 38, 50, Colors.red),
              _buildReserveProgress('B+ Positive (National Hospital Mesh)', 31, 40, Colors.teal),
              _buildReserveProgress('A+ Positive (Western Province Reserves)', 24, 35, Colors.blue),
              _buildReserveProgress('O- Negative (Critical Rare Reserve)', 6, 20, Colors.amber.shade800),
              _buildReserveProgress('AB+ Positive (Optimal)', 14, 25, Colors.purple),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // System Telemetry Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.dns_outlined, size: 20, color: Colors.green),
                  SizedBox(width: 8),
                  Text('System Telemetry & Health', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
              const Divider(height: 20),
              _buildTelemetryRow('Backend Spring Boot Cluster', 'ACTIVE (Port 8080)', Colors.green),
              _buildTelemetryRow('PostgreSQL Spatial (PostGIS)', 'CONNECTED (Port 5432)', Colors.green),
              _buildTelemetryRow('FastAPI AI Ranking Microservice', 'CONNECTED (Port 8000)', Colors.green),
              _buildTelemetryRow('STOMP Real-Time Dispatch Hub', 'LISTENING /ws', Colors.green),
              _buildTelemetryRow('Sri Lanka District Mesh Coverage', '25 / 25 Operational', Colors.blue),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildKpiCard(String title, String value, String subtitle, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: TextStyle(fontSize: 13, color: Colors.grey.shade600, fontWeight: FontWeight.w600)),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(value, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.textHeadline)),
          const SizedBox(height: 4),
          Text(subtitle, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }

  Widget _buildReserveProgress(String label, int units, int maxUnits, Color color) {
    final progress = (units / maxUnits).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              Text('$units units', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey.shade100,
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTelemetryRow(String label, String status, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 13, color: Colors.grey.shade700)),
          Text(status, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  // TAB 2: Hospital Approvals
  Widget _buildApprovalsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            const Text(
              'MOH Facility Accreditation Queue',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primaryNavy.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${_pendingApprovals.length} Pending Review',
                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryNavy, fontSize: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (_pendingApprovals.isEmpty)
          Container(
            padding: const EdgeInsets.all(32),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              children: [
                const Icon(Icons.check_circle_outline, color: Colors.green, size: 48),
                const SizedBox(height: 12),
                const Text('All Facility Registrations Verified', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text('No pending hospital accreditation requests in queue.', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
              ],
            ),
          )
        else
          ..._pendingApprovals.map((b) => _buildHospitalCard(b)),
      ],
    );
  }

  Widget _buildHospitalCard(PendingBankApproval bank) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.local_hospital, color: Colors.blue, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(bank.bankName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    Text('MOH License: ${bank.mohLicenseNumber}', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(8)),
                child: Text('PENDING', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.amber.shade900)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text('Facility Type: ${bank.facilityType}', style: TextStyle(fontSize: 13, color: Colors.grey.shade700)),
          Text('Medical Director: ${bank.directorName}', style: TextStyle(fontSize: 13, color: Colors.grey.shade700)),
          Text('District: ${bank.district}  •  Contact: ${bank.contactPhone}', style: TextStyle(fontSize: 13, color: Colors.grey.shade700)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  text: 'Reject',
                  variant: ButtonVariant.dangerOutline,
                  onPressed: () {
                    setState(() => _pendingApprovals.removeWhere((b) => b.id == bank.id));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${bank.bankName} registration rejected.')),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CustomButton(
                  text: 'Approve & Activate',
                  variant: ButtonVariant.success,
                  onPressed: () {
                    setState(() => _pendingApprovals.removeWhere((b) => b.id == bank.id));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${bank.bankName} approved and accredited in NBTS mesh!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // TAB 3: Moderation & Fraud Defense
  Widget _buildModerationTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Active Fraud & Safety Flags', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text('Automated system flags based on no-shows, duplicate entries, and geo-spoofing.', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
        const SizedBox(height: 14),
        ..._fraudFlags.map((f) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${f['user']} (${f['role']})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        Text('Flagged: ${f['time']}', style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(8)),
                    child: Text(f['status'] as String, style: const TextStyle(color: Colors.red, fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(f['reason'] as String, style: TextStyle(fontSize: 13, color: Colors.grey.shade800)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () {
                      setState(() => _fraudFlags.removeWhere((item) => item['id'] == f['id']));
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Flag dismissed.')));
                    },
                    child: const Text('Dismiss'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentCrimson),
                    onPressed: () {
                      setState(() => _fraudFlags.removeWhere((item) => item['id'] == f['id']));
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('User ${f['user']} suspended.')));
                    },
                    child: const Text('Suspend Account', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ],
          ),
        )),
      ],
    );
  }

  // TAB 4: National Emergency Alerts Broadcast
  Widget _buildBroadcastTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.cell_tower, color: AppColors.accentCrimson, size: 22),
                  SizedBox(width: 8),
                  Text('Broadcast National Emergency Alert', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 6),
              Text('Dispatches instant high-priority push notifications and in-app banners.', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
              const Divider(height: 24),

              // Urgency Level
              const Text('Urgency Classification', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                value: _selectedUrgency,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                items: const [
                  DropdownMenuItem(value: 'CRITICAL RED ALERT', child: Text('🔴 CRITICAL RED ALERT (Emergency Transfusion)')),
                  DropdownMenuItem(value: 'HIGH AMBER ALERT', child: Text('🟠 HIGH AMBER ALERT (Seasonal Surge / Platelets)')),
                  DropdownMenuItem(value: 'PREVENTATIVE ADVISORY', child: Text('🔵 PREVENTATIVE ADVISORY (Mobile Drive Scheduled)')),
                ],
                onChanged: (v) => setState(() => _selectedUrgency = v!),
              ),
              const SizedBox(height: 12),

              // Target District
              const Text('Target Province / District', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                value: _selectedDistrict,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                items: const [
                  DropdownMenuItem(value: 'Islandwide (All 25 Districts)', child: Text('Islandwide (All 25 Districts)')),
                  DropdownMenuItem(value: 'Colombo District', child: Text('Colombo District')),
                  DropdownMenuItem(value: 'Gampaha District', child: Text('Gampaha District')),
                  DropdownMenuItem(value: 'Kandy District', child: Text('Kandy District')),
                  DropdownMenuItem(value: 'Galle District', child: Text('Galle District')),
                  DropdownMenuItem(value: 'Jaffna District', child: Text('Jaffna District')),
                ],
                onChanged: (v) => setState(() => _selectedDistrict = v!),
              ),
              const SizedBox(height: 12),

              // Announcement message
              const Text('Broadcast Announcement Text', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              TextField(
                controller: _broadcastController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Enter clinical emergency message to broadcast...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentCrimson,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: _isBroadcasting ? null : _dispatchBroadcast,
                  icon: _isBroadcasting
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.send_rounded, color: Colors.white),
                  label: Text(
                    _isBroadcasting ? 'Broadcasting Push...' : 'Broadcast Regional Alert',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Recent Broadcast History
        const Text('Recent Broadcast History', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        ..._recentAlerts.map((a) => Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: a['urgency']!.contains('RED') ? Colors.red.shade50 : Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      a['urgency']!,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: a['urgency']!.contains('RED') ? Colors.red.shade800 : Colors.amber.shade900,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(a['time']!, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                ],
              ),
              const SizedBox(height: 6),
              Text(a['title']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 4),
              Text('Target: ${a['target']}  •  Area: ${a['district']}', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
            ],
          ),
        )),
      ],
    );
  }

  void _confirmSignOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Admin Sign Out'),
        content: const Text('Do you want to log out of the Central Administration Portal?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              final storage = TokenStorage();
              await storage.clearAll();
              if (context.mounted) {
                context.go('/sign-in');
              }
            },
            child: const Text('Sign Out', style: TextStyle(color: AppColors.accentCrimson)),
          ),
        ],
      ),
    );
  }
}
