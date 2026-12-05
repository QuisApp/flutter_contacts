import Contacts
@testable import flutter_contacts
import XCTest

final class PhotoTests: XCTestCase {
    func testUnchangedThumbnailKeepsTheFullSizeImage() {
        let contact = CNMutableContact()
        contact.imageData = Data([1, 2, 3])
        contact.setValue(Data([9]), forKey: "thumbnailImageData")

        Photo.apply(Photo(thumbnail: Data([9])), to: contact)
        XCTAssertEqual(contact.imageData, Data([1, 2, 3]))

        Photo.apply(Photo(thumbnail: Data([7])), to: contact)
        XCTAssertEqual(contact.imageData, Data([7]))
    }
}
