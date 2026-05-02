import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/chat_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/chat_bubble.dart';
import '../memory/memory_manager_screen.dart';
import '../voice/voice_generator_screen.dart';
import '../settings/settings_screen.dart';
import '../../providers/auth_provider.dart';
import '../../core/constants/api_constants.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      Provider.of<ChatProvider>(context, listen: false).loadSessions();
    });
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

  @override
  Widget build(BuildContext context) {
    final chatProvider = Provider.of<ChatProvider>(context);

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppTheme.primaryColor, AppTheme.secondaryColor]),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(color: AppTheme.primaryColor.withValues(alpha: 0.3), blurRadius: 10)
                ],
              ),
              child: const Icon(Icons.bolt, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("SiddhaBot"),
                Text("Online • ${chatProvider.selectedModel.split('/').last}", 
                  style: GoogleFonts.outfit(fontSize: 10, color: AppTheme.secondaryColor, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined, color: Colors.redAccent),
            onPressed: () => chatProvider.clearChat(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: _buildDrawer(context),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: const NetworkImage('https://www.transparenttextures.com/patterns/cubes.png'),
            opacity: 0.05,
            colorFilter: ColorFilter.mode(AppTheme.primaryColor.withValues(alpha: 0.1), BlendMode.srcIn),
          ),
        ),
        child: Column(
          children: [
            _buildModelSelector(chatProvider),
            Expanded(
              child: chatProvider.messages.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                      itemCount: chatProvider.messages.length,
                      itemBuilder: (context, index) {
                        final message = chatProvider.messages[index];
                        return FadeInUp(
                          duration: const Duration(milliseconds: 300),
                          child: ChatBubble(message: message),
                        );
                      },
                    ),
            ),
            if (chatProvider.isLoading)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(AppTheme.primaryColor)),
                        ),
                        const SizedBox(width: 10),
                        Text("Thinking...", style: GoogleFonts.outfit(fontSize: 12, color: AppTheme.textSecondary)),
                      ],
                    ),
                  ),
                ),
              ),
            _buildInputArea(chatProvider),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final chatProvider = Provider.of<ChatProvider>(context);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Drawer(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      child: Column(
        children: [
          // Premium Profile Header
          Container(
            padding: const EdgeInsets.only(top: 60, left: 24, right: 24, bottom: 30),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              border: Border(bottom: BorderSide(color: Colors.grey.withValues(alpha: 0.1))),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppTheme.primaryColor, width: 2),
                    shape: BoxShape.circle
                  ),
                  child: CircleAvatar(
                    radius: 35,
                    backgroundColor: Colors.grey[100],
                    backgroundImage: authProvider.user?.photoURL != null 
                        ? NetworkImage(authProvider.user!.photoURL!) 
                        : null,
                    child: authProvider.user?.photoURL == null 
                        ? const Icon(Icons.person, size: 35, color: AppTheme.primaryColor) 
                        : null,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        authProvider.user?.displayName ?? "Premium User",
                        style: GoogleFonts.outfit(
                          fontWeight: FontWeight.w900, 
                          fontSize: 18, 
                          color: isDark ? Colors.white : const Color(0xFF0F172A)
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        authProvider.user?.email ?? "AI Power User",
                        style: GoogleFonts.outfit(
                          color: isDark ? Colors.white70 : Colors.black54, 
                          fontSize: 13
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Action Buttons
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ElevatedButton.icon(
              onPressed: () {
                chatProvider.createNewChat();
                Navigator.pop(context);
              },
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text("New Session"),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
                backgroundColor: isDark ? AppTheme.primaryColor : AppTheme.primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
          
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Divider(height: 1, thickness: 0.5),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Row(
              children: [
                const Icon(Icons.history_rounded, size: 16, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  "RECENT SESSIONS", 
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.w800, 
                    fontSize: 11, 
                    letterSpacing: 1.2,
                    color: isDark ? Colors.white54 : Colors.black54,
                  )
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: chatProvider.sessions.length,
              itemBuilder: (context, index) {
                final session = chatProvider.sessions[index];
                final isSelected = chatProvider.currentChatId == session.id;
                return Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  decoration: BoxDecoration(
                    color: isSelected ? AppTheme.primaryColor.withValues(alpha: 0.1) : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    dense: true,
                    leading: Icon(Icons.chat_bubble_outline_rounded, size: 20, 
                      color: isSelected ? AppTheme.primaryColor : Colors.grey),
                    title: Text(
                      session.title,
                      style: GoogleFonts.outfit(
                        color: isSelected ? AppTheme.primaryColor : null,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                    onTap: () {
                      chatProvider.switchChat(session.id);
                      Navigator.pop(context);
                    },
                    trailing: isSelected ? null : IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Colors.grey),
                      onPressed: () => chatProvider.deleteChat(session.id),
                    ),
                  ),
                );
              },
            ),
          ),

          const Divider(color: Colors.white10),
          _drawerItem(Icons.mic_none, "Voice Studio", () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (context) => const VoiceGeneratorScreen()));
          }),
          _drawerItem(Icons.psychology_outlined, "Memory Vault", () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (context) => const MemoryManagerScreen()));
          }),
          _drawerItem(Icons.settings_outlined, "Settings", () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()));
          }),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              "v1.0.0",
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            ),
          ),
          const SizedBox(height: 10),
          _drawerItem(Icons.logout, "Logout", () {
            Provider.of<AuthProvider>(context, listen: false).signOut();
          }, color: Colors.redAccent),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, VoidCallback onTap, {Color? color}) {
    return ListTile(
      leading: Icon(icon, color: color ?? AppTheme.textSecondary),
      title: Text(title, style: GoogleFonts.outfit(color: color ?? Colors.white)),
      onTap: onTap,
    );
  }

  Widget _buildModelSelector(ChatProvider chatProvider) {
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(vertical: 12),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _modelChip("Gemini Flash", ApiConstants.fastModel, Icons.bolt_rounded, chatProvider),
          _modelChip("Claude 3.5", ApiConstants.smartModel, Icons.auto_awesome_rounded, chatProvider),
          _modelChip("Llama 3.3", ApiConstants.codingModel, Icons.terminal_rounded, chatProvider),
        ],
      ),
    );
  }

  Widget _modelChip(String label, String modelId, IconData icon, ChatProvider chatProvider) {
    final bool isSelected = chatProvider.selectedModel == modelId;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () => chatProvider.setSelectedModel(modelId),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : (isDark ? const Color(0xFF1E293B) : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppTheme.primaryColor : Colors.grey.withValues(alpha: 0.1),
            width: 1.5,
          ),
          boxShadow: isSelected ? [
            BoxShadow(color: AppTheme.primaryColor.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 4))
          ] : null,
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: isSelected ? Colors.white : Colors.grey),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.outfit(
                color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputArea(ChatProvider chatProvider) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildModelSelector(chatProvider),
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _controller,
                    style: GoogleFonts.outfit(fontSize: 15, color: isDark ? Colors.white : Colors.black87),
                    decoration: InputDecoration(
                      hintText: "Message SiddhaBot...",
                      hintStyle: GoogleFonts.outfit(color: Colors.grey, fontWeight: FontWeight.w400),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.mic_none_rounded, color: AppTheme.primaryColor),
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const VoiceGeneratorScreen())),
                      ),
                    ),
                    onSubmitted: (_) => _handleSend(chatProvider),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: chatProvider.isSending ? null : () => _handleSend(chatProvider),
                child: Container(
                  height: 56,
                  width: 56,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.primaryColor, Color(0xFF4F46E5)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryColor.withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: chatProvider.isSending
                      ? const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Icon(Icons.send_rounded, color: Colors.white, size: 24),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _handleSend(ChatProvider chatProvider) {
    if (_controller.text.trim().isEmpty) return;
    chatProvider.sendMessage(_controller.text.trim());
    _controller.clear();
    _scrollToBottom();
  }

  Widget _buildEmptyState() {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: FadeInUp(
        duration: const Duration(milliseconds: 600),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.auto_awesome_rounded, size: 60, color: AppTheme.primaryColor),
            ),
            const SizedBox(height: 32),
            Text(
              "How can I help you today?",
              style: GoogleFonts.outfit(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : const Color(0xFF1E293B),
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "Select a model and start a conversation",
              style: GoogleFonts.outfit(
                color: isDark ? Colors.white54 : Colors.black54,
                fontSize: 15,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
