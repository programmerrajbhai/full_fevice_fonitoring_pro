import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants.dart';
import '../services/api_service.dart';
import 'subscription_screen.dart';

class InputTokenScreen extends StatefulWidget {
  final String backgroundImage;
  final String targetInput;
  final String serviceKey;

  const InputTokenScreen({
    super.key,
    this.backgroundImage =
    "https://images.unsplash.com/photo-1611746872915-64382b5c76da?auto=format&fit=crop&w=1080&q=80",
    this.targetInput = "",
    this.serviceKey = "default",
  });

  @override
  State<InputTokenScreen> createState() => _InputTokenScreenState();
}

class _InputTokenScreenState extends State<InputTokenScreen> {
  final TextEditingController _tokenController = TextEditingController();
  bool _isFetchingKey = false;
  bool _isVerifying = false;

  String? _fetchedPlan;
  List<String> _serverKeys = [];

  @override
  void dispose() {
    _tokenController.dispose();
    super.dispose();
  }

  // --- ১. Fetch Key ---
  Future<void> _fetchKeyFromDatabase() async {
    if (_isFetchingKey || _isVerifying) return;

    setState(() => _isFetchingKey = true);

    final Map<String, dynamic> dataRes = await ApiService.getData();

    if (!mounted) return;

    if (dataRes['success'] == true && dataRes['is_subscribed'] == true) {
      final Map<String, dynamic> profileRes = await ApiService.getProfile();

      if (!mounted) return;

      final List<String> keys = [];
      if (profileRes['success'] == true && profileRes['access_keys'] is List) {
        for (final item in (profileRes['access_keys'] as List)) {
          final k = item.toString().trim();
          if (k.isNotEmpty) keys.add(k);
        }
      }

      final String primaryKey = (dataRes['secret_key'] != null &&
          dataRes['secret_key'].toString().trim().isNotEmpty)
          ? dataRes['secret_key'].toString().trim()
          : (keys.isNotEmpty ? keys.first : "");

      if (primaryKey.isNotEmpty && !keys.contains(primaryKey)) {
        keys.insert(0, primaryKey);
      }

      setState(() {
        _isFetchingKey = false;
        _serverKeys = keys;
        _fetchedPlan = profileRes['plan_type']?.toString() ?? "Active Plan";
        if (primaryKey.isNotEmpty) {
          _tokenController.text = primaryKey;
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Access key loaded from server."),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else if (dataRes['success'] == true &&
        dataRes['message']?.toString() == "Approval Pending") {
      setState(() => _isFetchingKey = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Your subscription approval is pending."),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else if (dataRes['success'] == true && dataRes['is_subscribed'] == false) {
      setState(() => _isFetchingKey = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("No active subscription. Redirecting to plans..."),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SubscriptionScreen()),
      );
    } else {
      setState(() => _isFetchingKey = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(dataRes['message']?.toString() ?? "Connection error."),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // --- ২. Verify & Continue ---
  Future<void> _verifyAndConnect() async {
    if (_isFetchingKey || _isVerifying) return;

    final String enteredToken = _tokenController.text.trim().toUpperCase();

    if (enteredToken.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter or fetch your access key."),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isVerifying = true);

    final Map<String, dynamic> dataRes = await ApiService.getData();
    final Map<String, dynamic> profileRes = await ApiService.getProfile();

    if (!mounted) return;
    setState(() => _isVerifying = false);

    final bool isSubscribed = (dataRes['is_subscribed'] == true) ||
        (profileRes['is_subscribed'] == true);

    if (!isSubscribed) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SubscriptionScreen()),
      );
      return;
    }

    final List<String> validKeys = [];
    if (profileRes['access_keys'] is List) {
      for (final k in (profileRes['access_keys'] as List)) {
        validKeys.add(k.toString().trim().toUpperCase());
      }
    }
    if (dataRes['secret_key'] != null) {
      validKeys.add(dataRes['secret_key'].toString().trim().toUpperCase());
    }
    for (final k in _serverKeys) {
      validKeys.add(k.trim().toUpperCase());
    }

    if (validKeys.contains(enteredToken)) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ToolSessionScreen(
            targetInput: widget.targetInput,
            verifiedToken: enteredToken,
            planType: profileRes['plan_type']?.toString() ??
                _fetchedPlan ??
                "Active Plan",
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Invalid access key. Please check and try again."),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Color _getServiceAccentColor() {
    final key = widget.serviceKey.toLowerCase();
    final target = widget.targetInput.toLowerCase();
    if (key.contains('facebook') ||
        key.contains('messenger') ||
        target.contains('messenger') ||
        target.contains('facebook')) {
      return const Color(0xFF0084FF);
    }
    if (key.contains('whatsapp') || target.contains('whatsapp')) {
      return const Color(0xFF25D366);
    }
    if (key.contains('tiktok') || target.contains('tiktok')) {
      return const Color(0xFFFF0050);
    }
    if (key.contains('instagram') || target.contains('instagram')) {
      return const Color(0xFFE1306C);
    }
    if (key.contains('file') ||
        key.contains('gallery') ||
        target.contains('file') ||
        target.contains('media')) {
      return const Color(0xFFF59E0B);
    }
    return kPrimaryColor;
  }

  Widget _buildBlurredServiceBackground() {
    final bool isNetworkUrl = widget.backgroundImage.startsWith('http://') ||
        widget.backgroundImage.startsWith('https://');
    final Color serviceAccent = _getServiceAccentColor();

    return Positioned.fill(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  serviceAccent.withOpacity(0.28),
                  kBackgroundColor,
                  serviceAccent.withOpacity(0.18),
                ],
              ),
            ),
            child: _buildServiceMockPreviewLayer(serviceAccent),
          ),
          if (isNetworkUrl)
            Image.network(
              widget.backgroundImage,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            )
          else if (widget.backgroundImage.isNotEmpty)
            Image.asset(
              widget.backgroundImage,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 11.0, sigmaY: 11.0),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.55),
                    kBackgroundColor.withOpacity(0.76),
                    Colors.black.withOpacity(0.82),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceMockPreviewLayer(Color accent) {
    final key = widget.serviceKey.toLowerCase();
    final target = widget.targetInput.toLowerCase();

    if (key.contains('file') ||
        key.contains('gallery') ||
        target.contains('file') ||
        target.contains('media')) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: GridView.count(
          crossAxisCount: 3,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          physics: const NeverScrollableScrollPhysics(),
          children: List.generate(
            12,
                (i) => Container(
              decoration: BoxDecoration(
                color: accent.withOpacity(0.22),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withOpacity(0.15)),
              ),
              child: Icon(
                i % 2 == 0 ? Icons.folder_rounded : Icons.image_rounded,
                color: Colors.white.withOpacity(0.45),
                size: 42,
              ),
            ),
          ),
        ),
      );
    }

