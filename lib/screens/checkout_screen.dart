import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';
import '../services/api_service.dart';
import '../services/pixel_tracker.dart';

class _PaymentMethodItem {
  final int id;
  final String methodName;
  final String accountType;
  final String number;

  const _PaymentMethodItem({
    required this.id,
    required this.methodName,
    required this.accountType,
    required this.number,
  });

  factory _PaymentMethodItem.fromJson(Map<String, dynamic> json) {
    return _PaymentMethodItem(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      methodName: (json['method_name'] ?? '').toString().trim(),
      accountType: (json['account_type'] ?? '').toString().trim(),
      number: (json['number'] ?? '').toString().trim(),
    );
  }

  int get sortPriority {
    final typeLower = accountType.toLowerCase();
    if (typeLower == 'payment' || typeLower == 'merchant') return 1;
    if (typeLower == 'agent') return 2;
    if (typeLower == 'personal') return 3;
    return 4;
  }

  String get displayLabel =>
      accountType.isNotEmpty ? "$number ($accountType)" : number;

  String get actionInstruction {
    final typeLower = accountType.toLowerCase();
    if (typeLower == 'payment' || typeLower == 'merchant') {
      return "Payment";
    } else if (typeLower == 'agent') {
      return "Cash Out";
    }
    return "Send Money";
  }

  Color get brandColor {
    final nameLower = methodName.toLowerCase();
    if (nameLower.contains('bkash')) {
      return const Color(0xFFE2136E);
    } else if (nameLower.contains('nagad')) {
      return const Color(0xFFF6921E);
    } else if (nameLower.contains('rocket')) {
      return const Color(0xFF8C3494);
    } else if (nameLower.contains('upay')) {
      return const Color(0xFF00A8E8);
    }
    return kPrimaryColor;
  }
}

class CheckoutScreen extends StatefulWidget {
  final String planName;
  final String price;
  final String duration;

  const CheckoutScreen({
    super.key,
    required this.planName,
    required this.price,
    required this.duration,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final TextEditingController _senderNumberController = TextEditingController();
  final TextEditingController _trxIdController = TextEditingController();

  bool _isLoading = false;
  bool _isFetchingMethods = true;
  String? _serverErrorMessage;
  String? _statusReason;
  String _profileName = "Registered Student";

  List<_PaymentMethodItem> _methods = [];
  int _selectedIndex = 0;

  double get _numericPrice {
    final clean = widget.price.replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(clean) ?? 0.0;
  }

  @override
  void initState() {
    super.initState();
    _loadProfileName();
    PixelTracker.trackInitiateCheckout(
      planName: widget.planName,
      amount: _numericPrice,
    );
    _fetchPaymentMethods();
  }

  // প্রোফাইল থেকে অটোমেটিক স্টুডেন্টের নাম লোড করা
  Future<void> _loadProfileName() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedName = prefs.getString('user_name') ??
          prefs.getString('name') ??
          prefs.getString('full_name') ??
          prefs.getString('username') ??
          prefs.getString('user_email') ??
          prefs.getString('email');

      if (savedName != null && savedName.trim().isNotEmpty && mounted) {
        setState(() {
          _profileName = savedName.trim();
        });
      }
    } catch (_) {
      // ডিফল্ট নাম থাকবে
    }
  }

  List<_PaymentMethodItem> _sortMethods(List<_PaymentMethodItem> list) {
    final sorted = List<_PaymentMethodItem>.of(list);
    sorted.sort((a, b) {
      final pCompare = a.sortPriority.compareTo(b.sortPriority);
      if (pCompare != 0) return pCompare;
      return a.id.compareTo(b.id);
    });
    return sorted;
  }

