import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/model_info.dart';
import '../services/model_manager.dart';
import '../utils/constants.dart';
import '../widgets/model_card.dart';
import 'chat_screen.dart';

/// Screen for downloading AI models
class ModelDownloadScreen extends StatelessWidget {
  final bool isInitialSetup;
  
  const ModelDownloadScreen({
    super.key,
    this.isInitialSetup = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(isInitialSetup ? 'Welcome' : 'Manage Models'),
        leading: isInitialSetup ? null : const BackButton(),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isInitialSetup) ...[
                    Text(
                      'Download an AI Model',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Choose a model to download. Once downloaded, you can chat completely offline.',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: Colors.grey[400],
                      ),
                    ),
                  ] else ...[
                    Text(
                      'Available Models',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            
            // Model list
            Expanded(
              child: Consumer<ModelManager>(
                builder: (context, modelManager, child) {
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: ModelRegistry.availableModels.length,
                    itemBuilder: (context, index) {
                      final model = ModelRegistry.availableModels[index];
                      final isDownloaded = modelManager.isModelDownloaded(model.id);
                      final progress = modelManager.getProgress(model.id);
                      final isActive = modelManager.activeModelId == model.id;
                      
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: ModelCard(
                          model: model,
                          isDownloaded: isDownloaded,
                          isActive: isActive,
                          downloadProgress: progress,
                          onDownload: () => _handleDownload(context, model),
                          onDelete: () => _handleDelete(context, model),
                          onSelect: () => _handleSelect(context, model),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            
            // Continue button (for initial setup)
            if (isInitialSetup)
              Consumer<ModelManager>(
                builder: (context, modelManager, child) {
                  final hasDownloaded = modelManager.downloadedModels.isNotEmpty;
                  
                  return Padding(
                    padding: const EdgeInsets.all(20),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: hasDownloaded 
                          ? () => _navigateToChat(context)
                          : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.primary,
                          foregroundColor: theme.colorScheme.onPrimary,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: Text(
                          hasDownloaded ? 'Start Chatting' : 'Download a model first',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
  
  void _handleDownload(BuildContext context, ModelInfo model) {
    final modelManager = context.read<ModelManager>();
    modelManager.downloadModel(model.id).catchError((e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Download failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    });
  }
  
  void _handleDelete(BuildContext context, ModelInfo model) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Model'),
        content: Text('Are you sure you want to delete ${model.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<ModelManager>().deleteModel(model.id);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
  
  void _handleSelect(BuildContext context, ModelInfo model) async {
    final modelManager = context.read<ModelManager>();
    
    try {
      await modelManager.loadModel(model.id);
      if (isInitialSetup && context.mounted) {
        _navigateToChat(context);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load model: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
  
  void _navigateToChat(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const ChatScreen()),
    );
  }
}
