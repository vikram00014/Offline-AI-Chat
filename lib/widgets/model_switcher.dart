import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/model_manager.dart';
import '../screens/model_download_screen.dart';

/// Bottom sheet widget for switching between models
class ModelSwitcher extends StatelessWidget {
  const ModelSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Consumer<ModelManager>(
      builder: (context, modelManager, _) {
        final downloadedModels = modelManager.downloadedModels;
        
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[600],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            
            // Title
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Switch Model',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ModelDownloadScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Get More'),
                  ),
                ],
              ),
            ),
            
            // Model list
            if (downloadedModels.isEmpty)
              Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(
                      Icons.download,
                      size: 48,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No models downloaded',
                      style: TextStyle(color: Colors.grey[400]),
                    ),
                  ],
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: downloadedModels.length,
                itemBuilder: (context, index) {
                  final model = downloadedModels[index];
                  final isActive = modelManager.activeModelId == model.id;
                  
                  return ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isActive 
                          ? theme.colorScheme.primary.withOpacity(0.2)
                          : Colors.grey[800],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.psychology,
                        color: isActive 
                          ? theme.colorScheme.primary
                          : Colors.grey[400],
                      ),
                    ),
                    title: Text(model.name),
                    subtitle: Text(
                      '${model.sizeString} • ${model.quantizationString}',
                      style: TextStyle(color: Colors.grey[500]),
                    ),
                    trailing: isActive
                      ? Icon(
                          Icons.check_circle,
                          color: theme.colorScheme.primary,
                        )
                      : modelManager.isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.chevron_right),
                    onTap: isActive || modelManager.isLoading
                      ? null
                      : () => _loadModel(context, model.id),
                  );
                },
              ),
            
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }
  
  void _loadModel(BuildContext context, String modelId) async {
    final modelManager = context.read<ModelManager>();
    
    try {
      await modelManager.loadModel(modelId);
      if (context.mounted) {
        Navigator.pop(context);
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
}
