import Contacts
import FlutterMacOS

enum AddContactsImpl {
    static func handle(call: FlutterMethodCall, result: @escaping FlutterResult) {
        let groupId: String = call.arg("groupId")!
        let contactIds: [String] = call.argList("contactIds")!
        let store = CNContactStore()

        HandlerHelpers.handleResult(result) {
            let groupPredicate = CNGroup.predicateForGroups(withIdentifiers: [groupId])
            let groups = try store.groups(matching: groupPredicate)
            guard let group = groups.first else {
                throw HandlerHelpers.nsError("Group not found")
            }
            let saveRequest = CNSaveRequest()
            for card in try GroupUtils.memberCards(contactIds: contactIds, group: group, store: store) {
                saveRequest.addMember(card, to: group)
            }
            try store.execute(saveRequest)
            return nil
        }
    }
}
