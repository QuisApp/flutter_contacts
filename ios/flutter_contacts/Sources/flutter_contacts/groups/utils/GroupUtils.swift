import Contacts

enum GroupUtils {
    /// The cards to add to or remove from `group`. Membership is stored on a card in the group's
    /// own container, and the store refuses a linked (unified) contact as a member.
    static func memberCards(contactIds: [String], group: CNGroup, store: CNContactStore) throws -> [CNMutableContact] {
        let keys: [CNKeyDescriptor] = [CNContactIdentifierKey as CNKeyDescriptor]
        let contacts = try store.unifiedContacts(matching: CNContact.predicateForContacts(withIdentifiers: contactIds), keysToFetch: keys)
        let ofGroup = CNContainer.predicateForContainerOfGroup(withIdentifier: group.identifier)
        guard !contacts.isEmpty, let container = try store.containers(matching: ofGroup).first else { return [] }
        let request = CNContactFetchRequest(keysToFetch: keys)
        request.predicate = CNContact.predicateForContactsInContainer(withIdentifier: container.identifier)
        request.unifyResults = false
        var cards: [CNContact] = []
        try store.enumerateContacts(with: request) { card, _ in cards.append(card) }
        return try contacts.flatMap { contact -> [CNMutableContact] in
            let own = cards.filter { $0.identifier == contact.identifier || contact.isUnifiedWithContact(withIdentifier: $0.identifier) }
            guard !own.isEmpty else {
                throw HandlerHelpers.nsError("Contact and group are in different accounts: \(contact.identifier)")
            }
            return own.map { $0.mutableCopy() as! CNMutableContact }
        }
    }
}
