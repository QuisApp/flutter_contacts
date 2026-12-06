import Cocoa
import FlutterMacOS

public class FlutterContactsPlugin: NSObject, FlutterPlugin {
    // Not lazy: calls arrive on several queues at once, and a lazy var isn't thread-safe.
    private let handlers: [String: HandlerProtocol] = [
        "crud": CrudHandler(),
        "accounts": AccountsHandler(),
        "groups": GroupsHandler(),
        "permissions": PermissionsHandler(),
        "profile": ProfileHandler(),
    ]

    /// Writes run one at a time: each fetches, changes and saves, and the store rejects one of two
    /// overlapping writes to the same contact. Reads stay concurrent.
    private static let writeMethods: Set<String> = [
        "crud.create", "crud.createAll", "crud.update", "crud.updateAll", "crud.delete", "crud.deleteAll",
        "groups.create", "groups.update", "groups.delete", "groups.addContacts", "groups.removeContacts",
    ]
    private let writeQueue = DispatchQueue(label: "co.quis.flutter_contacts.writes", qos: .userInitiated)

    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "flutter_contacts", binaryMessenger: registrar.messenger)
        registrar.addMethodCallDelegate(FlutterContactsPlugin(), channel: channel)
        ListenerPlugin.register(with: registrar)
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        let queue = Self.writeMethods.contains(call.method) ? writeQueue : DispatchQueue.global(qos: .userInitiated)
        queue.async {
            let parts = call.method.split(separator: ".", maxSplits: 1)
            guard parts.count == 2,
                  let handler = self.handlers[String(parts[0])]
            else { return result(FlutterMethodNotImplemented) }
            handler.handle(
                FlutterMethodCall(methodName: String(parts[1]), arguments: call.arguments),
                result: result
            )
        }
    }
}

protocol HandlerProtocol {
    func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult)
}

typealias MethodHandler = (FlutterMethodCall, @escaping FlutterResult) -> Void

class MethodRouter: HandlerProtocol {
    private let handlers: [String: MethodHandler]

    init(_ handlers: [String: MethodHandler]) {
        self.handlers = handlers
    }

    func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        handlers[call.method]?(call, result) ?? result(FlutterMethodNotImplemented)
    }
}
