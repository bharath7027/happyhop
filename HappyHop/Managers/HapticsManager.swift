import UIKit

@MainActor
final class HapticsManager {
    private let light = UIImpactFeedbackGenerator(style: .light)
    private let soft = UIImpactFeedbackGenerator(style: .soft)
    private let notification = UINotificationFeedbackGenerator()

    init() {
        light.prepare()
        soft.prepare()
    }

    func jump() { light.impactOccurred(intensity: 0.6); light.prepare() }
    func coin() { soft.impactOccurred(intensity: 0.5); soft.prepare() }
    func tap() { light.impactOccurred(intensity: 0.4) }
    func crash() { notification.notificationOccurred(.warning) }
    func celebrate() { notification.notificationOccurred(.success) }
}
