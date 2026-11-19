import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/presentation/auth_provider.dart';
import '../data/donor_models.dart';
import '../data/donor_repository.dart';

final donorRepositoryProvider = Provider<DonorRepository>((ref) {
  return DonorRepository();
});

final nearbyAppealsProvider = FutureProvider.autoDispose<List<AppealModel>>((ref) async {
  final repo = ref.watch(donorRepositoryProvider);
  return repo.getNearbyAppeals();
});

final donorAlertsProvider = FutureProvider.autoDispose<List<MatchAlertModel>>((ref) async {
  final repo = ref.watch(donorRepositoryProvider);
  return repo.getDonorAlerts();
});

class DonorAvailabilityNotifier extends Notifier<bool> {
  @override
  bool build() {
    final donorProfile = ref.watch(authStateProvider).profile?.donorProfile;
    if (donorProfile != null && donorProfile.containsKey('isAvailable')) {
      final val = donorProfile['isAvailable'];
      if (val is bool) return val;
    }
    return true;
  }

  Future<void> toggle(bool newValue) async {
    final previous = state;
    state = newValue;
    try {
      final repo = ref.read(donorRepositoryProvider);
      await repo.toggleAvailability(newValue);
      ref.read(authStateProvider.notifier).refreshProfile();
    } catch (_) {
      state = previous;
    }
  }
}

final donorAvailabilityProvider =
    NotifierProvider<DonorAvailabilityNotifier, bool>(DonorAvailabilityNotifier.new);
