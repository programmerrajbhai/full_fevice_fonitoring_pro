import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../constants.dart';
import '../widgets/hacker_drawer.dart';
import '../widgets/hacker_input.dart';
import '../widgets/hacker_button.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../widgets/hacker_loading.dart';
import '../widgets/universal_youtube_player_mobile.dart'
if (dart.library.html) '../widgets/universal_youtube_player_web.dart';
import 'login_screen.dart';
import 'input_token_screen.dart';
import 'ai_chat_screen.dart';

// =========================================================================
// ⏱️ ACTION TERMINAL LOADING TIME (৩০-৪০ সেকেন্ডের মধ্যে যেকোনো সময় দিন)
// =========================================================================
const int kActionTerminalSeconds = 35;
// =========================================================================

// =========================================================================
// 🎬 VIDEO TUTORIALS LIST (এখান থেকে সহজেই নতুন YouTube ভিডিও যোগ বা পরিবর্তন করুন)
// =========================================================================
class _TutorialVideoItem {
  final String title;
  final String subtitle;
  final String duration;
  final String category;
  final String youtubeUrlOrId;

  const _TutorialVideoItem({
    required this.title,
    required this.subtitle,
    required this.duration,
    required this.category,
    required this.youtubeUrlOrId,
  });

  String get videoId {
    return YoutubePlayer.convertUrlToId(youtubeUrlOrId) ??
        youtubeUrlOrId.trim();
  }

  String get thumbnailUrl =>
      "https://img.youtube.com/vi/$videoId/hqdefault.jpg";
}

const List<_TutorialVideoItem> _tutorialVideos = [
  _TutorialVideoItem(
    title: "1. How to Create & Verify Account",
    subtitle: "নতুন অ্যাকাউন্ট তৈরি এবং লগইন করার সম্পূর্ণ নিয়ম",
    duration: "03:25",
    category: "ACCOUNT",
    youtubeUrlOrId: "https://www.youtube.com/watch?v=aqz-KE-bpKQ",
  ),
  _TutorialVideoItem(
    title: "2. How to Deposit & Buy VIP Package",
    subtitle: "bKash / Nagad / Crypto দিয়ে ডিপোজিট ও প্যাকেজ অ্যাক্টিভেশন গাইড",
    duration: "04:50",
    category: "DEPOSIT",
    youtubeUrlOrId: "https://www.youtube.com/watch?v=LXb3EKWsInQ",
  ),
  _TutorialVideoItem(
    title: "3. How to Use Device & Live Location Tools",
    subtitle: "কান্ট্রি কোড ও Access Key ব্যবহার করে টুলস চালানোর নিয়ম",
    duration: "05:15",
    category: "GUIDE",
    youtubeUrlOrId: "https://www.youtube.com/watch?v=jNQXAC9IVRw",
  ),
];
// =========================================================================

class _CountryCodeItem {
  final String name;
  final String code;
  final String dialCode;
  final String flag;

  const _CountryCodeItem({
    required this.name,
    required this.code,
    required this.dialCode,
    required this.flag,
  });
}

