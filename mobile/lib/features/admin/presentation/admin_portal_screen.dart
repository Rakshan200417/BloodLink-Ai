import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bloodlink_mobile/core/storage/token_storage.dart';
import 'package:bloodlink_mobile/core/theme/app_colors.dart';
import 'package:bloodlink_mobile/core/widgets/bloodlink_logo.dart';
import 'package:bloodlink_mobile/core/widgets/custom_button.dart';
import 'package:bloodlink_mobile/core/utils/phone_launcher.dart';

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

class _AdminPortalScreenState extends ConsumerState<AdminPortalScreen> {
  int _currentSectionIndex = 0;
  String _userRoleFilter = 'ALL';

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

  final List<Map<String, dynamic>> _users = [
    {
      'id': 'u-0',
      'name': 'NBTS Central Admin',
      'email': 'admin@bloodlink.lk',
      'phone': '011 269 1111',
      'role': 'ADMIN',
      'blood': 'O-',
      'district': 'Colombo',
      'status': 'ACTIVE',
      'score': '1.00',
    },
    {
      'id': 'u-1',
      'name': 'Kukarakshan',
      'email': 'kukarakshan2004@gmail.com',
      'phone': '0756027337',
      'role': 'DONOR',
      'blood': 'O+',
      'district': 'Colombo',
      'status': 'ACTIVE',
      'score': '0.95',
    },
    {
      'id': 'u-2',
      'name': 'Kukarakshan Requester',
      'email': 'kukarakshankukku@gmail.com',
      'phone': '0703583684',
      'role': 'REQUESTER',
      'blood': 'O+',
      'district': 'Colombo',
      'status': 'ACTIVE',
      'score': '1.00',
    },
    {
      'id': 'u-3',
      'name': 'National Blood Center (NBC)',
      'email': 'nbc@nbts.health.gov.lk',
      'phone': '011 269 1111',
      'role': 'HOSPITAL',
      'blood': 'ALL',
      'district': 'Colombo',
      'status': 'ACTIVE',
      'score': 'MOH-001',
    },
    {
      'id': 'u-4',
      'name': 'NHSL Blood Bank',
      'email': 'nhsl@nbts.health.gov.lk',
      'phone': '011 269 1111',
      'role': 'HOSPITAL',
      'blood': 'ALL',
      'district': 'Colombo',
      'status': 'ACTIVE',
      'score': 'MOH-002',
    },
    {
      'id': 'u-5',
      'name': 'Kasun Jayawardena',
      'email': 'kasun.j@gmail.com',
      'phone': '0771234567',
      'role': 'DONOR',
      'blood': 'A+',
      'district': 'Gampaha',
      'status': 'ACTIVE',
      'score': '0.88',
    },
    {
      'id': 'u-6',
      'name': 'Nadeesha Perera',
      'email': 'nadeesha.p@gmail.com',
      'phone': '0719876543',
      'role': 'DONOR',
      'blood': 'B+',
      'district': 'Kandy',
      'status': 'ACTIVE',
      'score': '0.92',
    },
    {
      'id': 'u-7',
      'name': 'Sunil Jayasuriya',
      'email': 'sunil.j@gmail.com',
      'phone': '0723456789',
      'role': 'REQUESTER',
      'blood': 'AB+',
      'district': 'Colombo',
      'status': 'SUSPENDED',
      'score': '0.40',
    },
  ];

