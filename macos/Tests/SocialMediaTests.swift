import Contacts
@testable import flutter_contacts
import XCTest

final class SocialMediaTests: XCTestCase {
    func testUpdateKeepsWhatTheModelCannotCarry() {
        let contact = CNMutableContact()
        contact.socialProfiles = [
            CNLabeledValue(label: CNLabelWork, value: CNSocialProfile(urlString: "https://x.com/ada", username: "ada", userIdentifier: "42", service: CNSocialProfileServiceTwitter)),
            CNLabeledValue(label: nil, value: CNSocialProfile(urlString: nil, username: "ada.fb", userIdentifier: nil, service: CNSocialProfileServiceFacebook)),
            CNLabeledValue(label: CNLabelHome, value: CNSocialProfile(urlString: nil, username: "ada", userIdentifier: nil, service: "Mastodon")),
        ]
        let stored = contact.socialProfiles
        var models = stored.map { SocialMedia.fromJson(SocialMedia(fromSocialProfile: $0).toJson()) }

        SocialMedia.apply(models, to: contact)
        XCTAssertEqual(contact.socialProfiles, stored)
        XCTAssertTrue(contact.instantMessageAddresses.isEmpty)

        models[2] = SocialMedia(username: "lovelace", label: models[2].label, metadata: models[2].metadata)
        SocialMedia.apply(models, to: contact)
        XCTAssertEqual(contact.socialProfiles[2].label, CNLabelHome)
        XCTAssertEqual(contact.socialProfiles[2].value.service, "Mastodon")
    }
}
