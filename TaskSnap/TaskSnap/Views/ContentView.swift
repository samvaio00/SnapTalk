import SwiftUI
import CoreData

@MainActor
struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.sizeCategory) private var sizeCategory
    @StateObject private var taskViewModel = TaskViewModel()
    @StateObject private var gamificationViewModel: GamificationViewModel
    @StateObject private var accessibilitySettings = AccessibilitySettings.shared
    
    @State private var showingCaptureView = false
    @State private var selectedTab = 0
    @State private var previousTab = 0
    
    // Pre-filled data for suggested tasks
    @State private var capturePrefilledTitle: String?
    @State private var capturePrefilledCategory: TaskCategory?
    @State private var capturePrefilledDescription: String?
    
    // More menu sheet
    @State private var showingMoreMenu = false
    
    // Animation namespace for matched geometry effects
    @Namespace private var animation
    
    // Main tab configuration (consolidated)
    private let mainTabs: [TabItem] = [
        TabItem(index: 0, title: "Tasks", icon: "square.grid.2x2", accessibilityLabel: "Tasks Dashboard", accessibilityHint: "View and manage your tasks in kanban board view"),
        TabItem(index: 1, title: "Streak", icon: "flame.fill", accessibilityLabel: "Streak Tracker", accessibilityHint: "View your daily completion streak and plant growth"),
        TabItem(index: 2, title: "Focus", icon: "person.2.fill", accessibilityLabel: "Focus Room", accessibilityHint: "Join virtual body doubling sessions for accountability"),
        TabItem(index: 3, title: "Shared", icon: "person.3.fill", accessibilityLabel: "Shared Spaces", accessibilityHint: "View and collaborate on shared task spaces")
    ]
    
    // More menu items
    private let moreMenuItems: [MoreMenuItem] = [
        MoreMenuItem(title: "Awards", icon: "trophy.fill", color: .yellow, viewType: .awards),
        MoreMenuItem(title: "Stats", icon: "chart.bar.fill", color: .cyan, viewType: .stats),
        MoreMenuItem(title: "Settings", icon: "gear", color: .gray, viewType: .settings)
    ]
    
    @State private var selectedMoreView: MoreViewType?
    
    init() {
        // Initialize gamificationViewModel with shared context
        let context = PersistenceController.shared.container.viewContext
        _gamificationViewModel = StateObject(wrappedValue: GamificationViewModel(context: context))
    }
    
    var body: some View {
        NavigationView {
            ZStack(alignment: .bottom) {
                // Content area with transitions
                contentView
                    .padding(.bottom, 90) // Space for custom tab bar
                
                // Custom Tab Bar
                customTabBar
            }
            .ignoresSafeArea(.keyboard)
        }
        .navigationViewStyle(StackNavigationViewStyle())
        .tutorialOverlay()
        .sheet(isPresented: $showingCaptureView) {
            CaptureView(
                taskViewModel: taskViewModel,
                isPresented: $showingCaptureView,
                prefilledTitle: capturePrefilledTitle,
                prefilledCategory: capturePrefilledCategory,
                prefilledDescription: capturePrefilledDescription
            )
            .onDisappear {
                // Clear pre-filled data when sheet closes
                capturePrefilledTitle = nil
                capturePrefilledCategory = nil
                capturePrefilledDescription = nil
            }
        }
        .overlay(
            AchievementToastContainer()
        )
        .onAppear {
            // Check streak status when app appears
            StreakManager.shared.checkAndResetStreakIfNeeded()
        }
        .environmentObject(accessibilitySettings)
        .onReceive(NotificationCenter.default.publisher(for: .resetToDashboard)) { _ in
            // Reset to first tab when app becomes active
            withAnimation(accessibilitySettings.pageTransitionAnimation) {
                previousTab = selectedTab
                selectedTab = 0
            }
        }
    }
    
    // MARK: - Content View with Transitions
    private var contentView: some View {
        ZStack {
            // Dashboard Tab (index 0)
            DashboardView(
                taskViewModel: taskViewModel,
                gamificationViewModel: gamificationViewModel,
                onCaptureTap: { 
                    // Clear any pre-filled data when tapping regular capture
                    capturePrefilledTitle = nil
                    capturePrefilledCategory = nil
                    capturePrefilledDescription = nil
                    showingCaptureView = true 
                },
                onSuggestionTap: { title, category, reason in
                    // Set pre-filled data from suggestion
                    capturePrefilledTitle = title
                    capturePrefilledCategory = category
                    capturePrefilledDescription = "Suggested based on: \(reason)"
                    showingCaptureView = true
                }
            )
            .opacity(selectedTab == 0 ? 1 : 0)
            .offset(x: tabOffset(for: 0))
            .zIndex(selectedTab == 0 ? 1 : 0)
            
            // Streak Tab (index 1)
            StreakView(gamificationViewModel: gamificationViewModel)
                .opacity(selectedTab == 1 ? 1 : 0)
                .offset(x: tabOffset(for: 1))
                .zIndex(selectedTab == 1 ? 1 : 0)
            
            // Focus Tab (index 2)
            BodyDoublingRoomView()
                .opacity(selectedTab == 2 ? 1 : 0)
                .offset(x: tabOffset(for: 2))
                .zIndex(selectedTab == 2 ? 1 : 0)
            
            // Shared Spaces Tab (index 3)
            SharedSpacesListView()
                .opacity(selectedTab == 3 ? 1 : 0)
                .offset(x: tabOffset(for: 3))
                .zIndex(selectedTab == 3 ? 1 : 0)
        }
        .animation(accessibilitySettings.pageTransitionAnimation, value: selectedTab)
    }
    
    private func tabOffset(for tab: Int) -> CGFloat {
        guard selectedTab != tab else { return 0 }
        
        // Create a slide effect based on tab direction (disabled in reduced motion)
        guard !accessibilitySettings.reduceMotion else { return 0 }
        let direction = tab > selectedTab ? 1 : -1
        return CGFloat(direction) * 30
    }
    
    // MARK: - Custom Tab Bar
    private var customTabBar: some View {
        VStack(spacing: 0) {
            Divider()
            
            HStack(spacing: 0) {
                // Main tabs - distribute evenly
                ForEach(mainTabs) { tab in
                    tabButton(for: tab)
                        .frame(maxWidth: .infinity)
                }
                
                // More button - distribute evenly
                moreButton
                    .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, 8)
            .frame(height: 70)
            .background(
                Color(.systemBackground)
                    .opacity(0.95)
                    .background(.ultraThinMaterial)
            )
        }
    }
    
    private func tabButton(for tab: TabItem) -> some View {
        let isSelected = selectedTab == tab.index
        
        return Button {
            withAnimation(accessibilitySettings.pageTransitionAnimation) {
                previousTab = selectedTab
                selectedTab = tab.index
            }
            Haptics.shared.light()
        } label: {
            AccessibleTabLabel(
                tab: tab,
                isSelected: isSelected,
                namespace: animation
            )
        }
        .buttonStyle(AccessibleTabButtonStyle(accessibilitySettings: accessibilitySettings))
        .accessibilityLabel(tab.accessibilityLabel)
        .accessibilityHint(tab.accessibilityHint)
        .accessibilityAddTraits(isSelected ? [.isSelected, .isButton] : .isButton)
    }
    
    // MARK: - More Button
    private var moreButton: some View {
        let isSelected = showingMoreMenu
        
        return Button {
            Haptics.shared.light()
            showingMoreMenu = true
        } label: {
            VStack(spacing: spacing) {
                ZStack {
                    // Active indicator background
                    if isSelected {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(HighContrastColors.accent.opacity(accessibilitySettings.highContrast ? 0.25 : 0.15))
                            .frame(width: 44, height: 36)
                            .highContrastBorder(cornerRadius: 12, lineWidth: 1, color: isSelected ? HighContrastColors.accent.opacity(0.5) : Color.clear)
                            .matchedGeometryEffect(id: "activeTab", in: animation)
                    }
                    
                    // Icon
                    Image(systemName: "ellipsis")
                        .font(.system(size: isSelected ? 22 : 20, weight: isSelected ? .semibold : .regular))
                        .foregroundColor(isSelected ? HighContrastColors.accent : HighContrastColors.secondaryText)
                        .scaleEffect(isSelected ? 1.1 : 1.0)
                        .animation(accessibilitySettings.gentleSpringAnimation, value: isSelected)
                }
                .frame(height: 36)
                
                // Title
                Text("More")
                    .font(.caption2)
                    .fontWeight(isSelected ? .medium : .regular)
                    .foregroundColor(isSelected ? HighContrastColors.accent : HighContrastColors.secondaryText)
                    .accessibleText(lineLimit: 1)
            }
            .frame(width: 60)
            .contentShape(Rectangle())
        }
        .buttonStyle(AccessibleTabButtonStyle(accessibilitySettings: accessibilitySettings))
        .accessibilityLabel("More options")
        .accessibilityHint("Open menu for Awards, Stats, and Settings")
        .sheet(isPresented: $showingMoreMenu) {
            MoreMenuView(items: moreMenuItems, selectedView: $selectedMoreView)
        }
        // Present selected view from More menu as a sheet
        .sheet(item: $selectedMoreView) { viewType in
            moreViewNavigation(viewType)
        }
    }
    
    private var spacing: CGFloat {
        accessibilitySettings.isAccessibilitySize(sizeCategory) ? 6 : 4
    }
    
    @ViewBuilder
    private func moreViewNavigation(_ viewType: MoreViewType) -> some View {
        NavigationView {
            Group {
                switch viewType {
                case .awards:
                    AchievementView()
                        .navigationTitle("Awards")
                case .stats:
                    AnalyticsView()
                        .navigationTitle("Statistics")
                case .settings:
                    SettingsView()
                        .navigationTitle("Settings")
                }
            }
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        selectedMoreView = nil
                    }
                }
            }
        }
    }
}