  final List<Map<String, dynamic>> _bloodRequests = [
    {
      'id': 'req-1',
      'patient': 'Saman Kumara',
      'hospital': 'National Hospital of Sri Lanka (NHSL)',
      'blood': 'O+',
      'component': 'WHOLE_BLOOD',
      'units': 1,
      'urgency': 'CRITICAL',
      'status': 'DONOR_ACCEPTED',
      'donor': 'Kukarakshan',
      'donorPhone': '0756027337',
      'eta': '30 mins',
      'time': '15 mins ago',
    },
    {
      'id': 'req-2',
      'patient': 'Rakshan',
      'hospital': 'Colombo General Hospital (GV)',
      'blood': 'O+',
      'component': 'WHOLE_BLOOD',
      'units': 1,
      'urgency': 'URGENT',
      'status': 'DONOR_ACCEPTED',
      'donor': 'Kukarakshan',
      'donorPhone': '0756027337',
      'eta': '45 mins',
      'time': '1 hour ago',
    },
    {
      'id': 'req-3',
      'patient': 'Nimal Perera',
      'hospital': 'Lady Ridgeway Hospital for Children',
      'blood': 'A+',
      'component': 'RED_CELLS',
      'units': 2,
      'urgency': 'URGENT',
      'status': 'MATCHING',
      'donor': 'AI Scanning 3 Donors',
      'donorPhone': 'Pending',
      'eta': 'Scanning',
      'time': '2 hours ago',
    },
    {
      'id': 'req-4',
      'patient': 'Dilani Silva',
      'hospital': 'Colombo South Teaching Hospital',
      'blood': 'B+',
      'component': 'PLATELETS',
      'units': 1,
      'urgency': 'NORMAL',
      'status': 'FULFILLED',
      'donor': 'Nadeesha Perera',
      'donorPhone': '0719876543',
      'eta': 'Delivered',
      'time': '5 hours ago',
    },
  ];

  final List<Map<String, dynamic>> _facilities = [
    {
      'name': 'National Blood Center (NBC)',
      'city': 'Colombo 05 (Narahenpita)',
      'phone': '011 269 1111',
      'type': 'Apex Central Transfusion Center',
      'stock': 83,
      'status': 'OPERATIONAL',
      'license': 'MOH-NBTS-APEX-01',
    },
    {
      'name': 'National Hospital of Sri Lanka (NHSL)',
      'city': 'Colombo 08',
      'phone': '011 269 1111',
      'type': 'National Referral Blood Bank',
      'stock': 42,
      'status': 'OPERATIONAL',
      'license': 'MOH-HOSP-COL-001',
    },
    {
      'name': 'Lady Ridgeway Hospital for Children',
      'city': 'Colombo 08',
      'phone': '011 269 3711',
      'type': 'Pediatric Specialized Blood Bank',
      'stock': 28,
      'status': 'OPERATIONAL',
      'license': 'MOH-HOSP-COL-004',
    },
    {
      'name': 'Colombo South Teaching Hospital',
      'city': 'Kalubowila',
      'phone': '011 276 3064',
      'type': 'Teaching Hospital Blood Unit',
      'stock': 34,
      'status': 'OPERATIONAL',
      'license': 'MOH-HOSP-WES-012',
    },
    {
      'name': 'Teaching Hospital Kandy',
      'city': 'Kandy',
      'phone': '081 222 2261',
      'type': 'Central Province Regional Hub',
      'stock': 39,
      'status': 'OPERATIONAL',
      'license': 'MOH-HOSP-CEN-003',
    },
    {
      'name': 'Teaching Hospital Karapitiya',
      'city': 'Galle',
      'phone': '091 223 2176',
      'type': 'Southern Province Regional Hub',
      'stock': 25,
      'status': 'OPERATIONAL',
      'license': 'MOH-HOSP-SOU-007',
    },
  ];

