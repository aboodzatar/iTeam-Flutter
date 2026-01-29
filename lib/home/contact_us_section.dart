import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactUsSection extends StatelessWidget {
  final Map<String, dynamic> socialMedia = {
    'whatsapp': {
      'url': 'https://chat.whatsapp.com/yourgroup',
      'icon': FontAwesomeIcons.whatsapp,
      'color': Color(0xFF25D366),
    },
    'youtube': {
      'url': 'https://www.youtube.com/@iTeamJu',
      'icon': FontAwesomeIcons.youtube,
      'color': Color(0xFFFF0000),
    },
    'facebook': {
      'url': 'https://www.facebook.com/iTeam.Ju',
      'icon': FontAwesomeIcons.facebookF,
      'color': Color(0xFF4267B2),
    },
    'instagram': {
      'url': 'https://www.instagram.com/iteamju/',
      'icon': FontAwesomeIcons.instagram,
      'color': Color(0xFFE1306C),
    },
    'linkedin': {
      'url': 'https://www.linkedin.com/company/iteamju/',
      'icon': FontAwesomeIcons.linkedinIn,
      'color': Color(0xFF0077B5),
    },
  };

  void _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Cool Message
          const Text(
            "Stay connected with us on social media!",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),

          // Social Media Row
          Wrap(
            spacing: 16,
            children:
                socialMedia.entries.map((entry) {
                  final item = entry.value;
                  return GestureDetector(
                    onTap: () => _launchURL(item['url']),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: item['color'].withOpacity(0.2), // Less opacity
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: FaIcon(
                        item['icon'],
                        color: item['color'],
                        size: 24,
                      ),
                    ),
                  );
                }).toList(),
          ),
        ],
      ),
    );
  }
}
