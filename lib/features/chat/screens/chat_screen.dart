// filepath: lib/features/chat/screens/chat_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:klean_app/core/constants/app_constants.dart';
import 'package:klean_app/providers/chat_provider.dart';
import 'package:klean_app/features/chat/widgets/chat_bubble.dart';
import 'package:klean_app/features/chat/widgets/message_input.dart';

/// The main chat screen.
///
/// Displays the message list (real‑time from Firestore) and the input bar.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Sign in anonymously as soon as the screen loads.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChatProvider>().signInAnonymously();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Scrolls to the bottom of the list after a new message arrives.
  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appTitle),
        centerTitle: true,
        elevation: 1,
        actions: [
          // Optional: clear chat button.
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Clear chat',
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Clear chat?'),
                  content: const Text(
                    'This will delete all messages. This action cannot be undone.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );
              if (confirmed == true && context.mounted) {
                context.read<ChatProvider>().clearChat();
              }
            },
          ),
        ],
      ),
      body: Consumer<ChatProvider>(
        builder: (context, chatProvider, _) {
          // ── Loading state (auth in progress) ──
          if (chatProvider.isLoading && chatProvider.user == null) {
            return const Center(child: CircularProgressIndicator());
          }

          // ── Error state (auth failed) ──
          if (chatProvider.user == null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    chatProvider.errorMessage ?? 'Unable to sign in.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: chatProvider.signInAnonymously,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          // ── Authenticated: show chat ──
          // Scroll to bottom whenever the message list changes.
          WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

          final messages = chatProvider.messages;

          return Column(
            children: [
              // ── Message list ──
              Expanded(
                child: messages.isEmpty
                    ? const Center(
                        child: Text(
                          'Say hello 👋',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 16,
                        ),
                        itemCount: messages.length,
                        itemBuilder: (context, index) {
                          final msg = messages[index];
                          return ChatBubble(
                            message: msg,
                            onRetry: msg.isFailed
                                ? () => chatProvider.retryMessage(msg)
                                : null,
                          );
                        },
                      ),
              ),

              // ── Input bar ──
              MessageInput(
                onSend: chatProvider.sendMessage,
              ),
            ],
          );
        },
      ),
    );
  }
}
