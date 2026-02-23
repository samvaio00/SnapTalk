import SwiftUI
import UniformTypeIdentifiers

struct AnimationSettingsView: View {
    @AppStorage("animationIntensity") private var animationIntensity = "full"
    @AppStorage("hapticIntensity") private var hapticIntensity = "strong"
    @Environment(\.dismiss) private var dismiss
    @State private var showShare = false
    @State private var testAnimation: TaskSnapAnimation?
    @State private var showTestAnimation = false
    
    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Animation Intensity")
                        .font(.headline)
                    
                    Text("Choose how animations appear when you complete tasks and earn achievements")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.vertical, 4)
                
                ForEach(AnimationIntensity.allCases) { intensity in
                    Button {
                        animationIntensity = intensity.rawValue
                        Haptics.shared.selectionChanged()
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(intensity.displayName)
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                    .foregroundColor(.primary)
                                
                                Text(intensity.description)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            if animationIntensity == intensity.rawValue {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.accentColor)
                            }
                        }
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Haptic Feedback")
                        .font(.headline)
                    
                    Text("Adjust the strength of vibration feedback")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.vertical, 4)
                
                ForEach(HapticIntensity.allCases) { intensity in
                    Button {
                        hapticIntensity = intensity.rawValue
                        Haptics.shared.selectionChanged()
                        // Test the haptic
                        testHaptic(intensity)
                    } label: {
                        HStack {
                            Text(intensity.displayName)
                                .font(.subheadline)
                                .foregroundColor(.primary)
                            
                            Spacer()
                            
                            if hapticIntensity == intensity.rawValue {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.accentColor)
                            }
                        }
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            
            Section {
                Button("Test Animation") {
                    // Play a random animation from all available types
                    let allAnimations: [TaskSnapAnimation] = [
                        .captureSuccess,
                        .taskComplete,
                        .organizeTaskComplete,
                        .cleanTaskComplete,
                        .healthTaskComplete,
                        .streakGrow,
                        .streakBreak,
                        .badgeUnlock,
                        .focusStart,
                        .dailyGoalComplete
                    ]
                    testAnimation = allAnimations.randomElement()!
                    showTestAnimation = true
                }
                .frame(maxWidth: .infinity, alignment: .center)
                .foregroundColor(.accentColor)
            } footer: {
                Text("Test the current animation settings (random animation)")
            }
            
            Section("Diagnostics") {
                Button("Share Animation Logs") {
                    showShare = true
                }
                .sheet(isPresented: $showShare) {
                    AnimationActivityViewController(items: [AnimationLog.shared.exportURL()])
                }

                Button("Clear Logs") {
                    AnimationLog.shared.clear()
                    Haptics.shared.light()
                }
            }
        }
        .navigationTitle("Animation Settings")
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(item: $testAnimation) { animation in
            AnimationView(animation: animation) {
                showTestAnimation = false
                testAnimation = nil
            }
            .ignoresSafeArea()
        }
    }
    
    private func testHaptic(_ intensity: HapticIntensity) {
        switch intensity {
        case .strong:
            let generator = UIImpactFeedbackGenerator(style: .heavy)
            generator.impactOccurred()
        case .gentle:
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.impactOccurred()
        case .off:
            break
        }
    }
}

// MARK: - Animation Intensity Enum
enum AnimationIntensity: String, CaseIterable, Identifiable {
    case full = "full"
    case reduced = "reduced"
    case minimal = "minimal"
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .full: return "Full Animations"
        case .reduced: return "Reduced Speed"
        case .minimal: return "Minimal (Haptics Only)"
        }
    }
    
    var description: String {
        switch self {
        case .full: return "All animations play at full length with audio"
        case .reduced: return "Animations play at 2x speed"
        case .minimal: return "Only haptic feedback, no video animations"
        }
    }
}

// MARK: - Haptic Intensity Enum
enum HapticIntensity: String, CaseIterable, Identifiable {
    case strong = "strong"
    case gentle = "gentle"
    case off = "off"
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .strong: return "Strong"
        case .gentle: return "Gentle"
        case .off: return "Off"
        }
    }
}

// MARK: - UIKit Share Wrapper
struct ActivityViewController: UIViewControllerRepresentable {
    let activityItems: [Any]
    let applicationActivities: [UIActivity]?
    let subject: String?
    
    init(activityItems: [Any], applicationActivities: [UIActivity]? = nil, subject: String? = nil) {
        self.activityItems = activityItems
        self.applicationActivities = applicationActivities
        self.subject = subject
    }
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: activityItems, applicationActivities: applicationActivities)
        if let subject = subject {
            controller.setValue(subject, forKey: "subject")
        }
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - Preview
#Preview {
    NavigationView {
        AnimationSettingsView()
    }
}
import UIKit

struct AnimationActivityViewController: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

