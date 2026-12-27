import '../../core/constants/app_info.dart';

/// Built-in legal texts, shown when Firebase Remote Config has no link.
class LegalTexts {
  LegalTexts._();

  static const privacy =
      '''
${AppInfo.name} Privacy Policy

${AppInfo.name} works on your phone. Your measurements, history, favourites and settings are stored only on your device and are never uploaded by us.

Camera and microphone
The camera is used only for live camera tools, and photos are saved only when you choose to save or share them. The microphone is used only by the sound level meter: sound is analysed live and is never recorded or stored.

Sensors
Motion, compass and light sensor readings are processed on the device and are not sent anywhere.

Ads
The app is free and shows ads from Google AdMob. Google may collect and use device identifiers and usage data to show and measure ads. See https://policies.google.com/technologies/ads

App settings
The app uses Google Firebase Remote Config to receive settings such as which ads are shown. Firebase may process basic device and app information to deliver them.

Children
The app is not directed at children under 13.

Changes
We may update this policy. The latest version is always available in the app.

Contact
muhammadalamrush044@gmail.com
''';

  static const terms =
      '''
${AppInfo.name} Terms & Conditions

By using ${AppInfo.name} you agree to these terms.

Use of the app
${AppInfo.name} is provided free of charge for personal use. Do not misuse, copy, resell or reverse engineer the app.

Accuracy
Readings are estimates from consumer phone sensors. They are not certified and must not be used for professional, legal, medical or safety-critical decisions. Always check important measurements with proper instruments.

No warranty
The app is provided "as is", without any warranty. To the extent the law allows, we are not liable for any loss or damage from using the app or relying on its readings.

Ads
The app shows third-party ads. We are not responsible for the content of ads or the sites they lead to.

Changes
We may update the app and these terms at any time. Continuing to use the app means you accept the updated terms.

Contact
muhammadalamrush044@gmail.com
''';
}