const List<_CountryCodeItem> _countryCodes = [
  _CountryCodeItem(name: "Bangladesh", code: "BD", dialCode: "+880", flag: "🇧🇩"),
  _CountryCodeItem(name: "India", code: "IN", dialCode: "+91", flag: "🇮🇳"),
  _CountryCodeItem(name: "Pakistan", code: "PK", dialCode: "+92", flag: "🇵🇰"),
  _CountryCodeItem(name: "Saudi Arabia", code: "SA", dialCode: "+966", flag: "🇸🇦"),
  _CountryCodeItem(name: "United Arab Emirates", code: "AE", dialCode: "+971", flag: "🇦🇪"),
  _CountryCodeItem(name: "Malaysia", code: "MY", dialCode: "+60", flag: "🇲🇾"),
  _CountryCodeItem(name: "Singapore", code: "SG", dialCode: "+65", flag: "🇸🇬"),
  _CountryCodeItem(name: "Qatar", code: "QA", dialCode: "+974", flag: "🇶🇦"),
  _CountryCodeItem(name: "Oman", code: "OM", dialCode: "+968", flag: "🇴🇲"),
  _CountryCodeItem(name: "Kuwait", code: "KW", dialCode: "+965", flag: "🇰🇼"),
  _CountryCodeItem(name: "Bahrain", code: "BH", dialCode: "+973", flag: "🇧🇭"),
  _CountryCodeItem(name: "United Kingdom", code: "GB", dialCode: "+44", flag: "🇬🇧"),
  _CountryCodeItem(name: "United States", code: "US", dialCode: "+1", flag: "🇺🇸"),
  _CountryCodeItem(name: "Canada", code: "CA", dialCode: "+1", flag: "🇨🇦"),
  _CountryCodeItem(name: "Australia", code: "AU", dialCode: "+61", flag: "🇦🇺"),
  _CountryCodeItem(name: "Germany", code: "DE", dialCode: "+49", flag: "🇩🇪"),
  _CountryCodeItem(name: "France", code: "FR", dialCode: "+33", flag: "🇫🇷"),
  _CountryCodeItem(name: "Italy", code: "IT", dialCode: "+39", flag: "🇮🇹"),
  _CountryCodeItem(name: "Spain", code: "ES", dialCode: "+34", flag: "🇪🇸"),
  _CountryCodeItem(name: "Portugal", code: "PT", dialCode: "+351", flag: "🇵🇹"),
  _CountryCodeItem(name: "Turkey", code: "TR", dialCode: "+90", flag: "🇹🇷"),
  _CountryCodeItem(name: "Indonesia", code: "ID", dialCode: "+62", flag: "🇮🇩"),
  _CountryCodeItem(name: "Thailand", code: "TH", dialCode: "+66", flag: "🇹🇭"),
  _CountryCodeItem(name: "Vietnam", code: "VN", dialCode: "+84", flag: "🇻🇳"),
  _CountryCodeItem(name: "Philippines", code: "PH", dialCode: "+63", flag: "🇵🇭"),
  _CountryCodeItem(name: "Nepal", code: "NP", dialCode: "+977", flag: "🇳🇵"),
  _CountryCodeItem(name: "Sri Lanka", code: "LK", dialCode: "+94", flag: "🇱🇰"),
  _CountryCodeItem(name: "Maldives", code: "MV", dialCode: "+960", flag: "🇲🇻"),
  _CountryCodeItem(name: "Japan", code: "JP", dialCode: "+81", flag: "🇯🇵"),
  _CountryCodeItem(name: "South Korea", code: "KR", dialCode: "+82", flag: "🇰🇷"),
  _CountryCodeItem(name: "China", code: "CN", dialCode: "+86", flag: "🇨🇳"),
  _CountryCodeItem(name: "Russia", code: "RU", dialCode: "+7", flag: "🇷🇺"),
  _CountryCodeItem(name: "Brazil", code: "BR", dialCode: "+55", flag: "🇧🇷"),
  _CountryCodeItem(name: "South Africa", code: "ZA", dialCode: "+27", flag: "🇿🇦"),
  _CountryCodeItem(name: "Egypt", code: "EG", dialCode: "+20", flag: "🇪🇬"),
  _CountryCodeItem(name: "Nigeria", code: "NG", dialCode: "+234", flag: "🇳🇬"),
  _CountryCodeItem(name: "Netherlands", code: "NL", dialCode: "+31", flag: "🇳🇱"),
  _CountryCodeItem(name: "Sweden", code: "SE", dialCode: "+46", flag: "🇸🇪"),
  _CountryCodeItem(name: "Switzerland", code: "CH", dialCode: "+41", flag: "🇨🇭"),
  _CountryCodeItem(name: "Poland", code: "PL", dialCode: "+48", flag: "🇵🇱"),
  _CountryCodeItem(name: "Greece", code: "GR", dialCode: "+30", flag: "🇬🇷"),
  _CountryCodeItem(name: "Romania", code: "RO", dialCode: "+40", flag: "🇷🇴"),
];

