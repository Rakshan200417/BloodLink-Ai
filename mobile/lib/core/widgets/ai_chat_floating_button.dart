import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../theme/app_colors.dart';

class AiChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  AiChatMessage({
    required this.text,
    required this.isUser,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

class AiChatFloatingButton extends StatelessWidget {
  final String stakeholder;

  const AiChatFloatingButton({
    super.key,
    this.stakeholder = 'Donor',
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      heroTag: 'ai_assistant_fab_$stakeholder',
      onPressed: () => _openAiChatSheet(context),
      backgroundColor: const Color(0xFF0F172A),
      elevation: 6,
      icon: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFE11D48), Color(0xFF8B5CF6)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 16),
      ),
      label: const Row(
        children: [
          Text(
            'Ask AI Agent',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13,
              letterSpacing: 0.3,
            ),
          ),
          SizedBox(width: 4),
          Text(
            '• Clinical AI',
            style: TextStyle(
              color: Color(0xFF38BDF8),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  void _openAiChatSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _AiChatModal(stakeholder: stakeholder),
    );
  }
}

class _AiChatModal extends StatefulWidget {
  final String stakeholder;

  const _AiChatModal({required this.stakeholder});

  @override
  State<_AiChatModal> createState() => _AiChatModalState();
}

class _AiChatModalState extends State<_AiChatModal> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<AiChatMessage> _messages = [];
  bool _isLoading = false;

  final List<String> _suggestedQuestions = [
    'How often can I donate blood in Sri Lanka?',
    'What should I eat before giving blood?',
    'Can I donate blood if I have a tattoo?',
    'Who is the universal blood donor?',
  ];

  @override
  void initState() {
    super.initState();
    _messages.add(
      AiChatMessage(
        text: 'Ayubowan! I am your BloodLink AI Clinical Assistant. Ask me any questions regarding blood donation criteria, eligibility, donor care, or transfusion protocols.',
        isUser: false,
      ),
    );
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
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

  Future<void> _sendMessage(String query) async {
    final text = query.trim();
    if (text.isEmpty || _isLoading) return;

    _inputController.clear();
    setState(() {
      _messages.add(AiChatMessage(text: text, isUser: true));
      _isLoading = true;
    });
    _scrollToBottom();

    String botReply = '';
    try {
      final dio = Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 15),
      ));
      final response = await dio.post(
        'http://localhost:8000/clinical/ask',
        data: {'question': text},
      );

      if (response.statusCode == 200 && response.data != null) {
        botReply = response.data['answer'] ?? 'Answer received from BloodLink AI.';
      } else {
        botReply = _getFallbackClinicalAnswer(text);
      }
    } catch (_) {
      botReply = _getFallbackClinicalAnswer(text);
    }

    if (mounted) {
      setState(() {
        _messages.add(AiChatMessage(text: botReply, isUser: false));
        _isLoading = false;
      });
      _scrollToBottom();
    }
  }

  String _getFallbackClinicalAnswer(String q) {
    final lower = q.toLowerCase();
    if (lower.contains('often') || lower.contains('interval') || lower.contains('gap')) {
      return 'According to Sri Lanka NBTS standards, healthy adult men and women can donate whole blood once every 4 months (minimum 120-day interval). Platelet donations (apheresis) can be done every 14 days.';
    } else if (lower.contains('eat') || lower.contains('food') || lower.contains('diet')) {
      return 'Before blood donation: Have a substantial, nutritious non-fatty meal 2-3 hours prior and drink at least 500ml of clean water. Avoid heavy fried foods or alcohol 24 hours prior.';
    } else if (lower.contains('tattoo') || lower.contains('piercing')) {
      return 'In Sri Lanka, you must wait 12 months (1 year) after receiving a tattoo, permanent makeup, or body piercing before donating blood to ensure zero bloodborne viral transmission risks.';
    } else if (lower.contains('universal') || lower.contains('o-') || lower.contains('compatible')) {
      return 'O-Negative (O-) is the universal red blood cell donor, compatible with all recipients in emergency clinical situations. AB-Positive (AB+) is the universal plasma recipient.';
    } else if (lower.contains('weight') || lower.contains('age') || lower.contains('eligible')) {
      return 'Eligibility criteria in Sri Lanka: Age between 18 and 60 years (first-time donors under 55), weight at least 50 kg (45 kg for females in select protocols), and hemoglobin above 12.5 g/dL.';
    }
    return 'For personal medical guidance according to Sri Lanka National Blood Transfusion Service guidelines, please verify with your regional clinical coordinator or visit the nearest blood bank.';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFE11D48), Color(0xFF8B5CF6)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.auto_awesome, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'BloodLink AI Assistant',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFF38BDF8).withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'Clinical AI',
                              style: TextStyle(color: Color(0xFF38BDF8), fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Clinical Transfusion Advisor • Sri Lanka NBTS Standards',
                        style: TextStyle(color: Colors.grey.shade400, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white70),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          // Suggested prompts chips
          Container(
            color: const Color(0xFFF8FAFC),
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: _suggestedQuestions.map((q) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      label: Text(q, style: const TextStyle(fontSize: 12, color: Color(0xFF0F172A))),
                      backgroundColor: Colors.white,
                      side: BorderSide(color: Colors.grey.shade300),
                      elevation: 0,
                      onPressed: () => _sendMessage(q),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // Message list
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return _buildMessageBubble(msg);
              },
            ),
          ),

          // Loading indicator
          if (_isLoading)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF8B5CF6).withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF8B5CF6)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'BloodLink AI is consulting NBTS clinical guidelines...',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12, fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),

          // Input field
          Container(
            padding: EdgeInsets.fromLTRB(16, 8, 16, MediaQuery.of(context).viewInsets.bottom + 12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _inputController,
                    textInputAction: TextInputAction.send,
                    onSubmitted: _sendMessage,
                    decoration: InputDecoration(
                      hintText: 'Ask BloodLink AI clinical questions...',
                      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      filled: true,
                      fillColor: const Color(0xFFF1F5F9),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.send_rounded, color: AppColors.primaryNavy),
                  onPressed: () => _sendMessage(_inputController.text),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(AiChatMessage msg) {
    return Align(
      alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.82),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: msg.isUser ? AppColors.primaryNavy : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(msg.isUser ? 16 : 4),
            bottomRight: Radius.circular(msg.isUser ? 4 : 16),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: msg.isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (!msg.isUser)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.auto_awesome, color: Color(0xFF8B5CF6), size: 12),
                  const SizedBox(width: 4),
                  Text(
                    'BloodLink AI • Clinical Advisor',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            if (!msg.isUser) const SizedBox(height: 4),
            Text(
              msg.text,
              style: TextStyle(
                color: msg.isUser ? Colors.white : const Color(0xFF0F172A),
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
