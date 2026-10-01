import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bloodlink_mobile/core/storage/token_storage.dart';
import 'package:bloodlink_mobile/core/theme/app_colors.dart';
import 'package:bloodlink_mobile/core/theme/app_text_styles.dart';
import 'package:bloodlink_mobile/core/widgets/custom_button.dart';
import '../../auth/presentation/auth_provider.dart';
import 'donor_provider.dart';

class DonorProfileScreen extends ConsumerStatefulWidget {
  const DonorProfileScreen({super.key});

  @override
  ConsumerState<DonorProfileScreen> createState() => _DonorProfileScreenState();
}

class _DonorProfileScreenState extends ConsumerState<DonorProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(authStateProvider).profile == null) {
        ref.read(authStateProvider.notifier).refreshProfile();
      }
    });
  }

  String _formatBloodType(String? raw) {
    if (raw == null || raw.isEmpty) return 'O+';
    return raw
        .replaceAll('_POSITIVE', '+')
        .replaceAll('_NEGATIVE', '-')
        .replaceAll('_POS', '+')
        .replaceAll('_NEG', '-')
        .replaceAll('POS', '+')
        .replaceAll('NEG', '-');
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final isAvailable = ref.watch(donorAvailabilityProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      bottomNavigationBar: NavigationBar(
        selectedIndex: 4,
        backgroundColor: Colors.white,
        elevation: 4,
        onDestinationSelected: (idx) {
          if (idx == 0) context.go('/donor');
          if (idx == 1) context.push('/donor/alerts');
          if (idx == 2) context.push('/donor/eligibility');
          if (idx == 3) context.push('/donor/history');
          if (idx == 4) return;
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.notifications_outlined), selectedIcon: Icon(Icons.notifications_rounded), label: 'Alerts'),
          NavigationDestination(icon: Icon(Icons.water_drop_outlined), selectedIcon: Icon(Icons.water_drop_rounded), label: 'Donate'),
          NavigationDestination(icon: Icon(Icons.history_outlined), selectedIcon: Icon(Icons.history_rounded), label: 'History'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
      appBar: AppBar(
        title: const Text('Donor Profile & Settings'),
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
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Profile Card with Real User Information
            _buildProfileHeader(context, authState),
            const SizedBox(height: 20),

            // Availability Status Card
            _buildAvailabilityCard(context, isAvailable),
            const SizedBox(height: 20),

            // Quick Navigation Links
            _buildSectionHeader('Donation Records & AI'),
            _buildMenuItem(
              icon: Icons.history,
              title: 'Donation History & Certificates',
              subtitle: 'View your verified units and life-saving timeline',
              onTap: () => context.push('/donation-history'),
            ),
            _buildMenuItem(
              icon: Icons.psychology,
              title: 'NBTS AI Pre-Screening',
              subtitle: 'Check eligibility readiness and recovery timeline',
              onTap: () => context.push('/ai-eligibility'),
            ),
            _buildMenuItem(
              icon: Icons.local_hospital,
              title: 'Nearby Blood Banks & Centers',
              subtitle: 'National Blood Center, Kandy, Karapitiya stations',
              onTap: () => context.push('/facilities'),
            ),

            const SizedBox(height: 20),
            _buildSectionHeader('Emergency & Legal'),
            _buildMenuItem(
              icon: Icons.phone_in_talk,
              title: 'National Hotlines',
              subtitle: '1990 Suwa Seriya | NBTS 011 269 1111',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Call 1990 for emergency ambulance dispatch.')),
                );
              },
            ),
            _buildMenuItem(
              icon: Icons.shield_outlined,
              title: 'Privacy Policy & NBTS Terms',
              subtitle: 'Data governance and donor anonymity protocols',
              onTap: () => context.push('/terms'),
            ),

            const SizedBox(height: 28),
            CustomButton(
              text: 'Sign Out of Account',
              icon: Icons.logout,
              variant: ButtonVariant.dangerOutline,
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Confirm Sign Out'),
                    content: const Text('Are you sure you want to log out of BloodLink AI?'),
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
        : (authState.fullName?.isNotEmpty == true ? authState.fullName! : 'Verified Donor');

    final email = profile?.email ?? '';
    final phone = profile?.phone ?? '';

    final donorProfile = profile?.donorProfile;
    final bloodType = _formatBloodType(donorProfile?['bloodType']?.toString());
    final city = donorProfile?['city']?.toString() ?? '';
    final district = donorProfile?['district']?.toString() ?? '';
    final locationText = [city, district].where((s) => s.isNotEmpty).join(', ');
    final totalDonations = (donorProfile?['totalDonations'] as num?)?.toInt() ?? 0;
    final reliabilityScore = (donorProfile?['reliabilityScore'] as num?)?.toDouble() ?? 50.0;
    final initial = fullName.trim().isNotEmpty ? fullName.trim()[0].toUpperCase() : 'D';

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
                    colors: [AppColors.primaryNavy, AppColors.secondaryTeal],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryNavy.withValues(alpha: 0.25),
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
                    if (email.isNotEmpty) ...[
                      const SizedBox(height: 4),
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
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.phone_outlined, size: 14, color: AppColors.textSecondary),
                          const SizedBox(width: 6),
                          Text(
                            phone,
                            style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.accentCrimson.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Blood: $bloodType',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.accentCrimson,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        if (locationText.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.secondaryTeal.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.location_on, size: 12, color: AppColors.secondaryTeal),
                                const SizedBox(width: 2),
                                Text(
                                  locationText,
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.secondaryTeal,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.borderLight),
          const SizedBox(height: 14),
          // Statistics row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('Blood Group', bloodType, Icons.bloodtype, AppColors.accentCrimson),
              _buildStatItem('Total Donated', '$totalDonations units', Icons.volunteer_activism, AppColors.primaryNavy),
              _buildStatItem('Reliability', '${reliabilityScore.toStringAsFixed(0)}%', Icons.verified_user, AppColors.successGreen),
            ],
          ),
        ],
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
                fontSize: 15,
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

  Widget _buildAvailabilityCard(BuildContext context, bool isAvailable) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isAvailable
            ? AppColors.successGreen.withValues(alpha: 0.08)
            : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isAvailable
              ? AppColors.successGreen.withValues(alpha: 0.4)
              : AppColors.borderLight,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isAvailable ? Icons.notifications_active : Icons.notifications_off,
            color: isAvailable ? AppColors.successGreen : AppColors.textSecondary,
            size: 28,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAvailable ? 'Ready for Emergency Dispatch' : 'Currently Resting / Off Duty',
                  style: AppTextStyles.titleMedium.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: isAvailable ? AppColors.successGreen : AppColors.textPrimary,
                  ),
                ),
                Text(
                  isAvailable
                      ? 'You will receive real-time alerts when matched.'
                      : 'Hospitals cannot send you emergency requests.',
                  style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          Switch(
            value: isAvailable,
            activeTrackColor: AppColors.successGreen,
            onChanged: (val) {
              ref.read(donorAvailabilityProvider.notifier).toggle(val);
            },
          ),
        ],
      ),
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
          onTap: onTap,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primaryNavy.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.primaryNavy, size: 20),
          ),
          title: Text(
            title,
            style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            subtitle,
            style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
          ),
          trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary, size: 20),
        ),
      ),
    );
  }
}
