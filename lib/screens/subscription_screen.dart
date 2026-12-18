import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants.dart';
import 'checkout_screen.dart';

class _TrainingTrackPlan {
  final String title;
  final String badge;
  final String regularPrice;
  final String offerPrice;
  final String checkoutPrice;
  final String durationText;
  final String modeText;
  final String trackBadge;
  final IconData modeIcon;
  final Color iconBgColor;
  final Color iconColor;
  final bool isPopular;
  final bool isBestValue;

  const _TrainingTrackPlan({
    required this.title,
    required this.badge,
    required this.regularPrice,
    required this.offerPrice,
    required this.checkoutPrice,
    required this.durationText,
    required this.modeText,
    required this.trackBadge,
    required this.modeIcon,
    required this.iconBgColor,
    required this.iconColor,
    this.isPopular = false,
    this.isBestValue = false,
  });
}

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  int _selectedPlanIndex = 1; // Default: 6 Months - Pro Mentorship

  static const String _guideVideoUrl =
      "https://youtube.com/shorts/wStinOoRhow?si=MpbWHC0sQAMpL_RZ";

  final List<_TrainingTrackPlan> _plans = const [
    _TrainingTrackPlan(
      title: "3 Months - Core Skill Track",
      badge: "50% OFF",
      regularPrice: "৳6,999",
      offerPrice: "৳3,499",
      checkoutPrice: "3499৳",
      durationText: "Duration: 90 Days",
      modeText: "Offline Class + Sim Lab",
      trackBadge: "Core Curriculum",
      modeIcon: Icons.science_outlined,
      iconBgColor: Color(0xFF064E3B),
      iconColor: Color(0xFF34D399),
    ),
    _TrainingTrackPlan(
      title: "6 Months - Pro Mentorship",
      badge: "50% OFF • POPULAR",
      regularPrice: "৳9,999",
      offerPrice: "৳4,999",
      checkoutPrice: "4999৳",
      durationText: "Duration: 180 Days",
      modeText: "Offline Workshop + Sim",
      trackBadge: "Mentorship Track",
      modeIcon: Icons.groups_outlined,
      iconBgColor: Color(0xFF0C4A6E),
      iconColor: Color(0xFF38BDF8),
      isPopular: true,
    ),
    _TrainingTrackPlan(
      title: "1 Year - Advanced Mastery",
      badge: "50% OFF",
      regularPrice: "৳13,999",
      offerPrice: "৳6,999",
      checkoutPrice: "6999৳",
      durationText: "Duration: 365 Days",
      modeText: "In-Person + Case Labs",
      trackBadge: "Full Curriculum",
      modeIcon: Icons.menu_book_outlined,
      iconBgColor: Color(0xFF3B0764),
      iconColor: Color(0xFFC084FC),
    ),
    _TrainingTrackPlan(
      title: "Lifetime - Complete Career Track",
      badge: "50% OFF • BEST VALUE",
      regularPrice: "৳23,999",
      offerPrice: "৳11,999",
      checkoutPrice: "11999৳",
      durationText: "Duration: Lifetime",
      modeText: "Offline & Career Support",
      trackBadge: "All-Access Track",
      modeIcon: Icons.support_agent_outlined,
      iconBgColor: Color(0xFF422006),
      iconColor: Color(0xFFFACC15),
      isBestValue: true,
    ),
  ];

  Future<void> _openGuideVideo() async {
    final Uri uri = Uri.parse(_guideVideoUrl);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        _showSnack("Could not open the video guide link.");
      }
    } catch (_) {
      if (mounted) {
        _showSnack("Error opening the video guide link.");
      }
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedPlan = _plans[_selectedPlanIndex];
    const Color accentGreen = Color(0xFF22C55E);

    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        backgroundColor: kCardColor,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: const Color(0xFF0EA5E9).withOpacity(0.16),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFF38BDF8).withOpacity(0.45),
                ),
              ),
              child: const Icon(
                Icons.school_rounded,
                color: Color(0xFF38BDF8),
                size: 18,
              ),
            ),
            const SizedBox(width: 9),
            const Flexible(
              child: Text(
                "Full Device Monitoring Pro",
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16.5,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 7),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFEAB308),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                "Pro",
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Educational & Training Disclaimer Box
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1B0D).withOpacity(0.65),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: const Color(0xFFEAB308).withOpacity(0.55),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          color: Color(0xFFFACC15),
                          size: 21,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          "Disclaimer",
                          style: TextStyle(
                            color: Color(0xFFFACC15),
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Container(
                          height: 30,
                          width: 1,
                          margin: const EdgeInsets.symmetric(horizontal: 12),
                          color: Colors.white12,
                        ),
                        const Expanded(
                          child: Text(
                            "This app is offered for educational and training purposes on device management and simulation practice.",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11.5,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // 2. YouTube Watch Full Details Box
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF450A0A).withOpacity(0.85),
                          kCardColor,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: const Color(0xFFEF4444).withOpacity(0.45),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 32,
                          decoration: BoxDecoration(
                            color: const Color(0xFFDC2626),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Watch Full Details",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                "View the complete video for offline training & simulation guide.",
                                style: TextStyle(
                                  color: Colors.white60,
                                  fontSize: 11,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: _openGuideVideo,
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black26,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: const Color(0xFFEF4444).withOpacity(0.55),
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.play_circle_outline_rounded,
                                  color: Color(0xFFF87171),
                                  size: 15,
                                ),
                                SizedBox(width: 5),
                                Text(
                                  "Watch on YouTube",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 3. Section Heading
                  const Row(
                    children: [
                      Icon(
                        Icons.layers_rounded,
                        color: Color(0xFF2DD4BF),
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Text(
                        "SELECT TRAINING PROGRAM",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // 4. Training Program Cards
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _plans.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      return _buildPlanCard(index, accentGreen);
                    },
                  ),
                ],
              ),
            ),
          ),

          // 5. Bottom Application Bar
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              decoration: BoxDecoration(
                color: kCardColor,
                border: Border(
                  top: BorderSide(color: Colors.white.withOpacity(0.08)),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.35),
                    blurRadius: 12,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          selectedPlan.title,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            selectedPlan.regularPrice,
                            style: const TextStyle(
                              color: Colors.white38,
                              fontSize: 13,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            selectedPlan.offerPrice,
                            style: const TextStyle(
                              color: accentGreen,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0284C7),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CheckoutScreen(
                              planName: selectedPlan.title,
                              price: selectedPlan.checkoutPrice,
                              duration:
                              "${selectedPlan.durationText} • ${selectedPlan.trackBadge}",
                            ),
                          ),
                        );
                      },
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.edit_document,
                            color: Colors.white,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            "Submit Application",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15.5,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(
                            Icons.arrow_forward_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanCard(int index, Color accentGreen) {
    final bool isSelected = _selectedPlanIndex == index;
    final plan = _plans[index];

    final Color badgeBorder = plan.isBestValue
        ? const Color(0xFFEAB308)
        : accentGreen;
    final Color badgeText = plan.isBestValue
        ? const Color(0xFFFDE047)
        : const Color(0xFF4ADE80);

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPlanIndex = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0A2239) : kCardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF38BDF8)
                : Colors.white.withOpacity(0.08),
            width: isSelected ? 1.7 : 1,
          ),
          boxShadow: isSelected
              ? [
            BoxShadow(
              color: const Color(0xFF0EA5E9).withOpacity(0.20),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ]
              : [],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              isSelected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: isSelected ? const Color(0xFF38BDF8) : Colors.white38,
              size: 22,
            ),
            const SizedBox(width: 10),
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: plan.iconBgColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: plan.iconColor.withOpacity(0.35)),
              ),
              child: Icon(
                Icons.school_rounded,
                color: plan.iconColor,
                size: 21,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          plan.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: badgeBorder.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: badgeBorder.withOpacity(0.6),
                          ),
                        ),
                        child: Text(
                          plan.badge,
                          style: TextStyle(
                            color: badgeText,
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        plan.offerPrice,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        plan.regularPrice,
                        style: const TextStyle(
                          color: Color(0xFFF87171),
                          fontSize: 13,
                          decoration: TextDecoration.lineThrough,
                          decorationColor: Color(0xFFF87171),
                          decorationThickness: 2,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _buildFeatureChip(
                        Icons.calendar_today_rounded,
                        plan.durationText,
                      ),
                      _buildFeatureChip(
                        plan.modeIcon,
                        plan.modeText,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF06B6D4)
                              : const Color(0xFF0F2942),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF67E8F9)
                                : const Color(0xFF1D4ED8).withOpacity(0.45),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.bolt_rounded,
                              size: 12,
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF38BDF8),
                            ),
                            const SizedBox(width: 3),
                            Text(
                              plan.trackBadge,
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF93C5FD),
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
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
  }

  Widget _buildFeatureChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: kBackgroundColor.withOpacity(0.85),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withOpacity(0.07)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12.5,
            color: Colors.white60,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}