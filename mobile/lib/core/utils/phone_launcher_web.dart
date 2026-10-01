// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

void launchNativePhoneCall(String phone) {
  final clean = phone.replaceAll(RegExp(r'[^0-9+]'), '');
  html.window.open('tel:$clean', '_self');
}
