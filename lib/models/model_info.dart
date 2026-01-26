/// Data model representing an AI model that can be downloaded and used
/// 
/// Contains metadata about the model including download URL, file size,
/// and local storage path.
class ModelInfo {
  final String id;
  final String name;
  final String description;
  final String downloadUrl;
  final int sizeBytes;
  final String fileName;
  final ModelQuantization quantization;
  final int contextLength;
  
  const ModelInfo({
    required this.id,
    required this.name,
    required this.description,
    required this.downloadUrl,
    required this.sizeBytes,
    required this.fileName,
    required this.quantization,
    this.contextLength = 2048,
  });
  
  /// Human-readable size string
  String get sizeString {
    if (sizeBytes >= 1024 * 1024 * 1024) {
      return '${(sizeBytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
    } else if (sizeBytes >= 1024 * 1024) {
      return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(0)} MB';
    } else {
      return '${(sizeBytes / 1024).toStringAsFixed(0)} KB';
    }
  }
  
  /// Quantization level as string
  String get quantizationString {
    switch (quantization) {
      case ModelQuantization.q4_0:
        return 'Q4_0';
      case ModelQuantization.q4_k_m:
        return 'Q4_K_M';
      case ModelQuantization.q5_k_m:
        return 'Q5_K_M';
      case ModelQuantization.q8_0:
        return 'Q8_0';
    }
  }
  
  @override
  String toString() => 'ModelInfo(id: $id, name: $name)';
}

/// Model quantization levels
enum ModelQuantization {
  q4_0,
  q4_k_m,
  q5_k_m,
  q8_0,
}

/// Download state for a model
enum ModelDownloadState {
  notDownloaded,
  downloading,
  downloaded,
  error,
}

/// Tracks download progress for a model
class ModelDownloadProgress {
  final String modelId;
  final ModelDownloadState state;
  final double progress; // 0.0 to 1.0
  final String? errorMessage;
  
  const ModelDownloadProgress({
    required this.modelId,
    required this.state,
    this.progress = 0.0,
    this.errorMessage,
  });
  
  ModelDownloadProgress copyWith({
    ModelDownloadState? state,
    double? progress,
    String? errorMessage,
  }) {
    return ModelDownloadProgress(
      modelId: modelId,
      state: state ?? this.state,
      progress: progress ?? this.progress,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
