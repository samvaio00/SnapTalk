import SwiftUI
import AVKit

private func animDebugLog(_ message: String) {
    let line = "[AnimationDebug] \(message)"
    print(line)
    AnimationLog.shared.add(line)
}

enum TaskSnapAnimation: String, CaseIterable, Identifiable {
    var id: String { rawValue }
    
    case captureSuccess = "capture_success"
    case taskComplete = "task_complete"
    case streakGrow = "streak_grow"
    case streakBreak = "streak_break"
    case badgeUnlock = "badge_unlock"
    case focusStart = "focus_start"
    case dailyGoalComplete = "daily_goal_complete"
    case organizeTaskComplete = "organize_task_complete"
    case cleanTaskComplete = "clean_task_complete"
    case healthTaskComplete = "health_task_complete"
    case splash = "tasksnap_splash"
    
    var filename: String { "\(rawValue).mp4" }
    
    var duration: Double {
        switch self {
        case .dailyGoalComplete, .organizeTaskComplete, .cleanTaskComplete, .healthTaskComplete:
            return 8.0
        case .splash:
            return 3.0
        default:
            return 4.0
        }
    }
    
    var hapticStyle: UIImpactFeedbackGenerator.FeedbackStyle {
        switch self {
        case .taskComplete, .badgeUnlock, .dailyGoalComplete:
            return .heavy
        case .captureSuccess, .streakGrow:
            return .medium
        case .focusStart, .streakBreak, .organizeTaskComplete, .cleanTaskComplete, .healthTaskComplete, .splash:
            return .light
        }
    }
    
    var hapticDelay: Double {
        switch self {
        case .captureSuccess:
            return 0.5
        case .taskComplete, .badgeUnlock, .focusStart, .organizeTaskComplete, .cleanTaskComplete, .healthTaskComplete:
            return 1.5
        case .streakGrow, .streakBreak:
            return 2.5
        case .dailyGoalComplete:
            return 1.0
        case .splash:
            return 0.0
        }
    }
    
    var canSkip: Bool {
        switch self {
        case .taskComplete, .dailyGoalComplete, .organizeTaskComplete, .cleanTaskComplete, .healthTaskComplete:
            return false
        case .splash, .captureSuccess, .streakGrow, .streakBreak, .badgeUnlock, .focusStart:
            return true
        }
    }
}

// MARK: - Animation View
struct AnimationView: View {
    let animation: TaskSnapAnimation
    let onComplete: () -> Void
    
    @State private var player: AVPlayer?
    @State private var isPlaying = false
    @State private var useProgrammaticFallback = false
    @State private var isLoading = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    var body: some View {
        ZStack {
            // Black background covering everything
            Color.black
                .ignoresSafeArea()
            
            if reduceMotion {
                // Reduced motion fallback
                ReducedMotionView()
            } else if useProgrammaticFallback {
                // Programmatic animation fallback when video not available
                ProgrammaticAnimationView(animation: animation) {
                    onComplete()
                }
            } else if let player = player {
                // Portrait video player - fills screen
                PortraitVideoView(player: player)
            } else if isLoading {
                // Loading indicator while video prepares
                VStack(spacing: 20) {
                    ProgressView()
                        .scaleEffect(1.5)
                        .tint(.white)
                    
                    Text("Loading...")
                        .font(.headline)
                        .foregroundColor(.white)
                }
            }
            
            // Skip button for skippable animations
            if animation.canSkip && (player != nil || useProgrammaticFallback) {
                VStack {
                    HStack {
                        Spacer()
                        Button(action: {
                            player?.pause()
                            onComplete()
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.title)
                                .foregroundColor(.white.opacity(0.7))
                                .padding()
                        }
                    }
                    Spacer()
                }
                .ignoresSafeArea()
            }
        }
        .onAppear {
            animDebugLog("AnimationView onAppear for \(animation.rawValue)")
            if reduceMotion {
                animDebugLog("Reduced Motion active: showing fallback for \(animation.rawValue)")
            }
            if !reduceMotion {
                prepareAndPlay()
            }
        }
        .onDisappear {
            animDebugLog("AnimationView onDisappear")
            player?.pause()
            player = nil
        }
    }
    
