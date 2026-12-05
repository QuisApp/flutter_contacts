import Contacts
@testable import flutter_contacts
import XCTest

final class LabeledValuesTests: XCTestCase {
    func testUpdateKeepsStoredEntries() {
        let contact = CNMutableContact()
        contact.phoneNumbers = [
            CNLabeledValue(label: nil, value: CNPhoneNumber(stringValue: "555-0100")),
            CNLabeledValue(label: CNLabelWork, value: CNPhoneNumber(stringValue: "555-0101")),
        ]
        let stored = contact.phoneNumbers
        var phones = stored.map(Phone.init(fromPhone:))

        Phone.apply(phones, to: contact)
        XCTAssertEqual(contact.phoneNumbers, stored)

        phones[1] = Phone(number: "555-0199", label: phones[1].label, metadata: phones[1].metadata)
        Phone.apply(phones, to: contact)
        XCTAssertEqual(contact.phoneNumbers.map(\.identifier), stored.map(\.identifier))
        XCTAssertEqual(contact.phoneNumbers[1].value.stringValue, "555-0199")
    }

    func testTextOnlyAddressIsStoredAsTheStreet() {
        let contact = CNMutableContact()
        Address.apply([Address(formatted: "1 Main St")], to: contact)
        XCTAssertEqual(contact.postalAddresses.first?.value.street, "1 Main St")
    }
}
