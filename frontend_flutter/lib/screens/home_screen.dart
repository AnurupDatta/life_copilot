// e:\life_copilot\frontend_flutter\lib\screens\home_screen.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../auth_service.dart';
import '../api_service.dart';

// ─── Theme Constants ────────────────────────────────────────────────────────
class _AppColors {
  static const bg = Color(0xFF07090F);
  static const surface = Color(0xFF0D1117);
  static const surfaceElevated = Color(0xFF13181F);
  static const border = Color(0xFF1E2730);
  static const accent = Color(0xFF00D4FF);
  static const accentGlow = Color(0x2200D4FF);
  static const accentDim = Color(0xFF007A99);
  static const textPrimary = Color(0xFFEAEEF4);
  static const textSecondary = Color(0xFF6B7A8D);
  static const textMuted = Color(0xFF3A4553);
  static const userBubble = Color(0xFF0F1E2B);
  static const agentBubble = Color(0xFF0D1117);
}

// ─── Message Model ───────────────────────────────────────────────────────────
class _Message {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  _Message({required this.text, required this.isUser})
      : timestamp = DateTime.now();
}

// ─── Home Screen ─────────────────────────────────────────────────────────────
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final AuthService _authService = AuthService();
  final ApiService _apiService = ApiService();
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();

  final List<_Message> _messages = [];
  bool _isLoading = false;

  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnim;
  late final AnimationController _typingController;
  late final Animation<double> _typingAnim;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _typingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
    _typingAnim = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _typingController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _typingController.dispose();
    _scrollController.dispose();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.email == null) {
      setState(() {
        _messages.add(_Message(
          text: "Error: User is not authenticated.",
          isUser: false,
        ));
      });
      return;
    }

    final String sessionId = user.email!;

    setState(() {
      _messages.add(_Message(text: text, isUser: true));
      _controller.clear();
      _isLoading = true;
    });
    _scrollToBottom();

    try {
      final response = await _apiService.sendMessage(text, sessionId);
      if (mounted) {
        setState(() {
          _messages.add(_Message(
            text: response['response'] ?? "No response.",
            isUser: false,
          ));
        });
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _messages.add(_Message(
            text: "Error: ${e.toString()}",
            isUser: false,
          ));
        });
        _scrollToBottom();
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // ─── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;
    final displayName = user?.displayName ?? user?.email?.split('@').first ?? 'User';
    final initials = displayName.length >= 2
        ? displayName.substring(0, 2).toUpperCase()
        : displayName.toUpperCase();

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: _AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(displayName, initials),
            _buildDivider(),
            Expanded(
              child: _messages.isEmpty
                  ? _buildEmptyState()
                  : _buildMessageList(),
            ),
            if (_isLoading) _buildThinkingIndicator(),
            _buildDivider(),
            _buildInputBar(),
          ],
        ),
      ),
    );
  }

  // ─── Top Bar ────────────────────────────────────────────────────────────────
  Widget _buildTopBar(String displayName, String initials) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          // Brand mark
          AnimatedBuilder(
            animation: _pulseAnim,
            builder: (_, __) => Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: _AppColors.accent.withOpacity(_pulseAnim.value),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: _AppColors.accent.withOpacity(_pulseAnim.value * 0.3),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Center(
                child: Text(
                  "LC",
                  style: TextStyle(
                    color: _AppColors.accent,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "LIFE COPILOT",
                style: TextStyle(
                  color: _AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.5,
                ),
              ),
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF00FF88),
                    ),
                  ),
                  const SizedBox(width: 5),
                  const Text(
                    "BY ANURUP",
                    style: TextStyle(
                      color: Color(0xFF00FF88),
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Spacer(),
          // User avatar + sign out
          GestureDetector(
            onTap: () async => await _authService.signOut(),
            child: Row(
              children: [
                Text(
                  displayName,
                  style: const TextStyle(
                    color: _AppColors.textSecondary,
                    fontSize: 12,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _AppColors.surfaceElevated,
                    border: Border.all(color: _AppColors.border),
                  ),
                  child: Center(
                    child: Text(
                      initials,
                      style: const TextStyle(
                        color: _AppColors.accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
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

  // ─── Empty State ────────────────────────────────────────────────────────────
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedBuilder(
                animation: _pulseAnim,
                builder: (_, __) => Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _AppColors.accentGlow,
                    border: Border.all(
                      color: _AppColors.accent.withOpacity(_pulseAnim.value * 0.6),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _AppColors.accent.withOpacity(_pulseAnim.value * 0.2),
                        blurRadius: 30,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.auto_awesome,
                    color: _AppColors.accent,
                    size: 32,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                "Your AI Copilot is ready",
                style: TextStyle(
                  color: _AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                "Ask me to manage tasks, set reminders, search for information, or automate anything in your life.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 32),
              _buildSuggestionChips(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestionChips() {
    final suggestions = [
      "📅  Schedule my week",
      "🔍  Research a topic",
      "✅  Manage my tasks",
      "💡  Brainstorm ideas",
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: suggestions.map((s) {
        return GestureDetector(
          onTap: () {
            _controller.text = s.substring(3).trim();
            _focusNode.requestFocus();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: _AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _AppColors.border),
            ),
            child: Text(
              s,
              style: const TextStyle(
                color: _AppColors.textSecondary,
                fontSize: 12,
                letterSpacing: 0.2,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // ─── Message List ───────────────────────────────────────────────────────────
  Widget _buildMessageList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: _messages.length,
      itemBuilder: (_, i) => _buildMessageBubble(_messages[i]),
    );
  }

  Widget _buildMessageBubble(_Message msg) {
    final isUser = msg.isUser;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isUser) ...[
            _buildAvatar(isUser: false),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment:
                  isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isUser
                        ? _AppColors.userBubble
                        : _AppColors.agentBubble,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: Radius.circular(isUser ? 16 : 4),
                      bottomRight: Radius.circular(isUser ? 4 : 16),
                    ),
                    border: Border.all(
                      color: isUser
                          ? _AppColors.accent.withOpacity(0.25)
                          : _AppColors.border,
                    ),
                    boxShadow: isUser
                        ? [
                            BoxShadow(
                              color: _AppColors.accent.withOpacity(0.08),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            )
                          ]
                        : null,
                  ),
                  child: Text(
                    msg.text,
                    style: TextStyle(
                      color: isUser
                          ? _AppColors.textPrimary
                          : _AppColors.textPrimary,
                      fontSize: 14,
                      height: 1.55,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatTime(msg.timestamp),
                  style: const TextStyle(
                    color: _AppColors.textMuted,
                    fontSize: 10,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 10),
            _buildAvatar(isUser: true),
          ],
        ],
      ),
    );
  }

  Widget _buildAvatar({required bool isUser}) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _AppColors.surfaceElevated,
        border: Border.all(
          color: isUser
              ? _AppColors.border
              : _AppColors.accent.withOpacity(0.4),
        ),
      ),
      child: Center(
        child: isUser
            ? const Icon(Icons.person,
                color: _AppColors.textSecondary, size: 14)
            : const Icon(Icons.auto_awesome,
                color: _AppColors.accent, size: 13),
      ),
    );
  }

  // ─── Thinking Indicator ─────────────────────────────────────────────────────
  Widget _buildThinkingIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _buildAvatar(isUser: false),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: _AppColors.agentBubble,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
                bottomLeft: Radius.circular(4),
                bottomRight: Radius.circular(16),
              ),
              border: Border.all(color: _AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (i) {
                return AnimatedBuilder(
                  animation: _typingController,
                  builder: (_, __) {
                    final delay = i * 0.2;
                    final val = ((_typingController.value - delay)
                            .clamp(0.0, 0.6) /
                        0.6);
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _AppColors.accent
                            .withOpacity(0.3 + val * 0.7),
                      ),
                    );
                  },
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Input Bar ───────────────────────────────────────────────────────────────
  Widget _buildInputBar() {
    return Container(
      color: _AppColors.surface,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: _AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: _AppColors.border),
              ),
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                style: const TextStyle(
                  color: _AppColors.textPrimary,
                  fontSize: 14,
                  height: 1.4,
                ),
                cursorColor: _AppColors.accent,
                maxLines: 4,
                minLines: 1,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                decoration: InputDecoration(
                  hintText: "Ask your copilot anything...",
                  hintStyle: const TextStyle(
                    color: _AppColors.textMuted,
                    fontSize: 14,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          _buildSendButton(),
        ],
      ),
    );
  }

  Widget _buildSendButton() {
    return GestureDetector(
      onTap: _isLoading ? null : _sendMessage,
      child: AnimatedBuilder(
        animation: _pulseAnim,
        builder: (_, __) => Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: _isLoading
                  ? [_AppColors.textMuted, _AppColors.textMuted]
                  : [
                      _AppColors.accent,
                      _AppColors.accentDim,
                    ],
            ),
            boxShadow: _isLoading
                ? []
                : [
                    BoxShadow(
                      color: _AppColors.accent
                          .withOpacity(_pulseAnim.value * 0.45),
                      blurRadius: 16,
                      spreadRadius: 1,
                    ),
                  ],
          ),
          child: Icon(
            _isLoading ? Icons.hourglass_top : Icons.arrow_upward_rounded,
            color: _isLoading
                ? _AppColors.textSecondary
                : _AppColors.bg,
            size: 22,
          ),
        ),
      ),
    );
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────────
  Widget _buildDivider() => Container(
        height: 1,
        color: _AppColors.border,
      );

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return "$h:$m";
  }
}