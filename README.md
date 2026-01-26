# Offline AI Chat (v6)

A fully offline, privacy-first AI chatbot for Android built with **Flutter** and **llama.cpp** (via `fllama`).

![App Icon](assets/icon.png)

## 🚀 Key Features

- **🔒 100% Offline**: No internet required for inference. Your data never leaves your device.
- **📱 Real Inference**: Runs GGUF models locally on Android CPU/GPU using `llama.cpp`.
- **🔽 Robust Downloads**: Uses **FlutterDownloader** (Android Download Manager) for reliable background downloads. You can lock your phone while downloading models.
- **✨ Smart Chat**: Includes custom stop-token logic to prevent AI hallucinations/rambling.
- **🎨 Modern UI**: Material 3 Dark Mode with real-time token streaming.
- **🖼️ Custom Icon**: sleek robot icon.

---

## 📥 Quick Start

### 1. Install
Transfer `OfflineAIChat.apk` (~38 MB) to your Android device and install it.

### 2. Download a Model
Open the app. You will see a list of models.
> **Tip**: Start with **Qwen2 0.5B** or **TinyLlama** for instant speed.

### 3. Chat
Once downloaded, tap "Chat". The model loads instantly.

---

## 🤖 Available Models

| Model | Size | RAM | Speed | Best For |
|-------|------|-----|-------|----------|
| **Qwen2 0.5B** | 400 MB | 4GB | ⚡ Very Fast | Fast testing |
| **TinyLlama 1.1B** | 670 MB | 4GB | 🔥 Fast | Chat / Jokes |
| **Gemma 2B** | 1.6 GB | 4GB | 🚀 Balanced | General Query |
| **Phi-2** | 1.7 GB | 6GB | ⚖️ Good | Reasoning |
| **Mistral 7B** | 4.4 GB | 8GB+ | 🐢 Heavy | Complex Tasks |
| **Llama 3 8B** | 4.9 GB | 6GB+ | 🐢 Heavy | State-of-the-art |

---

## 🛠️ Technical Details

For a deep dive into the architecture, tech stack, and complete project documentation, please read:
📄 **[PROJECT_MEMORY.md](PROJECT_MEMORY.md)**

### Build from Source

Prerequisites: Flutter SDK, Android NDK.

```bash
# 1. Get dependencies
flutter pub get

# 2. Generate icons (optional)
flutter pub run flutter_launcher_icons

# 3. Build APK
flutter build apk --release
```

---

## 📂 Project Structure

```
lib/
├── main.dart              # Entry Point
├── services/
│   ├── llama_service.dart # AI Engine (fllama + Stop Logic)
│   └── model_manager.dart # Downloader (FlutterDownloader)
├── providers/             # State Management
├── screens/               # UI Layer
└── utils/constants.dart   # Model Registry
```

## Credits
- **Engine**: [llama.cpp](https://github.com/ggerganov/llama.cpp)
- **Plugin**: [fllama](https://github.com/Telosnex/fllama)
- **Models**: [Hugging Face](https://huggingface.co)
