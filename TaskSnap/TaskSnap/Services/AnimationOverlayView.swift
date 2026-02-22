import SwiftUI
import AVKit
import UIKit

struct AnimationOverlayView: View {
    let animation: AppAnimation
    let onFinished: () -> Void
    
    @State private var player: AVPlayer?
    @State private var isPlaying = false
    @State private var startDate: Date?
    
    var body: some View {
        ZStack {
            if let player = player {
                VideoPlayer(player: player)
                    .ignoresSafeArea()
                    .onAppear {
                        player.play()
                        isPlaying = true
                    }
                    .onDisappear {
                        player.pause()
                        isPlaying = false
                    }
            }
            
            if animation.allowsSkip {
                VStack {
                    HStack {
                        Spacer()
                        Button(action: {
                            onFinished()
                        }) {
                            Image(systemName: "xmark")
                                .foregroundColor(.white)
                                .padding(12)
                                .background(Color.black.opacity(0.4))
                                .clipShape(Circle())
                        }
                        .padding(.top, 44)
                        .padding(.trailing, 20)
                    }
                    Spacer()
                }
                .ignoresSafeArea()
            }
        }
        .onAppear {
            guard let url = Bundle.main.url(forResource: animation.resourceName, withExtension: "mp4") else {
                onFinished()
                return
            }
            let playerItem = AVPlayerItem(url: url)
            player = AVPlayer(playerItem: playerItem)
            player?.play()
            isPlaying = true
            startDate = Date()
            scheduleHaptics()
            if animation.autoDismiss {
                DispatchQueue.main.asyncAfter(deadline: .now() + animation.duration) {
                    onFinished()
                }
            }
        }
        .onDisappear {
            player?.pause()
            isPlaying = false
            player = nil
        }
    }
    
    private func scheduleHaptics() {
        guard let startDate = startDate else { return }
        
        for moment in animation.hapticMoments {
            let triggerTime = startDate.addingTimeInterval(moment.time)
            let delay = triggerTime.timeIntervalSinceNow
            if delay > 0 {
                DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                    let generator = UIImpactFeedbackGenerator(style: moment.style)
                    generator.prepare()
                    generator.impactOccurred()
                }
            } else {
                // If time already passed, fire immediately
                let generator = UIImpactFeedbackGenerator(style: moment.style)
                generator.prepare()
                generator.impactOccurred()
            }
        }
    }
}

struct TaskSnapAnimations: ViewModifier {
    func body(content: Content) -> some View {
        content
    }
}

extension View {
    func taskSnapAnimations() -> some View {
        self.modifier(TaskSnapAnimations())
    }
}
