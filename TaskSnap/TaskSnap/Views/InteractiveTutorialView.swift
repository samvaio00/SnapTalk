import SwiftUI

/// An interactive tutorial that guides users through creating and completing a task
@MainActor
struct InteractiveTutorialView: View {
    @ObservedObject private var tutorialManager = TutorialManager.shared
    @StateObject private var accessibilitySettings = AccessibilitySettings.shared
    @AppStorage("hapticsEnabled") private var hapticsEnabled = true
    @Environment(\.dismiss) private var dismiss
    @Environment(\.managedObjectContext) private var viewContext
    
    // Sample task for demonstration
    @State private var sampleTask: TutorialTask?
    @State private var showingSampleTask = false
    @State private var currentPhase: TutorialPhase = .intro
    
    enum TutorialPhase: CaseIterable {
        case intro
        case capture
        case taskDetails
        case dashboard
        case organizing
        case completing
        case celebration
        case outro
    }
    
    var body: some View {
        ZStack {
            // Background
            Color(.systemBackground)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                tutorialHeader
                
                // Main content based on phase
                ScrollView {
                    VStack(spacing: 24) {
                        switch currentPhase {
                        case .intro:
                            introView
                        case .capture:
                            captureDemoView
                        case .taskDetails:
                            taskDetailsDemoView
                        case .dashboard:
                            dashboardDemoView
                        case .organizing:
                            organizingDemoView
                        case .completing:
                            completingDemoView
                        case .celebration:
                            celebrationDemoView
                        case .outro:
                            outroView
                        }
                    }
                    .padding()
                }
                
                // Bottom navigation
                bottomNavigation
            }
        }
        .onAppear {
            createSampleTask()
        }
    }
    
    // MARK: - Header
    private var tutorialHeader: some View {
        VStack(spacing: 12) {
            HStack(spacing: 16) {
                // Progress bar
                TutorialProgressBar(progress: phaseProgress)
                    .frame(height: 8)
                
                // Exit button - always visible
                Button {
                    tutorialManager.skipTutorial()
                    dismiss()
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
            
            HStack {
                Text(phaseTitle)
                    .font(.headline)
                    .accessibleText()
                
                Spacer()
            }
            .padding(.horizontal)
        }
        .padding(.vertical, 12)
        .background(Color(.systemBackground))
        .shadow(color: .black.opacity(0.05), radius: 5, y: 2)
    }
    
    // MARK: - Intro View
    private var introView: some View {
        VStack(spacing: 32) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.accentColor, .accentColor.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 150, height: 150)
                
                Image(systemName: "graduationcap.fill")
                    .font(.system(size: 70))
                    .foregroundColor(.white)
            }
            
            VStack(spacing: 16) {
                Text("Welcome to TaskSnap!")
                    .font(.title)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                
                Text("Let's walk through creating and completing your first task step by step.")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            VStack(alignment: .leading, spacing: 12) {
                TutorialFeatureRow(icon: "camera.fill", text: "Capture tasks with photos")
                TutorialFeatureRow(icon: "arrow.left.arrow.right", text: "Drag to organize")
                TutorialFeatureRow(icon: "checkmark.circle.fill", text: "Celebrate completions")
            }
            .padding(.top, 20)
            
            Spacer()
        }
    }
    
    // MARK: - Capture Demo View
    private var captureDemoView: some View {
        VStack(spacing: 24) {
            Text("Step 1: Capture a Task")
                .font(.title2)
                .fontWeight(.bold)
            
            // Demo capture interface
            VStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.black)
                        .aspectRatio(3/4, contentMode: .fit)
                    
                    VStack {
                        Image(systemName: "deskclock.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.white.opacity(0.3))
                        
                        Text("Messy desk?")
                            .font(.title3)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    
                    // Focus frame
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.yellow, lineWidth: 2)
                        .padding(40)
                }
                .overlay(
                    // Hint
                    TutorialHintBubble(
                        text: "💡 Tap the shutter to capture anything that needs attention",
                        arrowDirection: .up
                    )
                    .offset(y: -20),
                    alignment: .top
                )
                
                // Camera controls demo
                HStack(spacing: 40) {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 15, height: 15)
                    
                    ZStack {
                        Circle()
                            .stroke(Color.white, lineWidth: 4)
                            .frame(width: 70, height: 70)
                        
                        Circle()
                            .fill(Color.white)
                            .frame(width: 60, height: 60)
                            .overlay(
                                Image(systemName: "camera.fill")
                                    .font(.title2)
                                    .foregroundColor(.black)
                            )
                    }
                    
                    Circle()
                        .fill(Color.white.opacity(0.3))
                        .frame(width: 15, height: 15)
                }
                .padding(.vertical)
            }
            .background(Color(.systemGray6))
            .cornerRadius(24)
            
            Text("Take a photo of anything you need to do - a messy room, a broken item, or a grocery list.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
    }
    
    // MARK: - Task Details Demo View
    private var taskDetailsDemoView: some View {
        VStack(spacing: 24) {
            Text("Step 2: Add Details")
                .font(.title2)
                .fontWeight(.bold)
            
            // Demo task form
            VStack(alignment: .leading, spacing: 16) {
                // Photo thumbnail
                HStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 80, height: 80)
                        .overlay(
                            Image(systemName: "deskclock")
                                .font(.title2)
                                .foregroundColor(.gray)
                        )
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Before Photo")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text("AI Suggested: 'Clean desk'")
                            .font(.subheadline)
                            .foregroundColor(.accentColor)
                    }
                }
                
                Divider()
                
                // Title field demo
                VStack(alignment: .leading, spacing: 8) {
                    Text("Task Title")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    TextField("", text: .constant("Clean my desk"))
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .disabled(true)
                        .overlay(
                            TutorialHintBubble(
                                text: "💡 AI suggests titles, but you can edit them",
                                arrowDirection: .down
                            )
                            .offset(y: 50)
                        )
                }
                
                // Category selection demo
                VStack(alignment: .leading, spacing: 8) {
                    Text("Category")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    HStack(spacing: 12) {
                        CategoryDemoBadge(icon: "sparkles", label: "Clean", color: .cyan, isSelected: true)
                        CategoryDemoBadge(icon: "wrench.fill", label: "Fix", color: .orange, isSelected: false)
                        CategoryDemoBadge(icon: "cart.fill", label: "Buy", color: .green, isSelected: false)
                        CategoryDemoBadge(icon: "heart.fill", label: "Health", color: .red, isSelected: false)
                    }
                }
                
                // Save button
                Button {} label: {
                    Text("Save Task")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentColor)
                        .cornerRadius(12)
                }
                .disabled(true)
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.1), radius: 10)
            
            Text("Pick a category to organize your tasks. Each category has its own celebration animation!")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
    }
    
    // MARK: - Dashboard Demo View
    private var dashboardDemoView: some View {
        VStack(spacing: 24) {
            Text("Step 3: Your Dashboard")
                .font(.title2)
                .fontWeight(.bold)
            
            // Demo Kanban board
            VStack(spacing: 16) {
                HStack(spacing: 12) {
                    TutorialColumn(
                        title: "To Do",
                        color: Color("todoColor"),
                        tasks: ["Clean my desk"],
                        hint: "New tasks start here"
                    )
                    
                    TutorialColumn(
                        title: "Doing",
                        color: Color("doingColor"),
                        tasks: [],
                        hint: "Tasks in progress"
                    )
                    
                    TutorialColumn(
                        title: "Done",
                        color: Color("doneColor"),
                        tasks: [],
                        hint: "Completed tasks"
                    )
                }
                .frame(height: 200)
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(16)
            
            VStack(alignment: .leading, spacing: 12) {
                TutorialTipRow(icon: "arrow.left.arrow.right", text: "Drag tasks between columns")
                TutorialTipRow(icon: "hand.tap.fill", text: "Tap a task to see details")
                TutorialTipRow(icon: "trash.fill", text: "Swipe to delete")
            }
        }
    }
    
    // MARK: - Organizing Demo View
    private var organizingDemoView: some View {
        VStack(spacing: 24) {
            Text("Step 4: Move Tasks to 'Doing'")
                .font(.title2)
                .fontWeight(.bold)
            
            // Animated drag demo
            VStack(spacing: 20) {
                ZStack {
                    // Columns
                    HStack(spacing: 16) {
                        VStack {
                            Text("To Do")
                                .font(.caption)
                                .fontWeight(.bold)
                            
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color("todoColor").opacity(0.2))
                                .frame(height: 120)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color("todoColor"), style: StrokeStyle(lineWidth: 2, dash: [5]))
                                )
                        }
                        
                        VStack {
                            Text("Doing")
                                .font(.caption)
                                .fontWeight(.bold)
                            
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color("doingColor").opacity(0.2))
                                .frame(height: 120)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color("doingColor"), style: StrokeStyle(lineWidth: 2, dash: [5]))
                                )
                        }
                        
                        VStack {
                            Text("Done")
                                .font(.caption)
                                .fontWeight(.bold)
                            
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color("doneColor").opacity(0.2))
                                .frame(height: 120)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color("doneColor"), style: StrokeStyle(lineWidth: 2, dash: [5]))
                                )
                        }
                    }
                    
                    // Animated task card
                    TutorialDraggableCard()
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(16)
                
                Text("Long press and drag tasks to move them between columns")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
    }
    
    // MARK: - Completing Demo View
    private var completingDemoView: some View {
        VStack(spacing: 24) {
            Text("Step 5: Complete Your Task")
                .font(.title2)
                .fontWeight(.bold)
            
            VStack(spacing: 16) {
                // Before/After demo
                HStack(spacing: 16) {
                    VStack {
                        Text("Before")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.gray.opacity(0.3))
                            .aspectRatio(1, contentMode: .fit)
                            .overlay(
                                Image(systemName: "deskclock")
                                    .font(.title2)
                                    .foregroundColor(.gray)
                            )
                    }
                    
                    Image(systemName: "arrow.right")
                        .font(.title2)
                        .foregroundColor(.accentColor)
                    
                    VStack {
                        Text("After")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.green.opacity(0.3))
                            .aspectRatio(1, contentMode: .fit)
                            .overlay(
                                Image(systemName: "checkmark")
                                    .font(.title2)
                                    .foregroundColor(.green)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.green, lineWidth: 2)
                            )
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(16)
                
                Text("Take an 'after' photo when you complete a task. You'll see a satisfying before & after comparison!")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
    }
    
    // MARK: - Celebration Demo View
    private var celebrationDemoView: some View {
        VStack(spacing: 24) {
            Text("Step 6: Celebrate Your Win!")
                .font(.title2)
                .fontWeight(.bold)
            
            VStack(spacing: 20) {
                ZStack {
                    // Celebration animation placeholder
                    RoundedRectangle(cornerRadius: 24)
                        .fill(Color.black)
                        .frame(height: 200)
                    
                    VStack(spacing: 16) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 60))
                            .foregroundColor(.yellow)
                        
                        Text("Task Complete!")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        
                        Text("Clean task celebration")
                            .font(.subheadline)
                            .foregroundColor(.cyan)
                    }
                }
                .overlay(
                    TutorialHintBubble(
                        text: "💡 Each category has its own unique animation!",
                        arrowDirection: .down
                    )
                    .offset(y: 20),
                    alignment: .bottom
                )
                
                Text("Enjoy your celebration animation! Each task category has its own special animation when you complete a task.")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
    }
    
    // MARK: - Outro View
    private var outroView: some View {
        VStack(spacing: 32) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(Color.green.opacity(0.2))
                    .frame(width: 150, height: 150)
                
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 70))
                    .foregroundColor(.green)
            }
            
            VStack(spacing: 16) {
                Text("You're Ready!")
                    .font(.title)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                
                Text("You've learned the basics. Now go capture your first real task!")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            VStack(alignment: .leading, spacing: 12) {
                TutorialFeatureRow(icon: "flame.fill", text: "Build your daily streak")
                TutorialFeatureRow(icon: "brain.head.profile", text: "Use Focus Mode for accountability")
                TutorialFeatureRow(icon: "arrow.counterclockwise", text: "Replay this tutorial anytime in Settings")
            }
            .padding(.top, 20)
            
            Spacer()
        }
    }
    
    // MARK: - Bottom Navigation
    private var bottomNavigation: some View {
        HStack(spacing: 16) {
            if currentPhase != .intro {
                Button {
                    previousPhase()
                } label: {
                    Image(systemName: "arrow.left")
                        .font(.title3)
                        .frame(width: 50, height: 50)
                        .background(Color(.systemGray5))
                        .clipShape(Circle())
                }
                .foregroundColor(.primary)
                .accessibleTouchTarget()
            }
            
            Button {
                if currentPhase == .outro {
                    tutorialManager.completeTutorial()
                    dismiss()
                } else {
                    nextPhase()
                }
            } label: {
                HStack {
                    Text(buttonText)
                    Image(systemName: buttonIcon)
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(Color.accentColor)
                .cornerRadius(25)
            }
            .accessibleTouchTarget()
            .pressableButton(type: .primary, hapticEnabled: hapticsEnabled)
        }
        .padding()
        .background(Color(.systemBackground))
        .shadow(color: .black.opacity(0.05), radius: 5, y: -2)
    }
    
    // MARK: - Helper Properties
    private var phaseProgress: Double {
        let phases = TutorialPhase.allCases
        guard let index = phases.firstIndex(of: currentPhase) else { return 0 }
        return Double(index + 1) / Double(phases.count)
    }
    
    private var phaseTitle: String {
        let phases = TutorialPhase.allCases
        guard let index = phases.firstIndex(of: currentPhase) else { return "" }
        return "Step \(index + 1) of \(phases.count)"
    }
    
    private var buttonText: String {
        switch currentPhase {
        case .intro:
            return "Start Tutorial"
        case .outro:
            return "Get Started"
        default:
            return "Next"
        }
    }
    
    private var buttonIcon: String {
        switch currentPhase {
        case .outro:
            return "checkmark"
        default:
            return "arrow.right"
        }
    }
    
    // MARK: - Helper Methods
    private func createSampleTask() {
        sampleTask = TutorialTask(
            title: "Clean my desk",
            category: .clean,
            status: .todo
        )
    }
    
    private func nextPhase() {
        let phases = TutorialPhase.allCases
        guard let index = phases.firstIndex(of: currentPhase),
              index < phases.count - 1 else { return }
        
        withAnimation(.easeInOut(duration: 0.3)) {
            currentPhase = phases[index + 1]
        }
    }
    
    private func previousPhase() {
        let phases = TutorialPhase.allCases
        guard let index = phases.firstIndex(of: currentPhase),
              index > 0 else { return }
        
        withAnimation(.easeInOut(duration: 0.3)) {
            currentPhase = phases[index - 1]
        }
    }
}

