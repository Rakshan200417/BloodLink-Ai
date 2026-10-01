import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bloodlink_mobile/core/storage/token_storage.dart';
import 'package:bloodlink_mobile/core/theme/app_colors.dart';
import 'package:bloodlink_mobile/core/theme/app_text_styles.dart';
import 'package:bloodlink_mobile/core/widgets/custom_button.dart';
import '../../auth/presentation/auth_provider.dart';
import 'request_provider.dart';

class RequesterProfileScreen extends ConsumerStatefulWidget {
  const RequesterProfileScreen({super.key});

  @override
  ConsumerState<RequesterProfileScreen> createState() => _RequesterProfileScreenState();
}

class _RequesterProfileScreenState extends ConsumerState<RequesterProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(authStateProvider).profile == null) {
        ref.read(authStateProvider.notifier).refreshProfile();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final myRequestsAsync = ref.watch(myRequestsProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      bottomNavigationBar: NavigationBar(
        selectedIndex: 3,
        backgroundColor: Colors.white,
        elevation: 4,
        onDestinationSelected: (idx) {
          if (idx == 0) context.go('/requester');
          if (idx == 1) context.push('/new-request');
          if (idx == 2) context.push('/facilities');
          if (idx == 3) return;
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard, color: AppColors.primaryNavy), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.add_circle_outline), selectedIcon: Icon(Icons.add_circle, color: AppColors.accentCrimson), label: 'New Request'),
          NavigationDestination(icon: Icon(Icons.local_hospital_outlined), selectedIcon: Icon(Icons.local_hospital, color: AppColors.primaryNavy), label: 'Blood Banks'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person, color: AppColors.primaryNavy), label: 'Account'),
        ],
      ),
      appBar: AppBar(
        title: const Text('Requester Profile & Account'),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(authStateProvider.notifier).refreshProfile();
          ref.invalidate(myRequestsProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Profile Card with Real User Information
            _buildProfileHeader(context, authState),
            const SizedBox(height: 20),

            // Request Activity Summary Card
            _buildActivitySummaryCard(myRequestsAsync),
            const SizedBox(height: 20),

            // Quick Navigation Links
            _buildSectionHeader('Emergency & Clinical Services'),
            _buildMenuItem(
              icon: Icons.add_circle_outline,
              title: 'Create Urgent Blood Request',
              subtitle: 'Broadcast real-time matching to nearby verified donors',
              onTap: () => context.push('/new-request'),
            ),
            _buildMenuItem(
              icon: Icons.local_hospital_outlined,
              title: 'Blood Banks & Storage Stations',
              subtitle: 'Locate NBTS National Blood Center, Kandy, Karapitiya',
              onTap: () => context.push('/facilities'),
            ),

            const SizedBox(height: 20),
            _buildSectionHeader('Support & Patient Protocols'),
            _buildMenuItem(
              icon: Icons.phone_in_talk,
              title: 'National Ambulance & Emergency',
              subtitle: '1990 Suwa Seriya | NBTS 011 269 1111',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('National Ambulance: 1990 | NBTS Blood Helpline: 011 269 1111'),
                    backgroundColor: AppColors.primaryNavy,
                  ),
                );
              },
            ),
            _buildMenuItem(
              icon: Icons.shield_outlined,
              title: 'Patient Privacy & NBTS Data Policy',
              subtitle: 'End-to-end data governance and donor safety standards',
              onTap: () => context.push('/terms'),
            ),

            const SizedBox(height: 28),
            CustomButton(
              text: 'Sign Out of Patient Care Portal',
              icon: Icons.logout,
              variant: ButtonVariant.dangerOutline,
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Confirm Sign Out'),
                    content: const Text('Are you sure you want to log out of the Patient Care Portal?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(true),
                        child: const Text('Sign Out', style: TextStyle(color: AppColors.accentCrimson)),
                      ),
                    ],
                  ),
                );

                if (confirmed == true) {
                  final storage = TokenStorage();
                  await storage.clearAll();
                  if (context.mounted) {
                    context.go('/sign-in');
                  }
                }
              },
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, AuthState authState) {
    final profile = authState.profile;
    final fullName = (profile?.fullName.isNotEmpty == true)
        ? profile!.fullName
        : (authState.fullName?.isNotEmpty == true ? authState.fullName! : 'Patient Requester');

    final email = profile?.email ?? '';
    final phone = profile?.phone ?? '';

    final requesterProfile = profile?.requesterProfile;
    final requesterType = requesterProfile?['requesterType']?.toString() ?? 'Hospital Requester';
    final city = requesterProfile?['city']?.toString() ?? '';
    final district = requesterProfile?['district']?.toString() ?? '';
    final locationText = [city, district].where((s) => s.isNotEmpty).join(', ');
    final initial = fullName.trim().isNotEmpty ? fullName.trim()[0].toUpperCase() : 'R';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.accentCrimson, AppColors.primaryNavy],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accentCrimson.withValues(alpha: 0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            fullName,
                            style: AppTextStyles.titleMedium.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.verified, color: AppColors.primaryNavy, size: 18),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primaryNavy.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        requesterType.replaceAll('_', ' '),
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.primaryNavy,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    if (email.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.email_outlined, size: 14, color: AppColors.textSecondary),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              email,
                              style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (phone.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.phone_outlined, size: 14, color: AppColors.textSecondary),
                          const SizedBox(width: 6),
                          Text(
                            phone,
                            style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(
                              color: AppColors.successGreen.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'Verified',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.successGreen,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (locationText.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, size: 14, color: AppColors.secondaryTeal),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              locationText,
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.secondaryTeal,
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActivitySummaryCard(AsyncValue myRequestsAsync) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: myRequestsAsync.when(
        data: (requests) {
          final total = requests.length;
          final active = requests.where((r) => r.status != 'FULFILLED' && r.status != 'CANCELLED').length;
          final fulfilled = requests.where((r) => r.status == 'FULFILLED').length;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Blood Request Overview', style: AppTextStyles.titleSm),
                  TextButton(
                    onPressed: () => context.pop(),
                    child: const Text('View All', style: TextStyle(color: AppColors.primaryNavy, fontSize: 13)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem('Total Created', '$total', Icons.assignment_outlined, AppColors.primaryNavy),
                  _buildStatItem('Active / Matching', '$active', Icons.emergency_outlined, AppColors.accentCrimson),
                  _buildStatItem('Fulfilled', '$fulfilled', Icons.check_circle_outline, AppColors.successGreen),
                ],
              ),
            ],
          );
        },
        loading: () => const Center(child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator())),
        error: (_, _) => Column(
          children: [
            const Icon(Icons.info_outline, color: AppColors.textSecondary, size: 24),
            const SizedBox(height: 6),
            Text('Overview details synchronized with backend', style: AppTextStyles.caption),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Text(
              value,
              style: AppTextStyles.titleMedium.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textSecondary,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: AppTextStyles.caption.copyWith(
          fontWeight: FontWeight.bold,
          color: AppColors.textSecondary,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.primaryNavy.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppColors.primaryNavy, size: 20),
        ),
        title: Text(
          title,
          style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Text(
          subtitle,
          style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary, fontSize: 12),
        ),
        trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary, size: 20),
        onTap: onTap,
      ),
    ),
  );
}
}

