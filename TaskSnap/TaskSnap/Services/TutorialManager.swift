import Foundation
import SwiftUI
import Combine

/// Manages the tutorial state and progress
@MainActor
class TutorialManager: ObservableObject {
    static let shared = TutorialManager()
    
    // MARK: - Published Properties
    @Published var isActive: Bool = false
    @Published var currentStep: TutorialStep = .welcome
    @Published var showHint: Bool = false
    @Published var hintText: String = ""
    @Published var hintPosition: HintPosition = .bottom
    
    // MARK: - User Defaults Keys
    private let hasCompletedTutorialKey = "hasCompletedTutorial"
    private let hasSkippedTutorialKey = "hasSkippedTutorial"
    
    // MARK: - Computed Properties
    var hasCompletedTutorial: Bool {
        get { UserDefaults.standard.bool(forKey: hasCompletedTutorialKey) }
        set { UserDefaults.standard.set(newValue, forKey: hasCompletedTutorialKey) }
    }
    
    var hasSkippedTutorial: Bool {
        get { UserDefaults.standard.bool(forKey: hasSkippedTutorialKey) }
        set { UserDefaults.standard.set(newValue, forKey: hasSkippedTutorialKey) }
    }
    
    var shouldShowTutorial: Bool {
        !hasCompletedTutorial && !hasSkippedTutorial
    }
    
    var isLastStep: Bool {
        currentStep == TutorialStep.allCases.last
    }
    
    var progress: Double {
        let allSteps = TutorialStep.allCases
        guard let currentIndex = allSteps.firstIndex(of: currentStep) else { return 0 }
        return Double(currentIndex + 1) / Double(allSteps.count)
    }
    
    // MARK: - Private Init
    private init() {}
    
    // MARK: - Public Methods
    func startTutorial() {
        currentStep = .welcome
        isActive = true
        showCurrentHint()
    }
    
    func skipTutorial() {
        hasSkippedTutorial = true
        isActive = false
        hideHint()
    }
    
    func completeTutorial() {
        hasCompletedTutorial = true
        isActive = false
        hideHint()
    }
    
    func resetTutorial() {
        hasCompletedTutorial = false
        hasSkippedTutorial = false
        startTutorial()
    }
    
    func nextStep() {
        let allSteps = TutorialStep.allCases
        guard let currentIndex = allSteps.firstIndex(of: currentStep),
              currentIndex < allSteps.count - 1 else {
            completeTutorial()
            return
        }
        
        withAnimation(.easeInOut(duration: 0.3)) {
            currentStep = allSteps[currentIndex + 1]
        }
        showCurrentHint()
    }
    
    func previousStep() {
        let allSteps = TutorialStep.allCases
        guard let currentIndex = allSteps.firstIndex(of: currentStep),
              currentIndex > 0 else { return }
        
        withAnimation(.easeInOut(duration: 0.3)) {
            currentStep = allSteps[currentIndex - 1]
        }
        showCurrentHint()
    }
    
    func goToStep(_ step: TutorialStep) {
        withAnimation(.easeInOut(duration: 0.3)) {
            currentStep = step
        }
        showCurrentHint()
    }
    
    func showHint(text: String, position: HintPosition = .bottom) {
        hintText = text
        hintPosition = position
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            showHint = true
        }
    }
    
    func hideHint() {
        withAnimation(.easeOut(duration: 0.2)) {
            showHint = false
        }
    }
    
    private func showCurrentHint() {
        showHint(text: currentStep.hintText, position: currentStep.hintPosition)
    }
}