// MARK: - Tab Item Model
struct TabItem: Identifiable {
    let id = UUID()
    let index: Int
    let title: String
    let icon: String
    let accessibilityLabel: String
    let accessibilityHint: String
}

// MARK: - Accessible Tab Label
struct AccessibleTabLabel: View {
    let tab: TabItem
    let isSelected: Bool
    var namespace: Namespace.ID
    
    @EnvironmentObject var accessibilitySettings: AccessibilitySettings
    @Environment(\.sizeCategory) var sizeCategory
    
    var body: some View {
        VStack(spacing: spacing) {
            ZStack {
                // Active indicator background with high contrast support
                if isSelected {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(HighContrastColors.accent.opacity(accessibilitySettings.highContrast ? 0.25 : 0.15))
                        .frame(width: 44, height: 36)
                        .highContrastBorder(cornerRadius: 12, lineWidth: 1, color: isSelected ? HighContrastColors.accent.opacity(0.5) : Color.clear)
                        .matchedGeometryEffect(id: "activeTab", in: namespace)
                }
                
                // Icon with morphing effect
                Image(systemName: tab.icon)
                    .font(.system(size: isSelected ? 22 : 20, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? HighContrastColors.accent : HighContrastColors.secondaryText)
                    .scaleEffect(isSelected ? 1.1 : 1.0)
                    .animation(accessibilitySettings.gentleSpringAnimation, value: isSelected)
            }
            .frame(height: 36)
            
            // Tab title with Dynamic Type support
            Text(tab.title)
                .font(.caption2)
                .fontWeight(isSelected ? .medium : .regular)
                .foregroundColor(isSelected ? HighContrastColors.accent : HighContrastColors.secondaryText)
                .accessibleText(lineLimit: 1)
        }
        .frame(width: 60)
        .contentShape(Rectangle())
    }
    
    private var spacing: CGFloat {
        accessibilitySettings.isAccessibilitySize(sizeCategory) ? 6 : 4
    }
}

// MARK: - Tab Button Style
struct TabButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.7 : 1.0)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Accessible Tab Button Style
struct AccessibleTabButtonStyle: ButtonStyle {
    let accessibilitySettings: AccessibilitySettings
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.7 : 1.0)
            .scaleEffect(configuration.isPressed ? accessibilitySettings.pressedScaleEffect : 1.0)
            .animation(accessibilitySettings.quickAnimationDuration > 0 ? .easeInOut(duration: 0.1) : nil, value: configuration.isPressed)
    }
}

