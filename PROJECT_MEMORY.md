# ==============================
# PROJECT MEMORY FILE
# ==============================
# Version: 1.0.0
# Last Updated: 2026-01-21

## Project Name:
Offline AI Chatbot

## Project Tagline (1 line):
A privacy-first Flutter mobile application for on-device LLM inference requiring zero internet connectivity.

---

## Problem Statement:
Users who require AI chat capabilities face significant privacy and connectivity concerns:
1. **Privacy Risks**: Cloud-based AI chatbots transmit all user data to external servers, exposing sensitive conversations to third parties.
2. **Connectivity Dependency**: Traditional AI assistants require constant internet access, making them unusable in offline scenarios (airplanes, remote areas, network restrictions).
3. **Data Sovereignty**: Users in regulated industries or privacy-conscious individuals cannot use cloud AI due to data residency and confidentiality requirements.

This project exists to provide a **100% offline, privacy-preserving AI chat experience** where no user data ever leaves the device.

---

## Solution Overview:
The application runs Large Language Models (LLMs) locally on Android devices using the `llama.cpp` C++ inference engine, accessed through a Flutter plugin (`fllama`). Users can:
1. Download pre-quantized GGUF model files from Hugging Face directly to their device.
2. Chat with the AI completely offline once a model is downloaded.
3. Switch between multiple downloaded models of varying sizes and capabilities.
4. Experience real-time token streaming for responsive conversations.

---

## Project Scope:

### IN SCOPE:
- Android mobile application (primary target platform)
- Local GGUF model inference via llama.cpp (CPU-only)
- Background model downloads with progress tracking (FlutterDownloader)
- Real-time token streaming to UI
- Multiple model support (TinyLlama 1.1B, Phi-2, Mistral 7B, Qwen2 0.5B, Gemma 2B, Llama 3 8B)
- Model lifecycle management (download, load, unload, delete, switch)
- Material 3 dark mode UI
- Stop-token logic to prevent AI hallucination/rambling
- System prompt injection for assistant persona
- Chat history within session (in-memory only)

### OUT OF SCOPE:
- iOS support (fllama plugin supports it, but not currently targeted)
- Persistent chat history across sessions (no local database implemented)
- GPU inference acceleration (numGpuLayers = 0)
- Fine-tuning or training models on-device
- RAG (Retrieval Augmented Generation) or document ingestion
- Multi-modal inputs (images, audio)
- User accounts or cloud sync
- Model caching/partial downloads/resume
- Push notifications
- In-app model conversion (requires pre-converted GGUF files)

---

## System Architecture:

### High-Level Architecture (Layered Design):
```
┌─────────────────────────────────────────────────────────────────┐
│                    FLUTTER UI LAYER                             │
│   (home_screen, chat_screen, model_download_screen, widgets)    │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│              STATE MANAGEMENT LAYER (Provider/MVVM)             │
│                       (ChatProvider)                            │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                    SERVICE LAYER                                │
│          (LlamaService, ModelManager Singletons)                │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                  FLUTTER PLUGIN LAYER (fllama)                  │
│            (Dart ↔ Native bridge via Method Channels)           │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│              NATIVE C++ ENGINE (llama.cpp)                      │
│       (Loads GGUF models, performs token generation)            │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                  DEVICE HARDWARE                                │
│                     (CPU / RAM)                                 │
└─────────────────────────────────────────────────────────────────┘
```

### Data Flow - Chat Session:
1. User types message in `ChatScreen` → UI Layer
2. `ChatProvider.sendMessage()` appends user message to `_messages` list
3. `ChatProvider` calls `LlamaService.generateResponse(messages)`
4. `LlamaService` converts `ChatMessage` list to fllama `Message` list
5. `LlamaService` injects system prompt ("You are a helpful AI assistant.")
6. `fllamaChat()` invokes native llama.cpp inference
7. Tokens stream back via callback → `StreamController` → Dart async generator
8. `ChatProvider` updates UI on each token via `notifyListeners()`
9. Stop tokens (`User:`, `Assistant:`) are detected to terminate generation early

### Data Flow - Model Download:
1. User taps "Download" on `ModelCard` in `ModelDownloadScreen`
2. `ModelManager.downloadModel()` enqueues task with `FlutterDownloader`
3. Android DownloadManager handles download in background (notification shown)
4. `downloadCallback()` (top-level @pragma entry-point) sends progress via IsolateNameServer port
5. `ModelManager._onDownloadUpdate()` updates `_downloadProgress` map → UI updates via Provider

