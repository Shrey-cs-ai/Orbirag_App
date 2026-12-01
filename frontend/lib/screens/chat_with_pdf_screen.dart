import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';
import '../services/ai_service.dart';
import '../services/chat_history_service.dart';
import '../services/usage_service.dart';
import '../widgets/app_drawer.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/app_brand_title.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/chat_history_drawer.dart';
import '../widgets/safe_chat_text.dart';
import 'voice_input_screen.dart';

class ChatWithPdfScreen extends StatefulWidget {
  final String paperTitle;
  final String fileName;
  final String? paperId;
  final String? initialConversationId;
  final List<ChatMessageItem>? initialMessages;

  const ChatWithPdfScreen({
    super.key,
    this.paperTitle = "Untitled Paper",
    this.fileName = "document.pdf",
    this.paperId,
    this.initialConversationId,
    this.initialMessages,
  });

  @override
  State<ChatWithPdfScreen> createState() => _ChatWithPdfScreenState();
}

class _ChatWithPdfScreenState extends State<ChatWithPdfScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  final AiService _aiService = AiService.instance;

  bool _isTyping = false;
  int _selectedIndex = 0;
  String? _activeConversationId;

  final List<Map<String, dynamic>> _messages = [
    {
      "isUser": false,
      "text":
          "Ready to explore\n\nI've analyzed the document. Ask me anything or try a suggestion below.",
      "time": "10:30 AM",
    },
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialConversationId != null &&
        widget.initialMessages != null) {
      _activeConversationId = widget.initialConversationId;
      _aiService.lastPdfConversationId = widget.initialConversationId;
      _messages
        ..clear()
        ..add({
          "isUser": false,
          "text":
              "Ready to explore\n\nLoaded from history. Continue the conversation.",
          "time": _getCurrentTime(),
        });
      for (final m in widget.initialMessages!) {
        _messages.add({
          "text": m.content,
          "isUser": m.role == 'user',
          "time": m.createdAt != null
              ? _formatTime(m.createdAt!)
              : _getCurrentTime(),
        });
      }
    } else {
      // Restore last PDF conversation ID if any
      _activeConversationId = _aiService.lastPdfConversationId;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  String _formatTime(DateTime dt) {
    final local = dt.toLocal();
    final hour = local.hour > 12
        ? local.hour - 12
        : (local.hour == 0 ? 12 : local.hour);
    final minute = local.minute.toString().padLeft(2, '0');
    final ampm = local.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $ampm';
  }

  String _getCurrentTime() => _formatTime(DateTime.now());

  // ---- SEND ----
  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isTyping) return;

    if (widget.paperId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No paper loaded. Please upload a PDF first.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    UsageService.recordEvent('paper_orbit');
    setState(() {
      _messages.add({
        "isUser": true,
        "text": text,
        "time": _getCurrentTime(),
      });
      _controller.clear();
      _isTyping = true;
    });
    _scrollToBottom();

    try {
      // Build history for context
      final history = _messages
          .where((m) => m['isUser'] != null)
          .map((m) => {
                'text': m['text'] as String,
                'isUser': m['isUser'] as bool,
              })
          .toList();

      final result = await _aiService.chatWithPdf(
        paperId: widget.paperId!,
        question: text,
        history: history,
        conversationId: _activeConversationId,
      );

      if (!mounted) return;
      final sources = result['sources'] as List?;
      final pageLabel = sources != null && sources.isNotEmpty
          ? "Page ${sources.first['page']}"
          : null;
      final convId = result['conversation_id'] as String?;

      setState(() {
        _messages.add({
          "isUser": false,
          "text": result['response'] as String? ?? 'No response',
          "source": pageLabel,
          "time": _getCurrentTime(),
        });
        _isTyping = false;
        if (convId != null) {
          _activeConversationId = convId;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _messages.add({
          "isUser": false,
          "text": "I couldn't reach the server. Please try again. 🔌",
          "time": _getCurrentTime(),
        });
        _isTyping = false;
      });
    }
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _handleVoiceInput() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const VoiceInputScreen()),
    );
    if (result != null && result is String && result.trim().isNotEmpty) {
      setState(() => _controller.text = result);
      Future.delayed(const Duration(milliseconds: 300), _sendMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: const AppDrawer(),
      // Right drawer: Paper Orbit chat history
      endDrawer: ChatHistoryDrawer(
        sessionType: 'paper_orbit',
        activeConversationId: _activeConversationId,
        onSelectConversation: _loadConversation,
        onNewChat: _startNewChat,
        onDeleteCurrent: () {
          if (_activeConversationId != null) {
            _startNewChat();
          }
        },
      ),
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () =>
              Navigator.of(context).pushReplacementNamed(AppConstants.routeHome),
        ),
        title: const AppBrandTitle(),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.history_rounded,
                  color: AppColors.textPrimary),
              tooltip: 'Chat History',
              onPressed: () => Scaffold.of(context).openEndDrawer(),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildPaperHeader(),
          Expanded(child: _buildMessagesList()),
          _buildSuggestions(),
          _buildInputArea(),
        ],
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() => _selectedIndex = index);
          final route = AppConstants.bottomNavItems[index]['route'] as String;
          Navigator.of(context).pushReplacementNamed(route);
        },
      ),
    );
  }

  // ---- Start a fresh chat ----
  void _startNewChat() {
    setState(() {
      _messages
        ..clear()
        ..add({
          "isUser": false,
          "text":
              "Ready to explore\n\nI've analyzed the document. Ask me anything or try a suggestion below.",
          "time": _getCurrentTime(),
        });
      _activeConversationId = null;
      _aiService.lastPdfConversationId = null;
    });
    _controller.clear();
  }

  // ---- Load a past conversation ----
  Future<void> _loadConversation(ChatConversationSummary summary) async {
    setState(() => _isTyping = true);
    try {
      final detail =
          await ChatHistoryService.instance.getConversation(summary.id);
      if (!mounted) return;
      if (detail == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not load conversation')),
        );
        setState(() => _isTyping = false);
        return;
      }

      final msgs = detail['messages'] as List<ChatMessageItem>? ?? [];
      final newMessages = <Map<String, dynamic>>[
        {
          "isUser": false,
          "text":
              "Ready to explore\n\nLoaded from history. Continue the conversation.",
          "time": _getCurrentTime(),
        },
      ];

      for (final m in msgs) {
        newMessages.add({
          "text": m.content,
          "isUser": m.role == 'user',
          "time": m.createdAt != null
              ? _formatTime(m.createdAt!)
              : _getCurrentTime(),
        });
      }

      setState(() {
        _messages
          ..clear()
          ..addAll(newMessages);
        _activeConversationId = summary.id;
        _aiService.lastPdfConversationId = summary.id;
        _isTyping = false;
      });
      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isTyping = false);
    }
  }

  Widget _buildPaperHeader() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.softShadow,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE4E6),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.picture_as_pdf,
                    color: Color(0xFFE11D48), size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.circle,
                            size: 8, color: AppColors.success),
                        SizedBox(width: 6),
                        Text("PAPER ANALYZED",
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.success)),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.paperTitle,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      widget.fileName,
                      style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.sageLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.chat_bubble_outline,
                    size: 14, color: AppColors.accent),
                SizedBox(width: 6),
                Text("Chatting with this paper",
                    style: TextStyle(
                        fontSize: 12,
                        color: AppColors.sageDark,
                        fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessagesList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
      itemCount: _messages.length + (_isTyping ? 1 : 0),
      itemBuilder: (context, index) {
        if (_isTyping && index == _messages.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: AppColors.primary)),
                SizedBox(width: 8),
                Text('Analyzing paper...',
                    style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary)),
              ],
            ),
          );
        }

        final msg = _messages[index];
        final isUser = msg["isUser"] as bool;
        final text = msg["text"] as String;
        final time = msg["time"] as String?;
        final source = msg["source"] as String?;

        if (isUser) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: ChatBubble(
                message: text, isUser: true, time: time, showAvatar: true),
          );
        }

        return _buildAiMessage(text, time, source);
      },
    );
  }

  Widget _buildAiMessage(String text, String? time, String? source) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                    gradient: AppColors.oriGradient,
                    shape: BoxShape.circle),
                child: const Center(
                  child: Text('O',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12)),
                ),
              ),
              const SizedBox(width: 8),
              const Text("Orbirag AI",
                  style: TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(4),
                bottomRight: Radius.circular(18),
              ),
              border: Border.all(color: AppColors.border),
              boxShadow: AppShadows.soft,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SafeChatText(
                  text,
                  style: const TextStyle(fontSize: 15, height: 1.4),
                ),
                if (source != null) ...[
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.sageLight,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.accent.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.description_outlined,
                              size: 14,
                              color: AppColors.accent,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              "Source: $source",
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.sageDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (time != null) ...[
            const SizedBox(height: 4),
            Text(time, style: AppTextStyles.chatTime),
          ],
        ],
      ),
    );
  }

  Widget _buildSuggestions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _chip("Summarize", Icons.notes),
            const SizedBox(width: 8),
            _chip("Key Findings", Icons.flag_outlined),
            const SizedBox(width: 8),
            _chip("Methodology", Icons.science_outlined),
            const SizedBox(width: 8),
            _chip("Conclusion", Icons.check_circle_outline),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, IconData icon) {
    return GestureDetector(
      onTap: () {
        _controller.text = label;
        _sendMessage();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: AppColors.primary),
            const SizedBox(width: 6),
            Text(label,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: AppColors.border),
                boxShadow: AppShadows.soft,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      focusNode: _focusNode,
                      maxLines: null,
                      minLines: 1,
                      textInputAction: TextInputAction.newline,
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppColors.textPrimary,
                      ),
                      decoration: const InputDecoration(
                        hintText: "Ask about this paper...",
                        hintStyle: TextStyle(color: AppColors.hintText),
                        filled: true,
                        fillColor: Colors.transparent,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                            horizontal: 16, vertical: 16),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.mic, color: AppColors.secondary),
                    onPressed: _handleVoiceInput,
                    padding: const EdgeInsets.only(right: 8),
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _sendMessage,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _controller.text.trim().isNotEmpty
                    ? AppColors.primary
                    : AppColors.border,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.send_rounded,
                color: _controller.text.trim().isNotEmpty
                    ? Colors.white
                    : AppColors.textSecondary,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }
}