    private var animationTitle: String {
        switch animation {
        case .captureSuccess: return "Photo Captured!"
        case .taskComplete: return "Task Complete!"
        case .streakGrow: return "Streak Growing!"
        case .streakBreak: return "New Beginning!"
        case .badgeUnlock: return "Achievement Unlocked!"
        case .focusStart: return "Focus Mode"
        case .dailyGoalComplete: return "Daily Goal Complete!"
        case .organizeTaskComplete: return "Organized!"
        case .cleanTaskComplete: return "Cleaned Up!"
        case .healthTaskComplete: return "Health Win!"
        case .splash: return "TaskSnap"
        }
    }
    
    @ViewBuilder
    private func ReducedMotionView() -> some View {
        VStack(spacing: 20) {
            Image(systemName: iconName)
                .font(.system(size: 80))
                .foregroundColor(iconColor)
            
            Text(animationTitle)
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.white)
        }
        .onAppear {
            animDebugLog("Reduced Motion active: showing fallback for \(animation.rawValue)")
            triggerHaptic()
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                onComplete()
            }
        }
    }
    
    private var iconName: String {
        switch animation {
        case .captureSuccess: return "camera.fill"
        case .taskComplete, .organizeTaskComplete: return "checkmark.circle.fill"
        case .streakGrow: return "flame.fill"
        case .streakBreak: return "arrow.clockwise"
        case .badgeUnlock: return "star.fill"
        case .focusStart: return "brain.head.profile"
        case .dailyGoalComplete: return "trophy.fill"
        case .cleanTaskComplete: return "sparkles.fill"
        case .healthTaskComplete: return "heart.fill"
        case .splash: return "camera.viewfinder"
        }
    }
    
    private var iconColor: Color {
        switch animation {
        case .captureSuccess: return .blue
        case .taskComplete, .organizeTaskComplete: return .green
        case .streakGrow: return .orange
        case .streakBreak: return .purple
        case .badgeUnlock: return .yellow
        case .focusStart: return .cyan
        case .dailyGoalComplete: return .yellow
        case .cleanTaskComplete: return .cyan
        case .healthTaskComplete: return .red
        case .splash: return .cyan
        }
    }
    
    private func prepareAndPlay() {
        animDebugLog("prepareAndPlay for \(animation.rawValue) started")
        
        // Check for animation intensity setting
        let intensity = UserDefaults.standard.string(forKey: "animationIntensity") ?? "full"
        animDebugLog("Resolved intensity: \(intensity)")
        
        guard intensity != "minimal" else {
            animDebugLog("Minimal intensity - using fallback")
            useProgrammaticFallback = true
            isLoading = false
            triggerHaptic()
            return
        }
        
        // Find video URL
        var foundURL: URL?
        if let url = Bundle.main.url(forResource: animation.rawValue, withExtension: "mp4", subdirectory: "Animations") {
            foundURL = url
            animDebugLog("Found animation in 'Animations' subdirectory: \(url.lastPathComponent)")
        } else if let url = Bundle.main.url(forResource: animation.rawValue, withExtension: "mp4") {
            foundURL = url
            animDebugLog("Found animation at bundle root: \(url.lastPathComponent)")
        }
        
        guard let url = foundURL else {
            animDebugLog("Animation file not found for \(animation.rawValue)")
            useProgrammaticFallback = true
            isLoading = false
            triggerHaptic()
            return
        }
        
        // Pre-load the asset asynchronously
        let asset = AVAsset(url: url)
        
        asset.loadValuesAsynchronously(forKeys: ["playable", "tracks", "duration"]) {
            DispatchQueue.main.async {
                var error: NSError?
                let status = asset.statusOfValue(forKey: "playable", error: &error)
                
                guard status == .loaded else {
                    animDebugLog("Asset not playable: \(error?.localizedDescription ?? "unknown error")")
                    self.useProgrammaticFallback = true
                    self.isLoading = false
                    self.triggerHaptic()
                    return
                }
                
                self.setupAndPlay(asset: asset, intensity: intensity)
            }
        }
    }
    
    private func setupAndPlay(asset: AVAsset, intensity: String) {
        let playerItem = AVPlayerItem(asset: asset)
        let newPlayer = AVPlayer(playerItem: playerItem)
        
        // Observe when item is ready to play
        let observation = playerItem.observe(\.status, options: [.new]) { item, _ in
            DispatchQueue.main.async {
                switch item.status {
                case .readyToPlay:
                    animDebugLog("Video ready to play")
                    self.isLoading = false
                case .failed:
                    animDebugLog("Video failed to load: \(item.error?.localizedDescription ?? "unknown")")
                    self.useProgrammaticFallback = true
                    self.isLoading = false
                    self.triggerHaptic()
                default:
                    break
                }
            }
        }
        // Keep observation alive
        _ = observation
        
        // Observe playback completion
        NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: playerItem,
            queue: .main
        ) { _ in
            animDebugLog("Playback completed")
            self.onComplete()
        }
        
        // Set player
        self.player = newPlayer
        
        // Check for reduced speed setting
        if intensity == "reduced" {
            animDebugLog("Playing at reduced speed (2x)")
            newPlayer.rate = 2.0
        }
        
        // Trigger haptic
        let hapticDelay = intensity == "reduced" ? animation.hapticDelay / 2 : animation.hapticDelay
        DispatchQueue.main.asyncAfter(deadline: .now() + hapticDelay) {
            self.triggerHaptic()
        }
        
        // Start playback after a short delay to ensure view is ready
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            animDebugLog("Starting playback")
            newPlayer.play()
            self.isPlaying = true
        }
    }
    
    private func useProgrammaticAnimation() {
        // Trigger haptic immediately
        triggerHaptic()
        
        // Complete after animation duration
        DispatchQueue.main.asyncAfter(deadline: .now() + animation.duration) {
            onComplete()
        }
    }
    
    private func setupPlayer() {
        // Already handled in loadAndPlay
    }
    
    private func triggerHaptic() {
        let generator = UIImpactFeedbackGenerator(style: animation.hapticStyle)
        generator.impactOccurred()
    }
}

