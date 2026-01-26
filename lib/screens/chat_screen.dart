import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/chat_provider.dart';
import '../services/model_manager.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/model_switcher.dart';
import 'model_download_screen.dart';
import 'settings_screen.dart';

/// Main chat screen with ChatGPT-like interface
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  bool _hasText = false;
  
  @override
  void initState() {
    super.initState();
    // Listen to text changes to enable/disable send button
    _inputController.addListener(_onTextChanged);
  }
  
  void _onTextChanged() {
    final hasText = _inputController.text.trim().isNotEmpty;
    if (hasText != _hasText) {
      setState(() {
        _hasText = hasText;
      });
    }
  }
  
  @override
  void dispose() {
    _inputController.removeListener(_onTextChanged);
    _inputController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }
  
  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Consumer<ModelManager>(
          builder: (context, modelManager, _) {
            if (modelManager.isLoading) {
              return const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 12),
                  Text('Loading model...'),
                ],
              );
            }
            
            final activeModel = modelManager.downloadedModels
              .where((m) => m.id == modelManager.activeModelId)
              .firstOrNull;
            
            return Text(
              activeModel?.name ?? 'No model loaded',
              style: const TextStyle(fontSize: 16),
            );
          },
        ),
        actions: [
          // Model switcher
          IconButton(
            icon: const Icon(Icons.swap_horiz),
            tooltip: 'Switch Model',
            onPressed: () => _showModelSwitcher(context),
          ),
          // Settings
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Chat messages
          Expanded(
            child: Consumer<ChatProvider>(
              builder: (context, chatProvider, _) {
                if (chatProvider.messages.isEmpty) {
                  return _buildEmptyState(theme);
                }
                
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _scrollToBottom();
                });
                
                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: chatProvider.messages.length,
                  itemBuilder: (context, index) {
                    final message = chatProvider.messages[index];
                    return ChatBubble(message: message);
                  },
                );
              },
            ),
          ),
          
          // Input area
          _buildInputArea(context, theme),
        ],
      ),
    );
  }
  
  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_bubble_outline,
            size: 64,
            color: Colors.grey[600],
          ),
          const SizedBox(height: 16),
          Text(
            'Start a conversation',
            style: theme.textTheme.titleLarge?.copyWith(
              color: Colors.grey[400],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Type a message to begin chatting offline',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildInputArea(BuildContext context, ThemeData theme) {
    return Consumer2<ChatProvider, ModelManager>(
      builder: (context, chatProvider, modelManager, _) {
        final isReady = modelManager.activeModelId != null && !modelManager.isLoading;
        final isGenerating = chatProvider.isGenerating;
        
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            border: Border(
              top: BorderSide(color: Colors.grey[800]!),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                // Text input
                Expanded(
                  child: TextField(
                    controller: _inputController,
                    focusNode: _focusNode,
                    enabled: isReady && !isGenerating,
                    maxLines: 4,
                    minLines: 1,
                    textInputAction: TextInputAction.send,
                    decoration: InputDecoration(
                      hintText: isReady 
                        ? 'Type a message...'
                        : 'Load a model to start chatting',
                      hintStyle: TextStyle(color: Colors.grey[500]),
                    ),
                    onSubmitted: isReady && !isGenerating 
                      ? (_) => _sendMessage(context)
                      : null,
                  ),
                ),
                const SizedBox(width: 12),
                
                // Send / Stop button
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: isGenerating
                    ? IconButton.filled(
                        key: const ValueKey('stop'),
                        onPressed: () => chatProvider.stopGeneration(),
                        icon: const Icon(Icons.stop),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                      )
                    : IconButton.filled(
                        key: const ValueKey('send'),
                        // Now uses _hasText state which updates on text change
                        onPressed: isReady && _hasText
                          ? () => _sendMessage(context)
                          : null,
                        icon: const Icon(Icons.send),
                      ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  
  void _sendMessage(BuildContext context) {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;
    
    _inputController.clear();
    context.read<ChatProvider>().sendMessage(text);
  }
  
  void _showModelSwitcher(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => const ModelSwitcher(),
    );
  }
}
