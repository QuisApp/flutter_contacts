import Contacts

enum LabeledValues {
    /// Entries for `items`, reusing the stored entry with the same dataId so its identifier, and its
    /// label when untouched, survive an update.
    static func merge<Item: Equatable, Value: NSCopying & NSSecureCoding>(
        _ items: [Item],
        stored: [CNLabeledValue<Value>],
        dataId: (Item) -> String?,
        read: (CNLabeledValue<Value>) -> Item?,
        write: (Item) -> (label: String, value: Value)
    ) -> [CNLabeledValue<Value>] {
        var storedById = Dictionary(stored.map { ($0.identifier, $0) }) { first, _ in first }
        return items.map { item in
            let (label, value) = write(item)
            guard let entry = dataId(item).flatMap({ storedById.removeValue(forKey: $0) }) else {
                return CNLabeledValue(label: label, value: value)
            }
            return read(entry) == item ? entry : entry.settingLabel(label, value: value)
        }
    }
}
