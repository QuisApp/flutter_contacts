import Contacts
import ContactsUI
import Flutter
import UIKit

enum ShowEditorImpl {
    private static var pendingResult: FlutterResult?
    private static var editorDelegate: EditorDelegate?
    private static var closeHandler: EditorCloseHandler?
    private static var storeObserver: NSObjectProtocol?

    static func handle(call: FlutterMethodCall, result: @escaping FlutterResult) {
        let contactId: String = call.arg("contactId")!
        // One editor at a time. The pending result, delegate and close handler are
        // single statics, so a second call would strand the first caller's Future and
        // overwrite `editorDelegate` — and since `CNContactViewController` holds its
        // delegate weakly, the editor already on screen would lose it and never be
        // able to complete. Reject the new call rather than break the live one.
        guard pendingResult == nil else {
            return result(HandlerHelpers.makeError("An editor is already presented"))
        }
        // Not `HandlerHelpers.handleResult`: that replies with the block's return
        // value, which would answer the channel before the editor is even on screen.
        // The answer comes from `completeWithResult` once the user is done, so hold
        // the result like ShowCreatorImpl does.
        let contact: CNContact
        do {
            let store = CNContactStore()
            let keys = CNContactViewController.descriptorForRequiredKeys()
            contact = try store.unifiedContact(withIdentifier: contactId, keysToFetch: [keys])
        } catch {
            return result(HandlerHelpers.makeError(error.localizedDescription))
        }

        pendingResult = result

        DispatchQueue.main.async {
            guard let presenter = ViewControllerUtils.presenter() else {
                result(HandlerHelpers.makeError("No view controller available"))
                pendingResult = nil
                return
            }
            let vc = CNContactViewController(for: contact)
            vc.allowsEditing = true
            let delegate = EditorDelegate()
            vc.delegate = delegate
            let navController = UINavigationController(rootViewController: vc)
            let handler = EditorCloseHandler(navController: navController)
            vc.navigationItem.leftBarButtonItem = UIBarButtonItem(
                barButtonSystemItem: .done,
                target: handler,
                action: #selector(EditorCloseHandler.handleClose)
            )
            editorDelegate = delegate
            closeHandler = handler
            navController.modalPresentationStyle = .pageSheet
            navController.presentationController?.delegate = delegate
            presenter.present(navController, animated: true) {
                observeDeletion(of: contactId, in: navController)
            }
            // UIKit refuses a presentation without saying so; don't leave the call waiting.
            if navController.presentingViewController == nil {
                completeWithResult(HandlerHelpers.makeError("Could not present the editor"))
            }
        }
    }

    /// Deleting from the editor's "Delete Contact" row never calls the delegate:
    /// the sheet stays up and the caller is left waiting on a contact that no
    /// longer exists. The store change that follows the deletion is the only
    /// signal, so close the editor once the contact is gone.
    private static func observeDeletion(
        of contactId: String,
        in navController: UINavigationController
    ) {
        storeObserver = NotificationCenter.default.addObserver(
            forName: .CNContactStoreDidChange,
            object: nil,
            queue: .main
        ) { [weak navController] _ in
            // An existence check, so fetch the identifier rather than every key
            // needed to render a contact card.
            let keys = [CNContactIdentifierKey as CNKeyDescriptor]
            let isDeleted: Bool
            do {
                _ = try CNContactStore().unifiedContact(withIdentifier: contactId, keysToFetch: keys)
                isDeleted = false
            } catch {
                // Only a missing record means deleted; any other failure keeps the editor open.
                isDeleted = (error as? CNError)?.code == .recordDoesNotExist
            }
            guard isDeleted, let navController else { return }
            // Stop observing before dismissing: `CNContactStoreDidChange` arrives in
            // bursts, and the completion below doesn't run until the dismissal
            // animation ends, so a later notification would dismiss a second time.
            removeStoreObserver()
            // Dismiss from the presenter so the delete confirmation, if it is
            // still on screen, goes away with the editor.
            let presenter = navController.presentingViewController ?? navController
            presenter.dismiss(animated: true) {
                completeWithResult(nil)
            }
        }
    }

    private static func removeStoreObserver() {
        storeObserver.map(NotificationCenter.default.removeObserver)
        storeObserver = nil
    }

    static func completeWithResult(_ value: Any?) {
        removeStoreObserver()
        pendingResult?(value)
        pendingResult = nil
        editorDelegate = nil
        closeHandler = nil
    }
}

private class EditorDelegate: NSObject, CNContactViewControllerDelegate, UIAdaptivePresentationControllerDelegate {
    func contactViewController(_ viewController: CNContactViewController, didCompleteWith contact: CNContact?) {
        viewController.dismiss(animated: true) {
            ShowEditorImpl.completeWithResult(contact?.identifier)
        }
    }

    /// Swiping the sheet down calls neither the method above nor the Done button.
    func presentationControllerDidDismiss(_: UIPresentationController) {
        ShowEditorImpl.completeWithResult(nil)
    }
}

private class EditorCloseHandler: NSObject {
    private weak var navController: UINavigationController?

    init(navController: UINavigationController) {
        self.navController = navController
    }

    @objc func handleClose() {
        navController?.dismiss(animated: true) {
            ShowEditorImpl.completeWithResult(nil)
        }
    }
}