---

## Tech Stack:

### Frontend:
- **Framework**: Flutter (Dart, SDK ^3.8.1)
- **State Management**: Provider (^6.1.2) with MVVM pattern
- **UI Design System**: Material 3, Dark theme only
- **Widgets**: Custom (ChatBubble, ModelCard, ModelSwitcher)

### Backend:
- N/A (fully local/on-device)

### AI/ML:
- **Inference Engine**: llama.cpp (C++)
- **Flutter Plugin**: fllama (git dependency from https://github.com/Telosnex/fllama.git, branch: main)
- **Model Format**: GGUF (quantized models from Hugging Face)
- **Quantization Levels Supported**: Q4_0, Q4_K_M, Q5_K_M, Q8_0

### Database:
- **Persistent Storage**: SharedPreferences (for downloaded model list, last active model ID)
- **In-Memory**: Dart List<ChatMessage> (no database, no persistence for chat history)

### Cloud / Hosting:
- **Model Hosting**: Hugging Face (direct download URLs, no authentication required for listed models)
- **App Distribution**: Direct APK sideloading (no Play Store deployment documented)

### DevOps / Tools:
- **Build**: Flutter CLI (`flutter build apk --release`)
- **Icons**: flutter_launcher_icons (^0.13.1)
- **Linting**: flutter_lints (^5.0.0)
- **Android Min SDK**: 21

---

## AI Details:

### Model Type:
Pre-trained instruction-tuned LLMs in GGUF format (quantized for mobile inference).

### Models Available:
| Model ID | Name | Parameters | Size (Approx) | RAM Requirement | Context Length |
|----------|------|------------|---------------|-----------------|----------------|
| qwen2-0.5b-instruct | Qwen2 0.5B Instruct | 0.5B | 400 MB | 4 GB | 2048 |
| tinyllama-1.1b-chat | TinyLlama 1.1B Chat | 1.1B | 669 MB | 4 GB | 2048 |
| gemma-2b-it | Gemma 2B IT | 2B | 1.6 GB | 4 GB | 2048 |
| phi-2 | Phi-2 (Microsoft) | 2.7B | 1.7 GB | 6 GB | 2048 |
| mistral-7b-instruct | Mistral 7B Instruct | 7B | 4.37 GB | 8+ GB | 2048 |
| llama-3-8b-instruct | Llama 3 8B Instruct | 8B | 4.92 GB | 6+ GB | 2048 |

### Dataset:
N/A (models are pre-trained externally; no on-device training)

### Training Method:
N/A (inference only)

### Metrics:
- **Inference Speed**: Depends on model size and device hardware (not formally benchmarked)
- **Accuracy**: Determined by upstream model quality (no local evaluation)

### Inference Setup:
- **Context Size**: 2048 tokens (configurable in OpenAiRequest)
- **Max Response Tokens**: 512
- **Temperature**: 0.7
- **Presence Penalty**: 1.1
- **GPU Layers**: 0 (CPU-only inference)
- **Stop Tokens**: Manually checked via string matching (`User:`, `\nUser:`, `Assistant:`, `\nAssistant:`)
- **System Prompt**: "You are a helpful AI assistant."

---

## Data Design:

### Data Sources:
1. **Model Files**: Downloaded from Hugging Face URLs (GGUF format)
2. **User Input**: Text entered in chat input field
3. **Preferences**: SharedPreferences (downloaded_models list, active_model string)

### Storage Format:
- **Model Files**: GGUF binary files stored in `{app_documents_dir}/models/`
- **Preferences**: Key-value pairs in Android SharedPreferences

### Schema Philosophy:
- Minimal persistence; prioritize privacy by not storing chat history
- Ephemeral session state held in-memory via Provider
- Model registry hardcoded in `constants.dart`; new models require code update

---

## Key Features:

1. **100% Offline Inference**: No network calls after model download; complete air-gap operation possible.
2. **Real-Time Token Streaming**: Tokens display incrementally as generated (ChatGPT-style UX).
3. **Background Model Downloads**: Uses Android DownloadManager; continues with screen locked or app backgrounded.
4. **Multi-Model Support**: Download and switch between 6 different models of varying sizes.
5. **Hallucination Prevention**: Stop-token logic terminates generation if model attempts to self-converse.
6. **Model Management**: Load, unload, delete models; automatic restoration of last-active model.
7. **Dark Mode UI**: Material 3 design with glassmorphism-style cards.
8. **Chat Clearing**: Clear conversation button to reset context.

---

## Non-Functional Requirements:

### Performance:
- Token generation speed varies by model size and device CPU (no formal SLA)
- Context size limited to 2048 tokens to balance memory and quality
- Max response capped at 512 tokens

### Scalability:
- Single-user, single-device application (no multi-tenancy)
- Memory-bound by device RAM; larger models (7B+) require 8GB+ RAM

### Cost:
- Zero recurring costs (no cloud services used)
- One-time download bandwidth for model files (400 MB to 5 GB per model)

### Security:
- No data exfiltration (100% offline inference)
- No authentication/authorization (single local user assumed)
- Model files are not encrypted at rest

### Privacy:
- **Complete data privacy**: No telemetry, no analytics, no server calls
- Chat history exists only in ephemeral in-memory state
- User data never leaves device

---

## Design Constraints:

1. **CPU-Only Inference**: GPU acceleration disabled (`numGpuLayers = 0`); maximizes compatibility but limits speed.
2. **Pre-quantized Models Only**: Requires GGUF format; no support for other formats (ONNX, PyTorch, etc.).
3. **Hardcoded Model Registry**: Adding new models requires code modification in `constants.dart`.
4. **No Chat Persistence**: Closing app loses all conversation history.
5. **Android Only**: iOS support exists in fllama but is not actively tested or documented for this project.
6. **Context Length Fixed**: 2048 tokens maximum; cannot be adjusted at runtime.
7. **Single Concurrent Generation**: Only one inference request can run at a time.
8. **Hugging Face Dependency**: Model URLs point to Hugging Face; URL changes break downloads.

---

## Target Users:

1. **Privacy-Conscious Individuals**: Users who refuse to share data with cloud AI providers.
2. **Offline/Remote Workers**: Professionals in connectivity-limited environments (field workers, travelers, military).
3. **AI Enthusiasts/Developers**: Hobbyists exploring on-device LLM inference.
4. **Regulated Industries**: Healthcare, legal, or financial professionals with data residency requirements.
5. **Education/Research**: Students and researchers experimenting with local AI capabilities.

---

## Current Project Status:

- **Version**: 1.0.0+2
- **Build Status**: Release APK generated (`OfflineAIChat.apk`, ~38 MB)
- **Feature Completeness**: Core features implemented and functional
- **Documentation**: README.md and PROJECT_EXPLANATION.md complete
- **Known Issues Resolved**:
  - Background download reliability (FlutterDownloader integration)
  - AI hallucination mitigation (stop-token logic)
  - Custom app icon implemented
- **Testing**: Manual testing only; no automated test suite

---

## Known Limitations:

1. **No Persistent Chat History**: Conversations are lost when app is closed.
2. **CPU-Only Performance**: Slower than GPU-accelerated alternatives.
3. **RAM Requirements**: Larger models (7B+) may crash on devices with <8GB RAM.
4. **No Download Resume**: Interrupted downloads must restart from beginning.
5. **Context Window Limit**: Long conversations may lose early context (2048 token limit).
6. **Stop Logic Imperfect**: Aggressive stop tokens may occasionally truncate valid responses.
7. **No Conversation Export**: Cannot save or share chat transcripts.
8. **Android Only**: No iOS testing or distribution.
9. **Hardcoded Models**: Cannot add custom models without code changes.

---

## Future Expansion (Optional):

1. **RAG Support**: Inject document context into prompts for knowledge-grounded responses.
2. **Multimodal Support**: Image inputs via LLaVA-style vision models (pending llama.cpp support).
3. **Chat Persistence**: SQLite or Hive database for conversation history.
4. **iOS Distribution**: Leverage existing fllama iOS support.
5. **GPU Acceleration**: Enable Metal (iOS) or Vulkan (Android) for faster inference.
6. **Dynamic Model Registry**: Allow users to paste custom Hugging Face URLs.
7. **Conversation Export**: Save/share chat as text or JSON.
8. **Model Fine-tuning UI**: Integrate LoRA adapters for personalization.
9. **Voice Input/Output**: Speech-to-text and text-to-speech integration.

---

# ==============================
# USAGE INSTRUCTIONS
# ==============================

This file must be pasted at the START of any new AI conversation.
The AI should treat it as persistent project memory and assume all future
queries relate to this project unless stated otherwise.

# ==============================
# END OF PROJECT MEMORY FILE
# ==============================
