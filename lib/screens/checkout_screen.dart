import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants.dart';
import '../services/api_service.dart';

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
  String _selectedMethod = 'bKash';
  bool _isLoading = false;

  final String _bkashNumber = "01355861973 (Personal)";
  final String _nagadNumber = "01333819608 (Personal)";

  // --- আসল পেমেন্ট সাবমিট হ্যান্ডলার ---
  Future<void> _submitPayment() async {
    final senderNumber = _senderNumberController.text.trim();
    final trxId = _trxIdController.text.trim();

    if (senderNumber.isEmpty || trxId.isEmpty) {
      _showMessage("Please enter both Sender Number and Transaction ID.", isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      // "2900৳" থেকে শুধু সংখ্যা "2900" আলাদা করা
      final cleanAmount = widget.price.replaceAll(RegExp(r'[^0-9.]'), '');
      // TrxID এবং Sender Number একসাথে পাঠানো (যাতে অ্যাডমিন প্যানেলে দুটোই দেখা যায়)
      final combinedTrxInfo = "$trxId ($senderNumber)";

      final res = await ApiService.submitPayment(
        method: _selectedMethod,
        amount: cleanAmount.isEmpty ? widget.price : cleanAmount,
        trxInfo: combinedTrxInfo,
        plan: widget.planName,
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (res['success'] == true) {
        _showSuccessDialog();
      } else {
        _showMessage(res['message'] ?? "Payment submission failed.", isError: true);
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 10),
            Text("Payment Received", style: TextStyle(color: Colors.white, fontSize: 18)),
          ],
        ),
        content: const Text(
          "Your payment details have been submitted successfully. Our admin will verify the TrxID and activate your physical coaching access shortly.",
          style: TextStyle(color: Colors.white70, height: 1.5, fontSize: 14),
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimaryColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Go back to packages
                Navigator.pop(context); // Go back to dashboard
              },
              child: const Text("Back to Dashboard", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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

  @override
  Widget build(BuildContext context) {
    String currentNumber = _selectedMethod == 'bKash' ? _bkashNumber : _nagadNumber;
    String rawCopyNumber = _selectedMethod == 'bKash' ? "01355861973" : "01333819608";

    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        title: const Text("Secure Checkout", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: Colors.white)),
        backgroundColor: kCardColor,
        centerTitle: true,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- ORDER SUMMARY ---
            const Text("ORDER SUMMARY", style: TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: kCardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: kPrimaryColor.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.planName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text(widget.duration, style: const TextStyle(color: Colors.white54, fontSize: 13)),
                    ],
                  ),
                  Text(widget.price, style: const TextStyle(color: kPrimaryColor, fontWeight: FontWeight.bold, fontSize: 22)),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // --- PAYMENT INSTRUCTIONS ---
            const Text("PAYMENT INSTRUCTIONS", style: TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: kCardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _buildPaymentMethodOption('bKash'),
                      const SizedBox(width: 16),
                      _buildPaymentMethodOption('Nagad'),
                    ],
                  ),
                  const SizedBox(height: 20),
                  RichText(
                    text: TextSpan(
                      style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
                      children: [
                        const TextSpan(text: "1. Go to your "),
                        TextSpan(text: _selectedMethod, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                        const TextSpan(text: " app.\n2. Use the "),
                        const TextSpan(text: "Send Money", style: TextStyle(fontWeight: FontWeight.bold, color: kPrimaryColor)),
                        const TextSpan(text: " option.\n3. Send exactly "),
                        TextSpan(text: widget.price, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                        const TextSpan(text: " to this number:\n\n"),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: rawCopyNumber));
                      _showMessage("Number copied: $rawCopyNumber");
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: kBackgroundColor, borderRadius: BorderRadius.circular(8)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            currentNumber,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: kPrimaryColor, fontSize: 17, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.copy, color: kPrimaryColor, size: 18),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // --- PAYMENT FORM ---
            const Text("VERIFY PAYMENT", style: TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
            const SizedBox(height: 10),
            TextField(
              controller: _senderNumberController,
              keyboardType: TextInputType.phone,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Enter Sender $_selectedMethod Number",
                hintStyle: const TextStyle(color: Colors.white30),
                prefixIcon: const Icon(Icons.phone_android, color: kPrimaryColor),
                filled: true,
                fillColor: kCardColor,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _trxIdController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Enter Transaction ID (TrxID)",
                hintStyle: const TextStyle(color: Colors.white30),
                prefixIcon: const Icon(Icons.tag, color: kPrimaryColor),
                filled: true,
                fillColor: kCardColor,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 32),

            // --- SUBMIT BUTTON ---
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: _isLoading ? null : _submitPayment,
                child: _isLoading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text("Verify & Submit Payment", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodOption(String method) {
    bool isSelected = _selectedMethod == method;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedMethod = method),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? kPrimaryColor.withOpacity(0.2) : kBackgroundColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: isSelected ? kPrimaryColor : Colors.white.withOpacity(0.1)),
          ),
          child: Center(
            child: Text(
              method,
              style: TextStyle(
                color: isSelected ? kPrimaryColor : Colors.white54,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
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