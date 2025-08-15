package com.example.mvp_sign_app

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.view.TextureRegistry

class MainActivity : FlutterActivity() {
    private val CHANNEL = "filament_avatar"
    
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        // Register platform channel for Filament 3D avatar
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            // Handle method calls from Flutter
            when (call.method) {
                "initialize" -> {
                    // Initialize Filament system
                    result.success(true)
                }
                "loadModel" -> {
                    val modelPath = call.argument<String>("modelPath")
                    if (modelPath != null) {
                        // Load 3D model
                        result.success(true)
                    } else {
                        result.error("INVALID_ARGUMENT", "Model path is required", null)
                    }
                }
                "getAvailableAnimations" -> {
                    // Return available animations
                    result.success(listOf("idle", "wave", "nodding", "thinking", "pointing_self"))
                }
                "playAnimation" -> {
                    val animationName = call.argument<String>("animationName")
                    if (animationName != null) {
                        // Play animation
                        result.success(true)
                    } else {
                        result.error("INVALID_ARGUMENT", "Animation name is required", null)
                    }
                }
                "stopAnimation" -> {
                    // Stop current animation
                    result.success(true)
                }
                "resetAnimation" -> {
                    // Reset animation
                    result.success(true)
                }
                "setAnimationSpeed" -> {
                    val speed = call.argument<Double>("speed")
                    if (speed != null) {
                        // Set animation speed
                        result.success(true)
                    } else {
                        result.error("INVALID_ARGUMENT", "Speed is required", null)
                    }
                }
                "sttResponse" -> {
                    val input = call.argument<String>("input")
                    if (input != null) {
                        // Respond to STT input
                        result.success(true)
                    } else {
                        result.error("INVALID_ARGUMENT", "STT input is required", null)
                    }
                }
                "isReady" -> {
                    // Check if system is ready
                    result.success(true)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
        
        println("🎬 Filament Avatar platform channel registered")
    }
} 