import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bloodlink_mobile/core/network/api_client.dart';
import 'package:bloodlink_mobile/core/theme/app_colors.dart';
import 'package:bloodlink_mobile/core/theme/app_text_styles.dart';
import 'package:bloodlink_mobile/core/widgets/custom_button.dart';

class BloodFacility {
  final String id;
  final String name;
  final String category;
  final String address;
  final String district;
  final String phone;
  final String hours;
  final double distanceKm;
  final bool isOpen247;
  final double? latitude;
  final double? longitude;

  const BloodFacility({
    required this.id,
    required this.name,
    required this.category,
    required this.address,
    required this.district,
    required this.phone,
    required this.hours,
    required this.distanceKm,
    this.isOpen247 = false,
    this.latitude,
    this.longitude,
  });

  factory BloodFacility.fromJson(Map<String, dynamic> json) {
    final bool is24 = json['is24h'] == true;
    final lat = (json['latitude'] as num?)?.toDouble();
    final lng = (json['longitude'] as num?)?.toDouble();

    return BloodFacility(
      id: json['id']?.toString() ?? '',
      name: json['institutionName']?.toString() ?? 'Blood Bank',
      category: 'NBTS Authorized Transfusion Center',
      address: json['address']?.toString() ?? '',
      district: json['district']?.toString() ?? 'Sri Lanka',
      phone: json['hotline']?.toString() ?? '011 269 1111',
      hours: is24 ? 'Open 24/7 (Emergency & Voluntary)' : '08:00 AM - 06:00 PM',
      distanceKm: (json['distanceKm'] as num?)?.toDouble() ?? 0.0,
      isOpen247: is24,
      latitude: lat,
      longitude: lng,
    );
  }
}

final nearbyFacilitiesProvider = FutureProvider<List<BloodFacility>>((ref) async {
  final dio = ApiClient().dio;
  final response = await dio.get('/api/banks/nearby', queryParameters: {'radiusKm': 500.0});
  final List<dynamic> list = response.data is List ? response.data : [];
  return list.map((item) => BloodFacility.fromJson(item as Map<String, dynamic>)).toList();
});

class NearbyFacilitiesScreen extends ConsumerStatefulWidget {
  const NearbyFacilitiesScreen({super.key});

  @override
  ConsumerState<NearbyFacilitiesScreen> createState() => _NearbyFacilitiesScreenState();
}

class _NearbyFacilitiesScreenState extends ConsumerState<NearbyFacilitiesScreen> {
  String _searchQuery = '';
  String _selectedDistrict = 'ALL';

  @override
  Widget build(BuildContext context) {
    final facilitiesAsync = ref.watch(nearbyFacilitiesProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Authorized Blood Banks'),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.primaryNavy),
            onPressed: () => ref.refresh(nearbyFacilitiesProvider),
            tooltip: 'Refresh Blood Banks',
          ),
        ],
      ),
      body: facilitiesAsync.when(
        loading: () => const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 12),
              Text('Fetching authorized blood banks from NBTS registry...'),
            ],
          ),
        ),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, color: AppColors.accentCrimson, size: 48),
                const SizedBox(height: 12),
                Text('Failed to load blood banks', style: AppTextStyles.titleMedium),
                const SizedBox(height: 6),
                Text(err.toString(), textAlign: TextAlign.center, style: AppTextStyles.caption),
                const SizedBox(height: 16),
                CustomButton(
                  text: 'Retry',
                  onPressed: () => ref.refresh(nearbyFacilitiesProvider),
                ),
              ],
            ),
          ),
        ),
        data: (facilities) {
          // Extract unique districts from real database results
          final districtSet = <String>{'ALL'};
          for (final f in facilities) {
            if (f.district.isNotEmpty) districtSet.add(f.district);
          }
          final districtList = districtSet.toList();

          final filtered = facilities.where((f) {
            if (_selectedDistrict != 'ALL' && f.district.toLowerCase() != _selectedDistrict.toLowerCase()) {
              return false;
            }
            if (_searchQuery.isNotEmpty) {
              final q = _searchQuery.toLowerCase();
              return f.name.toLowerCase().contains(q) ||
                  f.address.toLowerCase().contains(q) ||
                  f.district.toLowerCase().contains(q);
            }
            return true;
          }).toList();

          return Column(
            children: [
              // Search & Dynamic District Filters
              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(
                  children: [
                    TextField(
                      decoration: const InputDecoration(
                        hintText: 'Search hospital or blood center across Sri Lanka...',
                        prefixIcon: Icon(Icons.search),
                        contentPadding: EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                      ),
                      onChanged: (val) => setState(() => _searchQuery = val),
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: districtList.map((d) {
                          final label = d == 'ALL' ? 'All Centers (${facilities.length})' : d;
                          return _buildDistrictChip(label, d);
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),

              // Facilities List
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          'No blood banks found matching "$_searchQuery".',
                          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 14),
                        itemBuilder: (context, index) {
                          return _buildFacilityCard(filtered[index]);
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDistrictChip(String label, String value) {
    final isSelected = _selectedDistrict == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => setState(() => _selectedDistrict = value),
        selectedColor: AppColors.primaryNavy.withValues(alpha: 0.12),
        checkmarkColor: AppColors.primaryNavy,
        labelStyle: AppTextStyles.caption.copyWith(
          color: isSelected ? AppColors.primaryNavy : AppColors.textSecondary,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isSelected ? AppColors.primaryNavy : AppColors.borderLight,
          ),
        ),
      ),
    );
  }

  Widget _buildFacilityCard(BloodFacility facility) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primaryNavy.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.local_hospital, color: AppColors.primaryNavy, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            facility.name,
                            style: AppTextStyles.titleMedium.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (facility.isOpen247)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.successGreen.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '24/7 OPEN',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.successGreen,
                                fontWeight: FontWeight.bold,
                                fontSize: 9,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${facility.district} District • ${facility.category}',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.secondaryTeal,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      facility.address,
                      style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          Row(
            children: [
              const Icon(Icons.access_time, size: 16, color: AppColors.primaryNavy),
              const SizedBox(width: 6),
              Text(
                facility.hours,
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              const Icon(Icons.verified, size: 16, color: AppColors.successGreen),
              const SizedBox(width: 4),
              Text(
                'NBTS Verified',
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.successGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  text: 'Call Center (${facility.phone})',
                  icon: Icons.phone,
                  variant: ButtonVariant.primary,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Calling ${facility.name} hotline: ${facility.phone}'),
                        backgroundColor: AppColors.primaryNavy,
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
}
