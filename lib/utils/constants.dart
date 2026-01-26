import '../models/model_info.dart';

/// App-wide constants and configuration
class AppConstants {
  AppConstants._();
  
  /// App name
  static const String appName = 'Offline AI Chat';
  
  /// App version
  static const String appVersion = '1.0.0';
  
  /// Default context length for inference
  static const int defaultContextLength = 2048;
  
  /// Maximum tokens to generate per response
  static const int maxResponseTokens = 512;
  
  /// Models directory name (inside app documents)
  static const String modelsDirectory = 'models';
}

/// Available models registry
/// 
/// Add new models here by providing their Hugging Face download URLs
/// and metadata.
class ModelRegistry {
  ModelRegistry._();
  
  /// List of available models for download
  static const List<ModelInfo> availableModels = [
    // TinyLlama - Small and fast, good for testing
    ModelInfo(
      id: 'tinyllama-1.1b-chat',
      name: 'TinyLlama 1.1B Chat',
      description: 'Lightweight model, fast inference. Great for quick responses and testing.',
      downloadUrl: 'https://huggingface.co/TheBloke/TinyLlama-1.1B-Chat-v1.0-GGUF/resolve/main/tinyllama-1.1b-chat-v1.0.Q4_K_M.gguf',
      sizeBytes: 669000000, // ~669 MB
      fileName: 'tinyllama-1.1b-chat-v1.0.Q4_K_M.gguf',
      quantization: ModelQuantization.q4_k_m,
      contextLength: 2048,
    ),
    
    // Phi-2 - Microsoft's compact but capable model
    ModelInfo(
      id: 'phi-2',
      name: 'Phi-2 (Microsoft)',
      description: 'Microsoft\'s 2.7B model with strong reasoning capabilities.',
      downloadUrl: 'https://huggingface.co/TheBloke/phi-2-GGUF/resolve/main/phi-2.Q4_K_M.gguf',
      sizeBytes: 1700000000, // ~1.7 GB
      fileName: 'phi-2.Q4_K_M.gguf',
      quantization: ModelQuantization.q4_k_m,
      contextLength: 2048,
    ),
    
    // Mistral 7B - High quality, larger model
    ModelInfo(
      id: 'mistral-7b-instruct',
      name: 'Mistral 7B Instruct',
      description: 'Powerful 7B model with excellent instruction following. Requires 8GB+ RAM.',
      downloadUrl: 'https://huggingface.co/TheBloke/Mistral-7B-Instruct-v0.2-GGUF/resolve/main/mistral-7b-instruct-v0.2.Q4_K_M.gguf',
      sizeBytes: 4370000000, // ~4.37 GB
      fileName: 'mistral-7b-instruct-v0.2.Q4_K_M.gguf',
      quantization: ModelQuantization.q4_k_m,
      contextLength: 2048,
    ),
    
    // Qwen2 0.5B - Ultra lightweight
    ModelInfo(
      id: 'qwen2-0.5b-instruct',
      name: 'Qwen2 0.5B Instruct',
      description: 'Ultra-small model from Alibaba. Very fast, good for low-memory devices.',
      downloadUrl: 'https://huggingface.co/Qwen/Qwen2-0.5B-Instruct-GGUF/resolve/main/qwen2-0_5b-instruct-q4_k_m.gguf',
      sizeBytes: 400000000, // ~400 MB
      fileName: 'qwen2-0_5b-instruct-q4_k_m.gguf',
      quantization: ModelQuantization.q4_k_m,
      contextLength: 2048,
    ),

    // Google Gemma 2B (Public Mirror)
    ModelInfo(
      id: 'gemma-2b-it',
      name: 'Gemma 2B IT',
      description: 'Google\'s lightweight 2B model. Good balance of speed and quality.',
      // Using a public un-gated mirror
      downloadUrl: 'https://huggingface.co/bartowski/gemma-2-2b-it-GGUF/resolve/main/gemma-2-2b-it-Q4_K_M.gguf',
      sizeBytes: 1630000000, 
      fileName: 'gemma-2b-it-Q4_K_M.gguf',
      quantization: ModelQuantization.q4_k_m,
      contextLength: 2048,
    ),

    // Llama 3 8B (Quantum Optimized)
    ModelInfo(
      id: 'llama-3-8b-instruct',
      name: 'Llama 3 8B Instruct',
      description: 'State-of-the-art open model (Meta). Requires 6GB+ RAM.',
      downloadUrl: 'https://huggingface.co/lmstudio-community/Meta-Llama-3-8B-Instruct-GGUF/resolve/main/Meta-Llama-3-8B-Instruct-Q4_K_M.gguf',
      sizeBytes: 4920000000, // ~4.92 GB
      fileName: 'Meta-Llama-3-8B-Instruct-Q4_K_M.gguf',
      quantization: ModelQuantization.q4_k_m,
      contextLength: 2048,
    ),
  ];
  
  /// Get model by ID
  static ModelInfo? getModelById(String id) {
    try {
      return availableModels.firstWhere((m) => m.id == id);
    } catch (_) {
      return null;
    }
  }
}
