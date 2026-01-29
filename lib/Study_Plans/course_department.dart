import 'package:url_launcher/url_launcher.dart';

enum CourseDepartment {
  cs(
    'CS',
    'CS.png',
    'https://drive.google.com/file/d/1Mz8uO73YP3BTZxb_wXgyeJEonZfvtVmy/view?usp=drive_link',
  ),
  cis(
    'CIS',
    'CIS.png',
    'https://drive.google.com/file/d/1Mx2-vrRX24z4ktU1f8uhO8aOJeHDXSP4/view?usp=drive_link',
  ),
  cys(
    'CYS',
    'CYS.png',
    'https://drive.google.com/file/d/1N-h0kVijK4_fLtiirjSrU1-0eJ3EUlCr/view?usp=drive_link',
  ),
  ai(
    'AI',
    'AI.png',
    'https://drive.google.com/file/d/1N9TPhwNqSFmYIg80K3Xct1RRiL2LbnIj/view?usp=drive_link',
  ),
  bit(
    'BIT',
    'BIT.png',
    'https://drive.google.com/file/d/1MwXxAGbMaMaRD70566V78mbMz6WWTOtz/view?usp=drive_link',
  ),
  ds(
    'DS',
    'DS.png',
    'https://drive.google.com/file/d/1N6rlXDYzRFEkZExjZAIQrfyjfHXosvvw/view?usp=drive_link',
  );

  const CourseDepartment(this.name, this.assetPath, this.downloadLink);
  final String name;
  final String assetPath;
  final String downloadLink;

  // Helper to open URL in browser/app
  static Future<void> openUrl(String url) async {
    final Uri uri = Uri.parse(url.trim());
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch $url';
    }
  }
}
