import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants.dart';
import '../services/api_service.dart';
import 'subscription_screen.dart';

class InputTokenScreen extends StatefulWidget {
  final String backgroundImage;
  final String targetInput;

  const InputTokenScreen({
    super.key,
    this.backgroundImage = "assets/images/images2.jpg",
    this.targetInput = "",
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

  // --- ১. Fetch Key: সাবস্ক্রিপশন থাকলে সার্ভার ডেটা প্যাচ হবে, না থাকলে SubscriptionScreen-এ যাবে ---
  Future<void> _fetchKeyFromDatabase() async {
    if (_isFetchingKey || _isVerifying) return;

    setState(() => _isFetchingKey = true);

    final Map<String, dynamic> dataRes = await ApiService.getData();

    if (!mounted) return;

    if (dataRes['success'] == true && dataRes['is_subscribed'] == true) {
      // প্রোফাইল থেকে প্ল্যান ও সব সার্ভার কী প্যাচ করা হচ্ছে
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
        MaterialPageRoute(builder: (_) => SubscriptionScreen()),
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

  // --- ২. Verify & Continue: Access Key যাচাই করে পরের স্ক্রিনে নেওয়া ---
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
        MaterialPageRoute(builder: (_) => SubscriptionScreen()),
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

  @override
  Widget build(BuildContext context) {
    final bool hasTarget = widget.targetInput.trim().isNotEmpty;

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
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: Colors.white.withOpacity(0.06),
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // --- TARGET REFERENCE PILL ---
                  if (hasTarget) ...[
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: kCardColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.08),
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
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                widget.targetInput.trim(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],

                  // --- MAIN CARD ---
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: kCardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.07),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.22),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Shield Badge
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
                                  kPrimaryColor.withOpacity(0.22),
                                  kPrimaryColor.withOpacity(0.06),
                                ],
                              ),
                              border: Border.all(
                                color: kPrimaryColor.withOpacity(0.35),
                                width: 1.2,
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

                        // Title & Subtitle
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
                            color: Colors.white60,
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),

                        // সার্ভার থেকে ডেটা প্যাচ হলে প্ল্যান স্ট্যাটাস দেখাবে
                        if (_fetchedPlan != null) ...[
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.greenAccent.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.greenAccent.withOpacity(0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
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

                        // --- LARGE FETCH KEY BUTTON ---
                        SizedBox(
                          height: 54,
                          child: OutlinedButton.icon(
                            onPressed:
                            _isFetchingKey ? null : _fetchKeyFromDatabase,
                            style: OutlinedButton.styleFrom(
                              backgroundColor: kPrimaryColor.withOpacity(0.10),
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
                              _isFetchingKey ? "Fetching Key..." : "Fetch Key",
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

                        // --- KEY INPUT FIELD ---
                        TextField(
                          controller: _tokenController,
                          textCapitalization: TextCapitalization.characters,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                            fontFamily: 'monospace',
                            letterSpacing: 1.2,
                          ),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: kBackgroundColor,
                            hintText: "ECF-XXXX-XXXX",
                            hintStyle: const TextStyle(
                              color: Colors.white30,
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
                                        text: _tokenController.text,
                                      ),
                                    );
                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(
                                      const SnackBar(
                                        content: Text("Key copied."),
                                        duration: Duration(seconds: 1),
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
                                color: Colors.white.withOpacity(0.12),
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

                        // --- LARGE VERIFY & CONTINUE BUTTON ---
                        SizedBox(
                          height: 56,
                          child: ElevatedButton(
                            onPressed: _isVerifying ? null : _verifyAndConnect,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kPrimaryColor,
                              disabledBackgroundColor:
                              kPrimaryColor.withOpacity(0.5),
                              elevation: 3,
                              shadowColor: kPrimaryColor.withOpacity(0.4),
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
                              mainAxisAlignment: MainAxisAlignment.center,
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

                  const SizedBox(height: 18),

                  // --- FOOTER ---
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.shield_outlined,
                        color: Colors.white38,
                        size: 14,
                      ),
                      SizedBox(width: 6),
                      Text(
                        "Educational simulation environment",
                        style: TextStyle(
                          color: Colors.white38,
                          fontSize: 11,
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
    );
  }
}

// --- ভেরিফিকেশন সফল হওয়ার পরের স্ক্রিন ---
class ToolSessionScreen extends StatelessWidget {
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
  Widget build(BuildContext context) {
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
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: Colors.white.withOpacity(0.06),
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: kCardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.greenAccent.withOpacity(0.25),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.greenAccent.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.check_circle_rounded,
                            color: Colors.greenAccent,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Access Verified",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                "Simulation session is active",
                                style: TextStyle(
                                  color: Colors.greenAccent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Divider(
                      height: 1,
                      color: Colors.white.withOpacity(0.08),
                    ),
                    const SizedBox(height: 16),
                    _infoRow(
                      "Reference",
                      targetInput.isEmpty ? "Standard" : targetInput,
                    ),
                    const SizedBox(height: 12),
                    _infoRow("Access Key", verifiedToken, isMono: true),
                    const SizedBox(height: 12),
                    _infoRow("Plan", planType),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value, {bool isMono = false}) {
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
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontFamily: isMono ? 'monospace' : null,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}