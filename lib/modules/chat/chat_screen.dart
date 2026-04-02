import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/services/dashboard_provider.dart';
import '../../core/services/mission_provider.dart';
import '../../core/services/hardware_service.dart';
import '../../core/services/nlp_analyzer_service.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class ChatMessage {
  final String text;
  final bool isUser;
  final Color? accentColor;
  ChatMessage(this.text, this.isUser, {this.accentColor});
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;
  
  final List<ChatMessage> _messages = [
    ChatMessage(
        "SISTEM ONLINE. Tactical Analyst Siap. Berikan konteks misi atau kebutuhan audit Anda.",
        false)
  ];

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

  Future<void> _typewriterResponse(String fullText, {Color? accent}) async {
    setState(() {
      _isTyping = true;
      _messages.add(ChatMessage("", false, accentColor: accent));
    });

    String currentText = "";
    for (int i = 0; i < fullText.length; i++) {
      await Future.delayed(const Duration(milliseconds: 10));
      currentText += fullText[i];
      if (mounted) {
        setState(() {
          _messages[_messages.length - 1] = ChatMessage(currentText, false, accentColor: accent);
        });
        _scrollToBottom();
      }
    }
    
    setState(() {
      _isTyping = false;
    });
  }

  void _analyzeIntent(String input) async {
    if (input.trim().isEmpty || _isTyping) return;

    final text = input.trim();
    _controller.clear();
    
    setState(() {
      _messages.add(ChatMessage(text, true));
    });
    _scrollToBottom();

    // AI Processing
    await Future.delayed(const Duration(milliseconds: 600));
    
    if (!mounted) return;
    
    final hardware = Provider.of<HardwareService>(context, listen: false);
    final dashboard = Provider.of<DashboardProvider>(context, listen: false);
    
    final result = NLPAnalyzerService.analyze(text, hardware.sensorStatus);

    if (result != null) {
      final preset = result.preset;
      
      // Auto-trigger dashboard
      dashboard.activateMissionState(preset.id, result.readyModules);
      
      String response = "====================\n"
          "[ANALYSIS COMPLETE]\n"
          "MISSION DETECTED: ${preset.label}\n\n"
          ">> STATUS READY: ${result.readyModules.join(', ').toUpperCase()}\n";
          
      if (result.incompatibleModules.isNotEmpty) {
        response += ">> HARDWARE ALERT: ${result.incompatibleModules.join(', ').toUpperCase()} (Hardware Not Supported)\n";
      }
      
      response += "\nTactical Dashboard has been prepared in Tab Explore. Ready to proceed?\n"
          "====================";

      _typewriterResponse(response, accent: preset.accentColor);
      
      // Auto navigation to Explore after a short delay
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) dashboard.setTabIndex(0);
      });
      
    } else {
      // General fallbacks or keyword based additions (Legacy logic improved)
      if (text.toLowerCase().contains('clear') || text.toLowerCase().contains('bersih')) {
        dashboard.clearDashboard();
        _typewriterResponse("Dashboard dibersihkan. Semua modul dideaktivasi.");
      } else {
        _typewriterResponse("[SYSTEM_ERROR] Skenario tidak teridentifikasi. Harap berikan keyword yang lebih spesifik atau gunakan Tab Library.");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'SENSORIUM // TACTICAL_AI',
          style: GoogleFonts.shareTechMono(
            color: const Color(0xFF00FFCC),
            letterSpacing: 2,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return _buildChatBubble(msg);
              },
            ),
          ),
          if (_isTyping)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  Text("AI ANALYZING", style: GoogleFonts.shareTechMono(color: Colors.white24, fontSize: 10)),
                  const SizedBox(width: 8),
                  const SizedBox(width: 10, height: 10, child: CircularProgressIndicator(strokeWidth: 1, color: Colors.white24)),
                ],
              ),
            ),
          _buildInputBox(),
        ],
      ),
    );
  }

  Widget _buildChatBubble(ChatMessage msg) {
    final isUser = msg.isUser;
    final accent = msg.accentColor ?? (isUser ? const Color(0xFF0099FF) : const Color(0xFF00FFCC));
    final bgColor = isUser ? accent.withOpacity(0.1) : const Color(0xFF0F0F0F);
    final align = isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: align,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.85),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: accent.withOpacity(0.4)),
              boxShadow: !isUser ? [BoxShadow(color: accent.withOpacity(0.05), blurRadius: 10)] : null,
            ),
            child: Text(
              msg.text,
              style: GoogleFonts.shareTechMono(
                color: isUser ? Colors.white : accent,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputBox() {
    return Container(
      padding: const EdgeInsets.only(left: 16, right: 8, top: 12, bottom: 24),
      decoration: const BoxDecoration(
        color: Color(0xFF121212),
        border: Border(top: BorderSide(color: Colors.white10)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              enabled: !_isTyping,
              style: GoogleFonts.shareTechMono(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Enter mission context...',
                hintStyle: GoogleFonts.shareTechMono(color: Colors.white24),
                border: InputBorder.none,
              ),
              onSubmitted: _analyzeIntent,
            ),
          ),
          IconButton(
            icon: Icon(Icons.send, color: _isTyping ? Colors.white10 : const Color(0xFF0099FF)),
            onPressed: () => _analyzeIntent(_controller.text),
          ),
        ],
      ),
    );
  }
}
