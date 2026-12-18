import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';
import '../services/api_service.dart';
import 'device_overview_screen.dart';
import 'subscription_screen.dart';
import 'verification_screen.dart';

// =========================================================================
// 🎛️ BACKGROUND BLUR & OPACITY CONTROLLER (এখান থেকে সহজেই কন্ট্রোল করুন)
// =========================================================================
const double kBgBlurSigma = 4.5;     // ব্লার কমাতে 0.0 থেকে 5.0 দিন (0.0 = একদম ক্লিয়ার)
const double kBgDarkOpacity = 0.42;  // কালো শেড কমাতে 0.20 থেকে 0.50 এর মধ্যে রাখুন
const double kBgImageOpacity = 0.92; // ছবির উজ্জ্বলতা (0.1 থেকে 1.0)
// =========================================================================

class InputTokenScreen extends StatefulWidget {
  final String backgroundImage;
  final String targetInput;
  final String? serviceKey;

  const InputTokenScreen({
    super.key,
    required this.backgroundImage,
    required this.targetInput,
    this.serviceKey,
  });

  @override
  State<InputTokenScreen> createState() => _InputTokenScreenState();
}

class _InputTokenScreenState extends State<InputTokenScreen> {
  final TextEditingController _tokenController = TextEditingController();
  bool _isFetchingKey = false;
  bool _isVerifying = false;
  List<String> _serverKeys = [];

  @override
  void dispose() {
    _tokenController.dispose();
    super.dispose();
  }

  // --- সার্ভার থেকে অ্যাক্সেস কী ফেচ করা ---
  Future<void> _fetchKeyFromServer() async {
    setState(() => _isFetchingKey = true);

    try {
      final data = await ApiService.getProfile();
      if (!mounted) return;

      if (data['success'] == true &&
          data['access_keys'] is List &&
          (data['access_keys'] as List).isNotEmpty) {
        final List<String> keys = (data['access_keys'] as List)
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList();

        setState(() {
          _serverKeys = keys;
          _tokenController.text = keys.first;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Access key fetched from server!"),
            backgroundColor: Color(0xFF22C55E),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        _showNoKeyDialog();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Failed to connect server. Enter key manually."),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isFetchingKey = false);
      }
    }
  }

  void _showNoKeyDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kCardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Row(
          children: [
            Icon(Icons.lock_outline_rounded, color: kRedButtonColor),
            SizedBox(width: 10),
            Text(
              "No Active Key Found",
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: const Text(
          "Your account does not have an active Access Key yet. Please activate a package to unlock full access.",
          style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Close", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: kPrimaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SubscriptionScreen()),
              );
            },
            child: const Text(
              "Get Access Key",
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

  // --- কী ভেরিফাই করে সার্ভিস নাম ও কী-সহ VerificationScreen-এ নিয়ে যাওয়া ---
  Future<void> _verifyAndContinue() async {
    final String enteredKey = _tokenController.text.trim();

    if (enteredKey.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter or fetch your Access Key first!"),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isVerifying = true);

    try {
      List<String> validKeys = List.of(_serverKeys);

      if (validKeys.isEmpty) {
        final data = await ApiService.getProfile();
        if (data['success'] == true && data['access_keys'] is List) {
          validKeys = (data['access_keys'] as List)
              .map((e) => e.toString().trim())
              .toList();
        }
      }

      final prefs = await SharedPreferences.getInstance();
      final String? savedLocalKey = prefs.getString('access_key');
      if (savedLocalKey != null && savedLocalKey.isNotEmpty) {
        validKeys.add(savedLocalKey.trim());
      }

      if (!mounted) return;

      final bool isMatch = validKeys.any(
            (k) => k.toLowerCase() == enteredKey.toLowerCase(),
      );

      if (isMatch) {
        await prefs.setString('access_key', enteredKey);
        if (mounted) {
          final Widget nextScreen = widget.serviceKey == 'full_device'
              ? DeviceOverviewScreen(
            targetInput: widget.targetInput,
            accessKey: enteredKey,
          )
              : VerificationScreen(
            serviceKey: widget.serviceKey,
            targetReference: widget.targetInput,
            accessKey: enteredKey,
          );

          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => nextScreen),
          );
        }
      }else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Invalid or Expired Access Key!"),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isVerifying = false);
      }
    }
  }

  // --- ব্যাকগ্রাউন্ড ইমেজ বিল্ডার ---
  Widget _buildBackgroundImage() {
    final String path = widget.backgroundImage.trim();
    final bool isNetwork =
        path.startsWith('http://') || path.startsWith('https://');

    if (isNetwork) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => Image.asset(
          "assets/images/images2.jpg",
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
        ),
      );
    }

    return Image.asset(
      path.isNotEmpty ? path : "assets/images/images2.jpg",
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (_, __, ___) => Image.asset(
        "assets/images/images2.jpg",
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        backgroundColor: kCardColor,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Access Verification",
          style: TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Opacity(
            opacity: kBgImageOpacity.clamp(0.0, 1.0),
            child: _buildBackgroundImage(),
          ),
          BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: kBgBlurSigma,
              sigmaY: kBgBlurSigma,
            ),
            child: Container(
              color: Colors.black.withOpacity(kBgDarkOpacity.clamp(0.0, 1.0)),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: kCardColor.withOpacity(0.92),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.14),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.link_rounded,
                            color: kPrimaryColor,
                            size: 16,
                          ),
                          const SizedBox(width: 7),
                          Flexible(
                            child: Text(
                              widget.targetInput,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(maxWidth: 420),
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: kCardColor.withOpacity(0.92),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.12),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.45),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: kPrimaryColor.withOpacity(0.18),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.verified_user_rounded,
                              color: kPrimaryColor,
                              size: 28,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            "Verify Access Key",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            "Fetch your key from the server or enter it manually.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white60,
                              fontSize: 12.5,
                            ),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            height: 46,
                            child: OutlinedButton.icon(
                              onPressed:
                              _isFetchingKey ? null : _fetchKeyFromServer,
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(
                                  color: kPrimaryColor.withOpacity(0.75),
                                  width: 1.3,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              icon: _isFetchingKey
                                  ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: kPrimaryColor,
                                ),
                              )
                                  : const Icon(
                                Icons.cloud_download_rounded,
                                color: kPrimaryColor,
                                size: 19,
                              ),
                              label: Text(
                                _isFetchingKey ? "Fetching..." : "Fetch Key",
                                style: const TextStyle(
                                  color: kPrimaryColor,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _tokenController,
                            style: const TextStyle(
                              color: Colors.white,
                              fontFamily: 'monospace',
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                            decoration: InputDecoration(
                              hintText: "ECF-XXXX-XXXX",
                              hintStyle: const TextStyle(
                                color: Colors.white38,
                                fontFamily: 'monospace',
                                fontSize: 13.5,
                              ),
                              prefixIcon: const Icon(
                                Icons.vpn_key_rounded,
                                color: kPrimaryColor,
                                size: 19,
                              ),
                              filled: true,
                              fillColor: kBackgroundColor,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 15,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(
                                  color: Colors.white.withOpacity(0.08),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(
                                  color: Colors.white.withOpacity(0.08),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: kPrimaryColor,
                                  width: 1.3,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed:
                              _isVerifying ? null : _verifyAndContinue,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: kPrimaryColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: _isVerifying
                                  ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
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
                                      fontSize: 14.5,
                                    ),
                                  ),
                                  SizedBox(width: 6),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.45),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            color: Colors.white70,
                            size: 13,
                          ),
                          SizedBox(width: 6),
                          Text(
                            "Educational simulation environment",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}