// MARK: - Tutorial Task Model
struct TutorialTask: Identifiable {
    let id = UUID()
    var title: String
    var category: TaskCategory
    var status: TaskStatus
}

// MARK: - Supporting Views
struct TutorialFeatureRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.accentColor)
                .frame(width: 30)
            
            Text(text)
                .font(.body)
        }
    }
}

struct TutorialTipRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .frame(width: 24)
            
            Text(text)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }
}

struct CategoryDemoBadge: View {
    let icon: String
    let label: String
    let color: Color
    let isSelected: Bool
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption)
            Text(label)
                .font(.caption2)
        }
        .foregroundColor(isSelected ? .white : color)
        .frame(width: 60, height: 50)
        .background(isSelected ? color : color.opacity(0.1))
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(isSelected ? color : Color.clear, lineWidth: 2)
        )
    }
}

struct TutorialColumn: View {
    let title: String
    let color: Color
    let tasks: [String]
    let hint: String
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Circle()
                    .fill(color)
                    .frame(width: 8, height: 8)
                Text(title)
                    .font(.caption)
                    .fontWeight(.bold)
            }
            
            VStack(spacing: 8) {
                ForEach(tasks, id: \.self) { task in
                    Text(task)
                        .font(.caption2)
                        .padding(8)
                        .background(Color(.systemBackground))
                        .cornerRadius(8)
                        .shadow(color: .black.opacity(0.1), radius: 2)
                }
                
                if tasks.isEmpty {
                    Text("Empty")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .padding(.top, 20)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(color.opacity(0.1))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(color.opacity(0.3), style: StrokeStyle(lineWidth: 2, dash: [5]))
            )
        }
    }
}

struct TutorialDraggableCard: View {
    @State private var offset: CGSize = .zero
    @State private var isDragging = false
    
    var body: some View {
        Text("Clean my desk")
            .font(.caption)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(.systemBackground))
                    .shadow(color: .black.opacity(0.2), radius: isDragging ? 10 : 4)
            )
            .offset(offset)
            .gesture(
                DragGesture()
                    .onChanged { value in
                        isDragging = true
                        offset = value.translation
                    }
                    .onEnded { _ in
                        withAnimation(.spring()) {
                            isDragging = false
                            offset = .zero
                        }
                    }
            )
            .onAppear {
                // Auto-demo animation
                withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                    offset = CGSize(width: 100, height: 0)
                }
            }
    }
}

struct TutorialHintBubble: View {
    let text: String
    let arrowDirection: ArrowDirection
    
    enum ArrowDirection {
        case up, down
    }
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "lightbulb.fill")
                .foregroundColor(.yellow)
            Text(text)
                .font(.callout)
                .fontWeight(.medium)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.15), radius: 10)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.yellow.opacity(0.5), lineWidth: 2)
        )
    }
}

// MARK: - Preview
#Preview {
    InteractiveTutorialView()
}