class DashboardScreen extends StatefulWidget {
  final bool? isPremium;
  const DashboardScreen({super.key, this.isPremium});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TextEditingController _deviceController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _facebookController = TextEditingController();

  _CountryCodeItem _selectedDeviceCountry = _countryCodes.first;
  _CountryCodeItem _selectedLocationCountry = _countryCodes.first;

  String statusText = "System Status: Online | Ready";

  static const String _adminWhatsApp = "+8801889060775";
  static const String _supportWhatsApp = "+8801889060745";

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showDisclaimerDialog();
    });
  }

  @override
  void dispose() {
    _deviceController.dispose();
    _locationController.dispose();
    _facebookController.dispose();
    super.dispose();
  }

  void _openAiSupportChat() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AiChatScreen()),
    );
  }
  void _showTutorialsBottomSheet() {
    const Color ytRed = Color(0xFFFF0033);
    const String apiUrl =
        'https://teamethicalcyberforce.com/hacker_api/tutorials_admin.php?api=1';

    Future<List<_TutorialVideoItem>> fetchTutorials() async {
      try {
        final res = await http
            .get(Uri.parse(apiUrl))
            .timeout(const Duration(seconds: 8));
        if (res.statusCode != 200) return _tutorialVideos;

        final decoded = jsonDecode(res.body);
        final List<dynamic>? list = decoded is Map<String, dynamic>
            ? decoded['data'] as List<dynamic>?
            : null;
        if (list == null || list.isEmpty) return _tutorialVideos;

        final items = <_TutorialVideoItem>[];
        for (final raw in list) {
          if (raw is! Map) continue;
          final row = Map<String, dynamic>.from(raw);
          final ytUrl = (row['yt_url'] ?? '').toString().trim();
          final ytId = (row['yt_id'] ?? '').toString().trim();
          final title = (row['title'] ?? '').toString().trim();
          final source = ytUrl.isNotEmpty ? ytUrl : ytId;
          if (title.isEmpty || source.isEmpty) continue;

          items.add(
            _TutorialVideoItem(
              title: title,
              subtitle: (row['subtitle'] ?? '').toString().trim(),
              duration: (row['duration'] ?? '00:00').toString().trim(),
              category: (row['badge'] ?? 'GUIDE').toString().trim(),
              youtubeUrlOrId: source,
            ),
          );
        }

        return items.isNotEmpty ? items : _tutorialVideos;
      } catch (_) {
        return _tutorialVideos;
      }
    }
    var future = fetchTutorials();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kCardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.72,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 44,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: ytRed.withOpacity(0.16),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.play_circle_fill_rounded,
                              color: ytRed,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            "Video Tutorials & Guides",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.refresh_rounded, color: Colors.white70, size: 20),
                            onPressed: () => setSheetState(() => future = fetchTutorials()),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        "অ্যাকাউন্ট খোলা, ডিপোজিট ও ব্যবহারবিধি জানতে ভিডিও দেখুন",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white60, fontSize: 12),
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: FutureBuilder<List<_TutorialVideoItem>>(
                          future: future,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState == ConnectionState.waiting) {
                              return const Center(
                                child: CircularProgressIndicator(color: ytRed),
                              );
                            }
                            final videos = snapshot.data ?? _tutorialVideos;
                            return ListView.separated(
                              itemCount: videos.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 12),
                              itemBuilder: (context, index) => _buildTutorialVideoCard(
                                sheetContext: sheetContext,
                                video: videos[index],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
  Widget _buildTutorialVideoCard({
    required BuildContext sheetContext,
    required _TutorialVideoItem video,
  }) {
    const Color ytRed = Color(0xFFFF0033);

    return Material(
      color: kBackgroundColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          Navigator.pop(sheetContext);
          _openTutorialPlayerDialog(video);
        },
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 118,
                  height: 74,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        video.thumbnailUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: const Color(0xFF1E293B),
                          child: const Icon(
                            Icons.ondemand_video_rounded,
                            color: Colors.white54,
                            size: 30,
                          ),
                        ),
                      ),
                      Container(color: Colors.black.withOpacity(0.32)),
                      Center(
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: ytRed,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                      Positioned(
                        right: 5,
                        bottom: 5,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.8),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            video.duration,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: ytRed.withOpacity(0.16),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        video.category,
                        style: const TextStyle(
                          color: Color(0xFFFF6B81),
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      video.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      video.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openTutorialPlayerDialog(_TutorialVideoItem video) {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: kCardColor,
          insetPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: Colors.white.withOpacity(0.1)),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.ondemand_video_rounded,
                        color: Color(0xFFFF0033),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          video.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Colors.white70,
                        ),
                        onPressed: () => Navigator.pop(dialogContext),
                      ),
                    ],
                  ),
                ),
                UniversalYoutubePlayer(videoId: video.videoId),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        video.subtitle,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12.5,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton.icon(
                            onPressed: () async {
                              final Uri ytUri = Uri.parse(
                                "https://www.youtube.com/watch?v=${video.videoId}",
                              );
                              await launchUrl(
                                ytUri,
                                mode: LaunchMode.externalApplication,
                              );
                            },
                            icon: const Icon(
                              Icons.open_in_new_rounded,
                              color: Color(0xFFFF6B81),
                              size: 16,
                            ),
                            label: const Text(
                              "Watch on YouTube",
                              style: TextStyle(
                                color: Color(0xFFFF6B81),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _launchWhatsApp(String phoneNumber, String roleTitle) async {
    final String digitsOnly = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');
    final String message = Uri.encodeComponent(
      "Assalamu Alaikum! I need assistance from $roleTitle (Full Device Monitoring Pro).",
    );
    final Uri waUri = Uri.parse("https://wa.me/$digitsOnly?text=$message");

    try {
      final bool launched = await launchUrl(
        waUri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Could not open WhatsApp for $phoneNumber"),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error launching WhatsApp ($phoneNumber)"),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _showWhatsAppBottomSheet() {
    const Color waGreen = Color(0xFF25D366);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: kCardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: waGreen.withOpacity(0.16),
                        shape: BoxShape.circle,
                      ),
                      child: const _WhatsAppGlyph(size: 20, color: waGreen),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      "WhatsApp Direct Support",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  "সরাসরি কথা বলতে নিচের যেকোনো নম্বরে ট্যাপ করুন",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 18),
                _buildWhatsAppContactTile(
                  sheetContext: sheetContext,
                  roleTitle: "Admin",
                  subtitle: "Direct Admin • Activation & Billing",
                  phoneNumber: _adminWhatsApp,
                  badgeText: "ADMIN",
                  accentColor: waGreen,
                ),
                const SizedBox(height: 12),
                _buildWhatsAppContactTile(
                  sheetContext: sheetContext,
                  roleTitle: "Support Team",
                  subtitle: "24/7 Technical & Setup Help",
                  phoneNumber: _supportWhatsApp,
                  badgeText: "SUPPORT",
                  accentColor: const Color(0xFF10B981),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildWhatsAppContactTile({
    required BuildContext sheetContext,
    required String roleTitle,
    required String subtitle,
    required String phoneNumber,
    required String badgeText,
    required Color accentColor,
  }) {
    return Material(
      color: kBackgroundColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          Navigator.pop(sheetContext);
          _launchWhatsApp(phoneNumber, roleTitle);
        },
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: accentColor.withOpacity(0.35)),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: _WhatsAppGlyph(size: 24, color: accentColor),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          roleTitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: accentColor.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            badgeText,
                            style: TextStyle(
                              color: accentColor,
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      phoneNumber,
                      style: TextStyle(
                        color: accentColor,
                        fontSize: 13.5,
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.copy_rounded,
                  color: Colors.white54,
                  size: 18,
                ),
                tooltip: "Copy Number",
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: phoneNumber));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("$roleTitle number copied: $phoneNumber"),
                      duration: const Duration(seconds: 1),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: accentColor,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showCountryCodePicker({
    required _CountryCodeItem currentCountry,
    required ValueChanged<_CountryCodeItem> onSelected,
  }) async {
    final TextEditingController searchCtrl = TextEditingController();
    List<_CountryCodeItem> filteredList = List.of(_countryCodes);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kCardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 14,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 14,
                ),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.65,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 42,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        "Select Country Code",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: searchCtrl,
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                        decoration: InputDecoration(
                          hintText: "Search country or code (e.g. +880, India)...",
                          hintStyle: const TextStyle(
                            color: Colors.white38,
                            fontSize: 13,
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: kPrimaryColor,
                            size: 20,
                          ),
                          filled: true,
                          fillColor: kBackgroundColor,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        onChanged: (query) {
                          final q = query.trim().toLowerCase();
                          setModalState(() {
                            if (q.isEmpty) {
                              filteredList = List.of(_countryCodes);
                            } else {
                              filteredList = _countryCodes.where((item) {
                                return item.name.toLowerCase().contains(q) ||
                                    item.dialCode.contains(q) ||
                                    item.code.toLowerCase().contains(q);
                              }).toList();
                            }
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: filteredList.isEmpty
                            ? const Center(
                          child: Text(
                            "No country found",
                            style: TextStyle(color: Colors.white54),
                          ),
                        )
                            : ListView.separated(
                          itemCount: filteredList.length,
                          separatorBuilder: (_, __) => Divider(
                            height: 1,
                            color: Colors.white.withOpacity(0.06),
                          ),
                          itemBuilder: (context, index) {
                            final country = filteredList[index];
                            final bool isSelected =
                                country.code == currentCountry.code;
                            return ListTile(
                              dense: true,
                              onTap: () {
                                onSelected(country);
                                Navigator.pop(sheetContext);
                              },
                              leading: Text(
                                country.flag,
                                style: const TextStyle(fontSize: 22),
                              ),
                              title: Text(
                                country.name,
                                style: TextStyle(
                                  color: isSelected
                                      ? kPrimaryColor
                                      : Colors.white,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                  fontSize: 14,
                                ),
                              ),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? kPrimaryColor.withOpacity(0.18)
                                      : kBackgroundColor,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  country.dialCode,
                                  style: TextStyle(
                                    color: isSelected
                                        ? kPrimaryColor
                                        : Colors.white70,
                                    fontFamily: 'monospace',
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
    searchCtrl.dispose();
  }

  void _showDisclaimerDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: kCardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Row(
          children: [
            Icon(Icons.info_outline, color: kPrimaryColor),
            SizedBox(width: 10),
            Text(
              "NOTICE",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
        content: const Text(
          "This application provides standard utilities and educational tools. It complies with all privacy and security guidelines. No unauthorized access or operations are performed.",
          style: TextStyle(color: Colors.white70, height: 1.5, fontSize: 13),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: kPrimaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "CONTINUE",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- ৩৫ সেকেন্ডের সিরিয়াল টার্মিনাল লোডিং ডায়ালগ ---
  Future<void> _showLoading(String targetLabel) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => HackerLoading(
        statusText: "Initializing Session...",
        message: "Target: $targetLabel",
        durationSeconds: kActionTerminalSeconds,
      ),
    );
    await Future.delayed(const Duration(seconds: kActionTerminalSeconds));
    if (mounted) Navigator.pop(context);
  }

  Future<void> _handleAction({
    required TextEditingController controller,
    required String emptyWarning,
    required String serviceKey,
    required String backgroundImage,
    String? dialCodePrefix,
  }) async {
    final String rawInput = controller.text.trim();

    if (rawInput.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(emptyWarning),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final String formattedTarget =
    (dialCodePrefix != null && !rawInput.startsWith('+'))
        ? "$dialCodePrefix $rawInput"
        : rawInput;

    await _showLoading(formattedTarget);

    final prefs = await SharedPreferences.getInstance();
    final bool isLoggedIn = prefs.getBool('is_logged_in') ?? false;

    if (!isLoggedIn) {
      if (mounted) _showLoginRequiredDialog();
    } else {
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => InputTokenScreen(
              backgroundImage: backgroundImage,
              targetInput: formattedTarget,
              serviceKey: serviceKey,
            ),
          ),
        );
      }
    }
  }

  void _showLoginRequiredDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kCardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text(
          "Authentication Required",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          "Please login to access these tools.",
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: kPrimaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
            child: const Text("Login", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildCountryPhoneInput({
    required _CountryCodeItem selectedCountry,
    required ValueChanged<_CountryCodeItem> onCountryChanged,
    required TextEditingController controller,
    required String hintText,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: kBackgroundColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => _showCountryCodePicker(
              currentCountry: selectedCountry,
              onSelected: onCountryChanged,
            ),
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(10),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
              decoration: BoxDecoration(
                color: kPrimaryColor.withOpacity(0.1),
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(9),
                ),
                border: Border(
                  right: BorderSide(color: Colors.white.withOpacity(0.1)),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    selectedCountry.flag,
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    selectedCountry.dialCode,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(width: 3),
                  const Icon(
                    Icons.arrow_drop_down_rounded,
                    color: kPrimaryColor,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.phone,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: const TextStyle(
                  color: Colors.white38,
                  fontSize: 13.5,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 15,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color waGreen = Color(0xFF25D366);
    const Color ytRed = Color(0xFFFF0033);

    return Scaffold(
      drawer: const HackerDrawer(),
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        title: const Text(
          "Security & Activity Tools",
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: Colors.white,
          ),
        ),
        backgroundColor: kCardColor,
        centerTitle: true,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: "fab_video_tutorials",
            onPressed: _showTutorialsBottomSheet,
            backgroundColor: ytRed,
            foregroundColor: Colors.white,
            elevation: 6,
            tooltip: "Video Tutorials",
            child: const Icon(
              Icons.ondemand_video_rounded,
              color: Colors.white,
              size: 27,
            ),
          ),
          const SizedBox(height: 14),
          FloatingActionButton(
            heroTag: "fab_whatsapp_support",
            onPressed: _showWhatsAppBottomSheet,
            backgroundColor: waGreen,
            foregroundColor: Colors.white,
            elevation: 6,
            tooltip: "WhatsApp Support",
            child: const _WhatsAppGlyph(size: 28, color: Colors.white),
          ),
          const SizedBox(height: 14),
          FloatingActionButton(
            heroTag: "fab_ai_chatbot",
            onPressed: _openAiSupportChat,
            backgroundColor: const Color(0xFF0EA5E9),
            foregroundColor: Colors.white,
            elevation: 6,
            tooltip: "Live Chat Support",
            child: Padding(
              padding: const EdgeInsets.all(11.0),
              child: Image.asset(
                "assets/icon/live-chat.png",
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 220.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
              decoration: BoxDecoration(
                color: kCardColor,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    color: Colors.green,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      statusText,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _buildToolSection(
              title: "Device Overview",
              subtitle: "Select country code & enter target number or ID",
              icon: Icons.smartphone,
              child: Column(
                children: [
                  _buildCountryPhoneInput(
                    selectedCountry: _selectedDeviceCountry,
                    onCountryChanged: (country) {
                      setState(() => _selectedDeviceCountry = country);
                    },
                    controller: _deviceController,
                    hintText: "Enter Phone Number or Device ID...",
                  ),
                  const SizedBox(height: 12),
                  HackerButton(
                    text: "Open Device Manager",
                    color: kPrimaryColor,
                    onPressed: () => _handleAction(
                      controller: _deviceController,
                      emptyWarning: "Please enter a valid Number or Device ID!",
                      serviceKey: "full_device",
                      backgroundImage:
                      "assets/images/WhatsApp Image 2026-11-28 at 22.22.29 (2).jpeg",
                      dialCodePrefix: _selectedDeviceCountry.dialCode,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _buildToolSection(
              title: "Live Location Tracking",
              subtitle: "Real-time GPS coordinates & route monitoring",
              icon: Icons.location_on_outlined,
              badgeText: "LIVE GPS",
              child: Column(
                children: [
                  _buildCountryPhoneInput(
                    selectedCountry: _selectedLocationCountry,
                    onCountryChanged: (country) {
                      setState(() => _selectedLocationCountry = country);
                    },
                    controller: _locationController,
                    hintText: "Enter Number or IMEI to Track...",
                  ),
                  const SizedBox(height: 12),
                  HackerButton(
                    text: "Track Live Location",
                    color: kPrimaryColor,
                    onPressed: () => _handleAction(
                      controller: _locationController,
                      emptyWarning:
                      "Please enter a phone number or IMEI to track!",
                      serviceKey: "google",
                      backgroundImage:
                      "assets/images/WhatsApp Image 2026-11-28 at 22.22.28.jpeg",
                      dialCodePrefix: _selectedLocationCountry.dialCode,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _buildToolSection(
              title: "Facebook Tools",
              subtitle: "Profile utilities and activity management",
              icon: Icons.public,
              child: Column(
                children: [
                  HackerInput(
                    hintText: "Enter Profile Link...",
                    controller: _facebookController,
                    icon: Icons.link,
                  ),
                  const SizedBox(height: 12),
                  HackerButton(
                    text: "Open Utilities",
                    color: kPrimaryColor,
                    onPressed: () => _handleAction(
                      controller: _facebookController,
                      emptyWarning: "Please enter a profile link!",
                      serviceKey: "facebook",
                      backgroundImage:
                      "assets/images/WhatsApp Image 2026-11-28 at 22.22.26.jpeg",
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            const Text(
              "VERSION 3.0 | SECURE CONNECTION",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white38, fontSize: 11),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildToolSection({
    required String title,
    required String subtitle,
    required IconData icon,
    required Widget child,
    String? badgeText,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: kCardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Colors.white.withOpacity(0.05)),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: kPrimaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: kPrimaryColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                if (badgeText != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.green.withOpacity(0.4)),
                    ),
                    child: Text(
                      badgeText,
                      style: const TextStyle(
                        color: Colors.greenAccent,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(padding: const EdgeInsets.all(16.0), child: child),
        ],
      ),
    );
  }
}

class _WhatsAppGlyph extends StatelessWidget {
  final double size;
  final Color color;

  const _WhatsAppGlyph({
    this.size = 24,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _WhatsAppPainter(color: color),
    );
  }
}

class _WhatsAppPainter extends CustomPainter {
  final Color color;
  const _WhatsAppPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final Paint ringPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.11
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final Path bubblePath = Path()
      ..moveTo(w * 0.21, h * 0.79)
      ..lineTo(w * 0.14, h * 0.89)
      ..lineTo(w * 0.27, h * 0.84)
      ..arcToPoint(
        Offset(w * 0.21, h * 0.79),
        radius: Radius.circular(w * 0.38),
        largeArc: true,
        clockwise: false,
      );

    canvas.drawPath(bubblePath, ringPaint);

    final Paint phonePaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final Path phonePath = Path()
      ..moveTo(w * 0.37, h * 0.33)
      ..quadraticBezierTo(w * 0.34, h * 0.33, w * 0.33, h * 0.37)
      ..quadraticBezierTo(w * 0.31, h * 0.45, w * 0.40, h * 0.56)
      ..quadraticBezierTo(w * 0.50, h * 0.67, w * 0.60, h * 0.65)
      ..quadraticBezierTo(w * 0.65, h * 0.64, w * 0.66, h * 0.60)
      ..lineTo(w * 0.66, h * 0.56)
      ..quadraticBezierTo(w * 0.66, h * 0.54, w * 0.63, h * 0.53)
      ..lineTo(w * 0.58, h * 0.51)
      ..quadraticBezierTo(w * 0.56, h * 0.50, w * 0.55, h * 0.52)
      ..lineTo(w * 0.53, h * 0.54)
      ..quadraticBezierTo(w * 0.47, h * 0.51, w * 0.44, h * 0.46)
      ..lineTo(w * 0.46, h * 0.44)
      ..quadraticBezierTo(w * 0.47, h * 0.42, w * 0.46, h * 0.40)
      ..lineTo(w * 0.44, h * 0.35)
      ..quadraticBezierTo(w * 0.43, h * 0.33, w * 0.41, h * 0.33)
      ..close();

    canvas.drawPath(phonePath, phonePaint);
  }

  @override
  bool shouldRepaint(covariant _WhatsAppPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}