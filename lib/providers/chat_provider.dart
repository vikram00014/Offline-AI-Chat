import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/chat_message.dart';
import '../services/llama_service.dart';
import '../services/model_manager.dart';

/// Provider for chat state management
/// 
/// Manages chat messages, generation state, and model interactions.
class ChatProvider extends ChangeNotifier {
  final LlamaService _llamaService = LlamaService.instance;
  final ModelManager _modelManager = ModelManager.instance;
  
  final List<ChatMessage> _messages = [];
  bool _isGenerating = false;
  String _currentStreamingContent = '';
  
  /// All chat messages
  List<ChatMessage> get messages => List.unmodifiable(_messages);
  
  /// Whether AI is currently generating a response
  bool get isGenerating => _isGenerating;
  
  /// Whether a model is loaded and ready
  bool get isModelReady => _modelManager.activeModelId != null;
  
  /// Current active model name
  String get activeModelName {
    final modelId = _modelManager.activeModelId;
    if (modelId == null) return 'No model loaded';
    
    try {
      return _modelManager.downloadedModels
        .firstWhere((m) => m.id == modelId)
        .name;
    } catch (_) {
      return modelId;
    }
  }
  
  /// Send a message and get a streaming response
  Future<void> sendMessage(String content) async {
    if (content.trim().isEmpty) return;
    if (!isModelReady) {
      throw StateError('No model loaded');
    }
    if (_isGenerating) return;
    
    // Add user message
    final userMessage = ChatMessage.user(content);
    _messages.add(userMessage);
    notifyListeners();
    
    // Create placeholder for AI response
    _currentStreamingContent = '';
    final aiMessage = ChatMessage.assistant('', isStreaming: true);
    _messages.add(aiMessage);
    _isGenerating = true;
    notifyListeners();
    
    try {
      // Create message history for context (exclude empty streaming message)
      final history = _messages.sublist(0, _messages.length - 1);
      
      // Generate response with streaming
      await for (final token in _llamaService.generateResponse(history)) {
        _currentStreamingContent += token;
        
        // Update the last message with new content
        _messages[_messages.length - 1] = aiMessage.copyWith(
          content: _currentStreamingContent,
          isStreaming: true,
        );
        notifyListeners();
      }
      
      // Mark as complete
      _messages[_messages.length - 1] = aiMessage.copyWith(
        content: _currentStreamingContent,
        isStreaming: false,
      );
    } catch (e) {
      // Add error message
      _messages[_messages.length - 1] = aiMessage.copyWith(
        content: 'Error: ${e.toString()}',
        isStreaming: false,
      );
    } finally {
      _isGenerating = false;
      notifyListeners();
    }
  }
  
  /// Stop generation
  Future<void> stopGeneration() async {
    if (_isGenerating) {
      await _llamaService.stopGeneration();
      _isGenerating = false;
      
      // Mark current streaming message as complete
      if (_messages.isNotEmpty && _messages.last.isStreaming) {
        _messages[_messages.length - 1] = _messages.last.copyWith(
          isStreaming: false,
        );
      }
      notifyListeners();
    }
  }
  
  /// Clear all messages
  void clearMessages() {
    _messages.clear();
    notifyListeners();
  }
}
