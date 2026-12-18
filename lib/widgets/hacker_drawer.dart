import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';
import '../screens/login_screen.dart';
import '../screens/input_token_screen.dart';
import '../screens/support_screen.dart';
import '../screens/legal_screen.dart';
import 'hacker_loading.dart';

class HackerDrawer extends StatefulWidget {
  const HackerDrawer({super.key});

  @override
  State<HackerDrawer> createState() => _HackerDrawerState();
}

class _HackerDrawerState extends State<HackerDrawer> {
  String username = "User";

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      username = prefs.getString('username') ?? "User";
    });
  }

  // প্রতিটি সার্ভিসের জন্য assets/images/ থেকে নির্ভুল ইমেজ ম্যাপিং
  String _getServiceBackgroundAsset(String serviceKey) {
    switch (serviceKey) {
      case 'messenger':
        return 'assets/images/WhatsApp Image 2026-11-28 at 22.22.24.jpeg';
      case 'whatsapp':
        return 'assets/images/WhatsApp Image 2026-11-28 at 22.22.25.jpeg';
      case 'telegram':
        return 'assets/images/WhatsApp Image 2026-11-28 at 22.26.37.jpeg';
      case 'imo':
        return 'assets/images/WhatsApp Image 2026-11-28 at 22.22.27.jpeg';
      case 'instagram':
        return 'assets/images/WhatsApp Image 2026-11-28 at 22.22.26 (1).jpeg';
      case 'facebook':
        return 'assets/images/WhatsApp Image 2026-11-28 at 22.22.26.jpeg';
      case 'tiktok':
        return 'assets/images/WhatsApp Image 2026-11-28 at 22.22.27 (1).jpeg';
      case 'full_device':
        return 'assets/images/WhatsApp Image 2026-11-28 at 22.22.29 (2).jpeg';
      case 'remote':
        return 'assets/images/WhatsApp Image 2026-11-28 at 22.22.29 (1).jpeg';
      case 'file_manager':
        return 'assets/images/WhatsApp Image 2026-11-28 at 22.22.29.jpeg';
      case 'gallery':
        return 'assets/images/WhatsApp Image 2026-11-28 at 22.22.28 (2).jpeg';
      case 'google':
        return 'assets/images/WhatsApp Image 2026-11-28 at 22.22.28.jpeg';
      case 'call_logs':
        return 'assets/images/WhatsApp Image 2026-11-28 at 22.22.28 (1).jpeg';
      case 'camera':
        return 'assets/images/WhatsApp Image 2026-11-28 at 22.22.27 (2).jpeg';
      default:
        return 'assets/images/images2.jpg';
    }
  }

  void _handleMenuAction(
      BuildContext context,
      String serviceKey,
      String serviceTitle,
      ) async {
    final navigator = Navigator.of(context);
    navigator.pop(); // Close Drawer

    if (serviceKey == 'support') {
      navigator.push(
        MaterialPageRoute(builder: (_) => const SupportScreen()),
      );
      return;
    }

    if (serviceKey == 'privacy') {
      navigator.push(
        MaterialPageRoute(
          builder: (_) => const LegalScreen(initialTabIndex: 0),
        ),
      );
      return;
    }
    if (serviceKey == 'terms') {
      navigator.push(
        MaterialPageRoute(
          builder: (_) => const LegalScreen(initialTabIndex: 1),
        ),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final bool isLoggedIn = prefs.getBool('is_logged_in') ?? false;

    if (!isLoggedIn) {
      if (!isLoggedIn) {
        if (mounted) _showLoginRequiredDialog(context);
      } else {
        final String bgAsset = _getServiceBackgroundAsset(serviceKey);
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => HackerLoading(
            statusText: "Initializing $serviceTitle...",
            message: "Module: ${serviceKey.toUpperCase()}",
            durationSeconds: 35,
          ),
        );
        await Future.delayed(const Duration(seconds: 35));
        if (!context.mounted) return;
        navigator.pop();
        navigator.push(
          MaterialPageRoute(
            builder: (_) => InputTokenScreen(
              backgroundImage: bgAsset,
              targetInput: serviceTitle,
              serviceKey: serviceKey,
            ),
          ),
        );
      }
    } else {
      final String bgAsset = _getServiceBackgroundAsset(serviceKey);
      navigator.push(
        MaterialPageRoute(
          builder: (_) => _ToolTerminalScreen(
            serviceKey: serviceKey,
            serviceTitle: serviceTitle,
            backgroundImage: bgAsset,
          ),
        ),
      );
    }
  }

  void _handleLogout(BuildContext context) async {
    final navigator = Navigator.of(context);
    navigator.pop();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kCardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text(
          "End Session?",
          style: TextStyle(color: kRedButtonColor, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          "Are you sure you want to end your current session?",
          style: TextStyle(color: Colors.white70),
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
              navigator.pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
              );
            },
            child: const Text(
              "End Session",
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

  void _showLoginRequiredDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kCardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text(
          "Authentication Required",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          "Please login to access these tools.",
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: kPrimaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
            child: const Text("Login", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        decoration: const BoxDecoration(
          color: kBackgroundColor,
        ),
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(top: 10),
                children: [
                  _buildSectionTitle("SUPPORT & LEGAL"),
                  _buildMenuItem(
                    context,
                    icon: Icons.help_outline,
                    title: "Help & Tutorials",
                    serviceKey: 'support',
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.privacy_tip_outlined,
                    title: "Privacy Policy",
                    serviceKey: 'privacy',
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.description_outlined,
                    title: "Terms & Conditions",
                    serviceKey: 'terms',
                  ),

                  _buildDivider(),

                  _buildSectionTitle("COMMUNICATION TOOLS"),
                  _buildMenuItem(
                    context,
                    icon: Icons.message_outlined,
                    title: "Messenger Tools",
                    serviceKey: 'messenger',
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.chat_bubble_outline,
                    title: "WhatsApp Tools",
                    serviceKey: 'whatsapp',
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.send_outlined,
                    title: "Telegram Tools",
                    serviceKey: 'telegram',
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.video_call_outlined,
                    title: "IMO Tools",
                    serviceKey: 'imo',
                  ),

                  _buildDivider(),

                  _buildSectionTitle("SOCIAL MEDIA TOOLS"),
                  _buildMenuItem(
                    context,
                    icon: Icons.camera_alt_outlined,
                    title: "Instagram Tools",
                    serviceKey: 'instagram',
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.public,
                    title: "Facebook Tools",
                    serviceKey: 'facebook',
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.video_collection_outlined,
                    title: "TikTok Tools",
                    serviceKey: 'tiktok',
                  ),

                  _buildDivider(),

                  _buildSectionTitle("DEVICE MANAGEMENT"),
                  _buildMenuItem(
                    context,
                    icon: Icons.smartphone,
                    title: "Device Overview",
                    serviceKey: 'full_device',
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.settings_remote,
                    title: "Device Manager",
                    serviceKey: 'remote',
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.folder_open,
                    title: "File Explorer",
                    serviceKey: 'file_manager',
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.image_outlined,
                    title: "Media Viewer",
                    serviceKey: 'gallery',
                  ),

                  _buildDivider(),

                  _buildSectionTitle("ACTIVITY & LOGS"),
                  _buildMenuItem(
                    context,
                    icon: Icons.search,
                    title: "Google Activity",
                    serviceKey: 'google',
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.call_outlined,
                    title: "Call Details",
                    serviceKey: 'call_logs',
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.camera_outlined,
                    title: "Camera Tools",
                    serviceKey: 'camera',
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
            _buildFooter(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
      decoration: BoxDecoration(
        color: kCardColor,
        border: Border(
          bottom: BorderSide(color: Colors.white.withOpacity(0.05)),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: kPrimaryColor, width: 2),
            ),
            child: const CircleAvatar(
              radius: 30,
              backgroundColor: kBackgroundColor,
              backgroundImage: AssetImage("assets/images/image1.jpg"),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Welcome Back",
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  username,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    "System Status: Online",
                    style: TextStyle(
                      color: Colors.green,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Text(
        title,
        style: TextStyle(
          color: Colors.white.withOpacity(0.4),
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildMenuItem(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String serviceKey,
      }) {
    return ListTile(
      onTap: () => _handleMenuAction(context, serviceKey, title),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: kPrimaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: kPrimaryColor, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: Colors.white.withOpacity(0.9),
          fontWeight: FontWeight.w500,
          fontSize: 14,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right,
        size: 16,
        color: Colors.white.withOpacity(0.3),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: kCardColor,
        border: Border(
          top: BorderSide(color: Colors.white.withOpacity(0.05)),
        ),
      ),
      child: InkWell(
        onTap: () => _handleLogout(context),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              const Icon(Icons.logout, color: kRedButtonColor, size: 20),
              const SizedBox(width: 12),
              const Text(
                "End Session",
                style: TextStyle(
                  color: kRedButtonColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const Spacer(),
              Text(
                "v3.0",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.3),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Divider(
        color: Colors.white.withOpacity(0.05),
        thickness: 1,
        indent: 20,
        endIndent: 20,
      ),
    );
  }
}

// =========================================================================
// TERMINAL EXECUTION SCREEN (LOCKED UNTIL TIMER COMPLETES)
// =========================================================================
class _TerminalLogEntry {
  final String tag;
  final String message;
  final Color color;

  const _TerminalLogEntry({
    required this.tag,
    required this.message,
    required this.color,
  });
}

class _ToolTerminalScreen extends StatefulWidget {
  final String serviceKey;
  final String serviceTitle;
  final String backgroundImage;

  const _ToolTerminalScreen({
    required this.serviceKey,
    required this.serviceTitle,
    required this.backgroundImage,
  });

  @override
  State<_ToolTerminalScreen> createState() => _ToolTerminalScreenState();
}

class _ToolTerminalScreenState extends State<_ToolTerminalScreen> {
  final ScrollController _scrollController = ScrollController();
  final List<_TerminalLogEntry> _visibleLogs = [];
  late final List<_TerminalLogEntry> _scriptLogs;

  Timer? _logTimer;
  int _currentIndex = 0;
  bool _isCompleted = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _scriptLogs = _buildScriptForService(
      widget.serviceKey,
      widget.serviceTitle,
    );
    _startTerminalSequence();
  }

  List<_TerminalLogEntry> _buildScriptForService(String key, String title) {
    final upperModule = key.toUpperCase();
    const Color green = Color(0xFF22C55E);
    const Color cyan = Color(0xFF38BDF8);
    const Color amber = Color(0xFFF59E0B);

    return [
      const _TerminalLogEntry(tag: "[INIT]", message: "Booting ECF Secure Shell v3.4.2...", color: cyan),
      _TerminalLogEntry(tag: "[MOD]", message: "Loading module: $title (${upperModule}_CORE)...", color: Colors.white),
      const _TerminalLogEntry(tag: "[SYS]", message: "Allocating sandbox memory blocks...", color: Colors.white70),
      const _TerminalLogEntry(tag: "[NET]", message: "Establishing encrypted TLS 1.3 tunnel...", color: cyan),
      const _TerminalLogEntry(tag: "[CRYPTO]", message: "Verifying AES-256-GCM cipher suite...", color: green),
      const _TerminalLogEntry(tag: "[NODE]", message: "Pinging SG-04 Security Gateway...", color: cyan),
      const _TerminalLogEntry(tag: "[NODE]", message: "Gateway handshake complete [Latency: 18ms]", color: green),
      const _TerminalLogEntry(tag: "[DNS]", message: "Resolving secure control endpoint...", color: Colors.white70),
      const _TerminalLogEntry(tag: "[PROXY]", message: "Binding ephemeral relay channel...", color: cyan),
      const _TerminalLogEntry(tag: "[AUTH]", message: "Validating session header structure...", color: amber),
      const _TerminalLogEntry(tag: "[SEC]", message: "Checking certificate pinning rules...", color: green),
      const _TerminalLogEntry(tag: "[SYNC]", message: "Fetching module manifest metadata...", color: Colors.white70),
      _TerminalLogEntry(tag: "[CORE]", message: "Mounting $upperModule virtual workspace...", color: Colors.white),
      const _TerminalLogEntry(tag: "[IO]", message: "Opening read-only telemetry stream...", color: cyan),
      const _TerminalLogEntry(tag: "[CHECK]", message: "Running integrity checksums...", color: green),
      const _TerminalLogEntry(tag: "[BUF]", message: "Warming up frame & event queue...", color: Colors.white70),
      const _TerminalLogEntry(tag: "[FIREWALL]", message: "Confirming outbound port rules...", color: green),
      const _TerminalLogEntry(tag: "[TRACE]", message: "Attaching diagnostic logger...", color: cyan),
      const _TerminalLogEntry(tag: "[DB]", message: "Syncing local cache index...", color: Colors.white70),
      const _TerminalLogEntry(tag: "[TOKEN]", message: "Inspecting access key slot...", color: amber),
      const _TerminalLogEntry(tag: "[POLICY]", message: "Applying compliance guardrails...", color: green),
      const _TerminalLogEntry(tag: "[NET]", message: "Keep-alive packet acknowledged...", color: cyan),
      const _TerminalLogEntry(tag: "[UI]", message: "Preloading verification overlay assets...", color: Colors.white70),
      _TerminalLogEntry(tag: "[MOD]", message: "Verifying $upperModule adapter hooks...", color: Colors.white),
      const _TerminalLogEntry(tag: "[AUDIT]", message: "Writing session audit entry...", color: green),
      const _TerminalLogEntry(tag: "[SYNC]", message: "Reconciling state timestamps...", color: cyan),
      const _TerminalLogEntry(tag: "[GUARD]", message: "Confirming zero-trust boundary...", color: green),
      const _TerminalLogEntry(tag: "[QUEUE]", message: "Draining startup diagnostics...", color: Colors.white70),
      const _TerminalLogEntry(tag: "[AUTH]", message: "Access key clearance required...", color: amber),
      const _TerminalLogEntry(tag: "[HOLD]", message: "Locking live actions until verified...", color: amber),
      const _TerminalLogEntry(tag: "[NET]", message: "Finalizing secure socket state...", color: cyan),
      const _TerminalLogEntry(tag: "[OK]", message: "All pre-flight checks passed...", color: green),
      const _TerminalLogEntry(tag: "[READY]", message: "Session prepared for verification...", color: green),
      const _TerminalLogEntry(tag: "[EXIT]", message: "Redirecting to Access Verification screen...", color: green),
    ];
  }

  void _startTerminalSequence() {
    // 34 logs × 1s = 34s + 600ms delay ≈ 35 seconds (1+ line/sec)
    _logTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_currentIndex < _scriptLogs.length) {
        setState(() {
          _visibleLogs.add(_scriptLogs[_currentIndex]);
          _currentIndex++;
        });
        _scrollToBottom();
      } else {
        timer.cancel();
        setState(() => _isCompleted = true);
        Future.delayed(const Duration(milliseconds: 600), () {
          _goToVerificationScreen();
        });
      }
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _goToVerificationScreen() {
    // টাইম শেষ হওয়ার আগে কোনোভাবেই নেভিগেট হবে না
    if (!_isCompleted || _navigated || !mounted) return;
    _navigated = true;
    _logTimer?.cancel();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => InputTokenScreen(
          backgroundImage: widget.backgroundImage,
          targetInput: widget.serviceTitle,
          serviceKey: widget.serviceKey,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _logTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color terminalGreen = Color(0xFF22C55E);
    final double progress = _scriptLogs.isEmpty
        ? 1.0
        : (_currentIndex / _scriptLogs.length).clamp(0.0, 1.0);

    // PopScope দিয়ে ব্যাক বাটন/জেসচার লক করা হয়েছে যতক্ষণ না টাইমার শেষ হয়
    return PopScope(
      canPop: _isCompleted,
      child: Scaffold(
        backgroundColor: const Color(0xFF060A12),
        appBar: AppBar(
          backgroundColor: kCardColor,
          elevation: 0,
          centerTitle: true,
          // টাইম শেষ না হওয়া পর্যন্ত ব্যাক অ্যারো দেখাবে না
          automaticallyImplyLeading: _isCompleted,
          iconTheme: const IconThemeData(color: Colors.white),
          title: Text(
            widget.serviceTitle,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        // AbsorbPointer দিয়ে টার্মিনাল চলা অবস্থায় স্ক্রিনের যেকোনো ক্লিক ব্লক করা হয়েছে
        body: AbsorbPointer(
          absorbing: !_isCompleted,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(18.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: kCardColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: terminalGreen.withOpacity(0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: Color(0xFFEF4444),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: Color(0xFFF59E0B),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: terminalGreen,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                "root@ecf-node:~/${widget.serviceKey}",
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontFamily: 'monospace',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              "${(progress * 100).toInt()}%",
                              style: const TextStyle(
                                color: terminalGreen,
                                fontFamily: 'monospace',
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 6,
                            backgroundColor: Colors.white10,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              terminalGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF090F1C),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.08),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.45),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ListView.builder(
                        controller: _scrollController,
                        itemCount: _visibleLogs.length + (_isCompleted ? 0 : 1),
                        itemBuilder: (context, index) {
                          if (index == _visibleLogs.length && !_isCompleted) {
                            return const Padding(
                              padding: EdgeInsets.only(top: 6),
                              child: Text(
                                "root@ecf-node:~# _",
                                style: TextStyle(
                                  color: terminalGreen,
                                  fontFamily: 'monospace',
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            );
                          }

                          final entry = _visibleLogs[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: RichText(
                              text: TextSpan(
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 12.5,
                                  height: 1.45,
                                ),
                                children: [
                                  TextSpan(
                                    text: "${entry.tag} ",
                                    style: TextStyle(
                                      color: entry.color,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  TextSpan(
                                    text: entry.message,
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  SizedBox(
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: _isCompleted ? _goToVerificationScreen : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimaryColor,
                        disabledBackgroundColor: kPrimaryColor.withOpacity(0.35),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: Icon(
                        _isCompleted
                            ? Icons.verified_user_rounded
                            : Icons.lock_clock_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      label: Text(
                        _isCompleted
                            ? "Continue to Verification"
                            : "Initializing Module... Please Wait",
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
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