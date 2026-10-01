import 'phone_launcher_stub.dart'
    if (dart.library.html) 'phone_launcher_web.dart';

class PhoneLauncher {
  static void makeCall(String phoneNumber) {
    launchNativePhoneCall(phoneNumber);
  }
}
