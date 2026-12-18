import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants.dart';
import 'checkout_screen.dart';

class _SubscriptionPlan {
  final String title;
  final String badge;
  final String regularPrice;
  final String offerPrice;
  final String checkoutPrice;
  final String validity;
  final String deviceLimit;
  final String? dailyCredit;
  final bool isPopular;

  const _SubscriptionPlan({
    required this.title,
    required this.badge,
    required this.regularPrice,
    required this.offerPrice,
    required this.checkoutPrice,
    required this.validity,
    required this.deviceLimit,
    this.dailyCredit,
    this.isPopular = false,
  });
}

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  int _selectedPlanIndex = 1; // ডিফল্টভাবে Advanced প্ল্যান হাইলাইট করা

  static const String _guideVideoUrl =


      "https://www.youtube.com/shorts/2jxkyt_QBXQ";

  final List<_SubscriptionPlan> _plans = const [
    _SubscriptionPlan(
      title: "3 Months | Starter",
      badge: "50% OFF",
      regularPrice: "৳6,999",
      offerPrice: "৳3,499",
      checkoutPrice: "3499৳",
      validity: "90 Days",
      deviceLimit: "1 Device",
      dailyCredit: null,
    ),
    _SubscriptionPlan(
      title: "6 Months | Advanced",
      badge: "50% OFF • POPULAR",
      regularPrice: "৳9,999",
      offerPrice: "৳4,999",
      checkoutPrice: "4999৳",
      validity: "180 Days",
      deviceLimit: "180 Devices",
      dailyCredit: "Daily Credit: 1",
      isPopular: true,
    ),
    _SubscriptionPlan(
      title: "1 Year | Ultra Pro",
      badge: "50% OFF",
      regularPrice: "৳13,999",
      offerPrice: "৳6,999",
      checkoutPrice: "6999৳",
      validity: "365 Days",
      deviceLimit: "365 Devices",
      dailyCredit: "Daily Credit: 2",
    ),
    _SubscriptionPlan(
      title: "Lifetime | Ultra Pro Max",
      badge: "50% OFF • BEST VALUE",
      regularPrice: "৳23,999",
      offerPrice: "৳11,999",
      checkoutPrice: "11999৳",
      validity: "Lifetime Access",
      deviceLimit: "Unlimited Devices",
      dailyCredit: "Daily Credit: Unlimited",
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
    const Color offerOrange = Color(0xFFF59E0B);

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

                  // 4. প্যাকেজ কার্ড লিস্ট
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _plans.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      return _buildPlanCard(index, accentGreen, offerOrange);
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
                              "${selectedPlan.validity} • ${selectedPlan.deviceLimit}",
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

  Widget _buildPlanCard(int index, Color accentGreen, Color offerOrange) {
    final bool isSelected = _selectedPlanIndex == index;
    final plan = _plans[index];

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPlanIndex = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? kPrimaryColor.withOpacity(0.12) : kCardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? kPrimaryColor
                : (plan.isPopular
                ? offerOrange.withOpacity(0.35)
                : Colors.white.withOpacity(0.07)),
            width: isSelected ? 1.6 : 1,
          ),
          boxShadow: isSelected
              ? [
            BoxShadow(
              color: kPrimaryColor.withOpacity(0.16),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ]
              : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- টপ রো: রেডিও আইকন + টাইটেল + ৫০% অফ ব্যাজ ---
            Row(
              children: [
                Icon(
                  isSelected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: isSelected ? kPrimaryColor : Colors.white54,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    plan.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: accentGreen.withOpacity(0.16),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: accentGreen.withOpacity(0.45)),
                  ),
                  child: Text(
                    plan.badge,
                    style: TextStyle(
                      color: accentGreen,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // --- প্রাইস রো: অফার প্রাইস + রেগুলার প্রাইস (কাটা) ---
            Padding(
              padding: const EdgeInsets.only(left: 32),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    plan.offerPrice,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    plan.regularPrice,
                    style: const TextStyle(
                      color: Colors.white38,
                      fontSize: 14,
                      decoration: TextDecoration.lineThrough,
                      decorationColor: Colors.redAccent,
                      decorationThickness: 2,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),
            Divider(height: 1, color: Colors.white.withOpacity(0.06)),
            const SizedBox(height: 12),

            // --- ফিচার চিপস: Validity, Device Limit, Daily Credit (যদি থাকে) ---
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildFeatureChip(
                  Icons.calendar_today_rounded,
                  "Validity: ${plan.validity}",
                ),
                _buildFeatureChip(
                  Icons.devices_rounded,
                  plan.deviceLimit,
                ),
                if (plan.dailyCredit != null)
                  _buildFeatureChip(
                    Icons.card_giftcard_rounded,
                    plan.dailyCredit!,
                    highlight: true,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureChip(
      IconData icon,
      String label, {
        bool highlight = false,
      }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: highlight
            ? kPrimaryColor.withOpacity(0.14)
            : kBackgroundColor.withOpacity(0.8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: highlight
              ? kPrimaryColor.withOpacity(0.35)
              : Colors.white.withOpacity(0.06),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 13.5,
            color: highlight ? kPrimaryColor : Colors.white60,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: highlight ? Colors.white : Colors.white70,
              fontSize: 11.5,
              fontWeight: highlight ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}