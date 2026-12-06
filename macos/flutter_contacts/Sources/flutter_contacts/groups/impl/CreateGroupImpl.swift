import Contacts
import FlutterMacOS

enum CreateGroupImpl {
    static func handle(call: FlutterMethodCall, result: @escaping FlutterResult) {
        let name: String = call.arg("name")!
        let accountJson: Json? = call.arg("account")
        let account = accountJson.map(Account.fromJson)
        let store = CNContactStore()

        HandlerHelpers.handleResult(result) {
            let container = try account.flatMap { AccountUtils.findContainer(account: $0, store: store) }
                ?? AccountUtils.getDefaultContainer(store: store)
            let saveRequest = CNSaveRequest()
            let mutableGroup = CNMutableGroup()
            mutableGroup.name = name
            saveRequest.add(mutableGroup, toContainerWithIdentifier: container?.identifier)
            try store.execute(saveRequest)
            // The saved group carries its new identifier; a lookup by name could find an older group.
            let createdGroup = Group(
                id: mutableGroup.identifier,
                name: mutableGroup.name,
                account: container.map(Account.fromContainer),
                contactCount: 0
            )
            return createdGroup.toJson()
        }
    }
}
