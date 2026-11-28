import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';
import '../services/api_service.dart';
import 'login_screen.dart';
import 'subscription_screen.dart';

class ProfileScreen extends StatefulWidget {
  final bool isPremium;
  final VoidCallback onUpgrade;

  const ProfileScreen({
    super.key,
    required this.isPremium,
    required this.onUpgrade,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String username = "FETCHING...";
  String userId = "---";
  String phone = "HIDDEN";
  String joinDate = "--/--/----";
  String planType = "Basic Access";
  String planPrice = "0";
  List<dynamic> accessKeys = [];

  bool isLoading = true;
  bool isUserLoggedIn = false;
  bool _showPrimaryKey = false;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final bool loggedIn = prefs.getBool('is_logged_in') ?? false;
    final dynamic storedId = prefs.get('user_id') ?? prefs.get('id');

    if (mounted) {
      setState(() {
        isUserLoggedIn = loggedIn;
        if (storedId != null) {
          userId = "ECF-$storedId";
        }
      });

      if (loggedIn) {
        _fetchProfileData();
      } else {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> _fetchProfileData() async {
    setState(() => isLoading = true);

    final data = await ApiService.getProfile();

    if (mounted) {
      setState(() {
        if (data['success'] == true) {
          username = (data['username'] ?? "UNKNOWN").toString().toUpperCase();
          if (userId == "---") {
            userId = username;
          }
          phone = data['phone']?.toString() ?? "HIDDEN";
          joinDate = data['joined_date']?.toString() ?? "N/A";
          planType = data['plan_type']?.toString() ?? "Basic Access";
          planPrice = data['plan_price']?.toString() ?? "0";
          accessKeys =
          (data['access_keys'] is List) ? (data['access_keys'] as List) : [];

          if (data['is_subscribed'] == true && !widget.isPremium) {
            widget.onUpgrade();
          }
        } else {
          username = "ERROR LOADING";
        }
        isLoading = false;
      });
    }
  }

  void _copyValue(String label, String value) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("$label copied: $value"),
        backgroundColor: const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 1200),
      ),
    );
  }

