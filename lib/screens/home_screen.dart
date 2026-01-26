import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/model_manager.dart';
import 'chat_screen.dart';
import 'model_download_screen.dart';

/// Home screen - entry point of the app
/// 
/// Shows model download screen if no models downloaded,
/// otherwise shows the chat screen.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Try to restore the last active model
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final modelManager = context.read<ModelManager>();
      modelManager.restoreLastActiveModel();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ModelManager>(
      builder: (context, modelManager, child) {
        // If no models downloaded, show download screen
        if (modelManager.downloadedModels.isEmpty) {
          return const ModelDownloadScreen(isInitialSetup: true);
        }
        
        // Show chat screen
        return const ChatScreen();
      },
    );
  }
}
