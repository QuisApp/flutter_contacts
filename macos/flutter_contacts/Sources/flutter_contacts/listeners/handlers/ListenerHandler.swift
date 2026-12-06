import Contacts
import FlutterMacOS

class ListenerHandler: NSObject, FlutterStreamHandler {
    private let isDetailed: Bool
    private var state: ListenerState?

    init(isDetailed: Bool) {
        self.isDetailed = isDetailed
    }

    func onListen(withArguments _: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        // A detailed listener reads the store, which without access would raise the prompt and block.
        if isDetailed, !Permissions.hasReadPermission() {
            return FlutterError(code: "permission_denied", message: "Contacts permission is required", details: nil)
        }
        state?.reset()
        let newState = ListenerState(isDetailed: isDetailed, eventSink: events)
        newState.registerObserver()
        state = newState
        return nil
    }

    func onCancel(withArguments _: Any?) -> FlutterError? {
        state?.reset()
        state = nil
        return nil
    }
}