  void _showAccessKeysDialog() {
    const Color neonGreen = Color(0xFF22C55E);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF0B131E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: neonGreen.withOpacity(0.45)),
        ),
        title: const Row(
          children: [
            Icon(Icons.vpn_key_rounded, color: neonGreen),
            SizedBox(width: 10),
            Text(
              "ACCESS VAULT",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF060B12),
                  border: Border.all(color: neonGreen.withOpacity(0.25)),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "ACTIVE PLAN",
                          style: TextStyle(color: Colors.white54, fontSize: 10),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          planType,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          "PLAN VALUE",
                          style: TextStyle(color: Colors.white54, fontSize: 10),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "৳$planPrice",
                          style: const TextStyle(
                            color: neonGreen,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                "VERIFIED ACCESS KEYS:",
                style: TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.bold,
                  fontSize: 11.5,
                  letterSpacing: 0.6,
                ),
              ),
              const Divider(color: Colors.white10),
              accessKeys.isEmpty
                  ? const Padding(
                padding: EdgeInsets.symmetric(vertical: 20.0),
                child: Center(
                  child: Text(
                    "No Access Keys Found.\nUpgrade Plan to Unlock.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: kRedButtonColor),
                  ),
                ),
              )
                  : SizedBox(
                height: 190,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: accessKeys.length,
                  itemBuilder: (context, index) {
                    final keyStr = accessKeys[index].toString();
                    return Container(
                      margin: const EdgeInsets.symmetric(vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFF060B12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: neonGreen.withOpacity(0.35),
                        ),
                      ),
                      child: ListTile(
                        dense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                        ),
                        title: Text(
                          keyStr,
                          style: const TextStyle(
                            color: neonGreen,
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.copy_rounded,
                            color: Colors.white70,
                            size: 18,
                          ),
                          onPressed: () =>
                              _copyValue("Access Key", keyStr),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "CLOSE",
              style: TextStyle(
                color: Colors.white70,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToSubscription() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SubscriptionScreen()),
    );
    if (result == true || result == null) {
      if (isUserLoggedIn) _fetchProfileData();
    }
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF0B131E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: kRedButtonColor.withOpacity(0.45)),
        ),
        title: const Row(
          children: [
            Icon(Icons.logout_rounded, color: kRedButtonColor),
            SizedBox(width: 10),
            Text(
              "System Logout",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
        content: const Text(
          "Are you sure you want to securely log out from the server?",
          style: TextStyle(color: Colors.white70, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: kRedButtonColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () async {
              Navigator.pop(context);
              final prefs = await SharedPreferences.getInstance();
              await prefs.clear();
              if (mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false,
                );
              }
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

  @override
  Widget build(BuildContext context) {
    final bool isVip = widget.isPremium;
    const Color neonGreen = Color(0xFF22C55E);
    const Color cyberDarkBg = Color(0xFF050A10);
    const Color cyberCardBg = Color(0xFF0A121C);
    const Color royalPurple = Color(0xFFA855F7);

    final String primaryKeyDisplay = accessKeys.isNotEmpty
        ? (_showPrimaryKey ? accessKeys.first.toString() : "••••••••••••")
        : "LOCKED";

    final int keyCount = accessKeys.length;
    final double creditPercent = isVip ? 1.0 : 0.25;

    return Scaffold(
      backgroundColor: cyberDarkBg,
      appBar: AppBar(
        backgroundColor: cyberDarkBg,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: neonGreen.withOpacity(0.12),
                border: Border.all(color: neonGreen.withOpacity(0.45)),
              ),
              child: const Icon(
                Icons.person_outline_rounded,
                color: neonGreen,
                size: 19,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "My Profile",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    "Account overview and subscription details",
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white54,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: isVip ? _showAccessKeysDialog : _navigateToSubscription,
            tooltip: "Security Vault",
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(
                  Icons.notifications_none_rounded,
                  color: Colors.white70,
                  size: 24,
                ),
                Positioned(
                  right: 1,
                  top: 1,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.redAccent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Icon(
              Icons.verified_user_outlined,
              color: isVip ? neonGreen : Colors.white54,
              size: 22,
            ),
          ),
        ],
      ),
      body: !isUserLoggedIn && !isLoading
          ? _buildLoginRequestView()
          : isLoading
          ? const Center(
        child: CircularProgressIndicator(color: neonGreen),
      )
          : RefreshIndicator(
        onRefresh: _fetchProfileData,
        color: neonGreen,
        backgroundColor: cyberCardBg,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // =================================================
              // ১. CYBER HERO PROFILE HEADER
              // =================================================
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      neonGreen.withOpacity(0.14),
                      cyberCardBg,
                      const Color(0xFF071915),
                    ],
                  ),
                  border: Border.all(
                    color: neonGreen.withOpacity(0.32),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: neonGreen.withOpacity(0.08),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // গ্লোয়িং নিয়ন সার্কেল অ্যাভাটার
                    Container(
                      width: 84,
                      height: 84,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: neonGreen,
                          width: 2.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: neonGreen.withOpacity(0.35),
                            blurRadius: 16,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: const CircleAvatar(
                        backgroundColor: cyberDarkBg,
                        backgroundImage:
                        AssetImage("assets/images/image1.jpg"),
                      ),
                    ),
                    const SizedBox(width: 15),

                    // ইউজারনেম + ভেরিফাইড + স্ট্যাটাস
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  username,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.verified_rounded,
                                color: Color(0xFF38BDF8),
                                size: 18,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),

                          // প্রিমিয়াম / স্ট্যান্ডার্ড পিল ব্যাজ
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3.5,
                            ),
                            decoration: BoxDecoration(
                              color: (isVip
                                  ? royalPurple
                                  : Colors.blueGrey)
                                  .withOpacity(0.24),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: (isVip
                                    ? royalPurple
                                    : Colors.blueGrey)
                                    .withOpacity(0.55),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isVip
                                      ? Icons.workspace_premium_rounded
                                      : Icons.shield_outlined,
                                  color: isVip
                                      ? const Color(0xFFD8B4FE)
                                      : Colors.white70,
                                  size: 13,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  isVip
                                      ? "Premium User"
                                      : "Standard User",
                                  style: TextStyle(
                                    color: isVip
                                        ? const Color(0xFFE9D5FF)
                                        : Colors.white70,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 7),

                          // Active Account Dot
                          Row(
                            children: [
                              Icon(
                                Icons.circle,
                                color: isVip
                                    ? neonGreen
                                    : Colors.amberAccent,
                                size: 8,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                isVip
                                    ? "Active Account"
                                    : "Limited Access",
                                style: TextStyle(
                                  color: isVip
                                      ? neonGreen
                                      : Colors.amberAccent,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 4),

                          // Member Since
                          Row(
                            children: [
                              const Icon(
                                Icons.calendar_today_rounded,
                                color: Colors.white54,
                                size: 11.5,
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  "Member Since: $joinDate",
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

              const SizedBox(height: 14),

              // =================================================
              // ২. ৩টি গ্লোয়িং স্ট্যাটাস কার্ড (DEVICES / CREDIT / LIMIT)
              // =================================================
              Row(
                children: [
                  // কার্ড ১: Access Keys / Devices
                  Expanded(
                    child: _buildStatMiniCard(
                      icon: Icons.vpn_key_rounded,
                      title: "Access Keys",
                      mainValue: "$keyCount / ${isVip ? '∞' : '1'}",
                      accentColor: neonGreen,
                      onTap: isVip
                          ? _showAccessKeysDialog
                          : _navigateToSubscription,
                    ),
                  ),
                  const SizedBox(width: 10),

                  // কার্ড ২: Plan Value / Credit
                  Expanded(
                    child: _buildStatMiniCard(
                      icon: Icons.layers_rounded,
                      title: "Plan Value",
                      mainValue: "৳$planPrice",
                      accentColor: neonGreen,
                      progressValue: creditPercent,
                      progressLabel: isVip ? "100%" : "25%",
                      onTap: _navigateToSubscription,
                    ),
                  ),
                  const SizedBox(width: 10),

                  // কার্ড ৩: Clearance Level
                  Expanded(
                    child: _buildStatMiniCard(
                      icon: Icons.speed_rounded,
                      title: "Clearance",
                      mainValue: isVip ? "VIP" : "FREE",
                      accentColor:
                      isVip ? neonGreen : Colors.amberAccent,
                      onTap: isVip
                          ? _showAccessKeysDialog
                          : _navigateToSubscription,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // =================================================
              // ৩. CURRENT PLAN PURPLE GLOW BANNER CARD
              // =================================================
              GestureDetector(
                onTap: isVip
                    ? _showAccessKeysDialog
                    : _navigateToSubscription,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: isVip
                          ? [
                        neonGreen.withOpacity(0.16),
                        royalPurple.withOpacity(0.24),
                        const Color(0xFF1E1035),
                      ]
                          : [
                        const Color(0xFF1F1224),
                        kRedButtonColor.withOpacity(0.22),
                      ],
                    ),
                    border: Border.all(
                      color: isVip
                          ? royalPurple.withOpacity(0.65)
                          : kRedButtonColor.withOpacity(0.55),
                      width: 1.3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (isVip
                            ? royalPurple
                            : kRedButtonColor)
                            .withOpacity(0.16),
                        blurRadius: 16,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: (isVip
                              ? royalPurple
                              : kRedButtonColor)
                              .withOpacity(0.22),
                          border: Border.all(
                            color: (isVip
                                ? royalPurple
                                : kRedButtonColor)
                                .withOpacity(0.55),
                          ),
                        ),
                        child: Icon(
                          isVip
                              ? Icons.workspace_premium_rounded
                              : Icons.lock_open_rounded,
                          color: isVip
                              ? const Color(0xFFD8B4FE)
                              : Colors.amberAccent,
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
                                color: Colors.white60,
                                fontSize: 11.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              planType,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  isVip
                                      ? Icons.verified_rounded
                                      : Icons.bolt_rounded,
                                  color: isVip
                                      ? neonGreen
                                      : Colors.amberAccent,
                                  size: 13,
                                ),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    isVip
                                        ? "Tap to open Access Key Vault"
                                        : "Tap here to unlock 50% OFF VIP Plans",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: isVip
                                          ? Colors.white70
                                          : Colors.amberAccent,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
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
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.35),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: (isVip
                                ? royalPurple
                                : Colors.amberAccent)
                                .withOpacity(0.6),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.star_rounded,
                              color: isVip
                                  ? Colors.amberAccent
                                  : Colors.amber,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              isVip ? "VIP" : "UPGRADE",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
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

              // =================================================
              // ৪. ACCOUNT INFORMATION CARD (WITH COPY & EYE TOGGLE)
              // =================================================
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cyberCardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: neonGreen.withOpacity(0.24),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: neonGreen,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          "Account Information",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Divider(
                      height: 1,
                      color: Colors.white.withOpacity(0.07),
                    ),
                    _buildAccountInfoRow(
                      icon: Icons.person_outline_rounded,
                      label: "User ID",
                      value: userId,
                      canCopy: true,
                    ),
                    _buildAccountInfoRow(
                      icon: Icons.badge_outlined,
                      label: "Username",
                      value: username,
                      canCopy: true,
                    ),
                    _buildAccountInfoRow(
                      icon: Icons.phone_outlined,
                      label: "Phone Number",
                      value: phone,
                      canCopy: phone != "HIDDEN",
                    ),
                    _buildAccountInfoRow(
                      icon: Icons.layers_outlined,
                      label: "Access Level",
                      value: isVip ? "Premium" : "Restricted",
                      isPill: true,
                      pillColor:
                      isVip ? royalPurple : kRedButtonColor,
                    ),
                    _buildAccountInfoRow(
                      icon: Icons.calendar_month_outlined,
                      label: "Joined Date",
                      value: joinDate,
                    ),
                    _buildAccountInfoRow(
                      icon: Icons.vpn_key_outlined,
                      label: "Primary Access Key",
                      value: primaryKeyDisplay,
                      isMono: true,
                      valueColor: isVip ? neonGreen : Colors.white54,
                      trailingWidget: accessKeys.isNotEmpty
                          ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          InkWell(
                            onTap: () {
                              setState(() {
                                _showPrimaryKey =
                                !_showPrimaryKey;
                              });
                            },
                            child: Icon(
                              _showPrimaryKey
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: neonGreen,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 10),
                          InkWell(
                            onTap: () => _copyValue(
                              "Access Key",
                              accessKeys.first.toString(),
                            ),
                            child: const Icon(
                              Icons.copy_rounded,
                              color: Colors.white54,
                              size: 16,
                            ),
                          ),
                        ],
                      )
                          : null,
                      isLast: true,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // =================================================
              // ৫. SYSTEM LOGOUT BUTTON (RED BORDER GLOW)
              // =================================================
              SizedBox(
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: _handleLogout,
                  style: OutlinedButton.styleFrom(
                    backgroundColor:
                    kRedButtonColor.withOpacity(0.12),
                    side: BorderSide(
                      color: kRedButtonColor.withOpacity(0.65),
                      width: 1.3,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(
                    Icons.logout_rounded,
                    color: Color(0xFFF87171),
                    size: 20,
                  ),
                  label: const Text(
                    "System Logout",
                    style: TextStyle(
                      color: Color(0xFFF87171),
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      letterSpacing: 0.4,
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

  Widget _buildStatMiniCard({
    required IconData icon,
    required String title,
    required String mainValue,
    required Color accentColor,
    double? progressValue,
    String? progressLabel,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: const Color(0xFF0A121C),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accentColor.withOpacity(0.32)),
          boxShadow: [
            BoxShadow(
              color: accentColor.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Icon(icon, color: accentColor, size: 15),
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
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    mainValue,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: accentColor,
                      fontSize: 15,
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
            if (progressValue != null) ...[
              const SizedBox(height: 7),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progressValue,
                        minHeight: 4,
                        backgroundColor: Colors.white12,
                        valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                      ),
                    ),
                  ),
                  if (progressLabel != null) ...[
                    const SizedBox(width: 5),
                    Text(
                      progressLabel,
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 9.5,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAccountInfoRow({
    required IconData icon,
    required String label,
    required String value,
    bool canCopy = false,
    bool isPill = false,
    bool isMono = false,
    Color? pillColor,
    Color valueColor = Colors.white,
    Widget? trailingWidget,
    bool isLast = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(
          bottom: BorderSide(color: Colors.white.withOpacity(0.05)),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white54, size: 17),
          const SizedBox(width: 10),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12.5,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: isPill
                  ? Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: (pillColor ?? kPrimaryColor).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: (pillColor ?? kPrimaryColor).withOpacity(0.6),
                  ),
                ),
                child: Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
                  : Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: TextStyle(
                  color: valueColor,
                  fontFamily: isMono ? 'monospace' : null,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          if (trailingWidget != null) ...[
            const SizedBox(width: 10),
            trailingWidget,
          ] else if (canCopy) ...[
            const SizedBox(width: 8),
            InkWell(
              onTap: () => _copyValue(label, value),
              child: const Icon(
                Icons.copy_rounded,
                color: Colors.white54,
                size: 16,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLoginRequestView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_outline, size: 80, color: Colors.white24),
            const SizedBox(height: 20),
            const Text(
              "Authentication Required",
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              "You must be logged in to view your profile and manage access settings.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white54,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.login, color: Colors.white),
                label: const Text(
                  "Go to Login",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}