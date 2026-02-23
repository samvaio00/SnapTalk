import SwiftUI
import AVKit

/// Video-based splash screen that plays the splash animation
/// Falls back to static branding if video is unavailable
@MainActor
struct VideoSplashScreen: View {
    @State private var player: AVPlayer?
    @State private var isPlaying = false
    @State private var videoFailed = false
    @State private var showFallback = false
    
    // Animation states for fallback
    @State private var isVisible = false
    @State private var iconScale = 0.8
    @State private var textOpacity = 0.0
    
    var body: some View {
        ZStack {
            // Black background for video
            Color.black
                .ignoresSafeArea()
            
            if videoFailed || showFallback {
                // Fallback branding view
                fallbackBrandingView
            } else if let player = player {
                // Portrait video player
                PortraitVideoView(player: player)
                    .onAppear {
                        player.play()
                        isPlaying = true
                    }
            } else {
                // Loading state
                VStack(spacing: 20) {
                    ProgressView()
                        .scaleEffect(1.5)
                        .tint(.white)
                    
                    Text("Loading...")
                        .font(.headline)
                        .foregroundColor(.white)
                }
            }
        }
        .opacity(isVisible ? 1 : 0)
        .onAppear {
            // Fade in
            withAnimation(.easeIn(duration: 0.2)) {
                isVisible = true
            }
            
            // Try to load video
            loadVideo()
            
            // Fallback timer - show branding if video doesn't load in 1 second
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                if player == nil && !videoFailed {
                    showFallback = true
                }
            }
        }
    }
    
    private var fallbackBrandingView: some View {
        ZStack {
            // Background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.05, green: 0.08, blue: 0.15),
                    Color(red: 0.08, green: 0.12, blue: 0.20)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 32) {
                Spacer()
                
                // App Icon
                ZStack {
                    // Outer glow ring
                    Circle()
                        .stroke(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(red: 0.2, green: 0.6, blue: 1.0),
                                    Color(red: 0.4, green: 0.7, blue: 1.0)
                                ]),
                                startPoint: .leading,
                                endPoint: .trailing
                            ),
                            lineWidth: 2
                        )
                        .frame(width: 140, height: 140)
                        .opacity(0.3)
                    
                    // Main icon background
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(red: 0.2, green: 0.6, blue: 1.0),
                                    Color(red: 0.1, green: 0.45, blue: 0.9)
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 120, height: 120)
                        .shadow(
                            color: Color(red: 0.2, green: 0.6, blue: 1.0).opacity(0.4),
                            radius: 20,
                            x: 0,
                            y: 10
                        )
                    
                    // Camera with checkmark icon
                    ZStack {
                        Image(systemName: "camera.fill")
                            .font(.system(size: 48, weight: .semibold))
                            .foregroundColor(.white)
                        
                        Circle()
                            .fill(Color.green)
                            .frame(width: 36, height: 36)
                            .overlay(
                                Image(systemName: "checkmark")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.white)
                            )
                            .offset(x: 32, y: 32)
                            .shadow(radius: 4)
                    }
                }
                .scaleEffect(iconScale)
                
                // App Name
                Text("TaskSnap")
                    .font(.system(size: 42, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .tracking(0.5)
                    .opacity(textOpacity)
                
                Spacer()
                
                // Tagline
                Text("Capture Your Chaos. See Your Success.")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(Color.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                    .opacity(textOpacity)
                
                Spacer()
            }
            .padding(.vertical, 60)
        }
        .onAppear {
            // Animate fallback view
            withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
                iconScale = 1.0
            }
            
            withAnimation(.easeOut(duration: 0.6).delay(0.3)) {
                textOpacity = 1.0
            }
        }
    }
    
    private func loadVideo() {
        // Find video URL
        var foundURL: URL?
        
        // Try Animations subdirectory first
        if let url = Bundle.main.url(forResource: "tasksnap_splash", withExtension: "mp4", subdirectory: "Animations") {
            foundURL = url
            print("[Splash] Found video in Animations subdirectory: \(url.path)")
        } 
        // Try bundle root
        else if let url = Bundle.main.url(forResource: "tasksnap_splash", withExtension: "mp4") {
            foundURL = url
            print("[Splash] Found video at bundle root: \(url.path)")
        }
        
        guard let url = foundURL else {
            print("[Splash] Video file not found, using fallback")
            videoFailed = true
            return
        }
        
        // Check if file is valid (not empty)
        do {
            let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
            if let fileSize = attributes[.size] as? Int64 {
                print("[Splash] Video file size: \(fileSize) bytes")
                if fileSize < 1000 {
                    print("[Splash] Video file is too small, using fallback")
                    videoFailed = true
                    return
                }
            }
            
            // Test if we can read the file
            if !FileManager.default.isReadableFile(atPath: url.path) {
                print("[Splash] Video file is not readable")
                videoFailed = true
                return
            }
        } catch {
            print("[Splash] Could not check video file: \(error)")
            videoFailed = true
            return
        }
        
        // Load video asset asynchronously
        let asset = AVAsset(url: url)
        
        // Check asset loadable
        asset.loadValuesAsynchronously(forKeys: ["playable", "tracks", "duration"]) {
            DispatchQueue.main.async {
                var error: NSError?
                let status = asset.statusOfValue(forKey: "playable", error: &error)
                
                switch status {
                case .loaded:
                    print("[Splash] Asset is playable")
                    self.setupPlayer(with: asset)
                case .failed:
                    print("[Splash] Asset failed to load: \(error?.localizedDescription ?? "unknown")")
                    self.videoFailed = true
                case .cancelled:
                    print("[Splash] Asset loading cancelled")
                    self.videoFailed = true
                default:
                    print("[Splash] Asset status: \(status)")
                    self.setupPlayer(with: asset)
                }
            }
        }
    }
    
    private func setupPlayer(with asset: AVAsset) {
        let playerItem = AVPlayerItem(asset: asset)
        let newPlayer = AVPlayer(playerItem: playerItem)
        
        // Observe playback status
        let observation = playerItem.observe(\.status, options: [.new]) { item, _ in
            DispatchQueue.main.async {
                switch item.status {
                case .readyToPlay:
                    print("[Splash] Player item ready to play")
                case .failed:
                    print("[Splash] Player item failed: \(item.error?.localizedDescription ?? "unknown error")")
                    self.videoFailed = true
                default:
                    break
                }
            }
        }
        
        // Keep observation alive
        _ = observation
        
        self.player = newPlayer
        print("[Splash] Player setup complete")
    }
}

#Preview {
    VideoSplashScreen()
}