  final List<Map<String, dynamic>> _fraudFlags = [
    {
      'id': 'ff-1',
      'user': 'Sunil Jayasuriya',
      'role': 'REQUESTER',
      'reason':
          'High frequency requests (3 requests in 1 hour from unverified IP)',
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

  final List<String> _sectionTitles = [
    'Platform Analytics & KPIs',
    'User Management',
    'Blood Requests & Accepted Donations',
    'Blood Bank & Hospital Network',
    'MOH Accreditation Queue',
    'Moderation & Safety Flags',
    'National Emergency Broadcasts',
    'System Telemetry & Status',
  ];

  @override
  void dispose() {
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
            content: Text(
              'National alert [$_selectedUrgency] broadcasted to $_selectedDistrict via FCM push & SMS!',
            ),
            backgroundColor: AppColors.accentCrimson,
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      endDrawer: _buildNavigationDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        titleSpacing: 16,
        title: Row(
          children: [
            const BloodLinkLogo(size: 38),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'BloodLink AI',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.3,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'ADMIN',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 9,
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  'Admin Dashboard • ${_sectionTitles[_currentSectionIndex]}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Builder(
            builder: (ctx) => IconButton(
              icon: const Icon(
                Icons.menu_rounded,
                color: Color(0xFF0F172A),
                size: 28,
              ),
              onPressed: () => Scaffold.of(ctx).openEndDrawer(),
              tooltip: 'Open Navigation Sidebar',
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _buildCurrentSection(),
    );
  }

  Widget _buildNavigationDrawer() {
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          // Drawer Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 48, 20, 20),
            decoration: const BoxDecoration(color: Color(0xFF0F172A)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const BloodLinkLogo(size: 44),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'BloodLink AI',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.3,
                          ),
                        ),
                        Text(
                          'Central Administration Portal',
                          style: TextStyle(
                            color: Colors.grey.shade400,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFF10B981),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Root Superuser: admin@bloodlink.lk',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Drawer Navigation Items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _buildDrawerItem(
                  index: 0,
                  icon: Icons.analytics_outlined,
                  activeIcon: Icons.analytics,
                  title: 'Platform Analytics & KPIs',
                ),
                _buildDrawerItem(
                  index: 1,
                  icon: Icons.people_outline_rounded,
                  activeIcon: Icons.people_rounded,
                  title: 'User Management',
                  badgeText: '${_users.length}',
                ),
                _buildDrawerItem(
                  index: 2,
                  icon: Icons.bloodtype_outlined,
                  activeIcon: Icons.bloodtype,
                  title: 'Requests & Accepted Donations',
                  badgeText: '${_bloodRequests.length}',
                  badgeColor: AppColors.accentCrimson,
                ),
                _buildDrawerItem(
                  index: 3,
                  icon: Icons.domain_outlined,
                  activeIcon: Icons.domain_rounded,
                  title: 'Blood Bank & Hospital Network',
                  badgeText: '${_facilities.length}',
                ),
                _buildDrawerItem(
                  index: 4,
                  icon: Icons.local_hospital_outlined,
                  activeIcon: Icons.local_hospital_rounded,
                  title: 'MOH Accreditation Queue',
                  badgeText: '${_pendingApprovals.length}',
                  badgeColor: Colors.amber.shade800,
                ),
                _buildDrawerItem(
                  index: 5,
                  icon: Icons.gavel_outlined,
                  activeIcon: Icons.gavel_rounded,
                  title: 'Moderation & Safety Flags',
                  badgeText: '${_fraudFlags.length}',
                  badgeColor: Colors.orange.shade800,
                ),
                _buildDrawerItem(
                  index: 6,
                  icon: Icons.cell_tower_rounded,
                  activeIcon: Icons.cell_tower,
                  title: 'Emergency Alert Broadcasts',
                ),
                _buildDrawerItem(
                  index: 7,
                  icon: Icons.dns_outlined,
                  activeIcon: Icons.dns_rounded,
                  title: 'System Telemetry & Status',
                ),
              ],
            ),
          ),

          // Footer
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.verified_user_rounded,
                  color: Color(0xFF10B981),
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  'Sri Lanka NBTS Mesh 2026',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => _confirmSignOut(context),
                  child: const Text(
                    'Sign Out',
                    style: TextStyle(
                      color: AppColors.accentCrimson,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String title,
    String? badgeText,
    Color? badgeColor,
  }) {
    final isSelected = _currentSectionIndex == index;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFFF1F5F9) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        dense: true,
        leading: Icon(
          isSelected ? activeIcon : icon,
          color: isSelected ? AppColors.primaryNavy : const Color(0xFF64748B),
          size: 22,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
            color: isSelected
                ? const Color(0xFF0F172A)
                : const Color(0xFF334155),
            fontSize: 13.5,
          ),
        ),
        trailing: badgeText != null
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: (badgeColor ?? AppColors.primaryNavy).withValues(
                    alpha: 0.12,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    color: badgeColor ?? AppColors.primaryNavy,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              )
            : null,
        onTap: () {
          setState(() => _currentSectionIndex = index);
          Navigator.of(context).pop(); // close drawer
        },
      ),
    );
  }

  Widget _buildCurrentSection() {
    switch (_currentSectionIndex) {
      case 0:
        return _buildAnalyticsSection();
      case 1:
        return _buildUserManagementSection();
      case 2:
        return _buildBloodRequestsSection();
      case 3:
        return _buildFacilitiesSection();
      case 4:
        return _buildApprovalsSection();
      case 5:
        return _buildModerationSection();
      case 6:
        return _buildBroadcastSection();
      case 7:
        return _buildTelemetrySection();
      default:
        return _buildAnalyticsSection();
    }
  }

  // ===================== SECTION 0: ANALYTICS & KPIS =====================
  Widget _buildAnalyticsSection() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Quick Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'National Transfusion Overview',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFDCFCE7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.fiber_manual_record,
                    color: Color(0xFF16A34A),
                    size: 10,
                  ),
                  SizedBox(width: 4),
                  Text(
                    'Active Mesh Live',
                    style: TextStyle(
                      color: Color(0xFF16A34A),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // KPI Grid
        Row(
          children: [
            Expanded(
              child: _buildKpiCard(
                'Registered Donors',
                '6',
                '+2 today',
                Icons.people_alt,
                Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildKpiCard(
                'Regional Banks',
                '23',
                '20 NBTS Active',
                Icons.domain,
                Colors.indigo,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildKpiCard(
                'Emergency Appeals',
                '5',
                '80% Fulfilled',
                Icons.emergency,
                Colors.red,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildKpiCard(
                'Total Stock Units',
                '83',
                'Optimal Reserves',
                Icons.bloodtype,
                Colors.green,
              ),
            ),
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
                  Icon(
                    Icons.pie_chart_outline,
                    size: 20,
                    color: AppColors.primaryNavy,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'National Blood Reserves by Group',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const Divider(height: 24),
              _buildReserveProgress(
                'O+ Positive (Universal Emergency Target)',
                38,
                50,
                Colors.red,
              ),
              _buildReserveProgress(
                'B+ Positive (National Hospital Mesh)',
                31,
                40,
                Colors.teal,
              ),
              _buildReserveProgress(
                'A+ Positive (Western Province Reserves)',
                24,
                35,
                Colors.blue,
              ),
              _buildReserveProgress(
                'O- Negative (Critical Rare Reserve)',
                6,
                20,
                Colors.amber.shade800,
              ),
              _buildReserveProgress(
                'AB+ Positive (Optimal)',
                14,
                25,
                Colors.purple,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Quick Navigation Shortcuts
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Admin Quick Controls',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => setState(() => _currentSectionIndex = 1),
                      icon: const Icon(Icons.people_outline, size: 18),
                      label: const Text('Manage Users'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => setState(() => _currentSectionIndex = 2),
                      icon: const Icon(Icons.bloodtype_outlined, size: 18),
                      label: const Text('View Requests'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => setState(() => _currentSectionIndex = 6),
                      icon: const Icon(
                        Icons.cell_tower,
                        size: 18,
                        color: Colors.red,
                      ),
                      label: const Text(
                        'Send Alert',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => setState(() => _currentSectionIndex = 4),
                      icon: const Icon(
                        Icons.approval,
                        size: 18,
                        color: Colors.indigo,
                      ),
                      label: const Text(
                        'Approvals (3)',
                        style: TextStyle(color: Colors.indigo),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildKpiCard(
    String title,
    String value,
    String subtitle,
    IconData icon,
    Color color,
  ) {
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
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w600,
                ),
              ),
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
          Text(
            value,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: AppColors.textHeadline,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReserveProgress(
    String label,
    int units,
    int maxUnits,
    Color color,
  ) {
    final progress = (units / maxUnits).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '$units units',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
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

  void _showEditUserModal(Map<String, dynamic> user) {
    final nameController = TextEditingController(text: user['name']?.toString() ?? '');
    final emailController = TextEditingController(text: user['email']?.toString() ?? '');
    final phoneController = TextEditingController(text: user['phone']?.toString() ?? '');
    String selectedRole = user['role']?.toString() ?? 'DONOR';
    String selectedBlood = user['blood']?.toString() ?? 'O+';
    String selectedDistrict = user['district']?.toString() ?? 'Colombo';
    String selectedStatus = user['status']?.toString() ?? 'ACTIVE';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 24,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0D74B8).withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.edit_note_rounded, color: Color(0xFF0D74B8), size: 22),
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            'Edit User Profile',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 20),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: 'Full Name',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: const Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: emailController,
                    decoration: InputDecoration(
                      labelText: 'Email Address',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: const Icon(Icons.email_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: phoneController,
                    decoration: InputDecoration(
                      labelText: 'Contact Phone',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: const Icon(Icons.phone_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: selectedRole,
                          decoration: InputDecoration(
                            labelText: 'Role',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'DONOR', child: Text('Donor')),
                            DropdownMenuItem(value: 'REQUESTER', child: Text('Requester')),
                            DropdownMenuItem(value: 'HOSPITAL', child: Text('Hospital Bank')),
                            DropdownMenuItem(value: 'ADMIN', child: Text('Administrator')),
                          ],
                          onChanged: (val) {
                            if (val != null) setModalState(() => selectedRole = val);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-', 'ALL'].contains(selectedBlood) ? selectedBlood : 'O+',
                          decoration: InputDecoration(
                            labelText: 'Blood',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'A+', child: Text('A+')),
                            DropdownMenuItem(value: 'A-', child: Text('A-')),
                            DropdownMenuItem(value: 'B+', child: Text('B+')),
                            DropdownMenuItem(value: 'B-', child: Text('B-')),
                            DropdownMenuItem(value: 'AB+', child: Text('AB+')),
                            DropdownMenuItem(value: 'AB-', child: Text('AB-')),
                            DropdownMenuItem(value: 'O+', child: Text('O+')),
                            DropdownMenuItem(value: 'O-', child: Text('O-')),
                            DropdownMenuItem(value: 'ALL', child: Text('ALL')),
                          ],
                          onChanged: (val) {
                            if (val != null) setModalState(() => selectedBlood = val);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: ['Colombo', 'Gampaha', 'Kalutara', 'Kandy', 'Galle', 'Matara', 'Jaffna'].contains(selectedDistrict) ? selectedDistrict : 'Colombo',
                          decoration: InputDecoration(
                            labelText: 'District',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'Colombo', child: Text('Colombo')),
                            DropdownMenuItem(value: 'Gampaha', child: Text('Gampaha')),
                            DropdownMenuItem(value: 'Kalutara', child: Text('Kalutara')),
                            DropdownMenuItem(value: 'Kandy', child: Text('Kandy')),
                            DropdownMenuItem(value: 'Galle', child: Text('Galle')),
                            DropdownMenuItem(value: 'Matara', child: Text('Matara')),
                            DropdownMenuItem(value: 'Jaffna', child: Text('Jaffna')),
                          ],
                          onChanged: (val) {
                            if (val != null) setModalState(() => selectedDistrict = val);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: selectedStatus,
                          decoration: InputDecoration(
                            labelText: 'Status',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'ACTIVE', child: Text('ACTIVE')),
                            DropdownMenuItem(value: 'SUSPENDED', child: Text('SUSPENDED')),
                            DropdownMenuItem(value: 'PENDING', child: Text('PENDING')),
                          ],
                          onChanged: (val) {
                            if (val != null) setModalState(() => selectedStatus = val);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0D74B8),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.check_circle_outline, size: 20),
                      label: const Text('Save User Changes', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      onPressed: () {
                        setState(() {
                          user['name'] = nameController.text.trim();
                          user['email'] = emailController.text.trim();
                          user['phone'] = phoneController.text.trim();
                          user['role'] = selectedRole;
                          user['blood'] = selectedBlood;
                          user['district'] = selectedDistrict;
                          user['status'] = selectedStatus;
                        });
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('User ${user['name']} updated successfully!'),
                            backgroundColor: Colors.green.shade700,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ===================== SECTION 1: USER MANAGEMENT =====================
  Widget _buildUserManagementSection() {
    final filteredUsers = _users.where((u) {
      if (_userRoleFilter == 'ALL') return true;
      return u['role'] == _userRoleFilter;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Role Filter Bar
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildRoleFilterChip('All Users (${_users.length})', 'ALL'),
                _buildRoleFilterChip('Admins', 'ADMIN'),
                _buildRoleFilterChip('Donors', 'DONOR'),
                _buildRoleFilterChip('Requesters', 'REQUESTER'),
                _buildRoleFilterChip('Hospital Blood Banks', 'HOSPITAL'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        if (filteredUsers.isEmpty)
          Container(
            padding: const EdgeInsets.all(32),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Text(
              'No users registered under $_userRoleFilter',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
          )
        else
          ...filteredUsers.map((user) => _buildUserCard(user)),
      ],
    );
  }

  Widget _buildUserCard(Map<String, dynamic> user) {
    final isActive = user['status'] == 'ACTIVE';
    final name = user['name']?.toString() ?? 'User';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';
    final role = user['role']?.toString() ?? 'DONOR';
    final email = user['email']?.toString() ?? '';
    final phone = user['phone']?.toString() ?? '0756027337';
    final blood = user['blood']?.toString() ?? 'O+';
    final district = user['district']?.toString() ?? 'Colombo';

    return Container(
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
              CircleAvatar(
                radius: 20,
                backgroundColor: _getRoleColor(role).withValues(alpha: 0.12),
                child: Text(
                  initial,
                  style: TextStyle(
                    color: _getRoleColor(role),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      email,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: isActive
                      ? Colors.green.shade50
                      : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  user['status']?.toString() ?? 'ACTIVE',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isActive
                        ? Colors.green.shade800
                        : Colors.red.shade800,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Role: $role',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                'Blood Group: $blood',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.accentCrimson,
                ),
              ),
              Text(
                'District: $district',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.end,
            children: [
              TextButton.icon(
                onPressed: () {
                  PhoneLauncher.makeCall(phone);
                },
                icon: const Icon(Icons.call, size: 14),
                label: Text(
                  phone,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D74B8),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                  minimumSize: const Size(64, 32),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () => _showEditUserModal(user),
                icon: const Icon(Icons.edit, size: 13),
                label: const Text('Edit', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: isActive
                      ? Colors.red
                      : Colors.green,
                  side: BorderSide(
                    color: isActive
                        ? Colors.red.shade300
                        : Colors.green.shade300,
                  ),
                ),
                onPressed: () {
                  setState(() {
                    user['status'] = isActive
                        ? 'SUSPENDED'
                        : 'ACTIVE';
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'User $name status updated to ${user['status']}',
                      ),
                      backgroundColor: isActive
                          ? Colors.red
                          : Colors.green,
                    ),
                  );
                },
                child: Text(
                  isActive ? 'Suspend' : 'Activate',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRoleFilterChip(String label, String role) {
    final isSelected = _userRoleFilter == role;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => setState(() => _userRoleFilter = role),
        selectedColor: AppColors.primaryNavy.withValues(alpha: 0.12),
        checkmarkColor: AppColors.primaryNavy,
        labelStyle: TextStyle(
          color: isSelected ? AppColors.primaryNavy : Colors.grey.shade700,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          fontSize: 12,
        ),
      ),
    );
  }

  Color _getRoleColor(String role) {
    if (role == 'ADMIN') return const Color(0xFF0F172A);
    if (role == 'DONOR') return Colors.blue;
    if (role == 'REQUESTER') return Colors.red;
    if (role == 'HOSPITAL') return Colors.indigo;
    return Colors.purple;
  }

  // ===================== SECTION 2: REQUESTS & ACCEPTED DONATIONS =====================
  Widget _buildBloodRequestsSection() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            const Text(
              'National Blood Requests & Dispatches',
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
                '${_bloodRequests.length} Total Appeals',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryNavy,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ..._bloodRequests.map((req) {
          final isAccepted = req['status'] == 'DONOR_ACCEPTED';
          final isFulfilled = req['status'] == 'FULFILLED';

          return Container(
            margin: const EdgeInsets.only(bottom: 14),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: AppColors.accentCrimson.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          req['blood'],
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.accentCrimson,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: req['urgency'] == 'CRITICAL'
                                      ? Colors.red.shade50
                                      : Colors.amber.shade50,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  req['urgency'],
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: req['urgency'] == 'CRITICAL'
                                        ? Colors.red.shade800
                                        : Colors.amber.shade900,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: isFulfilled
                                      ? Colors.green.shade50
                                      : (isAccepted
                                            ? Colors.blue.shade50
                                            : Colors.orange.shade50),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  req['status'],
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: isFulfilled
                                        ? Colors.green.shade800
                                        : (isAccepted
                                              ? Colors.blue.shade800
                                              : Colors.orange.shade900),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Patient: ${req['patient']}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            req['hospital'],
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 20),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.volunteer_activism,
                        size: 16,
                        color: Color(0xFF0F172A),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Matched Donor: ${req['donor']} (${req['donorPhone']})',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        'ETA: ${req['eta']}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  alignment: WrapAlignment.end,
                  children: [
                    if (!isFulfilled)
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF16A34A),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                        ),
                        onPressed: () {
                          setState(() {
                            req['status'] = 'FULFILLED';
                            req['eta'] = 'Delivered';
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Request for ${req['patient']} marked as FULFILLED!',
                              ),
                              backgroundColor: Colors.green,
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.check_circle_outline,
                          size: 16,
                          color: Colors.white,
                        ),
                        label: const Text(
                          'Mark Transfusion Done',
                          style: TextStyle(fontSize: 12, color: Colors.white),
                        ),
                      ),
                    OutlinedButton(
                      onPressed: () {
                        PhoneLauncher.makeCall(
                          req['donorPhone'] != 'Pending'
                              ? req['donorPhone']
                              : '1990',
                        );
                      },
                      child: const Text(
                        'Call Coordinator / Donor',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  // ===================== SECTION 3: BLOOD BANKS & HOSPITALS =====================
  Widget _buildFacilitiesSection() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            const Text(
              'National Blood Bank & Hospital Network',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${_facilities.length} Verified Facilities',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade800,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ..._facilities.map(
          (fac) => Container(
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
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.indigo.shade50,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.domain,
                        color: Colors.indigo,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            fac['name'],
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            '${fac['city']} • ${fac['type']}',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${fac['stock']} Units',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'License: ${fac['license']}',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => PhoneLauncher.makeCall(fac['phone']),
                      icon: const Icon(Icons.call, size: 14),
                      label: Text(
                        fac['phone'],
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ===================== SECTION 4: HOSPITAL APPROVALS =====================
  Widget _buildApprovalsSection() {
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
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryNavy,
                  fontSize: 12,
                ),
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
                const Icon(
                  Icons.check_circle_outline,
                  color: Colors.green,
                  size: 48,
                ),
                const SizedBox(height: 12),
                const Text(
                  'All Facility Registrations Verified',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  'No pending hospital accreditation requests in queue.',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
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
                child: const Icon(
                  Icons.local_hospital,
                  color: Colors.blue,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bank.bankName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'MOH License: ${bank.mohLicenseNumber}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'PENDING',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.amber.shade900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Facility Type: ${bank.facilityType}',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
          ),
          Text(
            'Medical Director: ${bank.directorName}',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
          ),
          Text(
            'District: ${bank.district}  •  Contact: ${bank.contactPhone}',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  text: 'Reject',
                  variant: ButtonVariant.dangerOutline,
                  onPressed: () {
                    setState(
                      () =>
                          _pendingApprovals.removeWhere((b) => b.id == bank.id),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${bank.bankName} registration rejected.',
                        ),
                      ),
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
                    setState(
                      () =>
                          _pendingApprovals.removeWhere((b) => b.id == bank.id),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${bank.bankName} approved and accredited in NBTS mesh!',
                        ),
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

  // ===================== SECTION 5: MODERATION & FRAUD =====================
  Widget _buildModerationSection() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Active Fraud & Safety Flags',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          'Automated system flags based on no-shows, duplicate entries, and geo-spoofing.',
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 14),
        ..._fraudFlags.map(
          (f) => Container(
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
                      child: const Icon(
                        Icons.warning_amber_rounded,
                        color: Colors.red,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${f['user']} (${f['role']})',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            'Flagged: ${f['time']}',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        f['status'] as String,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  f['reason'] as String,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade800),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () {
                        setState(
                          () => _fraudFlags.removeWhere(
                            (item) => item['id'] == f['id'],
                          ),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Flag dismissed.')),
                        );
                      },
                      child: const Text('Dismiss'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accentCrimson,
                      ),
                      onPressed: () {
                        setState(
                          () => _fraudFlags.removeWhere(
                            (item) => item['id'] == f['id'],
                          ),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('User ${f['user']} suspended.'),
                          ),
                        );
                      },
                      child: const Text(
                        'Suspend Account',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ===================== SECTION 6: EMERGENCY BROADCASTS =====================
  Widget _buildBroadcastSection() {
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
                  Icon(
                    Icons.cell_tower,
                    color: AppColors.accentCrimson,
                    size: 22,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Broadcast National Emergency Alert',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Dispatches instant high-priority push notifications and in-app banners.',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
              const Divider(height: 24),

              // Urgency Level
              const Text(
                'Urgency Classification',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                value: _selectedUrgency,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'CRITICAL RED ALERT',
                    child: Text(
                      '🔴 CRITICAL RED ALERT (Emergency Transfusion)',
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'HIGH AMBER ALERT',
                    child: Text(
                      '🟠 HIGH AMBER ALERT (Seasonal Surge / Platelets)',
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'PREVENTATIVE ADVISORY',
                    child: Text(
                      '🔵 PREVENTATIVE ADVISORY (Mobile Drive Scheduled)',
                    ),
                  ),
                ],
                onChanged: (v) => setState(() => _selectedUrgency = v!),
              ),
              const SizedBox(height: 12),

              // Target District
              const Text(
                'Target Province / District',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                value: _selectedDistrict,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Islandwide (All 25 Districts)',
                    child: Text('Islandwide (All 25 Districts)'),
                  ),
                  DropdownMenuItem(
                    value: 'Colombo District',
                    child: Text('Colombo District'),
                  ),
                  DropdownMenuItem(
                    value: 'Gampaha District',
                    child: Text('Gampaha District'),
                  ),
                  DropdownMenuItem(
                    value: 'Kandy District',
                    child: Text('Kandy District'),
                  ),
                  DropdownMenuItem(
                    value: 'Galle District',
                    child: Text('Galle District'),
                  ),
                  DropdownMenuItem(
                    value: 'Jaffna District',
                    child: Text('Jaffna District'),
                  ),
                ],
                onChanged: (v) => setState(() => _selectedDistrict = v!),
              ),
              const SizedBox(height: 12),

              // Announcement message
              const Text(
                'Broadcast Announcement Text',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _broadcastController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Enter clinical emergency message to broadcast...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentCrimson,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: _isBroadcasting ? null : _dispatchBroadcast,
                  icon: _isBroadcasting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.send_rounded, color: Colors.white),
                  label: Text(
                    _isBroadcasting
                        ? 'Broadcasting Push...'
                        : 'Broadcast Regional Alert',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Recent Broadcast History
        const Text(
          'Recent Broadcast History',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        ..._recentAlerts.map(
          (a) => Container(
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
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: a['urgency']!.contains('RED')
                            ? Colors.red.shade50
                            : Colors.amber.shade50,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        a['urgency']!,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: a['urgency']!.contains('RED')
                              ? Colors.red.shade800
                              : Colors.amber.shade900,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      a['time']!,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  a['title']!,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Target: ${a['target']}  •  Area: ${a['district']}',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ===================== SECTION 7: SYSTEM TELEMETRY =====================
  Widget _buildTelemetrySection() {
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
                  Icon(Icons.dns_rounded, size: 22, color: Colors.green),
                  SizedBox(width: 10),
                  Text(
                    'BloodLink AI Infrastructure Health',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const Divider(height: 24),
              _buildTelemetryRow(
                'Backend Spring Boot API Cluster',
                'HEALTHY (Port 8080)',
                Colors.green,
              ),
              _buildTelemetryRow(
                'PostgreSQL Spatial Database (PostGIS)',
                'CONNECTED (Port 5432)',
                Colors.green,
              ),
              _buildTelemetryRow(
                'FastAPI AI Microservice (BloodLink Neural AI)',
                'HEALTHY (Port 8000)',
                Colors.green,
              ),
              _buildTelemetryRow(
                'Real-Time STOMP WebSocket Relay',
                'LISTENING /ws (Port 8080)',
                Colors.green,
              ),
              _buildTelemetryRow(
                'Sri Lanka Districts Covered',
                '25 / 25 Operational',
                Colors.blue,
              ),
              _buildTelemetryRow(
                'Cold-Chain Sensor Mesh',
                'ACTIVE (Telemetry OK)',
                Colors.green,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTelemetryRow(String label, String status, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade800,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            status,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  void _confirmSignOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Admin Sign Out'),
        content: const Text(
          'Do you want to log out of the BloodLink AI Admin Dashboard?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              final storage = TokenStorage();
              await storage.clearAll();
              if (context.mounted) {
                context.go('/sign-in');
              }
            },
            child: const Text(
              'Sign Out',
              style: TextStyle(color: AppColors.accentCrimson),
            ),
          ),
        ],
      ),
    );
  }
}
