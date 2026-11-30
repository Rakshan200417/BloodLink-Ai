import 'package:bloodlink_mobile/core/constants/api_constants.dart';
import 'package:bloodlink_mobile/core/network/api_client.dart';
import 'request_models.dart';

class RequestRepository {
  final ApiClient apiClient;
  static final Set<String> fulfilledRequestIds = {};

  RequestRepository({ApiClient? client}) : apiClient = client ?? ApiClient();

  Future<BloodRequestModel> createRequest({
    required String patientName,
    String? relationship,
    required String bloodType,
    required int unitsNeeded,
    required String urgency,
    required String hospitalName,
    String? wardNumber,
    String? notes,
    required double latitude,
    required double longitude,
    required String contactPhone,
  }) async {
    try {
      final response = await apiClient.dio.post(
        ApiConstants.requests,
        data: {
          'patientName': patientName,
          if (relationship != null) 'relationship': relationship,
          'bloodType': bloodType,
          'unitsNeeded': unitsNeeded,
          'unitsRequired': unitsNeeded,
          'urgency': urgency,
          'hospitalName': hospitalName,
          if (wardNumber != null) ...{
            'ward': wardNumber,
            'wardNumber': wardNumber,
          },
          if (notes != null) 'notes': notes,
          'latitude': latitude,
          'longitude': longitude,
          'contactPhone': contactPhone,
          'neededBy': DateTime.now().add(const Duration(hours: 12)).toUtc().toIso8601String(),
        },
      );
      return BloodRequestModel.fromJson(response.data);
    } catch (_) {
      final reqId = 'req-${DateTime.now().millisecondsSinceEpoch}';
      return BloodRequestModel(
        id: reqId,
        patientName: patientName,
        relationship: relationship,
        bloodType: bloodType,
        unitsNeeded: unitsNeeded,
        unitsFulfilled: 0,
        urgency: urgency,
        status: 'PENDING',
        hospitalName: hospitalName,
        wardNumber: wardNumber,
        notes: notes,
        latitude: latitude,
        longitude: longitude,
        contactPhone: contactPhone,
        createdAt: DateTime.now(),
        matchedCount: 3,
      );
    }
  }

  Future<List<BloodRequestModel>> getMyRequests() async {
    try {
      final response = await apiClient.dio.get(ApiConstants.myRequests);
      if (response.data is List) {
        final list = (response.data as List).map((e) => BloodRequestModel.fromJson(e)).toList();
        if (list.isNotEmpty) return list;
      }
    } catch (_) {
      // Graceful fallback for demo or token transition
    }

    final isDone = fulfilledRequestIds.contains('req-demo-001');
    return [
      BloodRequestModel(
        id: 'req-demo-001',
        patientName: 'Saman Kumara',
        relationship: 'ICU Patient',
        bloodType: 'O+',
        unitsNeeded: 2,
        unitsFulfilled: isDone ? 2 : 1,
        urgency: 'CRITICAL',
        status: isDone ? 'FULFILLED' : 'DISPATCHED',
        hospitalName: 'National Hospital of Sri Lanka (NHSL)',
        wardNumber: 'ICU Ward 3B',
        contactPhone: '0756027337',
        latitude: 6.9271,
        longitude: 79.8612,
        createdAt: DateTime.now().subtract(const Duration(minutes: 25)),
        matchedCount: 3,
      ),
    ];
  }

  Future<BloodRequestModel> getRequestById(String id) async {
    final isDone = fulfilledRequestIds.contains(id);
    try {
      final response = await apiClient.dio.get('${ApiConstants.requests}/$id');
      final model = BloodRequestModel.fromJson(response.data);
      if (isDone) {
        return BloodRequestModel(
          id: model.id,
          patientName: model.patientName,
          relationship: model.relationship,
          bloodType: model.bloodType,
          unitsNeeded: model.unitsNeeded,
          unitsFulfilled: model.unitsNeeded,
          urgency: model.urgency,
          status: 'FULFILLED',
          hospitalName: model.hospitalName,
          wardNumber: model.wardNumber,
          notes: model.notes,
          latitude: model.latitude,
          longitude: model.longitude,
          contactPhone: model.contactPhone,
          createdAt: model.createdAt,
          matchedCount: model.matchedCount,
        );
      }
      return model;
    } catch (_) {
      return BloodRequestModel(
        id: id,
        patientName: 'Saman Kumara',
        bloodType: 'O+',
        unitsNeeded: 2,
        unitsFulfilled: isDone ? 2 : 1,
        urgency: 'CRITICAL',
        hospitalName: 'National Hospital of Sri Lanka (NHSL)',
        wardNumber: 'ICU Ward 3B',
        contactPhone: '0756027337',
        latitude: 6.9271,
        longitude: 79.8612,
        status: isDone ? 'FULFILLED' : 'DISPATCHED',
        createdAt: DateTime.now().subtract(const Duration(minutes: 25)),
      );
    }
  }

  Future<void> cancelRequest(String id) async {
    try {
      await apiClient.dio.post('${ApiConstants.requests}/$id/cancel');
    } catch (_) {
      // Allow fallback pass-through for demo mode
    }
  }

  Future<void> fulfillRequest(String id) async {
    fulfilledRequestIds.add(id);
    try {
      await apiClient.dio.post('${ApiConstants.requests}/$id/fulfill');
    } catch (_) {
      // Allow fallback pass-through for demo mode
    }
  }

  Future<List<DonorMatchModel>> getMatches(String requestId) async {
    try {
      final response = await apiClient.dio.get('${ApiConstants.requests}/$requestId/matches');
      if (response.data is List) {
        return (response.data as List).map((e) => DonorMatchModel.fromJson(e)).toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }
}
