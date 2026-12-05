import Contacts
import Foundation

struct Event: Equatable, Hashable {
    let year: Int?
    let month: Int
    let day: Int
    let label: Label<EventLabel>
    let metadata: PropertyMetadata?

    init(year: Int? = nil, month: Int, day: Int, label: Label<EventLabel>? = nil, metadata: PropertyMetadata? = nil) {
        self.year = year
        self.month = month
        self.day = day
        self.label = label ?? Label(label: .other)
        self.metadata = metadata
    }

    init?(fromDate date: CNLabeledValue<NSDateComponents>) {
        let dateComponents = date.value as DateComponents
        guard let month = dateComponents.month, let day = dateComponents.day else { return nil }
        self.init(
            year: dateComponents.year,
            month: month,
            day: day,
            label: EventLabel.fromCN(date.label),
            metadata: PropertyMetadata(dataId: date.identifier)
        )
    }

    func toJson() -> Json {
        var json: Json = ["month": month, "day": day, "label": label.toJson()]
        json.set("year", year)
        json.setJson("metadata", metadata) { $0.toJson() }
        return json
    }

    static func fromJson(_ json: Json) -> Event {
        Event(
            year: json["year"] as? Int,
            month: json["month"] as! Int,
            day: json["day"] as! Int,
            label: Label.fromJson(json["label"] as! Json, fromName: { EventLabel(rawValue: $0)! }),
            metadata: json.json("metadata", PropertyMetadata.fromJson)
        )
    }

    static func apply(_ events: [Event], to cnContact: CNMutableContact) {
        var dates: [Event] = []
        var birthday: DateComponents? = nil

        for event in events {
            if event.label.label == EventLabel.birthday {
                birthday = event.dateComponents as DateComponents
            } else {
                dates.append(event)
            }
        }

        cnContact.birthday = birthday
        cnContact.dates = LabeledValues.merge(
            dates, stored: cnContact.dates, dataId: { $0.metadata?.dataId }, read: Event.init(fromDate:)
        ) { event in
            let label = event.label.label.toCNLabel(customLabel: event.label.customLabel)
            return (label, event.dateComponents)
        }
    }

    private var dateComponents: NSDateComponents {
        let dateComponents = NSDateComponents()
        dateComponents.calendar = Calendar(identifier: .gregorian)
        if let year { dateComponents.year = year }
        dateComponents.month = month
        dateComponents.day = day
        return dateComponents
    }
}