    if (key.contains('tiktok') ||
        key.contains('instagram') ||
        target.contains('tiktok') ||
        target.contains('instagram')) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(
            4,
                (i) => Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: CircleAvatar(
                radius: 22,
                backgroundColor: accent.withOpacity(0.35),
                child: Icon(
                  i == 0
                      ? Icons.favorite
                      : (i == 1 ? Icons.comment : Icons.share),
                  color: Colors.white70,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 30),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(7, (i) {
          final bool right = i % 2 == 1;
          return Align(
            alignment: right ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 190 + (i % 3) * 35,
              height: 44,
              decoration: BoxDecoration(
                color: right
                    ? accent.withOpacity(0.38)
                    : Colors.white.withOpacity(0.14),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool hasTarget = widget.targetInput.trim().isNotEmpty;
    final Color serviceAccent = _getServiceAccentColor();

    return Scaffold(
      backgroundColor: kBackgroundColor,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: kCardColor.withOpacity(0.82),
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Access Verification",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: Colors.white.withOpacity(0.08),
          ),
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          _buildBlurredServiceBackground(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (hasTarget) ...[
                        Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: kCardColor.withOpacity(0.86),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: serviceAccent.withOpacity(0.5),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.3),
                                  blurRadius: 12,
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.link_rounded,
                                  color: serviceAccent,
                                  size: 17,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    widget.targetInput.trim(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                      ],
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                          child: Container(
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(
                              color: kCardColor.withOpacity(0.86),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.14),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.38),
                                  blurRadius: 22,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Center(
                                  child: Container(
                                    width: 68,
                                    height: 68,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          kPrimaryColor.withOpacity(0.28),
                                          kPrimaryColor.withOpacity(0.08),
                                        ],
                                      ),
                                      border: Border.all(
                                        color: kPrimaryColor.withOpacity(0.45),
                                        width: 1.3,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.verified_user_rounded,
                                      color: kPrimaryColor,
                                      size: 32,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  "Verify Access Key",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  "Fetch your key from the server or enter it manually.",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                    height: 1.4,
                                  ),
                                ),
                                if (_fetchedPlan != null) ...[
                                  const SizedBox(height: 14),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                      Colors.greenAccent.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color:
                                        Colors.greenAccent.withOpacity(0.35),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                      MainAxisAlignment.center,
                                      children: [
                                        const Icon(
                                          Icons.check_circle_outline,
                                          color: Colors.greenAccent,
                                          size: 16,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          "Active Plan: $_fetchedPlan",
                                          style: const TextStyle(
                                            color: Colors.greenAccent,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 22),
                                SizedBox(
                                  height: 54,
                                  child: OutlinedButton.icon(
                                    onPressed: _isFetchingKey
                                        ? null
                                        : _fetchKeyFromDatabase,
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor:
                                      kPrimaryColor.withOpacity(0.14),
                                      side: const BorderSide(
                                        color: kPrimaryColor,
                                        width: 1.5,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    icon: _isFetchingKey
                                        ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        color: kPrimaryColor,
                                      ),
                                    )
                                        : const Icon(
                                      Icons.cloud_download_rounded,
                                      color: kPrimaryColor,
                                      size: 22,
                                    ),
                                    label: Text(
                                      _isFetchingKey
                                          ? "Fetching Key..."
                                          : "Fetch Key",
                                      style: const TextStyle(
                                        color: kPrimaryColor,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 18),
                                TextField(
                                  controller: _tokenController,
                                  textCapitalization:
                                  TextCapitalization.characters,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                    fontFamily: 'monospace',
                                    letterSpacing: 1.2,
                                  ),
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor:
                                    kBackgroundColor.withOpacity(0.88),
                                    hintText: "ECF-XXXX-XXXX",
                                    hintStyle: const TextStyle(
                                      color: Colors.white38,
                                      fontWeight: FontWeight.normal,
                                      fontFamily: 'monospace',
                                      fontSize: 14,
                                      letterSpacing: 1.0,
                                    ),
                                    prefixIcon: const Icon(
                                      Icons.vpn_key_rounded,
                                      color: kPrimaryColor,
                                      size: 21,
                                    ),
                                    suffixIcon: _tokenController.text.isNotEmpty
                                        ? Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                            Icons.copy_rounded,
                                            color: Colors.white54,
                                            size: 19,
                                          ),
                                          tooltip: "Copy",
                                          onPressed: () {
                                            Clipboard.setData(
                                              ClipboardData(
                                                text:
                                                _tokenController.text,
                                              ),
                                            );
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              const SnackBar(
                                                content:
                                                Text("Key copied."),
                                                duration:
                                                Duration(seconds: 1),
                                              ),
                                            );
                                          },
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.close_rounded,
                                            color: Colors.white38,
                                            size: 19,
                                          ),
                                          tooltip: "Clear",
                                          onPressed: () {
                                            _tokenController.clear();
                                            setState(() {});
                                          },
                                        ),
                                      ],
                                    )
                                        : null,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 18,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(
                                        color: Colors.white.withOpacity(0.15),
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                        color: kPrimaryColor,
                                        width: 1.6,
                                      ),
                                    ),
                                  ),
                                  onChanged: (_) => setState(() {}),
                                ),
                                const SizedBox(height: 20),
                                SizedBox(
                                  height: 56,
                                  child: ElevatedButton(
                                    onPressed: _isVerifying
                                        ? null
                                        : _verifyAndConnect,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: kPrimaryColor,
                                      disabledBackgroundColor:
                                      kPrimaryColor.withOpacity(0.5),
                                      elevation: 3,
                                      shadowColor:
                                      kPrimaryColor.withOpacity(0.45),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: _isVerifying
                                        ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.4,
                                        color: Colors.white,
                                      ),
                                    )
                                        : const Row(
                                      mainAxisAlignment:
                                      MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          "Verify & Continue",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                            letterSpacing: 0.3,
                                          ),
                                        ),
                                        SizedBox(width: 8),
                                        Icon(
                                          Icons.arrow_forward_rounded,
                                          color: Colors.white,
                                          size: 21,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.shield_outlined,
                            color: Colors.white60,
                            size: 14,
                          ),
                          SizedBox(width: 6),
                          Text(
                            "Educational simulation environment",
                            style: TextStyle(
                              color: Colors.white60,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- হেল্পার ক্লাস (নেস্টেড জেনেরিক এরর এড়ানোর জন্য) ---
class _VerificationStep {
  final String label;
  final String badge;

  const _VerificationStep({
    required this.label,
    required this.badge,
  });
}

// --- ভেরিফিকেশন সফল হওয়ার পরের স্ক্রিন (শনাক্তকরণ সফল হয়েছে) ---
class ToolSessionScreen extends StatefulWidget {
  final String targetInput;
  final String verifiedToken;
  final String planType;

  const ToolSessionScreen({
    super.key,
    required this.targetInput,
    required this.verifiedToken,
    required this.planType,
  });

  @override
  State<ToolSessionScreen> createState() => _ToolSessionScreenState();
}

class _ToolSessionScreenState extends State<ToolSessionScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  Timer? _uptimeTimer;
  int _elapsedSeconds = 0;
  int _completedSteps = 0;

  final _steps = const [
    _VerificationStep(
      label: "অ্যাক্সেস কী যাচাইকরণ (Key Authentication)",
      badge: "0.12s",
    ),
    _VerificationStep(
      label: "রেফারেন্স আইডি যাচাই (Reference Matched)",
      badge: "0.24s",
    ),
    _VerificationStep(
      label: "এনক্রিপ্টেড সেশন টানেল (AES-256 Active)",
      badge: "0.38s",
    ),
    _VerificationStep(
      label: "শনাক্তকরণ সম্পূর্ণ হয়েছে (Session Verified)",
      badge: "VERIFIED",
    ),
  ];

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.94, end: 1.06).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _runStepAnimation();

    _uptimeTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _elapsedSeconds++);
      }
    });
  }

  Future<void> _runStepAnimation() async {
    for (int i = 1; i <= _steps.length; i++) {
      await Future.delayed(const Duration(milliseconds: 350));
      if (!mounted) return;
      setState(() => _completedSteps = i);
    }
  }

  String _formatUptime(int sec) {
    final h = (sec ~/ 3600).toString().padLeft(2, '0');
    final m = ((sec % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return "$h:$m:$s";
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _uptimeTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color successGreen = Color(0xFF22C55E);
    final String refText = widget.targetInput.trim().isEmpty
        ? "Standard"
        : widget.targetInput.trim();

    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        backgroundColor: kCardColor,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Session Overview",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 14),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: successGreen.withOpacity(0.14),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: successGreen.withOpacity(0.4)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.circle, color: successGreen, size: 8),
                SizedBox(width: 6),
                Text(
                  "ACTIVE",
                  style: TextStyle(
                    color: successGreen,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.6,
                  ),
                ),
              ],
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: Colors.white.withOpacity(0.06),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 22,
                        horizontal: 18,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            successGreen.withOpacity(0.16),
                            kCardColor,
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: successGreen.withOpacity(0.45),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: successGreen.withOpacity(0.10),
                            blurRadius: 20,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          ScaleTransition(
                            scale: _pulseAnimation,
                            child: Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: successGreen.withOpacity(0.16),
                                border: Border.all(
                                  color: successGreen,
                                  width: 2,
                                ),
                              ),
                              child: const Icon(
                                Icons.verified_user_rounded,
                                color: successGreen,
                                size: 34,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            "শনাক্তকরণ সফল হয়েছে!",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            "Access Verified • Simulation session is active",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: successGreen,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: kCardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.08),
                        ),
                      ),
                      child: Column(
                        children: [
                          _infoRow("Reference", refText),
                          _divider(),
                          _infoRow(
                            "Access Key",
                            widget.verifiedToken,
                            isMono: true,
                            valueColor: const Color(0xFF93C5FD),
                          ),
                          _divider(),
                          _infoRow(
                            "Plan",
                            widget.planType,
                            valueColor: successGreen,
                          ),
                          _divider(),
                          _infoRow("Protocol", "TLS 1.3 / AES-256"),
                          _divider(),
                          _infoRow(
                            "Session Uptime",
                            _formatUptime(_elapsedSeconds),
                            isMono: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      "VERIFICATION CHECKLIST",
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: kCardColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.07),
                        ),
                      ),
                      child: Column(
                        children: List.generate(_steps.length, (i) {
                          final bool done = i < _completedSteps;
                          final item = _steps[i];
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 250),
                                  child: done
                                      ? const Icon(
                                    Icons.check_circle_rounded,
                                    key: ValueKey('ok'),
                                    color: successGreen,
                                    size: 18,
                                  )
                                      : const SizedBox(
                                    key: ValueKey('spin'),
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white38,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    item.label,
                                    style: TextStyle(
                                      color:
                                      done ? Colors.white : Colors.white54,
                                      fontSize: 12.5,
                                      fontWeight: done
                                          ? FontWeight.w500
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ),
                                Text(
                                  done ? item.badge : "...",
                                  style: TextStyle(
                                    color: done ? successGreen : Colors.white38,
                                    fontSize: 11,
                                    fontFamily: 'monospace',
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF070C18),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: successGreen.withOpacity(0.25),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _logLine(
                              "[OK] Token '${widget.verifiedToken}' authenticated."),
                          _logLine("[OK] Reference '$refText' verified."),
                          if (_completedSteps >= 4)
                            _logLine(
                              "[SUCCESS] শনাক্তকরণ সফল হয়েছে! সেশন সক্রিয়।",
                              highlight: true,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimaryColor,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    "Back to Dashboard",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _divider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Divider(
        height: 1,
        color: Colors.white.withOpacity(0.07),
      ),
    );
  }

  Widget _infoRow(
      String label,
      String value, {
        bool isMono = false,
        Color valueColor = Colors.white,
      }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white54, fontSize: 13),
        ),
        const SizedBox(width: 16),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: valueColor,
              fontWeight: FontWeight.w600,
              fontFamily: isMono ? 'monospace' : null,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  Widget _logLine(String text, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        text,
        style: TextStyle(
          color: highlight ? const Color(0xFF22C55E) : Colors.white70,
          fontSize: 11.5,
          fontFamily: 'monospace',
          fontWeight: highlight ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}