import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';
import '../services/api_service.dart';
import 'login_screen.dart';
import 'register_screen.dart';
import 'subscription_screen.dart';

class _PlanQuota {
  final String deviceLimit;
  final String dailyDeviceLimit;
  final String dailyCredit;
  final double usageRatio;
  final String badgeLabel;

  const _PlanQuota({
    required this.deviceLimit,
    required this.dailyDeviceLimit,
    required this.dailyCredit,
    required this.usageRatio,
    required this.badgeLabel,
  });
}

class ProfileScreen extends StatefulWidget {
  final bool? isPremium;
  final VoidCallback? onUpgrade;

  const ProfileScreen({
    super.key,
    this.isPremium,
    this.onUpgrade,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLoading = true;
  bool _isLoggedIn = false;
  bool _obscureKey = true;

  String _userId = "ECF-0000";
  String _username = "User";
  String _phone = "N/A";
  String _joinedDate = "N/A";
  late bool _isSubscribed;
  String _planType = "Basic Access";
  List<String> _accessKeys = [];

  @override
  void initState() {
    super.initState();
    _isSubscribed = widget.isPremium ?? false;
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    if (mounted) {
      setState(() => _isLoading = true);
    }

    final prefs = await SharedPreferences.getInstance();
    final bool isLoggedInFlag = prefs.getBool('is_logged_in') ?? false;
    final String token =
    (prefs.getString('token') ?? prefs.getString('auth_token') ?? '').trim();
    final String savedUser = (prefs.getString('username') ?? '').trim();
    final String savedPhone = (prefs.getString('phone') ?? 'N/A').trim();
    final String savedJoined = (prefs.getString('joined_date') ?? 'N/A').trim();
    final String savedPlan = (prefs.getString('plan_type') ?? '').trim();
    final bool savedSub = prefs.getBool('is_subscribed') ?? false;
    final String savedKey = (prefs.getString('access_key') ?? '').trim();
    final String rawLocalId = (prefs.get('user_id')?.toString() ?? '').trim();

    // লগইন করা আছে কি না যাচাই (শুধু রেজিস্টার করে লগইন না করলে গেস্ট দেখাবে)
    final bool hasLocalSession =
        isLoggedInFlag || token.isNotEmpty || savedUser.isNotEmpty;

    if (!hasLocalSession) {
      if (!mounted) return;
      setState(() {
        _isLoggedIn = false;
        _isLoading = false;
      });
      return;
    }

    // প্রথমেই লোকাল স্টোরেজের আসল আইডি ও তথ্য বসিয়ে নেওয়া
    if (mounted) {
      setState(() {
        _isLoggedIn = true;
        if (rawLocalId.isNotEmpty) {
          _userId =
          rawLocalId.startsWith("ECF-") ? rawLocalId : "ECF-$rawLocalId";
        }
        _username = savedUser.isNotEmpty ? savedUser : "User";
        _phone = savedPhone.isNotEmpty ? savedPhone : "N/A";
        _joinedDate = savedJoined.isNotEmpty ? savedJoined : "N/A";
        _isSubscribed = savedSub || (widget.isPremium ?? false);
        if (savedPlan.isNotEmpty) {
          _planType = savedPlan;
        } else if (_isSubscribed) {
          _planType = "Unlimited Package";
        } else {
          _planType = "Basic Access";
        }
        if (savedKey.isNotEmpty && !_accessKeys.contains(savedKey)) {
          _accessKeys = [savedKey];
        }
      });
    }

    try {
      final data = await ApiService.getProfile();
      if (!mounted) return;

      if (data['success'] == true) {
        final rawId = data['id']?.toString() ?? rawLocalId;
        final List<String> serverKeys = (data['access_keys'] is List)
            ? (data['access_keys'] as List)
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList()
            : [];

        if (serverKeys.isEmpty && savedKey.isNotEmpty) {
          serverKeys.add(savedKey);
        }

        final bool serverSub = (data['is_subscribed'] == 1 ||
            data['is_subscribed'] == true ||
            data['is_subscribed']?.toString() == '1');

        final String resolvedPlan = (data['plan_type'] ?? '').toString().trim();
        final bool finalSub = serverSub || (widget.isPremium ?? false);
        final String finalPlan = resolvedPlan.isNotEmpty
            ? resolvedPlan
            : (finalSub ? "Unlimited Package" : "Basic Access");

        final String finalPhone = (data['phone'] ?? savedPhone).toString();
        final String finalJoined =
        (data['joined_date'] ?? data['created_at'] ?? savedJoined)
            .toString();

        // লোকাল ক্যাশ আপডেট রাখা
        await prefs.setBool('is_subscribed', finalSub);
        await prefs.setString('plan_type', finalPlan);
        if (finalPhone != "N/A") await prefs.setString('phone', finalPhone);
        if (finalJoined != "N/A") {
          await prefs.setString('joined_date', finalJoined);
        }
        if (serverKeys.isNotEmpty) {
          await prefs.setString('access_key', serverKeys.first);
        }

        if (!mounted) return;
        setState(() {
          _isLoggedIn = true;
          if (rawId.isNotEmpty) {
            _userId = rawId.startsWith("ECF-") ? rawId : "ECF-$rawId";
          }
          _username = (data['username'] ?? _username).toString();
          _phone = finalPhone;
          _joinedDate = finalJoined;
          _isSubscribed = finalSub;
          _planType = finalPlan;
          _accessKeys = serverKeys;
          _isLoading = false;
        });
        return;
      } else {
        // সার্ভার থেকে সেশন ইনভ্যালিড বা আনঅথরাইজড বললে গেস্ট মোডে পাঠানো
        final msg = (data['message'] ?? '').toString().toLowerCase();
        if (msg.contains('unauthorized') ||
            msg.contains('not logged') ||
            msg.contains('invalid token') ||
            msg.contains('user not found')) {
          await _clearUserSessionOnly(prefs);
          if (!mounted) return;
          setState(() {
            _isLoggedIn = false;
            _isLoading = false;
          });
          return;
        }
      }
    } catch (_) {
      // অফলাইন থাকলে লোকাল ডেটা দেখাবে
    }

    if (!mounted) return;
    setState(() {
      _isLoading = false;
    });
  }

  /// লগআউটের সময় শুধু ইউজার সেশন মুছবে, pixel_first_install_sent নিরাপদ থাকবে
  Future<void> _clearUserSessionOnly(SharedPreferences prefs) async {
    const sessionKeys = [
      'is_logged_in',
      'token',
      'auth_token',
      'user_id',
      'username',
      'phone',
      'email',
      'joined_date',
      'plan_type',
      'is_subscribed',
      'access_key',
    ];
    for (final key in sessionKeys) {
      await prefs.remove(key);
    }
  }

  // --- প্যাকেজ অনুযায়ী Device Limit, Daily Device Limit ও Daily Credit নির্ধারণ ---
  _PlanQuota _resolveQuotaForPlan() {
    final p = _planType.toLowerCase();
    final bool hasUnlimitedKeyword = p.contains('unlimited') ||
        p.contains('lifetime') ||
        p.contains('ultra') ||
        p.contains('1 year');

    if (!_isSubscribed && !hasUnlimitedKeyword) {
      return const _PlanQuota(
        deviceLimit: "1 Device",
        dailyDeviceLimit: "1 / Day",
        dailyCredit: "10 CR",
        usageRatio: 0.25,
        badgeLabel: "FREE",
      );
    }

    if (hasUnlimitedKeyword) {
      return const _PlanQuota(
        deviceLimit: "Unlimited",
        dailyDeviceLimit: "100 / Day",
        dailyCredit: "1,000 CR",
        usageRatio: 1.0,
        badgeLabel: "UNLIMITED",
      );
    }

    if (p.contains('6 month') || p.contains('advanced') || p.contains('pro')) {
      return const _PlanQuota(
        deviceLimit: "10 Devices",
        dailyDeviceLimit: "30 / Day",
        dailyCredit: "500 CR",
        usageRatio: 0.85,
        badgeLabel: "VIP",
      );
    }

    if (p.contains('3 month') || p.contains('standard')) {
      return const _PlanQuota(
        deviceLimit: "5 Devices",
        dailyDeviceLimit: "15 / Day",
        dailyCredit: "300 CR",
        usageRatio: 0.65,
        badgeLabel: "PRO",
      );
    }

    return const _PlanQuota(
      deviceLimit: "3 Devices",
      dailyDeviceLimit: "5 / Day",
      dailyCredit: "100 CR",
      usageRatio: 0.50,
      badgeLabel: "ACTIVE",
    );
  }

  void _copyText(String value, String label) {
    if (value.isEmpty || value == "N/A" || value == "Not Assigned") return;
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("$label copied to clipboard!"),
        backgroundColor: const Color(0xFF16A34A),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _showQuotaDetailsModal(_PlanQuota quota) {
    const Color neonGreen = Color(0xFF22C55E);

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0E1714),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.analytics_outlined,
                    color: neonGreen,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "$_planType Limits",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                "Allocated quota based on your active subscription package",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white60, fontSize: 12),
              ),
              const SizedBox(height: 18),
              _buildModalQuotaTile(
                icon: Icons.devices_other_rounded,
                title: "Total Device Limit",
                subtitle: "Maximum target devices supported under this plan",
                value: quota.deviceLimit,
              ),
              const SizedBox(height: 10),
              _buildModalQuotaTile(
                icon: Icons.today_rounded,
                title: "Daily Device Limit",
                subtitle: "Maximum device sessions allowed per 24 hours",
                value: quota.dailyDeviceLimit,
              ),
              const SizedBox(height: 10),
              _buildModalQuotaTile(
                icon: Icons.bolt_rounded,
                title: "Daily Credit",
                subtitle: "Auto-refills every 24 hours at 12:00 AM",
                value: quota.dailyCredit,
              ),
              const SizedBox(height: 18),
              if (!_isSubscribed)
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: neonGreen,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      if (widget.onUpgrade != null) {
                        widget.onUpgrade!();
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SubscriptionScreen(),
                          ),
                        );
                      }
                    },
                    child: const Text(
                      "Upgrade Package for Higher Limits",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModalQuotaTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required String value,
  }) {
    const Color neonGreen = Color(0xFF22C55E);

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFF0A100E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: neonGreen.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: neonGreen.withOpacity(0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: neonGreen, size: 20),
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
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.white54, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: const TextStyle(
              color: neonGreen,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void _showAccessKeyVault() {
    const Color neonGreen = Color(0xFF22C55E);

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0E1714),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 16),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.vpn_key_rounded, color: neonGreen, size: 22),
                  SizedBox(width: 8),
                  Text(
                    "Access Key Vault",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (_accessKeys.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 18),
                  child: Text(
                    "No active access keys assigned yet.",
                    style: TextStyle(color: Colors.white60, fontSize: 13),
                  ),
                )
              else
                ..._accessKeys.map(
                      (keyStr) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A100E),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: neonGreen.withOpacity(0.35)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.key_rounded,
                          color: neonGreen,
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            keyStr,
                            style: const TextStyle(
                              color: neonGreen,
                              fontFamily: 'monospace',
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.copy_rounded,
                            color: Colors.white70,
                            size: 18,
                          ),
                          onPressed: () => _copyText(keyStr, "Access Key"),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleLogout() async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kCardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text(
          "System Logout",
          style: TextStyle(
            color: Colors.redAccent,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text(
          "Are you sure you want to logout from your account?",
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              Navigator.pop(ctx);
              final prefs = await SharedPreferences.getInstance();
              await _clearUserSessionOnly(prefs);
              if (!mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
              );
            },
            child: const Text(
              "Logout",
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

  /// লগইন/রেজিস্টার করা না থাকলে এই সুন্দর গেস্ট প্রোফাইল স্ক্রিন দেখাবে
  Widget _buildGuestProfileView() {
    const Color cardSurface = Color(0xFF0E1714);
    const Color neonGreen = Color(0xFF22C55E);
    const Color softPurple = Color(0xFFA78BFA);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // মেইন হিরো কার্ড
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 28),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF132A1E),
                    Color(0xFF0C1512),
                  ],
                ),
                border: Border.all(
                  color: neonGreen.withOpacity(0.35),
                ),
                boxShadow: [
                  BoxShadow(
                    color: neonGreen.withOpacity(0.08),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: 82,
                    height: 82,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: neonGreen.withOpacity(0.12),
                      border: Border.all(
                        color: neonGreen.withOpacity(0.6),
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.lock_person_rounded,
                      color: neonGreen,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: softPurple.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: softPurple.withOpacity(0.45),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.shield_outlined,
                          color: softPurple,
                          size: 13,
                        ),
                        SizedBox(width: 5),
                        Text(
                          "GUEST MODE",
                          style: TextStyle(
                            color: Color(0xFFDDD6FE),
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    "Sign In to View Profile",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Login or create a free account to unlock your subscription dashboard, daily credits, and Access Key Vault.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white60,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // প্রাইমারি Sign In বাটন
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: neonGreen,
                        foregroundColor: Colors.black,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(),
                          ),
                        );
                        _loadProfileData();
                      },
                      icon: const Icon(Icons.login_rounded, size: 20),
                      label: const Text(
                        "Sign In to Account",
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // সেকেন্ডারি Create Account বাটন
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: neonGreen,
                        backgroundColor: neonGreen.withOpacity(0.06),
                        side: BorderSide(
                          color: neonGreen.withOpacity(0.55),
                          width: 1.2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const RegisterScreen(),
                          ),
                        );
                        _loadProfileData();
                      },
                      icon: const Icon(Icons.person_add_alt_1_rounded, size: 20),
                      label: const Text(
                        "Create New Account",
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // লগইন করলে কী কী ফিচার পাওয়া যাবে তার প্রিভিউ কার্ড
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: cardSurface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: neonGreen.withOpacity(0.22),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        color: neonGreen,
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Text(
                        "What You Unlock After Login",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _buildGuestFeatureRow(
                    icon: Icons.workspace_premium_outlined,
                    title: "Subscription & Plan Status",
                    subtitle: "Track active packages and upgrade anytime",
                  ),
                  const SizedBox(height: 12),
                  _buildGuestFeatureRow(
                    icon: Icons.vpn_key_outlined,
                    title: "Private Access Key Vault",
                    subtitle: "Securely store and copy your assigned access keys",
                  ),
                  const SizedBox(height: 12),
                  _buildGuestFeatureRow(
                    icon: Icons.bolt_rounded,
                    title: "Device Limits & Daily Credits",
                    subtitle: "Monitor daily device quota and auto-refill credits",
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGuestFeatureRow({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    const Color neonGreen = Color(0xFF22C55E);

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: neonGreen.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: neonGreen, size: 19),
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
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color bgDark = Color(0xFF070D0B);
    const Color cardSurface = Color(0xFF0E1714);
    const Color neonGreen = Color(0xFF22C55E);
    const Color softPurple = Color(0xFFA78BFA);

    final quota = _resolveQuotaForPlan();
    final String primaryKey =
    _accessKeys.isNotEmpty ? _accessKeys.first : "Not Assigned";

    return Scaffold(
      backgroundColor: bgDark,
      appBar: AppBar(
        backgroundColor: bgDark,
        elevation: 0,
        automaticallyImplyLeading: false,
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: neonGreen.withOpacity(0.12),
                shape: BoxShape.circle,
                border: Border.all(color: neonGreen.withOpacity(0.45)),
              ),
              child: const Icon(
                Icons.person_outline_rounded,
                color: neonGreen,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "My Profile",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    _isLoggedIn
                        ? "Account overview and subscription details"
                        : "Sign in to manage your account",
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 11,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (_isLoggedIn) ...[
            IconButton(
              tooltip: "Refresh Profile",
              onPressed: _loadProfileData,
              icon: const Icon(
                Icons.refresh_rounded,
                color: Colors.white70,
                size: 22,
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Icon(
                Icons.verified_user_outlined,
                color: neonGreen,
                size: 21,
              ),
            ),
          ] else
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Icon(
                Icons.lock_outline_rounded,
                color: Colors.white54,
                size: 21,
              ),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: neonGreen))
          : !_isLoggedIn
          ? _buildGuestProfileView()
          : RefreshIndicator(
        color: neonGreen,
        backgroundColor: cardSurface,
        onRefresh: _loadProfileData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // =======================================================
              // ১. TOP HERO USER PROFILE CARD
              // =======================================================
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF132A1E),
                      Color(0xFF0C1512),
                    ],
                  ),
                  border: Border.all(
                    color: neonGreen.withOpacity(0.35),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border:
                        Border.all(color: neonGreen, width: 2.2),
                      ),
                      child: const CircleAvatar(
                        radius: 34,
                        backgroundColor: Color(0xFF0A100E),
                        backgroundImage:
                        AssetImage("assets/images/image1.jpg"),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  _username,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.verified_rounded,
                                color: Color(0xFF38BDF8),
                                size: 19,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: softPurple.withOpacity(0.16),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: softPurple.withOpacity(0.45),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.workspace_premium_rounded,
                                  color: softPurple,
                                  size: 13,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  _isSubscribed
                                      ? "Premium User"
                                      : "Standard User",
                                  style: const TextStyle(
                                    color: Color(0xFFDDD6FE),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(
                                Icons.circle,
                                color: _isSubscribed
                                    ? neonGreen
                                    : Colors.orangeAccent,
                                size: 8,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _isSubscribed
                                    ? "Active Account"
                                    : "Limited Access",
                                style: TextStyle(
                                  color: _isSubscribed
                                      ? neonGreen
                                      : Colors.orangeAccent,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.calendar_today_outlined,
                                color: Colors.white54,
                                size: 12,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  "Member Since: $_joinedDate",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white60,
                                    fontSize: 11,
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

              const SizedBox(height: 16),

              // =======================================================
              // ২. THREE PACKAGE-BASED QUOTA BOXES (সমান উচ্চতায়)
              // =======================================================
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _buildQuotaCard(
                        icon: Icons.devices_rounded,
                        title: "Device Limit",
                        value: quota.deviceLimit,
                        onTap: () => _showQuotaDetailsModal(quota),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildQuotaCard(
                        icon: Icons.today_rounded,
                        title: "Daily Device Limit",
                        value: quota.dailyDeviceLimit,
                        progressRatio: quota.usageRatio,
                        onTap: () => _showQuotaDetailsModal(quota),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildQuotaCard(
                        icon: Icons.bolt_rounded,
                        title: "Daily Credit",
                        value: quota.dailyCredit,
                        onTap: () => _showQuotaDetailsModal(quota),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // =======================================================
              // ৩. CURRENT PLAN BANNER (TAP TO OPEN ACCESS KEY VAULT)
              // =======================================================
              InkWell(
                onTap: _showAccessKeyVault,
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: const LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Color(0xFF281D45),
                        Color(0xFF3B1E66),
                      ],
                    ),
                    border: Border.all(
                      color: softPurple.withOpacity(0.45),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.workspace_premium_outlined,
                          color: Color(0xFFDDD6FE),
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Current Plan",
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11.5,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _planType,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 5),
                            const Row(
                              children: [
                                Icon(
                                  Icons.check_circle_rounded,
                                  color: neonGreen,
                                  size: 13,
                                ),
                                SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    "Tap to open Access Key Vault",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.32),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color:
                            Colors.amberAccent.withOpacity(0.55),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: Colors.amberAccent,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              quota.badgeLabel,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // =======================================================
              // ৪. ACCOUNT INFORMATION CARD
              // =======================================================
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: cardSurface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: neonGreen.withOpacity(0.28),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: neonGreen,
                          size: 19,
                        ),
                        SizedBox(width: 8),
                        Text(
                          "Account Information",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildAccountRow(
                      icon: Icons.person_outline_rounded,
                      label: "User ID",
                      value: _userId,
                      onCopy: () => _copyText(_userId, "User ID"),
                    ),
                    _buildRowDivider(),
                    _buildAccountRow(
                      icon: Icons.badge_outlined,
                      label: "Username",
                      value: _username,
                      onCopy: () => _copyText(_username, "Username"),
                    ),
                    _buildRowDivider(),
                    _buildAccountRow(
                      icon: Icons.phone_outlined,
                      label: "Phone Number",
                      value: _phone,
                      onCopy: () =>
                          _copyText(_phone, "Phone Number"),
                    ),
                    _buildRowDivider(),
                    Padding(
                      padding:
                      const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.layers_outlined,
                            color: Colors.white54,
                            size: 18,
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            "Access Level",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13.5,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: softPurple.withOpacity(0.16),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: softPurple.withOpacity(0.5),
                              ),
                            ),
                            child: Text(
                              _isSubscribed ? "Premium" : "Basic",
                              style: const TextStyle(
                                color: Color(0xFFDDD6FE),
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _buildRowDivider(),
                    _buildAccountRow(
                      icon: Icons.calendar_month_outlined,
                      label: "Joined Date",
                      value: _joinedDate,
                    ),
                    _buildRowDivider(),
                    Padding(
                      padding:
                      const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.vpn_key_outlined,
                            color: Colors.white54,
                            size: 18,
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            "Primary Access Key",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13.5,
                            ),
                          ),
                          const Spacer(),
                          Flexible(
                            child: Text(
                              _obscureKey &&
                                  primaryKey != "Not Assigned"
                                  ? "••••••••••"
                                  : primaryKey,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: neonGreen,
                                fontFamily: 'monospace',
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          if (primaryKey != "Not Assigned") ...[
                            const SizedBox(width: 8),
                            InkWell(
                              onTap: () => setState(
                                    () => _obscureKey = !_obscureKey,
                              ),
                              child: Icon(
                                _obscureKey
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: neonGreen,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 10),
                            InkWell(
                              onTap: () =>
                                  _copyText(primaryKey, "Access Key"),
                              child: const Icon(
                                Icons.copy_rounded,
                                color: Colors.white60,
                                size: 17,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // =======================================================
              // ৫. SYSTEM LOGOUT BUTTON
              // =======================================================
              SizedBox(
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: _handleLogout,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: const Color(0xFF1F1114),
                    foregroundColor: const Color(0xFFF87171),
                    side: BorderSide(
                      color: Colors.redAccent.withOpacity(0.55),
                      width: 1.2,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.logout_rounded, size: 20),
                  label: const Text(
                    "System Logout",
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuotaCard({
    required IconData icon,
    required String title,
    required String value,
    double? progressRatio,
    required VoidCallback onTap,
  }) {
    const Color cardSurface = Color(0xFF0E1714);
    const Color neonGreen = Color(0xFF22C55E);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 13),
        decoration: BoxDecoration(
          color: cardSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: neonGreen.withOpacity(0.28),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: neonGreen.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Icon(icon, color: neonGreen, size: 14),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: neonGreen,
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white38,
                      size: 16,
                    ),
                  ],
                ),
                if (progressRatio != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: progressRatio,
                            minHeight: 3.5,
                            backgroundColor: Colors.white12,
                            valueColor:
                            const AlwaysStoppedAnimation<Color>(neonGreen),
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        "${(progressRatio * 100).round()}%",
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountRow({
    required IconData icon,
    required String label,
    required String value,
    VoidCallback? onCopy,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: Colors.white54, size: 18),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13.5,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          if (onCopy != null) ...[
            const SizedBox(width: 10),
            InkWell(
              onTap: onCopy,
              child: const Icon(
                Icons.copy_rounded,
                color: Colors.white60,
                size: 17,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRowDivider() {
    return Divider(
      height: 14,
      color: Colors.white.withOpacity(0.06),
    );
  }
}