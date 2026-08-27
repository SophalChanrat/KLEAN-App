import 'package:flutter/material.dart';
import 'package:klean_app/services/chatbot.dart';
import 'package:klean_app/data/repository/auth_repository.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/display/nav_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/router/app_router.dart';
import 'widgets/widgets.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ChatbotService _chatbotService = ChatbotService();
  final AuthRepository _auth = AuthRepository();

  final List<ChatMessage> _messages = [];
  bool _isLoading = false;
  bool _isConnected = true;
  String _userName = 'User';
  String? _userId;

  static const List<String> _quickActions = [
    'How to Book',
    'Popular Food',
    'Nearest Restaurant',
    'Budget Restaurant',
  ];

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    _loadUserInfo();
    await _checkConnection();
  }

  void _loadUserInfo() {
    final user = _auth.currentUser;
    if (user != null) {
      setState(() {
        _userName = user.displayName ?? user.email?.split('@').first ?? 'User';
        _userId = user.uid;
      });
    }
  }

  Future<void> _checkConnection() async {
    final isConnected = await _chatbotService.healthCheck();
    if (mounted) {
      setState(() {
        _isConnected = isConnected;
      });

      if (!isConnected) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('⚠️ Chatbot server is not reachable'),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: _checkConnection,
            ),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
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

  Future<void> _sendMessage(String message) async {
    if (message.trim().isEmpty) return;

    final userMessage = ChatMessage(content: message.trim(), isUser: true);

    setState(() {
      _messages.add(userMessage);
      _isLoading = true;
    });

    _messageController.clear();
    _scrollToBottom();

    try {
      final response = await _chatbotService.sendMessage(
        message.trim(),
        userId: _userId,
      );

      setState(() {
        _messages.add(ChatMessage(content: response, isUser: false));
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _messages.add(
          ChatMessage(
            content:
                'Sorry, I couldn\'t connect to the server. Please check your internet connection and try again.',
            isUser: false,
          ),
        );
        _isLoading = false;
      });
    }

    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KleanColors.primary,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            const ChatbotHeader(),

            // Chat area
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(KleanSpacings.radiusLarge),
                    topRight: Radius.circular(KleanSpacings.radiusLarge),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(KleanSpacings.radiusLarge),
                    topRight: Radius.circular(KleanSpacings.radiusLarge),
                  ),
                  child: _messages.isEmpty
                      ? ChatbotWelcomeView(
                          userName: _userName,
                          quickActions: _quickActions,
                          onQuickAction: _sendMessage,
                        )
                      : _buildChatView(),
                ),
              ),
            ),

            // Input area
            ChatInputArea(controller: _messageController, onSend: _sendMessage),
            SafeArea(
              top: false,
              child: KleanNavBar(
                items: const [
                  NavBarItem(icon: Icons.home, label: 'Home'),
                  NavBarItem(icon: Icons.search, label: 'Search'),
                  NavBarItem(icon: Icons.chat_bubble_outline, label: 'Chat'),
                  NavBarItem(icon: Icons.favorite_border, label: 'Favourite'),
                  NavBarItem(icon: Icons.person, label: 'Profile'),
                ],
                currentIndex: 2, // Chat tab selected
                onTap: (index) {
                  context.go(AppRouter.routeForBottomTab(index));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatView() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(KleanSpacings.m),
      itemCount: _messages.length + (_isLoading ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _messages.length && _isLoading) {
          return const ChatLoadingBubble();
        }
        return ChatMessageBubble(message: _messages[index]);
      },
    );
  }
}
