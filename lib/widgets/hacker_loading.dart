import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

class _ZshLine {
  final String? promptPath;
  final String? command;
  final String output;
  final Color outputColor;
  final bool isDirectoryListing;
  final String? dirName;

  const _ZshLine({
    this.promptPath,
    this.command,
    this.output = '',
    this.outputColor = const Color(0xFF4ADE80),
    this.isDirectoryListing = false,
    this.dirName,
  });
}

class HackerLoading extends StatefulWidget {
  final String statusText;
  final String message;
  final int durationSeconds;

  const HackerLoading({
    super.key,
    required this.statusText,
    this.message = '',
    this.durationSeconds = 35,
  });

  @override
  State<HackerLoading> createState() => _HackerLoadingState();
}

class _HackerLoadingState extends State<HackerLoading> {
  final ScrollController _scrollController = ScrollController();
  final Random _random = Random();

  Timer? _secondTimer;
  Timer? _streamTimer;
  Timer? _cursorTimer;

  int _elapsedSeconds = 0;
  bool _cursorVisible = true;
  final List<_ZshLine> _lines = [];
  int _stepCursor = 0;

  late final List<_ZshLine> _scriptPool;

  @override
  void initState() {
    super.initState();
    _scriptPool = _generateRandomZshScript();

    // শুরুতেই ২টি লাইন দেখানো
    _pushNextLine();
    _pushNextLine();

    // ১ সেকেন্ড পরপর প্রোগ্রেস ও টাইমার আপডেট
    _secondTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_elapsedSeconds < widget.durationSeconds) {
          _elapsedSeconds++;
        }
      });
    });

    // র‍্যান্ডম বিরতিতে (৪০০ms - ১১০০ms) নতুন zsh কমান্ড ও আউটপুট স্ট্রিম
    _scheduleNextStreamTick();

    // ব্লিঙ্কিং টার্মিনাল কার্সর
    _cursorTimer = Timer.periodic(const Duration(milliseconds: 520), (_) {
      if (!mounted) return;
      setState(() {
        _cursorVisible = !_cursorVisible;
      });
    });
  }

  void _scheduleNextStreamTick() {
    final int delayMs = 420 + _random.nextInt(680);
    _streamTimer = Timer(Duration(milliseconds: delayMs), () {
      if (!mounted) return;
      if (_elapsedSeconds < widget.durationSeconds) {
        _pushNextLine();
        _scheduleNextStreamTick();
      }
    });
  }

  String _randomHex(int length) {
    const chars = '0123456789abcdef';
    return List.generate(length, (_) => chars[_random.nextInt(chars.length)])
        .join();
  }

  String _randomNodeIp() {
    return "10.${10 + _random.nextInt(230)}.${1 + _random.nextInt(250)}.${1 + _random.nextInt(250)}";
  }

  List<_ZshLine> _generateRandomZshScript() {
    final targetLabel =
    widget.message.isNotEmpty ? widget.message : "target://node-01";
    final sessionHex = _randomHex(16);
    final shaDigest = _randomHex(32);
    final gatewayIp = _randomNodeIp();
    final relayIp = _randomNodeIp();

    final List<_ZshLine> baseScript = [
      const _ZshLine(
        promptPath: "/Users/ecf-node",
        command: "ls -la",
      ),
      const _ZshLine(
        output: "total 64",
        outputColor: Color(0xFF4ADE80),
      ),
      const _ZshLine(
        isDirectoryListing: true,
        output: "drwxr-xr-x   8 ecf-node  staff   256 Dec  3 08:41 ",
        dirName: "core-modules/",
      ),
      const _ZshLine(
        isDirectoryListing: true,
        output: "drwx------   5 ecf-node  staff   160 Dec  3 08:41 ",
        dirName: "EncryptedVault/",
      ),
      const _ZshLine(
        isDirectoryListing: true,
        output: "drwxr-xr-x  14 ecf-node  staff   448 Dec  3 08:41 ",
        dirName: "net-gateway/",
      ),
      const _ZshLine(
        isDirectoryListing: true,
        output: "drwxr-xr-x  11 ecf-node  staff   352 Dec  3 08:41 ",
        dirName: "telemetry-sdk/",
      ),
      const _ZshLine(
        isDirectoryListing: true,
        output: "drwxr-xr-x   6 ecf-node  staff   192 Dec  3 08:41 ",
        dirName: "tls-certificates/",
      ),
      const _ZshLine(
        promptPath: "/Users/ecf-node",
        command: "cd core-modules && pwd",
      ),
      const _ZshLine(
        output: "/Users/ecf-node/core-modules",
        outputColor: Color(0xFF4ADE80),
      ),
      _ZshLine(
        promptPath: "/Users/ecf-node/core-modules",
        command: "./init_sandbox --session=0x$sessionHex",
      ),
      _ZshLine(
        output: "[+] Bound context -> $targetLabel",
        outputColor: const Color(0xFF38BDF8),
      ),
      _ZshLine(
        output: "[+] Gateway route: $gatewayIp -> $relayIp (TLS 1.3)",
        outputColor: const Color(0xFF4ADE80),
      ),
      const _ZshLine(
        promptPath: "/Users/ecf-node/core-modules",
        command: "ls -la ./bin",
      ),
      const _ZshLine(
        isDirectoryListing: true,
        output: "-rwxr-xr-x   1 ecf-node  staff  48.2K Dec  3 08:41 ",
        dirName: "auth_daemon*",
      ),
      const _ZshLine(
        isDirectoryListing: true,
        output: "-rwxr-xr-x   1 ecf-node  staff  92.6K Dec  3 08:41 ",
        dirName: "packet_router*",
      ),
      const _ZshLine(
        isDirectoryListing: true,
        output: "-rwxr-xr-x   1 ecf-node  staff  64.0K Dec  3 08:41 ",
        dirName: "session_guard*",
      ),
      _ZshLine(
        promptPath: "/Users/ecf-node/core-modules",
        command: "openssl dgst -sha256 session.key",
      ),
      _ZshLine(
        output: "SHA256(session.key)= $shaDigest",
        outputColor: const Color(0xFF4ADE80),
      ),
    ];

    return baseScript;
  }

  _ZshLine _buildDynamicRandomLine() {
    final int pick = _random.nextInt(6);
    switch (pick) {
      case 0:
        final ms = 11 + _random.nextInt(28);
        return _ZshLine(
          output:
          "64 bytes from ${_randomNodeIp()}: icmp_seq=${10 + _random.nextInt(89)} ttl=57 time=${ms}ms",
          outputColor: const Color(0xFF4ADE80),
        );
      case 1:
        final dirNames = [
          "cluster-node-${_random.nextInt(9)}/",
          "iso-container/",
          "stream-buffer/",
          "cipher-keys/",
          "socket-pool/",
        ];
        final dir = dirNames[_random.nextInt(dirNames.length)];
        return _ZshLine(
          isDirectoryListing: true,
          output:
          "drwxr-xr-x  ${10 + _random.nextInt(25)} ecf-node  staff   ${160 + _random.nextInt(640)} Dec  3 08:41 ",
          dirName: dir,
        );
      case 2:
        return _ZshLine(
          promptPath: "/Users/ecf-node/core-modules",
          command: "verify-chunk --block=0x${_randomHex(8)}",
        );
      case 3:
        return _ZshLine(
          output:
          "[OK] Frame 0x${_randomHex(6)} verified [entropy=${96 + _random.nextInt(4)}.${_random.nextInt(9)}%]",
          outputColor: const Color(0xFF38BDF8),
        );
      case 4:
        return _ZshLine(
          output:
          "mem_alloc: 0x7ff${_randomHex(7)} -> 0x7ff${_randomHex(7)} [LOCKED]",
          outputColor: const Color(0xFF4ADE80),
        );
      default:
        return _ZshLine(
          promptPath: "/Users/ecf-node/core-modules",
          command: "sync --token=${_randomHex(12)} --verify",
        );
    }
  }

  void _pushNextLine() {
    if (!mounted) return;
    setState(() {
      if (_stepCursor < _scriptPool.length) {
        _lines.add(_scriptPool[_stepCursor]);
        _stepCursor++;
      } else {
        _lines.add(_buildDynamicRandomLine());
      }
    });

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

  @override
  void dispose() {
    _secondTimer?.cancel();
    _streamTimer?.cancel();
    _cursorTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final int total = widget.durationSeconds > 0 ? widget.durationSeconds : 35;
    final double progress = (_elapsedSeconds / total).clamp(0.0, 1.0);
    final int percent = (progress * 100).round();

    const Color terminalBg = Color(0xFF14161B);
    const Color titleBarBg = Color(0xFF252830);
    const Color promptMagenta = Color(0xFFE879F9);
    const Color termGreen = Color(0xFF4ADE80);
    const Color termCyan = Color(0xFF22D3EE);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Container(
          decoration: BoxDecoration(
            color: terminalBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.white.withOpacity(0.14),
              width: 1.1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.75),
                blurRadius: 28,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ===============================================================
              // ১. macOS STYLE ZSH WINDOW TITLE BAR
              // ===============================================================
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: titleBarBg,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(11),
                  ),
                  border: Border(
                    bottom: BorderSide(color: Colors.white.withOpacity(0.08)),
                  ),
                ),
                child: Row(
                  children: [
                    // macOS Traffic Light Buttons
                    Container(
                      width: 11,
                      height: 11,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFF5F56),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      width: 11,
                      height: 11,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFBD2E),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      width: 11,
                      height: 11,
                      decoration: const BoxDecoration(
                        color: Color(0xFF27C93F),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        "~/ecf-node — -zsh",
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white70,
                          fontFamily: 'monospace',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: termGreen.withOpacity(0.14),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        "${_elapsedSeconds}s/${total}s",
                        style: const TextStyle(
                          color: termGreen,
                          fontFamily: 'monospace',
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ===============================================================
              // ২. SLIM NEON PROGRESS LINE
              // ===============================================================
              LinearProgressIndicator(
                value: progress,
                minHeight: 3,
                backgroundColor: Colors.white.withOpacity(0.06),
                valueColor: const AlwaysStoppedAnimation<Color>(termGreen),
              ),

              // ===============================================================
              // ৩. ZSH LIVE COMMAND & DIRECTORY LISTING BODY
              // ===============================================================
              SizedBox(
                height: 245,
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  itemCount: _lines.length + 1,
                  itemBuilder: (context, index) {
                    // সর্বশেষ লাইনে অ্যাক্টিভ zsh প্রম্পট ও ব্লিঙ্কিং ব্লক কার্সর
                    if (index == _lines.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          children: [
                            const Text(
                              "/Users/ecf-node/core-modules > ",
                              style: TextStyle(
                                color: promptMagenta,
                                fontFamily: 'monospace',
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            AnimatedOpacity(
                              opacity: _cursorVisible ? 1.0 : 0.0,
                              duration: const Duration(milliseconds: 120),
                              child: Container(
                                width: 7,
                                height: 13,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    final line = _lines[index];

                    // প্রম্পট + কমান্ড লাইন (যেমন: /Users/tsmith > ls)
                    if (line.promptPath != null && line.command != null) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 3, bottom: 2),
                        child: RichText(
                          text: TextSpan(
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 11.5,
                              height: 1.35,
                            ),
                            children: [
                              TextSpan(
                                text: "${line.promptPath} > ",
                                style: const TextStyle(
                                  color: promptMagenta,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              TextSpan(
                                text: line.command,
                                style: const TextStyle(
                                  color: termGreen,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    // ডিরেক্টরি লিস্টিং লাইন (সবুজ পারমিশন + সায়ান ফোল্ডার নাম)
                    if (line.isDirectoryListing) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 1.5),
                        child: RichText(
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          text: TextSpan(
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 10.8,
                              height: 1.3,
                            ),
                            children: [
                              TextSpan(
                                text: line.output,
                                style: const TextStyle(color: termGreen),
                              ),
                              TextSpan(
                                text: line.dirName ?? '',
                                style: const TextStyle(
                                  color: termCyan,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    // সাধারণ আউটপুট লাইন
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        line.output,
                        style: TextStyle(
                          color: line.outputColor,
                          fontFamily: 'monospace',
                          fontSize: 11,
                          height: 1.35,
                        ),
                      ),
                    );
                  },
                ),
              ),

              // ===============================================================
              // ৪. BOTTOM STATUS FOOTER
              // ===============================================================
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: titleBarBg.withOpacity(0.75),
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(11),
                  ),
                  border: Border(
                    top: BorderSide(color: Colors.white.withOpacity(0.07)),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        widget.statusText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white60,
                          fontFamily: 'monospace',
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "$percent%",
                      style: const TextStyle(
                        color: termGreen,
                        fontFamily: 'monospace',
                        fontSize: 11.5,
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
    );
  }
}