import UIKit

enum ViewControllerUtils {
    static func rootViewController() -> UIViewController? {
        let scene = UIApplication.shared.connectedScenes.first { $0 is UIWindowScene } as? UIWindowScene
        return scene?.windows.first { $0.isKeyWindow }?.rootViewController
    }

    /// The screen to present on: the top-most one, so a screen already up (a viewer, a share
    /// sheet) doesn't make UIKit refuse it. Nil while that one is still sliding in or out, when
    /// UIKit would refuse too; it refuses without calling back, so the call would never answer.
    static func presenter() -> UIViewController? {
        guard var controller = rootViewController() else { return nil }
        while let presented = controller.presentedViewController {
            controller = presented
        }
        return controller.isBeingPresented || controller.isBeingDismissed ? nil : controller
    }
}
