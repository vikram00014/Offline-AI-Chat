import 'dart:async';
import 'package:fllama/fllama.dart';
import '../models/chat_message.dart';

/// Service for running local LLM inference using fllama (llama.cpp binding)
/// 
/// This service provides methods to load models and generate responses
/// using the fllama package which wraps llama.cpp for Flutter.
class LlamaService {
  static LlamaService? _instance;
  
  /// Singleton instance
  static LlamaService get instance {
    _instance ??= LlamaService._();
    return _instance!;
  }
  
  LlamaService._();
  
  String? _currentModelPath;
  String? _currentModelId;
  bool _isGenerating = false;
  
  /// Currently loaded model ID
  String? get currentModelId => _currentModelId;
  
  /// Whether a model is currently loaded
  bool get isModelLoaded => _currentModelPath != null;
  
  /// Whether generation is in progress
  bool get isGenerating => _isGenerating;
  
  /// Load a GGUF model from the specified path
  /// 
  /// With fllama, models are loaded per-request, so this just stores the path.
  Future<bool> loadModel(String modelPath, String modelId) async {
    _currentModelPath = modelPath;
    _currentModelId = modelId;
    return true;
  }
  
  /// Unload the current model
  Future<void> unloadModel() async {
    _currentModelPath = null;
    _currentModelId = null;
  }
  
  /// Generate a response with streaming tokens
  /// 
  /// Returns a stream of response strings as they are generated.
  Stream<String> generateResponse(List<ChatMessage> messages) async* {
    if (_currentModelPath == null) {
      throw StateError('No model loaded');
    }
    
    if (_isGenerating) {
      throw StateError('Generation already in progress');
    }
    
    _isGenerating = true;
    
    try {
      final completer = Completer<void>();
      String lastResponse = '';
      
      // Convert internal ChatMessage to fllama Message
      final fllamaMessages = messages.map((msg) {
        return Message(
          msg.role == MessageRole.user ? Role.user : Role.assistant,
          msg.content,
        );
      }).toList();
      
      // Add system prompt if needed (or ensure it's first)
      if (fllamaMessages.isEmpty || fllamaMessages.first.role != Role.system) {
        fllamaMessages.insert(0, Message(Role.system, 'You are a helpful AI assistant.'));
      }
      
      final request = OpenAiRequest(
        maxTokens: 512,
        messages: fllamaMessages, // Pass the conversation history
        modelPath: _currentModelPath!,
        numGpuLayers: 0,
        contextSize: 2048,
        temperature: 0.7,
        presencePenalty: 1.1,
        // Stop tokens removed as they were not supported in this fllama version
      );
      
      // Use StreamController to yield tokens
      final controller = StreamController<String>();
      
      // Stop tokens to check for
      final stopTokens = ['User:', '\nUser:', 'Assistant:', '\nAssistant:'];
      bool stopped = false;
      
      // fllama callback: (response, stopReason, done)
      fllamaChat(request, (String response, String stopReason, bool done) {
        if (stopped) return;

        // Calculate the new tokens (delta)
        if (response.length > lastResponse.length) {
          final newContent = response.substring(lastResponse.length);
          
          // Check for full response leakage
          bool foundStop = false;
          for (final stop in stopTokens) {
            if (response.contains(stop) || newContent.contains(stop)) {
              foundStop = true;
              break; 
            }
          }
          
          if (foundStop) {
             stopped = true;
             controller.close();
             completer.complete();
             return;
          }

          controller.add(newContent);
        }
        lastResponse = response;
        
        if (done && !stopped) {
          controller.close();
          completer.complete();
        }
      });
      
      // Yield tokens from the stream
      await for (final token in controller.stream) {
        yield token;
      }
      
      await completer.future;
    } finally {
      _isGenerating = false;
    }
  }
  
  /// Stop ongoing text generation
  Future<void> stopGeneration() async {
    // fllama doesn't have a stop method, but we can set flag
    _isGenerating = false;
  }
}
