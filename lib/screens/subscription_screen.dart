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
  final String dailyCredit;
  final bool isPopular;

  const _SubscriptionPlan({
    required this.title,
    required this.badge,
    required this.regularPrice,
    required this.offerPrice,
    required this.checkoutPrice,
    required this.validity,
    required this.deviceLimit,
    required this.dailyCredit,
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
      "https://youtube.com/shorts/wStinOoRhow?si=MpbWHC0sQAMpL_RZ";

  final _plans = const [
    _SubscriptionPlan(
      title: "3 Months - Starter",
      badge: "50% OFF",
      regularPrice: "৳6,999",
      offerPrice: "৳3,499",
      checkoutPrice: "3499৳",
      validity: "90 Days",
      deviceLimit: "1 Device",
      dailyCredit: "Standard",
    ),
    _SubscriptionPlan(
      title: "6 Months - Advanced",
      badge: "50% OFF • POPULAR",
      regularPrice: "৳9,999",
      offerPrice: "৳4,999",
      checkoutPrice: "4999৳",
      validity: "180 Days",
      deviceLimit: "180 Devices",
      dailyCredit: "1 Daily Credit",
      isPopular: true,
    ),
    _SubscriptionPlan(
      title: "1 Year - Ultra Pro",
      badge: "50% OFF",
      regularPrice: "৳13,999",
      offerPrice: "৳6,999",
      checkoutPrice: "6999৳",
      validity: "365 Days",
      deviceLimit: "365 Devices",
      dailyCredit: "2 Daily Credits",
    ),
    _SubscriptionPlan(
      title: "Lifetime - Ultra Pro Max",
      badge: "50% OFF • BEST VALUE",
      regularPrice: "৳23,999",
      offerPrice: "৳11,999",
      checkoutPrice: "11999৳",
      validity: "Lifetime Access",
      deviceLimit: "Unlimited Devices",
      dailyCredit: "Unlimited Credits",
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
        _showSnack("ভিডিও লিংক ওপেন করা যায়নি।");
      }
    } catch (_) {
      if (mounted) {
        _showSnack("ভিডিও লিংক ওপেন করতে সমস্যা হচ্ছে।");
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
    const Color offerOrange = Color(0xFFF59E0B);
    const Color accentGreen = Color(0xFF22C55E);

    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        title: const Text(
          "Full Device Monitoring Pro",
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 17,
            color: Colors.white,
          ),
        ),
        backgroundColor: kCardColor,
        centerTitle: true,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // --- ১. ফ্ল্যাশ অফার ব্যানার ---
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          offerOrange.withOpacity(0.22),
                          kCardColor,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: offerOrange.withOpacity(0.5),
                        width: 1.2,
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.local_fire_department_rounded,
                              color: offerOrange,
                              size: 22,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                "LIMITED TIME OFFER: FLAT 50% OFF!",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.amber.shade300,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13.5,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          "সব সাবস্ক্রিপশন প্ল্যানে ৫০% ছাড় চলছে। নিচের গাইড ভিডিও দেখে সহজেই অ্যাক্টিভ করুন।",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 38,
                          child: OutlinedButton.icon(
                            onPressed: _openGuideVideo,
                            style: OutlinedButton.styleFrom(
                              backgroundColor: Colors.redAccent.withOpacity(0.14),
                              side: BorderSide(
                                color: Colors.redAccent.withOpacity(0.6),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            icon: const Icon(
                              Icons.play_circle_fill_rounded,
                              color: Colors.redAccent,
                              size: 19,
                            ),
                            label: const Text(
                              "কিভাবে ব্যবহার করবেন? (ভিডিও গাইড)",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  const Text(
                    "SELECT SUBSCRIPTION PLAN",
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // --- ২. সাবস্ক্রিপশন প্ল্যান কার্ড লিস্ট ---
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

          // --- ৩. বটম চেকআউট বার ---
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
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
                        backgroundColor: kPrimaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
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
                          Text(
                            "Proceed to Secure Checkout",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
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

            // --- প্রাইস রো: রেগুলার প্রাইস (কাটা) + অফার প্রাইস ---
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

            // --- ফিচার চিপস: Validity, Device Limit, Daily Credit ---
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
                  "Limit: ${plan.deviceLimit}",
                ),
                _buildFeatureChip(
                  Icons.bolt_rounded,
                  plan.dailyCredit,
                  highlight: plan.dailyCredit != "Standard",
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