#Preview {
    ContentView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}

// MARK: - More Menu Types
enum MoreViewType: Identifiable {
    case awards
    case stats
    case settings
    
    var id: String {
        switch self {
        case .awards: return "awards"
        case .stats: return "stats"
        case .settings: return "settings"
        }
    }
}

struct MoreMenuItem: Identifiable {
    let id = UUID()
    let title: String
    let icon: String
    let color: Color
    let viewType: MoreViewType
}

// MARK: - More Menu View
struct MoreMenuView: View {
    let items: [MoreMenuItem]
    @Binding var selectedView: MoreViewType?
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var accessibilitySettings: AccessibilitySettings
    
    var body: some View {
        NavigationView {
            List {
                Section("Menu") {
                    ForEach(items) { item in
                        Button {
                            Haptics.shared.light()
                            // Dismiss first, then set selected view after animation completes
                            dismiss()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                                selectedView = item.viewType
                            }
                        } label: {
                            HStack(spacing: 16) {
                                ZStack {
                                    Circle()
                                        .fill(item.color.opacity(0.2))
                                        .frame(width: 44, height: 44)
                                    
                                    Image(systemName: item.icon)
                                        .font(.title3)
                                        .foregroundColor(item.color)
                                }
                                
                                Text(item.title)
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                
                                Spacer()
                                
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.vertical, 12)
                        }
                        .buttonStyle(.borderless)
                        .contentShape(Rectangle())
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("More")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

