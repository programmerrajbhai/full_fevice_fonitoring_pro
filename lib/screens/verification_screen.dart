import 'dart:async';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

// =========================================================================
// 🔗 VERIFICATION & ADMIN SETTINGS (এখান থেকে সময় ও লিংক পরিবর্তন করুন)
// =========================================================================
const int kTerminalLoadSeconds = 40; // মোট ৪০ সেকেন্ড সিরিয়াল লোডিং সময়
const String kVerifyRedirectUrl = "https://google.com";
const String kAdminContactUrl = "https://wa.me/8801333819608";
// =========================================================================

class VerificationScreen extends StatefulWidget {
  final String? serviceKey;
  final String? targetReference;
  final String? accessKey;

  const VerificationScreen({
    super.key,
    this.serviceKey,
    this.targetReference,
    this.accessKey,
  });

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  Timer? _timer;
  int _elapsedLoadSeconds = 0;      // 0 থেকে 40 সেকেন্ড পর্যন্ত চলবে
  int _remainingProtocolSeconds = 259188; // 71:59:48 (72 Hours)
  int _uptimeSeconds = 1;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_elapsedLoadSeconds < kTerminalLoadSeconds) {
          _elapsedLoadSeconds++;
        }
        if (_remainingProtocolSeconds > 0) {
          _remainingProtocolSeconds--;
        }
        _uptimeSeconds++;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  bool get _isSequenceFinished => _elapsedLoadSeconds >= kTerminalLoadSeconds;

  // --- কোন সার্ভিস থেকে এসেছে তার নাম বের করা ---
  String _resolveServiceName() {
    final String key = (widget.serviceKey ?? "").trim().toLowerCase();

    switch (key) {
      case "full_device":
      case "device":
      case "device_overview":
        return "Device Overview";
      case "google":
      case "location":
      case "live_location":
        return "Live Location Tracking";
      case "facebook":
      case "fb":
        return "Facebook Tools";
      case "whatsapp":
      case "wa":
        return "WhatsApp Tools";
      case "messenger":
        return "Messenger Tools";
      case "instagram":
      case "insta":
        return "Instagram Tools";
      case "imo":
        return "IMO Tools";
      case "telegram":
        return "Telegram Tools";
      case "gallery":
      case "media":
        return "Media & Gallery Viewer";
      case "call_log":
      case "calls":
        return "Call & SMS Logs";
      case "camera":
      case "live_camera":
        return "Live Camera Stream";
      case "screen":
      case "live_screen":
        return "Live Screen Mirror";
      default:
        if (key.isNotEmpty) {
          return key
              .split('_')
              .where((w) => w.isNotEmpty)
              .map((w) => "${w[0].toUpperCase()}${w.substring(1)}")
              .join(' ');
        }
        if (widget.targetReference != null &&
            widget.targetReference!.trim().isNotEmpty) {
          return widget.targetReference!.trim();
        }
        return "Device Overview";
    }
  }

  String _formatDuration(int totalSeconds) {
    final int hours = totalSeconds ~/ 3600;
    final int minutes = (totalSeconds % 3600) ~/ 60;
    final int seconds = totalSeconds % 60;
    return "${hours.toString().padLeft(2, '0')}:"
        "${minutes.toString().padLeft(2, '0')}:"
        "${seconds.toString().padLeft(2, '0')}";
  }

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    try {
      final bool launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Could not open $url"),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error launching $url"),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color bgDark = Color(0xFF0A111A);
    const Color cardDark = Color(0xFF101926);
    const Color alertRed = Color(0xFFEF4444);
    const Color neonGreen = Color(0xFF22C55E);
    const Color amberColor = Color(0xFFF59E0B);
    const Color cyanKey = Color(0xFF38BDF8);

    final String serviceName = _resolveServiceName();
    final String displayKey =
    (widget.accessKey != null && widget.accessKey!.trim().isNotEmpty)
        ? widget.accessKey!.trim()
        : "ECF-FULL-SEC-91A";

    // ৪০ সেকেন্ডকে ৪টি ১০-সেকেন্ডের সিরিয়াল ধাপে ভাগ করা হয়েছে
    final int stepDuration = (kTerminalLoadSeconds / 4).ceil(); // 10s per step
    final int step1End = stepDuration;         // 10s
    final int step2End = stepDuration * 2;     // 20s
    final int step3End = stepDuration * 3;     // 30s
    final int step4End = kTerminalLoadSeconds; // 40s

    final double progressValue =
    (_elapsedLoadSeconds / kTerminalLoadSeconds).clamp(0.0, 1.0);
    final int progressPercent = (progressValue * 100).round();

    return Scaffold(
      backgroundColor: bgDark,
      appBar: AppBar(
        backgroundColor: bgDark,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Session Overview",
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16, top: 12, bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
            decoration: BoxDecoration(
              color: (_isSequenceFinished ? alertRed : amberColor)
                  .withOpacity(0.14),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: (_isSequenceFinished ? alertRed : amberColor)
                    .withOpacity(0.55),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _isSequenceFinished
                      ? Icons.lock_rounded
                      : Icons.sync_rounded,
                  color: _isSequenceFinished ? alertRed : amberColor,
                  size: 12,
                ),
                const SizedBox(width: 5),
                Text(
                  _isSequenceFinished ? "RESTRICTED" : "SCANNING...",
                  style: TextStyle(
                    color: _isSequenceFinished
                        ? const Color(0xFFF87171)
                        : amberColor,
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // =========================================================
                  // ১. TOP STATUS / RESTRICTION BANNER
                  // =========================================================
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 350),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: _isSequenceFinished
                            ? const [Color(0xFF3B1219), Color(0xFF230E15)]
                            : const [Color(0xFF10253E), Color(0xFF0C1829)],
                      ),
                      border: Border.all(
                        color: (_isSequenceFinished ? alertRed : cyanKey)
                            .withOpacity(0.50),
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 62,
                          decoration: BoxDecoration(
                            color: (_isSequenceFinished ? alertRed : cyanKey)
                                .withOpacity(0.14),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: (_isSequenceFinished ? alertRed : cyanKey)
                                  .withOpacity(0.55),
                              width: 1.4,
                            ),
                          ),
                          child: _isSequenceFinished
                              ? const Icon(
                            Icons.shield_outlined,
                            color: Color(0xFFF87171),
                            size: 32,
                          )
                              : const Padding(
                            padding: EdgeInsets.all(15),
                            child: CircularProgressIndicator(
                              strokeWidth: 2.6,
                              color: cyanKey,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _isSequenceFinished
                                    ? "Temporary Access Restriction"
                                    : "Verifying Session Protocols...",
                                style: TextStyle(
                                  color: _isSequenceFinished
                                      ? const Color(0xFFF87171)
                                      : cyanKey,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                _isSequenceFinished
                                    ? "Unusual activity detected. Complete verification within the allowed time to restore access."
                                    : "Running deep security diagnostics (${_elapsedLoadSeconds}s / ${kTerminalLoadSeconds}s). Please wait...",
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // =========================================================
                  // ২. SESSION DETAILS CARD
                  // =========================================================
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardDark,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.07),
                      ),
                    ),
                    child: Column(
                      children: [
                        _buildInfoRow("Access Connect by", serviceName),
                        const SizedBox(height: 13),
                        _buildInfoRow(
                          "Access Key",
                          displayKey,
                          valueColor: cyanKey,
                          isMono: true,
                        ),
                        const SizedBox(height: 13),
                        _buildInfoRow(
                          "Plan",
                          "1 Year - Ultra Pro",
                          valueColor: const Color(0xFF4ADE80),
                        ),
                        const SizedBox(height: 13),
                        _buildInfoRow("Protocol", "TLS 1.3 / AES-256"),
                        const SizedBox(height: 13),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Time Protocol",
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.access_time_rounded,
                                    color: Color(0xFFF87171),
                                    size: 15,
                                  ),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      "${_formatDuration(_remainingProtocolSeconds)} (Verify within 72 Hours)",
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Color(0xFFF87171),
                                        fontSize: 12.2,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 13),
                        _buildInfoRow(
                          "Session Uptime",
                          _formatDuration(_uptimeSeconds),
                          isMono: true,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // =========================================================
                  // ৩. SERIAL VERIFICATION CHECKLIST (ONE BY ONE IN 40s)
                  // =========================================================
                  Padding(
                    padding: const EdgeInsets.only(left: 4, right: 4, bottom: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "VERIFICATION CHECKLIST",
                          style: TextStyle(
                            color: Colors.white60,
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.1,
                          ),
                        ),
                        Text(
                          "$progressPercent% (${_elapsedLoadSeconds}s/${kTerminalLoadSeconds}s)",
                          style: TextStyle(
                            color: _isSequenceFinished ? neonGreen : cyanKey,
                            fontFamily: 'monospace',
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // লাইভ প্রোগ্রেস বার
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: progressValue,
                      minHeight: 5,
                      backgroundColor: Colors.white.withOpacity(0.08),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _isSequenceFinished ? neonGreen : cyanKey,
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: cardDark,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.07),
                      ),
                    ),
                    child: Column(
                      children: [
                        // ধাপ ১: ০ থেকে ১০ সেকেন্ড
                        _buildSerialChecklistItem(
                          isVisible: true,
                          isDone: _elapsedLoadSeconds >= step1End,
                          isPendingFinal: false,
                          title: "অ্যাক্সেস কী যাচাইকরণ (Key Authentication)",
                          doneTimeText: "${step1End}s",
                          runningSeconds:
                          _elapsedLoadSeconds.clamp(0, step1End),
                        ),

                        // ধাপ ২: ১০ সেকেন্ড পর আসবে -> ২০ সেকেন্ডে কমপ্লিট
                        if (_elapsedLoadSeconds >= step1End) ...[
                          const SizedBox(height: 13),
                          _buildSerialChecklistItem(
                            isVisible: true,
                            isDone: _elapsedLoadSeconds >= step2End,
                            isPendingFinal: false,
                            title: "Reference page যাচাই (Reference Matched)",
                            doneTimeText: "${step2End}s",
                            runningSeconds: (_elapsedLoadSeconds - step1End)
                                .clamp(0, stepDuration),
                          ),
                        ],

                        // ধাপ ৩: ২০ সেকেন্ড পর আসবে -> ৩০ সেকেন্ডে কমপ্লিট
                        if (_elapsedLoadSeconds >= step2End) ...[
                          const SizedBox(height: 13),
                          _buildSerialChecklistItem(
                            isVisible: true,
                            isDone: _elapsedLoadSeconds >= step3End,
                            isPendingFinal: false,
                            title:
                            "অ্যাকাউন্ট তথ্য যাচাই (Account Verification)",
                            doneTimeText: "${step3End}s",
                            runningSeconds: (_elapsedLoadSeconds - step2End)
                                .clamp(0, stepDuration),
                          ),
                        ],

                        // ধাপ ৪: ৩০ সেকেন্ড পর আসবে -> ৪০ সেকেন্ডে Pending দেখাবে
                        if (_elapsedLoadSeconds >= step3End) ...[
                          const SizedBox(height: 13),
                          _buildSerialChecklistItem(
                            isVisible: true,
                            isDone: false,
                            isPendingFinal: _elapsedLoadSeconds >= step4End,
                            title: "চূড়ান্ত যাচাইকরণ (Final Verification)",
                            doneTimeText: "Pending",
                            runningSeconds: (_elapsedLoadSeconds - step3End)
                                .clamp(0, stepDuration),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // =========================================================
                  // ৪. SERIAL TERMINAL LOG BOX (একটির পর একটি লাইন আসবে)
                  // =========================================================
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0C141F),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: neonGreen.withOpacity(0.22),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // লাইন ১: শুরুতেই প্রসেসিং -> ১০ সেকেন্ডে [OK]
                        _buildLogLine(
                          tag: _elapsedLoadSeconds >= step1End
                              ? "[OK]"
                              : "[WAIT]",
                          tagColor: _elapsedLoadSeconds >= step1End
                              ? neonGreen
                              : cyanKey,
                          message: _elapsedLoadSeconds >= step1End
                              ? "Token '$displayKey' authenticated."
                              : "Authenticating token '$displayKey'...",
                        ),

                        // লাইন ২: ১০ সেকেন্ড পর আসবে -> ২০ সেকেন্ডে [OK]
                        if (_elapsedLoadSeconds >= step1End) ...[
                          const SizedBox(height: 6),
                          _buildLogLine(
                            tag: _elapsedLoadSeconds >= step2End
                                ? "[OK]"
                                : "[WAIT]",
                            tagColor: _elapsedLoadSeconds >= step2End
                                ? neonGreen
                                : cyanKey,
                            message: _elapsedLoadSeconds >= step2End
                                ? "Access Connect by '$serviceName' verified."
                                : "Matching reference '$serviceName'...",
                          ),
                        ],

                        // লাইন ৩: ২০ সেকেন্ড পর আসবে -> ৩০ সেকেন্ডে [OK]
                        if (_elapsedLoadSeconds >= step2End) ...[
                          const SizedBox(height: 6),
                          _buildLogLine(
                            tag: _elapsedLoadSeconds >= step3End
                                ? "[OK]"
                                : "[WAIT]",
                            tagColor: _elapsedLoadSeconds >= step3End
                                ? neonGreen
                                : cyanKey,
                            message: _elapsedLoadSeconds >= step3End
                                ? "Account security & TLS tunnel verified."
                                : "Checking account security parameters...",
                          ),
                        ],

                        // লাইন ৪: ৩০ সেকেন্ড পর আসবে -> ৪০ সেকেন্ডে [PENDING]
                        if (_elapsedLoadSeconds >= step3End) ...[
                          const SizedBox(height: 6),
                          _buildLogLine(
                            tag: _elapsedLoadSeconds >= step4End
                                ? "[PENDING]"
                                : "[WAIT]",
                            tagColor: amberColor,
                            message: _elapsedLoadSeconds >= step4End
                                ? "Final verification required to unlock access."
                                : "Running final verification check...",
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // =========================================================
                  // ৫. ACTION BUTTONS (৪০ সেকেন্ড শেষ হলেই আনলক হবে)
                  // =========================================================
                  if (!_isSequenceFinished)
                    Container(
                      height: 52,
                      decoration: BoxDecoration(
                        color: cardDark,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: cyanKey.withOpacity(0.30),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: cyanKey,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            "Please wait ${kTerminalLoadSeconds - _elapsedLoadSeconds}s for verification...",
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    // PRIMARY BUTTON: VERIFY NOW -> GOOGLE.COM
                    Container(
                      height: 52,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: const LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            Color(0xFF38BDF8),
                            Color(0xFF3B82F6),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF3B82F6).withOpacity(0.35),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => _launchURL(kVerifyRedirectUrl),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.verified_user_outlined,
                                color: Colors.white,
                                size: 21,
                              ),
                              SizedBox(width: 9),
                              Text(
                                "Verify Now",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 11),

                    // SECONDARY BUTTON: CONTACT ADMIN
                    SizedBox(
                      height: 50,
                      child: OutlinedButton.icon(
                        onPressed: () => _launchURL(kAdminContactUrl),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: const Color(0xFF131C2B),
                          foregroundColor: Colors.white,
                          side: BorderSide(
                            color: Colors.white.withOpacity(0.25),
                            width: 1.1,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(
                          Icons.headset_mic_outlined,
                          color: Colors.white,
                          size: 20,
                        ),
                        label: const Text(
                          "Contact Admin",
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w600,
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
      ),
    );
  }

  Widget _buildInfoRow(
      String label,
      String value, {
        Color valueColor = Colors.white,
        bool isMono = false,
      }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 13,
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: valueColor,
              fontFamily: isMono ? 'monospace' : null,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSerialChecklistItem({
    required bool isVisible,
    required bool isDone,
    required bool isPendingFinal,
    required String title,
    required String doneTimeText,
    required int runningSeconds,
  }) {
    const Color neonGreen = Color(0xFF22C55E);
    const Color amberColor = Color(0xFFF59E0B);
    const Color cyanKey = Color(0xFF38BDF8);

    Widget leadingIcon;
    String trailingLabel;
    Color trailingColor;

    if (isDone) {
      leadingIcon = Container(
        width: 21,
        height: 21,
        decoration: const BoxDecoration(
          color: neonGreen,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.check_rounded,
          color: Color(0xFF0A111A),
          size: 14,
        ),
      );
      trailingLabel = doneTimeText;
      trailingColor = neonGreen;
    } else if (isPendingFinal) {
      leadingIcon = Container(
        width: 21,
        height: 21,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: amberColor, width: 1.5),
        ),
        child: const Icon(
          Icons.access_time_rounded,
          color: amberColor,
          size: 13,
        ),
      );
      trailingLabel = "Pending";
      trailingColor = amberColor;
    } else {
      leadingIcon = const SizedBox(
        width: 21,
        height: 21,
        child: Padding(
          padding: EdgeInsets.all(2),
          child: CircularProgressIndicator(
            strokeWidth: 2.2,
            color: cyanKey,
          ),
        ),
      );
      trailingLabel = "${runningSeconds}s...";
      trailingColor = cyanKey;
    }

    return AnimatedOpacity(
      opacity: isVisible ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 300),
      child: Row(
        children: [
          leadingIcon,
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: isDone || isPendingFinal ? Colors.white : Colors.white70,
                fontSize: 12.8,
                fontWeight:
                isDone || isPendingFinal ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            trailingLabel,
            style: TextStyle(
              color: trailingColor,
              fontFamily: 'monospace',
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogLine({
    required String tag,
    required Color tagColor,
    required String message,
  }) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(
          fontFamily: 'monospace',
          fontSize: 11.5,
          height: 1.4,
        ),
        children: [
          TextSpan(
            text: "$tag ",
            style: TextStyle(
              color: tagColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          TextSpan(
            text: message,
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}