// MARK: - Programmatic Animation View (Fallback)
struct ProgrammaticAnimationView: View {
    let animation: TaskSnapAnimation
    let onComplete: () -> Void
    
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    @State private var rotation: Double = -180
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.9)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                ZStack {
                    // Background circle
                    Circle()
                        .fill(gradient.opacity(0.3))
                        .frame(width: 200, height: 200)
                        .scaleEffect(scale)
                    
                    // Main icon
                    Image(systemName: iconName)
                        .font(.system(size: 100))
                        .foregroundColor(iconColor)
                        .scaleEffect(scale)
                        .rotationEffect(.degrees(rotation))
                }
                
                Text(animationTitle)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .opacity(opacity)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.6)) {
                scale = 1.0
                rotation = 0
            }
            
            withAnimation(.easeOut(duration: 0.4).delay(0.2)) {
                opacity = 1.0
            }
            
            // Pulse animation
            withAnimation(.easeInOut(duration: 0.8).repeatCount(3, autoreverses: true).delay(0.3)) {
                scale = 1.1
            }
            
            // Complete after duration
            DispatchQueue.main.asyncAfter(deadline: .now() + animation.duration) {
                onComplete()
            }
        }
    }
    
    private var animationTitle: String {
        switch animation {
        case .captureSuccess: return "Photo Captured!"
        case .taskComplete: return "Task Complete!"
        case .streakGrow: return "Streak Growing!"
        case .streakBreak: return "New Beginning!"
        case .badgeUnlock: return "Achievement Unlocked!"
        case .focusStart: return "Focus Mode"
        case .dailyGoalComplete: return "Daily Goal Complete!"
        case .organizeTaskComplete: return "Organized!"
        case .cleanTaskComplete: return "Cleaned Up!"
        case .healthTaskComplete: return "Health Win!"
        case .splash: return "TaskSnap"
        }
    }
    
    private var iconName: String {
        switch animation {
        case .captureSuccess: return "camera.fill"
        case .taskComplete, .organizeTaskComplete: return "checkmark.circle.fill"
        case .streakGrow: return "flame.fill"
        case .streakBreak: return "arrow.clockwise"
        case .badgeUnlock: return "star.fill"
        case .focusStart: return "brain.head.profile"
        case .dailyGoalComplete: return "trophy.fill"
        case .cleanTaskComplete: return "sparkles.fill"
        case .healthTaskComplete: return "heart.fill"
        case .splash: return "camera.viewfinder"
        }
    }
    
    private var iconColor: Color {
        switch animation {
        case .captureSuccess: return .blue
        case .taskComplete, .organizeTaskComplete: return .green
        case .streakGrow: return .orange
        case .streakBreak: return .purple
        case .badgeUnlock: return .yellow
        case .focusStart: return .cyan
        case .dailyGoalComplete: return .yellow
        case .cleanTaskComplete: return .cyan
        case .healthTaskComplete: return .red
        case .splash: return .cyan
        }
    }
    
    private var gradient: LinearGradient {
        LinearGradient(
            colors: [iconColor.opacity(0.5), iconColor.opacity(0.1)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

// MARK: - Animation Manager
class AnimationManager: ObservableObject {
    static let shared = AnimationManager()
    
    @Published var currentAnimation: TaskSnapAnimation?
    @Published var isShowingAnimation = false
    
    private var completionHandler: (() -> Void)?
    
    func play(_ animation: TaskSnapAnimation, completion: @escaping () -> Void = {}) {
        animDebugLog("Request to play animation: \(animation.rawValue)")
        
        // Check user preferences
        let intensity = UserDefaults.standard.string(forKey: "animationIntensity") ?? "full"
        animDebugLog("Animation intensity: \(intensity)")
        
        if intensity == "minimal" {
            animDebugLog("Minimal intensity: haptics only, no video overlay")
            // Just trigger haptic and completion
            let generator = UIImpactFeedbackGenerator(style: animation.hapticStyle)
            generator.impactOccurred()
            completion()
            return
        }
        
        completionHandler = completion
        DispatchQueue.main.async {
            self.currentAnimation = animation
            self.isShowingAnimation = true
            animDebugLog("Set isShowingAnimation = true for \(animation.rawValue)")
        }
    }
    
    func onAnimationComplete() {
        isShowingAnimation = false
        completionHandler?()
        completionHandler = nil
        currentAnimation = nil
    }
}

// MARK: - Animation Modifier
struct AnimationOverlay: ViewModifier {
    @ObservedObject private var manager = AnimationManager.shared
    
    func body(content: Content) -> some View {
        content
            .fullScreenCover(item: $manager.currentAnimation) { animation in
                AnimationView(animation: animation) {
                    manager.onAnimationComplete()
                }
                .ignoresSafeArea()
                .onAppear { animDebugLog("FullScreenCover presenting animation: \(animation.rawValue)") }
            }
            .onChange(of: manager.currentAnimation) { oldValue, newValue in
                animDebugLog("currentAnimation changed from \(oldValue?.rawValue ?? "nil") to \(newValue?.rawValue ?? "nil")")
            }
    }
}

extension View {
    func animationOverlay() -> some View {
        modifier(AnimationOverlay())
    }
}

// MARK: - Preview
#Preview {
    AnimationView(animation: .badgeUnlock) {}
}
