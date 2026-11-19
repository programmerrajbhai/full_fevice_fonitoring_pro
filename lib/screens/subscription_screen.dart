import 'package:flutter/material.dart';
import '../constants.dart';
import 'checkout_screen.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  int _selectedPlanIndex = 0;

  // প্ল্যানের ডেটা (টাইপ ডিক্লেয়ারেশন সিম্পল করা হয়েছে যাতে অপারেটর এরর না আসে)
  final _plans = [
    {"name": "3 Months", "price": "2900৳", "desc": "90 Days Physical Class"},
    {"name": "6 Months", "price": "4900৳", "desc": "180 Days Physical Class"},
    {"name": "1 Year", "price": "6100৳", "desc": "365 Days Physical Class"},
    {"name": "LIFETIME", "price": "12000৳", "desc": "Unlimited Center Access"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        title: const Text(
          "Coaching Admission",
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: Colors.white),
        ),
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
            // --- TOP BANNER ---
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: kCardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.school_outlined, color: kPrimaryColor, size: 32),
                  SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Join Physical Coaching",
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        SizedBox(height: 4),
                        Text(
                          "Register for in-person training and physical practice sessions at our coaching center.",
                          style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.3),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            const Text(
              "SELECT ADMISSION PLAN:",
              style: TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2),
            ),
            const SizedBox(height: 16),

            // --- PLAN CARDS ---
            Row(
              children: [
                Expanded(child: _buildPlanCard(0)),
                const SizedBox(width: 16),
                Expanded(child: _buildPlanCard(1)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildPlanCard(2)),
                const SizedBox(width: 16),
                Expanded(child: _buildPlanCard(3)),
              ],
            ),

            const SizedBox(height: 32),

            // --- SECURE CHECKOUT BUTTON ---
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CheckoutScreen(
                        planName: _plans[_selectedPlanIndex]["name"]!,
                        price: _plans[_selectedPlanIndex]["price"]!,
                        duration: _plans[_selectedPlanIndex]["desc"]!,
                      ),
                    ),
                  );
                },
                child: const Text(
                  "Proceed to Secure Checkout",
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
            ),

            const SizedBox(height: 16),
            const Center(
              child: Text(
                "Payments are for physical coaching center admission and in-person training.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white38, fontSize: 11),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // --- PLAN CARD WIDGET ---
  Widget _buildPlanCard(int index) {
    bool isSelected = _selectedPlanIndex == index;
    var plan = _plans[index];

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPlanIndex = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected ? kPrimaryColor.withOpacity(0.1) : kCardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? kPrimaryColor : Colors.white.withOpacity(0.05),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: isSelected ? kPrimaryColor : Colors.white54,
              size: 24,
            ),
            const SizedBox(height: 12),
            Text(
              plan["name"]!,
              style: const TextStyle(color: Colors.white54, fontSize: 13, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              plan["price"]!,
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              plan["desc"]!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white38, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}