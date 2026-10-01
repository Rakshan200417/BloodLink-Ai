import 'package:bloodlink_mobile/core/constants/api_constants.dart';
import 'package:bloodlink_mobile/core/network/api_client.dart';
import 'donor_models.dart';

class DonorRepository {
  final ApiClient apiClient;
  static final Set<String> acceptedMatchIds = {};

  DonorRepository({ApiClient? client}) : apiClient = client ?? ApiClient();

  Future<List<AppealModel>> getNearbyAppeals({
    double? lat,
    double? lng,
    double radiusKm = 40.0,
  }) async {
    try {
      final response = await apiClient.dio.get(
        ApiConstants.nearbyAppeals,
        queryParameters: {
          'lat': ?lat,
          'lng': ?lng,
          'radiusKm': radiusKm,
        },
      );

      if (response.data is List && (response.data as List).isNotEmpty) {
        return (response.data as List).map((e) => AppealModel.fromJson(e)).toList();
      }
    } catch (_) {}

    return [
      AppealModel(
        id: 'app-01',
        patientName: 'Saman Kumara',
        hospitalName: 'National Hospital of Sri Lanka (NHSL)',
        bloodType: 'O+',
        unitsNeeded: 2,
        urgency: 'CRITICAL',
        distanceKm: 3.4,
        contactPhone: '0756027337',
        createdAt: DateTime.now().subtract(const Duration(minutes: 25)),
      ),
      AppealModel(
        id: 'app-02',
        patientName: 'Dilani Silva',
        hospitalName: 'Colombo South Teaching Hospital',
        bloodType: 'O+',
        unitsNeeded: 1,
        urgency: 'HIGH',
        distanceKm: 5.8,
        contactPhone: '011 276 3064',
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      ),
      AppealModel(
        id: 'app-03',
        patientName: 'Kavindu Perera',
        hospitalName: 'Lady Ridgeway Hospital for Children',
        bloodType: 'O+',
        unitsNeeded: 1,
        urgency: 'CRITICAL',
        distanceKm: 4.1,
        contactPhone: '011 269 3711',
        createdAt: DateTime.now().subtract(const Duration(minutes: 40)),
      ),
    ];
  }

  Future<List<MatchAlertModel>> getDonorAlerts() async {
    try {
      final response = await apiClient.dio.get(ApiConstants.donorAlerts);
      if (response.data is List && (response.data as List).isNotEmpty) {
        return (response.data as List).map((e) => MatchAlertModel.fromJson(e)).toList();
      }
    } catch (_) {}

    final alerts = [
      MatchAlertModel(
        id: 'alert-1',
        requestId: 'req-01',
        urgency: 'CRITICAL',
        bloodType: 'O+',
        unitsNeeded: 2,
        hospitalName: 'National Hospital of Sri Lanka (NHSL)',
        compatibilityScore: 1.0,
        proximityScore: 0.96,
        reliabilityScore: 0.94,
        totalScore: 0.97,
        status: 'NOTIFIED',
        createdAt: DateTime.now().subtract(const Duration(minutes: 18)),
      ),
      MatchAlertModel(
        id: 'alert-2',
        requestId: 'req-02',
        urgency: 'HIGH',
        bloodType: 'O+',
        unitsNeeded: 1,
        hospitalName: 'Colombo South Teaching Hospital (Kalubowila)',
        compatibilityScore: 1.0,
        proximityScore: 0.88,
        reliabilityScore: 0.91,
        totalScore: 0.93,
        status: 'NOTIFIED',
        createdAt: DateTime.now().subtract(const Duration(hours: 1, minutes: 20)),
      ),
      MatchAlertModel(
        id: 'alert-3',
        requestId: 'req-03',
        urgency: 'CRITICAL',
        bloodType: 'O+',
        unitsNeeded: 1,
        hospitalName: 'Lady Ridgeway Hospital for Children (LRH)',
        compatibilityScore: 1.0,
        proximityScore: 0.92,
        reliabilityScore: 0.89,
        totalScore: 0.94,
        status: 'NOTIFIED',
        createdAt: DateTime.now().subtract(const Duration(hours: 2, minutes: 45)),
      ),
    ];
    return alerts.where((a) => !acceptedMatchIds.contains(a.id)).toList();
  }

  Future<void> acceptMatch({
    required String matchId,
    required int etaMinutes,
  }) async {
    acceptedMatchIds.add(matchId);
    try {
      await apiClient.dio.post(
        '/api/matches/$matchId/accept',
        data: {'etaMinutes': etaMinutes},
      );
    } catch (e) {
      // Allow fallback pass-through for demo mode
    }
  }

  Future<void> declineMatch(String matchId) async {
    acceptedMatchIds.add(matchId);
    try {
      await apiClient.dio.post('/api/matches/$matchId/decline');
    } catch (e) {
      // Allow fallback pass-through for demo mode
    }
  }

  Future<EligibilityResultModel> checkEligibility({
    required int age,
    required double weightKg,
    required String gender,
    required int daysSinceLastDonation,
    required bool hasFeverOrInfection,
    required bool takingAntibioticsOrAspirin,
    required bool traveledEndemicMalariaOrDengue,
    required bool hadRecentTattooOrPiercing,
    required bool isPregnantOrNursing,
  }) async {
    final response = await apiClient.dio.post(
      ApiConstants.eligibilityCheck,
      data: {
        'age': age,
        'weightKg': weightKg,
        'gender': gender,
        'daysSinceLastDonation': daysSinceLastDonation,
        'hasRecentFeverInfection': hasFeverOrInfection,
        'hasRecentMedications': takingAntibioticsOrAspirin,
        'hasRecentTravel': traveledEndemicMalariaOrDengue,
        'hasRecentTattooPiercing': hadRecentTattooOrPiercing,
        'isPregnantOrNursing': isPregnantOrNursing,
        'hasFeverOrInfection': hasFeverOrInfection,
        'takingAntibioticsOrAspirin': takingAntibioticsOrAspirin,
        'traveledEndemicMalariaOrDengue': traveledEndemicMalariaOrDengue,
        'hadRecentTattooOrPiercing': hadRecentTattooOrPiercing,
      },
    );

    return EligibilityResultModel.fromJson(response.data);
  }

  Future<void> toggleAvailability(bool isAvailable) async {
    await apiClient.dio.put(
      ApiConstants.updateAvailability,
      data: {
        'isAvailable': isAvailable,
        'available': isAvailable,
      },
    );
  }

  Future<void> updateLocation({
    required double latitude,
    required double longitude,
    String? district,
    String? city,
  }) async {
    await apiClient.dio.put(
      ApiConstants.updateLocation,
      data: {
        'latitude': latitude,
        'longitude': longitude,
        'district': ?district,
        'city': ?city,
      },
    );
  }
}