  List<_PaymentMethodItem>? _extractMethodsFromResponse(String body) {
    try {
      final dynamic decoded = json.decode(body);
      List<dynamic>? rawList;

      if (decoded is Map<String, dynamic>) {
        if (decoded['data'] is List) {
          rawList = decoded['data'] as List;
        } else if (decoded['methods'] is List) {
          rawList = decoded['methods'] as List;
        } else if (decoded['payment_methods'] is List) {
          rawList = decoded['payment_methods'] as List;
        }
      } else if (decoded is List) {
        rawList = decoded;
      }

      if (rawList == null) return null;

      return rawList
          .whereType()
          .map((item) =>
          _PaymentMethodItem.fromJson(Map<String, dynamic>.from(item)))
          .where((m) => m.methodName.isNotEmpty && m.number.isNotEmpty)
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> _fetchPaymentMethods({bool showToast = false}) async {
    setState(() {
      _isFetchingMethods = true;
      _serverErrorMessage = null;
      _statusReason = null;
    });

    final Uri endpoint =
    Uri.parse("${ApiService.baseUrl}/get_payment_methods.php");

    try {
      http.Response response = await http
          .post(
        endpoint,
        headers: {"Content-Type": "text/plain; charset=UTF-8"},
        body: jsonEncode({"action": "get_methods"}),
      )
          .timeout(const Duration(seconds: 12));

      if (response.statusCode != 200) {
        response = await http.get(endpoint).timeout(const Duration(seconds: 12));
      }

      if (response.statusCode == 200) {
        final List<_PaymentMethodItem>? loaded =
        _extractMethodsFromResponse(response.body);

        if (!mounted) return;

        if (loaded != null) {
          if (loaded.isEmpty) {
            setState(() {
              _methods = [];
              _selectedIndex = 0;
              _isFetchingMethods = false;
              _serverErrorMessage =
              "No active admission payment accounts are currently available.";
              _statusReason = "Active methods count: 0";
            });
            return;
          }

          setState(() {
            _methods = _sortMethods(loaded);
            if (_selectedIndex >= _methods.length) {
              _selectedIndex = 0;
            }
            _isFetchingMethods = false;
            _serverErrorMessage = null;
            _statusReason = null;
          });

          if (showToast) {
            _showMessage(
              "${_methods.length} admission payment accounts loaded.",
            );
          }
          return;
        } else {
          setState(() {
            _methods = [];
            _isFetchingMethods = false;
            _serverErrorMessage =
            "Unable to parse admission server response.";
            _statusReason = "Invalid JSON response from server";
          });
          return;
        }
      }

      if (!mounted) return;
      setState(() {
        _methods = [];
        _isFetchingMethods = false;
        _serverErrorMessage =
        "Admission server is unreachable right now. Please try again.";
        _statusReason = "Server HTTP ${response.statusCode}";
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _methods = [];
        _isFetchingMethods = false;
        _serverErrorMessage =
        "Network connection issue. Please check your internet and retry.";
        _statusReason = "Network / Connection error";
      });
    }
  }

  _PaymentMethodItem? get _currentMethod {
    if (_methods.isEmpty) return null;
    final safeIdx = _selectedIndex.clamp(0, _methods.length - 1);
    return _methods[safeIdx];
  }

  Future<void> _submitPayment() async {
    final selected = _currentMethod;
    if (selected == null) {
      _showMessage(
        "Admission server is offline. Please try again shortly.",
        isError: true,
      );
      return;
    }

    final senderNumber = _senderNumberController.text.trim();
    final trxId = _trxIdController.text.trim();

    if (senderNumber.isEmpty || trxId.isEmpty) {
      _showMessage(
        "Please enter both Sender Number and Transaction ID.",
        isError: true,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final cleanAmount = widget.price.replaceAll(RegExp(r'[^0-9.]'), '');
      final methodLabel = selected.accountType.isNotEmpty
          ? "${selected.methodName} (${selected.accountType})"
          : selected.methodName;

      // অরিজিনাল API ফরম্যাট রাখা হয়েছে যাতে ব্যাকএন্ডে কোনো এরর না আসে
      final combinedTrxInfo = "$trxId ($senderNumber)";

      final res = await ApiService.submitPayment(
        method: methodLabel,
        amount: cleanAmount.isEmpty ? widget.price : cleanAmount,
        trxInfo: combinedTrxInfo,
        plan: widget.planName,
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (res['success'] == true) {
        PixelTracker.trackPurchase(
          planName: widget.planName,
          amount: _numericPrice,
          paymentMethod: methodLabel,
          trxId: trxId,
          phone: senderNumber,
        );
        _showSuccessDialog();
      } else {
        _showMessage(
          res['message'] ?? "Admission submission failed.",
          isError: true,
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showMessage("Connection Error. Please try again.", isError: true);
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: kCardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Row(
          children: [
            Icon(Icons.verified_rounded, color: Colors.greenAccent),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                "Offline Course Admission Received",
                style: TextStyle(color: Colors.white, fontSize: 17),
              ),
            ),
          ],
        ),
        content: Text(
          "Thank you, $_profileName! Your online admission form for the in-person offline training program has been submitted.\n\nOur academic coordinator will verify your TrxID, confirm your offline class schedule, and enable your Training Simulation Lab access shortly.",
          style: const TextStyle(color: Colors.white70, height: 1.5, fontSize: 13.5),
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text(
                "Return to Training Dashboard",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: isError ? kRedButtonColor : Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildServerUnavailableBox() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 26),
      decoration: BoxDecoration(
        color: kCardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kRedButtonColor.withOpacity(0.45)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: kRedButtonColor.withOpacity(0.14),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.cloud_off_rounded,
              color: kRedButtonColor,
              size: 34,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            "Admission Portal Temporarily Offline",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _serverErrorMessage ??
                "Unable to connect to the admission server right now.",
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          if (_statusReason != null) ...[
            const SizedBox(height: 6),
            Text(
              _statusReason!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white38,
                fontFamily: 'monospace',
                fontSize: 11,
              ),
            ),
          ],
          const SizedBox(height: 18),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: kPrimaryColor,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => _fetchPaymentMethods(showToast: true),
            icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 18),
            label: const Text(
              "Retry Connection",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeMethod = _currentMethod;
    final bool hasMethods = activeMethod != null;

    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        title: const Text(
          "Course Admission Checkout",
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 17.5,
            color: Colors.white,
          ),
        ),
        backgroundColor: kCardColor,
        centerTitle: true,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            tooltip: "Refresh Admission Accounts",
            onPressed: _isFetchingMethods
                ? null
                : () => _fetchPaymentMethods(showToast: true),
            icon: const Icon(Icons.refresh_rounded, color: Colors.white70),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Clear Policy & Program Mode Disclosure Card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF0C4A6E).withOpacity(0.55),
                        kCardColor,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFF38BDF8).withOpacity(0.45),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.school_rounded,
                            color: Color(0xFF38BDF8),
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              "Online Admission for Offline In-Person Course",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "This enrollment registers your seat for our physical/in-person classroom training program. Included with admission, students receive companion app simulation access for practical exercises.",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _infoChip(
                            Icons.how_to_reg_rounded,
                            "Online Seat Registration",
                          ),
                          _infoChip(
                            Icons.location_on_outlined,
                            "Offline Classroom Training",
                          ),
                          _infoChip(
                            Icons.terminal_rounded,
                            "Companion App Simulation",
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // 2. Admission Summary Card (Auto Profile Name সহ)
                const Text(
                  "ADMISSION & PROGRAM SUMMARY",
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: kCardColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: kPrimaryColor.withOpacity(0.35)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Auto-detected Student Profile Row
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0EA5E9).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xFF38BDF8).withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.account_circle_rounded,
                              color: Color(0xFF38BDF8),
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                "Applicant Profile: $_profileName",
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.planName,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  widget.duration,
                                  style: const TextStyle(
                                    color: Colors.white54,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            widget.price,
                            style: const TextStyle(
                              color: Color(0xFF38BDF8),
                              fontWeight: FontWeight.w800,
                              fontSize: 22,
                            ),
                          ),
                        ],
                      ),
                      const Divider(color: Colors.white12, height: 22),
                      const Row(
                        children: [
                          Icon(
                            Icons.check_circle_outline_rounded,
                            color: Color(0xFF4ADE80),
                            size: 15,
                          ),
                          SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              "Includes: Offline In-Person Classes + Educational Simulation Lab Access",
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // 3. Payment Method Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      hasMethods
                          ? "ADMISSION FEE PAYMENT METHOD (${_methods.length})"
                          : "ADMISSION PORTAL STATUS",
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                      ),
                    ),
                    if (_isFetchingMethods)
                      const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: kPrimaryColor,
                        ),
                      )
                    else if (hasMethods)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          "ADMISSIONS OPEN",
                          style: TextStyle(
                            color: Colors.greenAccent,
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),

