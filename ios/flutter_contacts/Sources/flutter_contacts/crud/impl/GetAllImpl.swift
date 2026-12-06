import Contacts
import Flutter

enum GetAllImpl {
    static func handle(call: FlutterMethodCall, result: @escaping FlutterResult) {
        let properties = Set(call.argList("properties") as [String]? ?? [])
        let enableIosNotes = call.arg("enableIosNotes", default: false)
        let filter: Json? = call.arg("filter")
        let accountJson: Json? = call.arg("account")
        let account = accountJson.map(Account.fromJson)
        let limit: Int? = call.arg("limit")
        let store = ContactStoreProvider.shared
        let containerId = AccountUtils.findContainer(account: account, store: store)?.identifier
        // Contacts refuses an identifier predicate with no identifiers; the answer is simply none.
        if let ids = filter?["id"] as? [String], ids.isEmpty { return result([Json]()) }
        // The loop below only checks the limit after appending a contact.
        if let limit = limit, limit <= 0 { return result([Json]()) }
        let predicate = PredicateBuilder.build(filter: filter, containerId: containerId)
        let keys = KeysBuilder.build(properties: properties, enableIosNotes: enableIosNotes)

        DispatchQueue.global(qos: .userInitiated).async {
            HandlerHelpers.handleResult(result) {
                let request = CNContactFetchRequest(keysToFetch: keys)
                request.predicate = predicate
                request.sortOrder = .givenName
                let options = ContactConverter.makeOptions(properties: properties, enableIosNotes: enableIosNotes)
                var contacts: [Json] = []
                if let limit = limit { contacts.reserveCapacity(min(limit, 1024)) }
                try store.enumerateContacts(with: request) { contact, stop in
                    autoreleasepool {
                        contacts.append(ContactConverter.toJson(contact, options: options))
                    }
                    if let limit = limit, contacts.count >= limit {
                        stop.pointee = true
                    }
                }
                return contacts
            }
        }
    }
}
