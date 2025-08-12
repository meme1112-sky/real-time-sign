# MVP Sign App

A Flutter application for sign language recognition and translation using speech-to-text, text-to-speech, and avatar visualization. This MVP demonstrates the core functionality for converting spoken words to sign language representations.

## Project Overview

The MVP Sign App is designed to bridge communication gaps by providing real-time speech-to-sign language translation. It combines multiple technologies:

- **Speech Recognition**: Captures and converts spoken words to text
- **Sign Mapping**: Maps recognized text to appropriate sign language assets
- **Avatar Visualization**: Displays sign language animations using WebView technology
- **Text-to-Speech**: Provides audio feedback for recognized phrases

## Features Included in MVP

### Core Functionality
- ✅ **Speech-to-Text Integration**: Real-time microphone input with `speech_to_text` package
- ✅ **Text-to-Speech**: Audio output using `flutter_tts` package
- ✅ **Sign Language Mapping**: JSON-based mapping system with 20 sample phrases
- ✅ **Avatar Display**: WebView-based avatar visualization with local HTML fallback
- ✅ **Mode Selection**: Toggle between GIF and Avatar display modes
- ✅ **Error Handling**: Comprehensive error handling and user feedback

### Technical Features
- ✅ **Service Architecture**: Modular design with separate services for STT, TTS, and sign mapping
- ✅ **Asset Management**: Organized asset structure for sign language resources
- ✅ **Cross-Platform**: Flutter-based for Android and iOS compatibility
- ✅ **Responsive UI**: Material Design 3 with adaptive layouts
- ✅ **Debug Tools**: Built-in debugging and status monitoring

### Sample Phrases Included
- Basic greetings: hello, goodbye, thank you, please, sorry
- Common responses: yes, no, help
- Essential words: water, food, family, friend, love
- Daily activities: work, home, time, money, school
- Health-related: doctor, hospital

## Building on VPS

### Prerequisites
- Ubuntu 20.04+ or CentOS 8+
- 4GB+ RAM, 20GB+ storage
- Flutter SDK 3.8.1+
- Android SDK (command line tools)
- Java 11+

### VPS Setup Steps

1. **Install Dependencies**
```bash
# Update system
sudo apt update && sudo apt upgrade -y

# Install required packages
sudo apt install -y curl git unzip xz-utils zip libglu1-mesa

# Install Java 11
sudo apt install -y openjdk-11-jdk

# Set JAVA_HOME
echo 'export JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64' >> ~/.bashrc
source ~/.bashrc
```

2. **Install Flutter**
```bash
# Download Flutter
cd ~
wget https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.8.1-stable.tar.xz

# Extract Flutter
tar xf flutter_linux_3.8.1-stable.tar.xz

# Add Flutter to PATH
echo 'export PATH="$PATH:$HOME/flutter/bin"' >> ~/.bashrc
source ~/.bashrc

# Verify installation
flutter doctor
```

3. **Install Android SDK**
```bash
# Download Android command line tools
cd ~
wget https://dl.google.com/android/repository/commandlinetools-linux-8512546_latest.zip

# Extract and set up
unzip commandlinetools-linux-8512546_latest.zip
mkdir -p ~/Android/Sdk/cmdline-tools/latest
mv cmdline-tools/* ~/Android/Sdk/cmdline-tools/latest/

# Set environment variables
echo 'export ANDROID_HOME=$HOME/Android/Sdk' >> ~/.bashrc
echo 'export PATH=$PATH:$ANDROID_HOME/cmdline-tools/latest/bin' >> ~/.bashrc
source ~/.bashrc

# Accept licenses and install required packages
yes | sdkmanager --licenses
sdkmanager "platform-tools" "platforms;android-33" "build-tools;33.0.0"
```

4. **Build the APK**
```bash
# Clone repository
git clone <your-repo-url>
cd mvp_sign_app

# Build APK
flutter clean
flutter pub get
flutter build apk --release

# Copy APK to accessible location
cp build/app/outputs/flutter-apk/app-release.apk ~/mvp_sign_app_release.apk
```

## Installing on Android Device using ADB

### Prerequisites
- Android device with USB debugging enabled
- ADB (Android Debug Bridge) installed on your computer
- USB cable for device connection

### Installation Steps

1. **Enable Developer Options on Android Device**
   - Go to Settings > About Phone
   - Tap "Build Number" 7 times
   - Go back to Settings > Developer Options
   - Enable "USB Debugging"

2. **Connect Device and Verify**
```bash
# Connect device via USB
adb devices

# Should show your device listed
# Example: List of devices attached
# ABC123DEF456    device
```

3. **Install APK**
```bash
# Install the APK
adb install mvp_sign_app_release.apk

# Verify installation
adb shell pm list packages | grep mvp_sign_app
```

4. **Launch App**
```bash
# Launch the app
adb shell am start -n com.example.mvp_sign_app/.MainActivity

# Or manually launch from device app drawer
```

## How to Run the Demo

### Prerequisites
- Flutter development environment set up
- Android device or emulator connected
- All dependencies installed

### Demo Setup

1. **Clone and Setup**
```bash
git clone <repository-url>
cd mvp_sign_app
flutter pub get
```

2. **Run the App**
```bash
flutter run
```

3. **Demo Flow**
   - App launches with home screen
   - Grant microphone permissions when prompted
   - Use mode selector to switch between GIF and Avatar modes
   - Tap microphone button to start speech recognition
   - Speak one of the sample phrases clearly
   - Watch the sign language visualization
   - Use the SignInputPlaceholder screen to test TTS functionality

### Demo Features to Showcase