// MARK: - Tutorial Steps
enum TutorialStep: String, CaseIterable, Identifiable {
    case welcome
    case captureButton
    case takePhoto
    case addTaskDetails
    case taskCategory
    case saveTask
    case dashboardOverview
    case taskColumns
    case dragToDoing
    case dragToDone
    case completeTask
    case celebration
    case victoryView
    case streaks
    case focusMode
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .welcome:
            return "Welcome to TaskSnap!"
        case .captureButton:
            return "Creating Tasks"
        case .takePhoto:
            return "Capture a Photo"
        case .addTaskDetails:
            return "Add Task Details"
        case .taskCategory:
            return "Choose a Category"
        case .saveTask:
            return "Save Your Task"
        case .dashboardOverview:
            return "Your Dashboard"
        case .taskColumns:
            return "Task Columns"
        case .dragToDoing:
            return "Start a Task"
        case .dragToDone:
            return "Complete a Task"
        case .completeTask:
            return "Take an After Photo"
        case .celebration:
            return "Celebrate!"
        case .victoryView:
            return "See Your Progress"
        case .streaks:
            return "Build Your Streak"
        case .focusMode:
            return "Focus Mode"
        }
    }
    
    var description: String {
        switch self {
        case .welcome:
            return "Let's take a quick tour to learn how to create, manage, and complete tasks."
        case .captureButton:
            return "Tap the camera button to create a new task. You can capture anything that needs your attention."
        case .takePhoto:
            return "Take a photo of the task. This creates a visual reminder of what needs to be done."
        case .addTaskDetails:
            return "Add a title and description. The AI can suggest a title based on your photo!"
        case .taskCategory:
            return "Pick a category like Clean, Fix, Buy, or Health. This helps organize your tasks."
        case .saveTask:
            return "Tap Save to add the task to your dashboard."
        case .dashboardOverview:
            return "This is your task dashboard. All your tasks appear here organized in columns."
        case .taskColumns:
            return "Tasks move through three columns: To Do → Doing → Done"
        case .dragToDoing:
            return "Drag a task to 'Doing' when you start working on it."
        case .dragToDone:
            return "Drag a task to 'Done' when you've completed it."
        case .completeTask:
            return "Take an 'after' photo to show your progress. Compare before and after!"
        case .celebration:
            return "Enjoy the celebration animation! You've earned it."
        case .victoryView:
            return "See your before and after photos side by side. Great work!"
        case .streaks:
            return "Complete tasks daily to build your streak. Don't break the chain!"
        case .focusMode:
            return "Use Focus Mode for body doubling sessions when you need extra accountability."
        }
    }
    
    var hintText: String {
        switch self {
        case .welcome:
            return "👋 Tap 'Start Tutorial' to begin your guided tour!"
        case .captureButton:
            return "💡 Tap this button anytime to quickly capture a new task"
        case .takePhoto:
            return "💡 Point your camera and tap the shutter button"
        case .addTaskDetails:
            return "💡 AI suggests titles, but you can always edit them"
        case .taskCategory:
            return "💡 Categories help you batch similar tasks together"
        case .saveTask:
            return "💡 Your task will appear in the 'To Do' column"
        case .dashboardOverview:
            return "💡 This is your command center for all tasks"
        case .taskColumns:
            return "💡 Visual progress keeps you motivated!"
        case .dragToDoing:
            return "💡 Long press and drag to move tasks between columns"
        case .dragToDone:
            return "💡 Moving to Done triggers the celebration!"
        case .completeTask:
            return "💡 After photos create a satisfying visual record"
        case .celebration:
            return "💡 Each category has its own special animation"
        case .victoryView:
            return "💡 Your progress is saved and tracked over time"
        case .streaks:
            return "💡 Check your streak on the Streak tab"
        case .focusMode:
            return "💡 Focus Mode helps you stay on track with virtual body doubling"
        }
    }
    
    var hintPosition: HintPosition {
        switch self {
        case .welcome, .captureButton, .dashboardOverview:
            return .bottom
        case .takePhoto, .addTaskDetails, .taskCategory, .saveTask:
            return .top
        case .taskColumns:
            return .center
        case .dragToDoing:
            return .leading
        case .dragToDone:
            return .trailing
        case .completeTask, .celebration, .victoryView, .streaks, .focusMode:
            return .bottom
        }
    }
    
    var icon: String {
        switch self {
        case .welcome:
            return "hand.wave.fill"
        case .captureButton:
            return "camera.fill"
        case .takePhoto:
            return "camera.shutter.button.fill"
        case .addTaskDetails:
            return "text.cursor"
        case .taskCategory:
            return "tag.fill"
        case .saveTask:
            return "checkmark.circle.fill"
        case .dashboardOverview:
            return "square.grid.2x2.fill"
        case .taskColumns:
            return "columns"
        case .dragToDoing:
            return "arrow.right.circle.fill"
        case .dragToDone:
            return "checkmark.seal.fill"
        case .completeTask:
            return "camera.badge.clock.fill"
        case .celebration:
            return "sparkles"
        case .victoryView:
            return "photo.on.rectangle.angled"
        case .streaks:
            return "flame.fill"
        case .focusMode:
            return "brain.head.profile"
        }
    }
    
    var color: Color {
        switch self {
        case .welcome:
            return .accentColor
        case .captureButton, .takePhoto:
            return .blue
        case .addTaskDetails:
            return .cyan
        case .taskCategory:
            return .orange
        case .saveTask, .dragToDone, .completeTask:
            return Color("doneColor")
        case .dashboardOverview, .taskColumns:
            return .purple
        case .dragToDoing:
            return Color("doingColor")
        case .celebration:
            return .yellow
        case .victoryView:
            return .pink
        case .streaks:
            return .orange
        case .focusMode:
            return .green
        }
    }
}

// MARK: - Hint Position
enum HintPosition {
    case top
    case bottom
    case leading
    case trailing
    case center
}

// MARK: - Tutorial Preference Keys
struct TutorialAnchorKey: PreferenceKey {
    static var defaultValue: [TutorialStep: Anchor<CGRect>] = [:]
    static func reduce(value: inout [TutorialStep: Anchor<CGRect>], nextValue: () -> [TutorialStep: Anchor<CGRect>]) {
        value.merge(nextValue()) { $1 }
    }
}