                if (_isFetchingMethods)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 34),
                    decoration: BoxDecoration(
                      color: kCardColor,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Column(
                      children: [
                        CircularProgressIndicator(color: kPrimaryColor),
                        SizedBox(height: 12),
                        Text(
                          "Loading admission payment details...",
                          style: TextStyle(color: Colors.white60, fontSize: 13),
                        ),
                      ],
                    ),
                  )
                else if (!hasMethods)
                  _buildServerUnavailableBox()
                else ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: kCardColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.white.withOpacity(0.06)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LayoutBuilder(
                            builder: (context, constraints) {
                              const double spacing = 10.0;
                              final double itemWidth =
                                  (constraints.maxWidth - spacing) / 2;

                              return Wrap(
                                spacing: spacing,
                                runSpacing: spacing,
                                children: List.generate(_methods.length, (index) {
                                  return _buildPaymentMethodOption(
                                    index: index,
                                    item: _methods[index],
                                    width: itemWidth,
                                  );
                                }),
                              );
                            },
                          ),
                          const SizedBox(height: 20),
                          RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13.5,
                                height: 1.55,
                              ),
                              children: [
                                const TextSpan(text: "1. Open your "),
                                TextSpan(
                                  text: activeMethod.methodName,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: activeMethod.brandColor,
                                  ),
                                ),
                                const TextSpan(text: " app.\n2. Select the "),
                                TextSpan(
                                  text: activeMethod.actionInstruction,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: kPrimaryColor,
                                  ),
                                ),
                                const TextSpan(
                                    text: " option.\n3. Send course admission fee "),
                                TextSpan(
                                  text: widget.price,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const TextSpan(text: " to this official number:\n"),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          GestureDetector(
                            onTap: () {
                              Clipboard.setData(
                                ClipboardData(text: activeMethod.number),
                              );
                              _showMessage(
                                "Copied admission number: ${activeMethod.number}",
                              );
                            },
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: kBackgroundColor,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color:
                                  activeMethod.brandColor.withOpacity(0.45),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Flexible(
                                    child: Text(
                                      activeMethod.displayLabel,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: activeMethod.brandColor,
                                        fontSize: 16.5,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1.0,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Icon(
                                    Icons.copy_rounded,
                                    color: activeMethod.brandColor,
                                    size: 18,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Center(
                            child: Text(
                              "Tap the number box above to copy",
                              style:
                              TextStyle(color: Colors.white38, fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 22),

                    // 4. Only Sender Number & TrxID Fields
                    const Text(
                      "FEE PAYMENT VERIFICATION",
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 10),

                    TextField(
                      controller: _senderNumberController,
                      keyboardType: TextInputType.phone,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: activeMethod.accountType.isNotEmpty
                            ? "Enter Sender ${activeMethod.methodName} (${activeMethod.accountType}) Number"
                            : "Enter Sender ${activeMethod.methodName} Number",
                        hintStyle:
                        const TextStyle(color: Colors.white30, fontSize: 13),
                        prefixIcon: Icon(
                          Icons.phone_android_rounded,
                          color: activeMethod.brandColor,
                        ),
                        filled: true,
                        fillColor: kCardColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    TextField(
                      controller: _trxIdController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: "Enter Fee Transaction ID (TrxID)",
                        hintStyle:
                        const TextStyle(color: Colors.white30, fontSize: 13),
                        prefixIcon:
                        Icon(Icons.tag_rounded, color: activeMethod.brandColor),
                        filled: true,
                        fillColor: kCardColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 26),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kPrimaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _isLoading ? null : _submitPayment,
                        icon: _isLoading
                            ? const SizedBox.shrink()
                            : const Icon(
                          Icons.how_to_reg_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                        label: _isLoading
                            ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                            : const Text(
                          "Complete Offline Course Admission",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: const Color(0xFF38BDF8)),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodOption({
    required int index,
    required _PaymentMethodItem item,
    required double width,
  }) {
    final bool isSelected = _selectedIndex == index;
    final Color accent = item.brandColor;

    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: width,
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 10),
        decoration: BoxDecoration(
          color: isSelected ? accent.withOpacity(0.18) : kBackgroundColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? accent : Colors.white.withOpacity(0.1),
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isSelected) ...[
                  Icon(Icons.check_circle_rounded, color: accent, size: 15),
                  const SizedBox(width: 5),
                ],
                Flexible(
                  child: Text(
                    item.methodName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.white70,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
            if (item.accountType.isNotEmpty) ...[
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected
                      ? accent.withOpacity(0.28)
                      : Colors.white.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  item.accountType,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.white54,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _senderNumberController.dispose();
    _trxIdController.dispose();
    super.dispose();
  }
}