1. **Speech Recognition**: Tap mic, say "hello" or "thank you"
2. **Mode Switching**: Toggle between GIF and Avatar modes
3. **Sign Mapping**: Show how different phrases map to assets
4. **TTS Simulation**: Use SignInputPlaceholder screen
5. **Error Handling**: Demonstrate permission and fallback scenarios

## Demo Script for Video Recording

### Introduction (30 seconds)
- [ ] Show app icon and name "MVP Sign App"
- [ ] Explain this is a sign language translation MVP
- [ ] Mention it converts speech to sign language

### Home Screen Walkthrough (1 minute)
- [ ] Show the main interface with mode selector
- [ ] Point out GIF vs Avatar mode options
- [ ] Highlight the microphone button
- [ ] Show the display area where signs will appear

### Speech Recognition Demo (2 minutes)
- [ ] Tap microphone button to start listening
- [ ] Say "hello" clearly and slowly
- [ ] Show the partial text appearing
- [ ] Show the final recognized text
- [ ] Demonstrate the sign mapping process
- [ ] Show the asset path being generated

### Mode Switching Demo (1 minute)
- [ ] Switch from GIF mode to Avatar mode
- [ ] Show the WebView loading
- [ ] Demonstrate the avatar display
- [ ] Show the fallback HTML if WebView fails

### TTS Simulation Demo (1 minute)
- [ ] Navigate to SignInputPlaceholder screen
- [ ] Show the "Simulate sign input" button
- [ ] Tap button to generate random phrase
- [ ] Show TTS speaking the phrase
- [ ] Display the mapped asset path

### Technical Features (1 minute)
- [ ] Show the debug information dialog
- [ ] Point out the sign mapping service
- [ ] Show the asset structure
- [ ] Demonstrate error handling

### Conclusion (30 seconds)
- [ ] Summarize what the MVP demonstrates
- [ ] Mention next steps for ML integration
- [ ] Show the app working smoothly

## Next Steps for ML Integration

### Phase 2: Machine Learning Implementation

#### 1. **Computer Vision for Sign Recognition**
- Implement real-time hand gesture detection
- Use MediaPipe or TensorFlow Lite for hand tracking
- Train models on sign language datasets (ASL, BSL, etc.)
- Real-time classification of hand poses and movements

#### 2. **Natural Language Processing**
- Implement intent recognition for complex phrases
- Add context awareness for better sign selection
- Support for multiple sign language variants
- Grammar and syntax correction for better accuracy

#### 3. **Advanced Avatar Animation**
- Replace WebView with native 3D rendering
- Implement skeletal animation system
- Add facial expressions and body language
- Support for custom avatar creation

#### 4. **Real-time Translation Pipeline**
- Speech → Text → Intent → Sign Selection → Animation
- Low-latency processing for real-time communication
- Offline capability for core functionality
- Multi-language support expansion

#### 5. **Data Collection and Training**
- Gather sign language video datasets
- Implement data augmentation techniques
- Train custom models for specific sign languages
- Continuous learning from user interactions

#### 6. **Accessibility Features**
- Voice commands for hands-free operation
- Haptic feedback for deaf users
- Integration with hearing aid devices
- Support for assistive technologies

### Technical Implementation Roadmap

#### Month 1-2: Foundation
- Set up ML development environment
- Implement basic hand detection
- Create data collection pipeline

#### Month 3-4: Core ML
- Train initial sign recognition models
- Implement real-time processing
- Basic accuracy validation

#### Month 5-6: Integration
- Integrate ML with existing Flutter app
- Performance optimization
- User testing and feedback

#### Month 7-8: Enhancement
- Advanced features implementation
- Multi-language support
- Production deployment preparation

## Project Structure

```
mvp_sign_app/
├── lib/
│   ├── main.dart                 # Main application entry point
│   ├── screens/
│   │   ├── home_screen.dart      # Main home screen with STT integration
│   │   └── sign_input_placeholder.dart # TTS simulation screen
│   ├── services/
│   │   ├── stt_service.dart      # Speech-to-text service
│   │   ├── tts_service.dart      # Text-to-speech service
│   │   └── sign_mapping.dart     # Sign language asset mapping
│   └── widgets/
│       └── avatar_widget.dart    # WebView-based avatar display
├── assets/
│   ├── signs/                    # Sign language assets (GIFs, etc.)
│   ├── sign_map.json            # Text-to-asset mapping configuration
│   └── avatar_viewer.html       # Local HTML fallback for avatar display
├── build_scripts/
│   ├── build_apk.sh             # Linux/Mac build script
│   └── build_apk.bat            # Windows build script
└── README.md                     # This file
```

## Troubleshooting

### Common Issues

#### Build Problems
- **Flutter version mismatch**: Ensure Flutter 3.8.1+ is installed
- **Android SDK issues**: Verify ANDROID_HOME and SDK paths
- **Dependencies**: Run `flutter pub get` and `flutter clean`

#### Runtime Issues
- **Microphone permissions**: Grant microphone access in device settings
- **WebView errors**: Check internet connection and fallback to local HTML
- **TTS not working**: Verify device audio and TTS engine

#### Installation Issues
- **ADB not recognizing device**: Enable USB debugging and install drivers
- **APK installation fails**: Check device storage and unknown sources setting

## Support and Contributing

This project is open for contributions and improvements. For issues, questions, or contributions:

1. Check existing issues in the repository
2. Create detailed bug reports with reproduction steps
3. Submit pull requests with clear descriptions
4. Follow the existing code style and architecture

## License

This project is for educational and development purposes. Please respect the licenses of all included dependencies and packages.
