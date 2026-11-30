import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/request_models.dart';
import '../data/request_repository.dart';

final requestRepositoryProvider = Provider<RequestRepository>((ref) {
  return RequestRepository();
});

final myRequestsProvider = FutureProvider.autoDispose<List<BloodRequestModel>>((ref) async {
  final repo = ref.watch(requestRepositoryProvider);
  try {
    return await repo.getMyRequests();
  } catch (_) {
    final isDone = RequestRepository.fulfilledRequestIds.contains('req-demo-001');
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
});

final requestDetailProvider =
    FutureProvider.autoDispose.family<BloodRequestModel, String>((ref, id) async {
  final repo = ref.watch(requestRepositoryProvider);
  return repo.getRequestById(id);
});

final requestMatchesProvider =
    FutureProvider.autoDispose.family<List<DonorMatchModel>, String>((ref, requestId) async {
  final repo = ref.watch(requestRepositoryProvider);
  return repo.getMatches(requestId);
});
