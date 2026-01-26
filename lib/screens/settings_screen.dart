import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/chat_provider.dart';
import '../services/model_manager.dart';
import 'model_download_screen.dart';

/// Settings screen
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          // Model Management
          _buildSectionHeader(theme, 'Model Management'),
          ListTile(
            leading: const Icon(Icons.download),
            title: const Text('Manage Models'),
            subtitle: const Text('Download or delete AI models'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ModelDownloadScreen(),
              ),
            ),
          ),
          Consumer<ModelManager>(
            builder: (context, modelManager, _) {
              final downloaded = modelManager.downloadedModels.length;
              return ListTile(
                leading: const Icon(Icons.storage),
                title: const Text('Downloaded Models'),
                subtitle: Text('$downloaded model${downloaded != 1 ? 's' : ''} downloaded'),
              );
            },
          ),
          
          const Divider(),
          
          // Chat Options
          _buildSectionHeader(theme, 'Chat'),
          ListTile(
            leading: const Icon(Icons.delete_sweep),
            title: const Text('Clear Chat History'),
            subtitle: const Text('Remove all messages'),
            onTap: () => _showClearChatDialog(context),
          ),
          
          const Divider(),
          
          // About
          _buildSectionHeader(theme, 'About'),
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('Offline AI Chat'),
            subtitle: const Text('Version 1.0.0'),
          ),
          ListTile(
            leading: const Icon(Icons.code),
            title: const Text('Powered by llama.cpp'),
            subtitle: const Text('Local inference engine'),
          ),
          
          const SizedBox(height: 32),
          
          // Info card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              color: theme.colorScheme.primaryContainer.withOpacity(0.3),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.offline_bolt,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '100% Offline',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'All AI inference runs locally on your device. No data is sent to the internet.',
                      style: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildSectionHeader(ThemeData theme, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
  
  void _showClearChatDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Chat History'),
        content: const Text('Are you sure you want to clear all messages?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<ChatProvider>().clearMessages();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Chat history cleared')),
              );
            },
            child: const Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
