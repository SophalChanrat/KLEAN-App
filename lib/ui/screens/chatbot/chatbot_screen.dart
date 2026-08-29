import 'package:flutter/material.dart';
import 'package:klean_app/ui/screens/chatbot/viewmodels/chatbot_viewmodel.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:provider/provider.dart';

import 'widgets/widgets.dart';

class ChatbotScreen extends StatelessWidget {
  const ChatbotScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ChatbotViewModel()..init(),
      child: const _ChatbotView(),
    );
  }
}

class _ChatbotView extends StatefulWidget {
  const _ChatbotView();

  @override
  State<_ChatbotView> createState() => _ChatbotViewState();
}

class _ChatbotViewState extends State<_ChatbotView> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _warnedOffline = false;

  static const List<String> _quickActions = [
    'How to Book',
    'Popular Food',
    'Nearest Restaurant',
    'Budget Restaurant',
  ];

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _send(String message) async {
    _messageController.clear();
    _scrollToBottom();
    await context.read<ChatbotViewModel>().send(message);
    _scrollToBottom();
  }

  void _showOfflineBanner(ChatbotViewModel vm) {
    if (_warnedOffline || vm.isBackendReachable) return;
    _warnedOffline = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Chatbot server is not reachable'),
          backgroundColor: KleanColors.warning,
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'Retry',
            textColor: KleanColors.textWhite,
            onPressed: () {
              _warnedOffline = false;
              context.read<ChatbotViewModel>().checkConnection();
            },
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ChatbotViewModel>(
      builder: (context, vm, _) {
        _showOfflineBanner(vm);

        return Scaffold(
          backgroundColor: KleanColors.primary,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                const ChatbotHeader(),
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      color: KleanColors.surface,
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
                      child: vm.hasMessages
                          ? _buildChatView(vm)
                          : ChatbotWelcomeView(
                              userName: vm.userName,
                              quickActions: _quickActions,
                              onQuickAction: _send,
                            ),
                    ),
                  ),
                ),
                ChatInputArea(controller: _messageController, onSend: _send),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildChatView(ChatbotViewModel vm) {
    final messages = vm.messages;
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(KleanSpacings.m),
      itemCount: messages.length + (vm.isSending ? 1 : 0),
      itemBuilder: (context, index) => index == messages.length
          ? const ChatLoadingBubble()
          : ChatMessageBubble(message: messages[index]),
    );
  }
}
