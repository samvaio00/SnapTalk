import SwiftUI

/// A view modifier that adds tutorial hint overlays
struct TutorialOverlay: ViewModifier {
    @ObservedObject private var tutorialManager = TutorialManager.shared
    @StateObject private var accessibilitySettings = AccessibilitySettings.shared
    
    func body(content: Content) -> some View {
        ZStack {
            content
            
            if tutorialManager.isActive {
                // Dim background
                Color.black.opacity(0.5)
                    .ignoresSafeArea()
                    .transition(.opacity)
                    .onTapGesture {
                        // Tap to advance
                        tutorialManager.nextStep()
                    }
                
                // Tutorial content
                TutorialContentView()
                    .transition(.opacity.combined(with: .scale))
            }
            
            // Hint overlay
            if tutorialManager.showHint && !tutorialManager.isActive {
                HintBubble(
                    text: tutorialManager.hintText,
                    position: tutorialManager.hintPosition
                )
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
        }
    }
}

// MARK: - Tutorial Content View
struct TutorialContentView: View {
    @ObservedObject private var tutorialManager = TutorialManager.shared
    @StateObject private var accessibilitySettings = AccessibilitySettings.shared
    @AppStorage("hapticsEnabled") private var hapticsEnabled = true
    
    var body: some View {
        VStack {
            Spacer()
            
            VStack(spacing: 20) {
                // Header with progress and exit button
                HStack {
                    // Progress bar
                    TutorialProgressBar(progress: tutorialManager.progress)
                    
                    Spacer()
                    
                    // Exit button - always visible
                    Button {
                        tutorialManager.skipTutorial()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(.secondary)
                    }
                    .accessibleTouchTarget()
                    .accessibilityLabel("Exit tutorial")
                    .accessibilityHint("Close the tutorial and return to the app")
                }
                .padding(.horizontal)
                
                // Step indicator
                HStack {
                    Image(systemName: tutorialManager.currentStep.icon)
                        .font(.title2)
                        .foregroundColor(tutorialManager.currentStep.color)
                    
                    Text("Step \(tutorialManager.currentStep.rawValue)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .textCase(.uppercase)
                }
                
                // Icon
                ZStack {
                    Circle()
                        .fill(tutorialManager.currentStep.color.opacity(0.2))
                        .frame(width: 100, height: 100)
                    
                    Image(systemName: tutorialManager.currentStep.icon)
                        .font(.system(size: 50))
                        .foregroundColor(tutorialManager.currentStep.color)
                }
                
                // Title
                Text(tutorialManager.currentStep.title)
                    .font(.title)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                    .accessibleText()
                
                // Description
                Text(tutorialManager.currentStep.description)
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.secondary)
                    .accessibleText()
                    .padding(.horizontal)
                
                // Hint
                HStack(spacing: 8) {
                    Image(systemName: "lightbulb.fill")
                        .foregroundColor(.yellow)
                    Text(tutorialManager.currentStep.hintText)
                        .font(.callout)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemBackground))
                        .shadow(color: .black.opacity(0.1), radius: 5)
                )
                .padding(.horizontal)
                
                // Navigation buttons
                HStack(spacing: 16) {
                    // Skip button
                    Button("Skip") {
                        tutorialManager.skipTutorial()
                    }
                    .foregroundColor(.secondary)
                    .accessibleTouchTarget()
                    
                    Spacer()
                    
                    // Back button
                    if tutorialManager.currentStep != .welcome {
                        Button {
                            tutorialManager.previousStep()
                        } label: {
                            Image(systemName: "arrow.left")
                                .font(.title3)
                                .frame(width: 44, height: 44)
                                .background(Color(.systemGray5))
                                .clipShape(Circle())
                        }
                        .foregroundColor(.primary)
                        .accessibleTouchTarget()
                    }
                    
                    // Next/Finish button
                    Button {
                        tutorialManager.nextStep()
                    } label: {
                        HStack {
                            Text(tutorialManager.isLastStep ? "Finish" : "Next")
                            Image(systemName: tutorialManager.isLastStep ? "checkmark" : "arrow.right")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(height: 44)
                        .padding(.horizontal, 24)
                        .background(tutorialManager.currentStep.color)
                        .cornerRadius(22)
                    }
                    .accessibleTouchTarget()
                    .pressableButton(type: .primary, hapticEnabled: hapticsEnabled)
                }
                .padding(.horizontal)
                .padding(.top, 10)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color(.systemBackground))
                    .shadow(color: .black.opacity(0.2), radius: 20)
            )
            .padding()
            
            Spacer()
        }
    }
}

// MARK: - Tutorial Progress Bar
struct TutorialProgressBar: View {
    let progress: Double
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // Background
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color(.systemGray5))
                    .frame(height: 8)
                
                // Progress
                RoundedRectangle(cornerRadius: 4)
                    .fill(
                        LinearGradient(
                            colors: [.accentColor, .accentColor.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: geometry.size.width * progress, height: 8)
                    .animation(.easeInOut(duration: 0.3), value: progress)
            }
        }
        .frame(height: 8)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Tutorial progress")
        .accessibilityValue("\(Int(progress * 100)) percent complete")
    }
}

// MARK: - Hint Bubble
struct HintBubble: View {
    let text: String
    let position: HintPosition
    
    @State private var showPulse = false
    
    var body: some View {
        VStack {
            switch position {
            case .top:
                Spacer()
                hintContent
                    .padding(.bottom, 100)
            case .bottom:
                Spacer()
                hintContent
                    .padding(.bottom, 100)
            case .center:
                hintContent
            case .leading, .trailing:
                hintContent
            }
        }
        .padding()
    }
    
    private var hintContent: some View {
        HStack(spacing: 12) {
            // Pulsing indicator
            ZStack {
                Circle()
                    .fill(Color.yellow.opacity(0.3))
                    .frame(width: showPulse ? 40 : 20, height: showPulse ? 40 : 20)
                    .scaleEffect(showPulse ? 1.5 : 1)
                
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(.yellow)
                    .font(.title3)
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 1).repeatForever(autoreverses: true)) {
                    showPulse = true
                }
            }
            
            Text(text)
                .font(.callout)
                .fontWeight(.medium)
                .foregroundColor(.primary)
                .multilineTextAlignment(.leading)
            
            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.15), radius: 10, x: 0, y: 5)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.yellow.opacity(0.5), lineWidth: 2)
        )
    }
}

// MARK: - Tutorial Button Modifier
struct TutorialButton: ViewModifier {
    let step: TutorialStep
    
    func body(content: Content) -> some View {
        content
            .anchorPreference(key: TutorialAnchorKey.self, value: .bounds) { [step: $0] }
    }
}

// MARK: - View Extensions
extension View {
    func tutorialOverlay() -> some View {
        modifier(TutorialOverlay())
    }
    
    func tutorialStep(_ step: TutorialStep) -> some View {
        modifier(TutorialButton(step: step))
    }
}

// MARK: - Preview
#Preview {
    ZStack {
        Color(.systemBackground)
            .ignoresSafeArea()
        
        VStack {
            Text("Sample Content")
                .font(.title)
        }
    }
    .tutorialOverlay()
}
