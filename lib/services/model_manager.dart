import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter_downloader/flutter_downloader.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/model_info.dart';
import '../utils/constants.dart';
import 'llama_service.dart';

/// Manages model downloads, storage, and switching
class ModelManager extends ChangeNotifier {
  static ModelManager? _instance;
  
  static ModelManager get instance {
    _instance ??= ModelManager._();
    return _instance!;
  }
  
  ModelManager._() {
    _init();
  }
  
  final LlamaService _llamaService = LlamaService.instance;
  final ReceivePort _port = ReceivePort();
  
  // State
  final Map<String, ModelDownloadProgress> _downloadProgress = {};
  final Set<String> _downloadedModels = {};
  // Map taskId -> modelId
  final Map<String, String> _activeTasks = {}; 
  
  String? _activeModelId;
  bool _isLoading = false;
  String? _modelsDirectory;
  
  String? get activeModelId => _activeModelId;
  bool get isLoading => _isLoading;
  ModelDownloadProgress? getProgress(String modelId) => _downloadProgress[modelId];
  bool isModelDownloaded(String modelId) => _downloadedModels.contains(modelId);
  
  List<ModelInfo> get downloadedModels {
    return ModelRegistry.availableModels
      .where((m) => _downloadedModels.contains(m.id))
      .toList();
  }
  
  Future<void> _init() async {
    final appDir = await getApplicationDocumentsDirectory();
    _modelsDirectory = '${appDir.path}/${AppConstants.modelsDirectory}';
    
    final dir = Directory(_modelsDirectory!);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    
    // Register background isolate callback
    IsolateNameServer.registerPortWithName(_port.sendPort, 'downloader_send_port');
    _port.listen((dynamic data) {
      String id = data[0];
      int status = data[1];
      int progress = data[2];
      _onDownloadUpdate(id, status, progress);
    });
    FlutterDownloader.registerCallback(downloadCallback);
    
    await _loadDownloadedModels();
    notifyListeners();
  }
  
  void _onDownloadUpdate(String taskId, int status, int progress) {
    // Find modelId for this taskId
    final modelId = _activeTasks[taskId];
    if (modelId == null) return;
    
    // Status constants: 2=Running, 3=Complete, 4=Failed, 5=Canceled
    if (status == 2) { // Running
       _downloadProgress[modelId] = ModelDownloadProgress(
        modelId: modelId,
        state: ModelDownloadState.downloading,
        progress: progress / 100.0,
      );
    } else if (status == 3) { // Complete
      _downloadProgress[modelId] = ModelDownloadProgress(
        modelId: modelId,
        state: ModelDownloadState.downloaded,
        progress: 1.0,
      );
      _downloadedModels.add(modelId);
      _saveDownloadedModels();
      _activeTasks.remove(taskId);
    } else if (status == 4 || status == 5) { // Failed or Canceled
      if (status == 4) {
         _downloadProgress[modelId] = ModelDownloadProgress(
          modelId: modelId,
          state: ModelDownloadState.error,
          errorMessage: 'Download failed',
        );
      }
      _activeTasks.remove(taskId);
    }
    notifyListeners();
  }
  
  Future<void> _saveDownloadedModels() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('downloaded_models', _downloadedModels.toList());
  }

  Future<void> _loadDownloadedModels() async {
    final prefs = await SharedPreferences.getInstance();
    final downloaded = prefs.getStringList('downloaded_models') ?? [];
    
    for (final modelId in downloaded) {
      final model = ModelRegistry.getModelById(modelId);
      if (model != null) {
        final filePath = await getModelPath(modelId);
        if (await File(filePath).exists()) {
          _downloadedModels.add(modelId);
        }
      }
    }
    notifyListeners();
  }
  
  Future<String> getModelPath(String modelId) async {
    if (_modelsDirectory == null) {
      final appDir = await getApplicationDocumentsDirectory();
      _modelsDirectory = '${appDir.path}/${AppConstants.modelsDirectory}';
    }
    final model = ModelRegistry.getModelById(modelId);
    return '$_modelsDirectory/${model!.fileName}';
  }
  
  Future<void> downloadModel(String modelId) async {
    final model = ModelRegistry.getModelById(modelId);
    if (model == null) return;
    
    // Check if already downloading (simple check)
    if (_downloadProgress[modelId]?.state == ModelDownloadState.downloading) return;
    
    // Set initial progress
    _downloadProgress[modelId] = ModelDownloadProgress(
      modelId: modelId,
      state: ModelDownloadState.downloading,
      progress: 0.0,
    );
    notifyListeners();
    
    // Enqueue
    final taskId = await FlutterDownloader.enqueue(
      url: model.downloadUrl,
      savedDir: _modelsDirectory!,
      fileName: model.fileName,
      showNotification: true, // Show notification on status bar
      openFileFromNotification: false,
    );
    
    if (taskId != null) {
      _activeTasks[taskId] = modelId;
    }
  }
  
  Future<void> cancelDownload(String modelId) async {
    // Find taskId
    String? taskId;
    for (final entry in _activeTasks.entries) {
      if (entry.value == modelId) {
        taskId = entry.key;
        break;
      }
    }
    
    if (taskId != null) {
      await FlutterDownloader.cancel(taskId: taskId);
      _activeTasks.remove(taskId);
    }
    
    _downloadProgress[modelId] = ModelDownloadProgress(
      modelId: modelId,
      state: ModelDownloadState.notDownloaded,
    );
    
    // Clean up file if needed (FlutterDownloader might leave partials, usually ok)
    notifyListeners();
  }
  
  Future<void> deleteModel(String modelId) async {
    if (_activeModelId == modelId) {
      await unloadCurrentModel();
    }
    
    try {
      final filePath = await getModelPath(modelId);
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
    
    _downloadedModels.remove(modelId);
    _downloadProgress.remove(modelId);
    await _saveDownloadedModels();
    
    notifyListeners();
  }
  
  Future<bool> loadModel(String modelId) async {
    if (!_downloadedModels.contains(modelId)) {
      throw StateError('Model not downloaded: $modelId');
    }
    
    _isLoading = true;
    notifyListeners();
    
    try {
      if (_activeModelId != null && _activeModelId != modelId) {
        await _llamaService.unloadModel();
      }
      
      final filePath = await getModelPath(modelId);
      final success = await _llamaService.loadModel(filePath, modelId);
      
      if (success) {
        _activeModelId = modelId;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('active_model', modelId);
      }
      
      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }
  
  Future<void> unloadCurrentModel() async {
    await _llamaService.unloadModel();
    _activeModelId = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('active_model');
    notifyListeners();
  }
  
  Future<void> restoreLastActiveModel() async {
    final prefs = await SharedPreferences.getInstance();
    final lastActive = prefs.getString('active_model');
    if (lastActive != null && _downloadedModels.contains(lastActive)) {
      await loadModel(lastActive);
    }
  }
}

// Top-level callback function
@pragma('vm:entry-point')
void downloadCallback(String id, int status, int progress) {
  final SendPort? send = IsolateNameServer.lookupPortByName('downloader_send_port');
  send?.send([id, status, progress]);
}
