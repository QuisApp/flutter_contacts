import Contacts
import ContactsUI
import Flutter
import UIKit

enum ShowViewerImpl {
    static func handle(call: FlutterMethodCall, result: @escaping FlutterResult) {
        let contactId: String = call.arg("contactId")!
        let contact: CNContact
        do {
            let store = CNContactStore()
            let keys = CNContactViewController.descriptorForRequiredKeys()
            contact = try store.unifiedContact(withIdentifier: contactId, keysToFetch: [keys])
        } catch {
            return result(HandlerHelpers.makeError(from: error))
        }
        DispatchQueue.main.async {
            guard let rootVC = ViewControllerUtils.rootViewController() else {
                return result(HandlerHelpers.makeError("No view controller available"))
            }
            let vc = CNContactViewController(for: contact)
            vc.allowsEditing = false
            let navController = ViewerNavigationController(rootViewController: vc)
            vc.navigationItem.leftBarButtonItem = UIBarButtonItem(
                barButtonSystemItem: .done,
                target: navController,
                action: #selector(ViewerNavigationController.close)
            )
            navController.modalPresentationStyle = .pageSheet
            rootVC.present(navController, animated: true)
            // UIKit refuses a presentation (e.g. while another sheet is up) without saying so.
            guard navController.presentingViewController != nil else {
                return result(HandlerHelpers.makeError("Could not present the contact card"))
            }
            result(nil)
        }
    }
}

/// Each viewer is its own Done button's target, so a second viewer doesn't disable the first's.
private class ViewerNavigationController: UINavigationController {
    @objc func close() {
        dismiss(animated: true)
    }
}
