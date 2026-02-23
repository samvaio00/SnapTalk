import Foundation
import UIKit

public enum AppAnimation: Equatable, Hashable {
    case captureSuccess
    case taskComplete
    case streakGrow
    case streakBreak
    case badgeUnlock
    case focusStart
    case dailyGoalComplete
    case organizeTaskComplete
    case cleanTaskComplete
    case healthTaskComplete
    case splash

    public struct HapticMoment: Equatable, Hashable {
        public let time: TimeInterval
        public let style: UIImpactFeedbackGenerator.FeedbackStyle

        public init(time: TimeInterval, style: UIImpactFeedbackGenerator.FeedbackStyle) {
            self.time = time
            self.style = style
        }
    }

    public var resourceName: String {
        switch self {
        case .captureSuccess:
            return "capture_success"
        case .taskComplete:
            return "task_complete"
        case .streakGrow:
            return "streak_grow"
        case .streakBreak:
            return "streak_break"
        case .badgeUnlock:
            return "badge_unlock"
        case .focusStart:
            return "focus_start"
        case .dailyGoalComplete:
            return "daily_goal_complete"
        case .organizeTaskComplete:
            return "organize_task_complete"
        case .cleanTaskComplete:
            return "clean_task_complete"
        case .healthTaskComplete:
            return "health_task_complete"
        case .splash:
            return "tasksnap_splash"
        }
    }

    public var duration: TimeInterval {
        switch self {
        case .captureSuccess, .taskComplete, .streakGrow, .streakBreak, .badgeUnlock, .focusStart:
            return 4.0
        case .dailyGoalComplete, .organizeTaskComplete, .cleanTaskComplete, .healthTaskComplete:
            return 8.0
        case .splash:
            return 3.0
        }
    }

    public var allowsSkip: Bool {
        switch self {
        case .captureSuccess, .streakGrow, .streakBreak, .badgeUnlock, .focusStart, .dailyGoalComplete, .splash:
            return true
        case .taskComplete, .organizeTaskComplete, .cleanTaskComplete, .healthTaskComplete:
            return false
        }
    }

    public var autoDismiss: Bool {
        switch self {
        case .captureSuccess, .taskComplete, .focusStart, .organizeTaskComplete, .cleanTaskComplete, .healthTaskComplete, .splash:
            return true
        case .streakGrow, .streakBreak, .badgeUnlock, .dailyGoalComplete:
            return false
        }
    }

    public var hapticMoments: [HapticMoment] {
        switch self {
        case .captureSuccess:
            return [
                HapticMoment(time: 0.5, style: .medium)
            ]
        case .taskComplete:
            return [
                HapticMoment(time: 1.5, style: .heavy)
            ]
        case .streakGrow:
            return [
                HapticMoment(time: 2.5, style: .medium)
            ]
        case .streakBreak:
            return [
                HapticMoment(time: 2.5, style: .light)
            ]
        case .badgeUnlock:
            return [
                HapticMoment(time: 1.5, style: .heavy)
            ]
        case .focusStart:
            return [
                HapticMoment(time: 1.5, style: .light)
            ]
        case .dailyGoalComplete:
            return [
                HapticMoment(time: 1.0, style: .heavy),
                HapticMoment(time: 3.0, style: .heavy),
                HapticMoment(time: 5.0, style: .heavy),
                HapticMoment(time: 7.0, style: .heavy)
            ]
        case .organizeTaskComplete, .cleanTaskComplete, .healthTaskComplete:
            return [
                HapticMoment(time: 1.0, style: .light),
                HapticMoment(time: 3.0, style: .light),
                HapticMoment(time: 5.0, style: .light),
                HapticMoment(time: 7.0, style: .light)
            ]
        case .splash:
            return [
                HapticMoment(time: 0.5, style: .light)
            ]
        }
    }

    public static func triggerHaptic(for style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.prepare()
        generator.impactOccurred()
    }
}
