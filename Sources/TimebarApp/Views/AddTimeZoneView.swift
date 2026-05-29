import SwiftUI
import TimebarCore

struct AddTimeZoneView: View {
    @ObservedObject var store: TimebarStore
    let onAdded: () -> Void
    @State private var query = ""

    private enum Metrics {
        static let maxResults = 6
        static let contentSpacing: CGFloat = 8
        static let gridItemMinimumWidth: CGFloat = 190
        static let gridItemSpacing: CGFloat = 8
        static let gridSpacing: CGFloat = 8
        static let resultLabelSpacing: CGFloat = 2
        static let resultPadding: CGFloat = 8
        static let resultCornerRadius: CGFloat = 8
    }

    private var results: [TimeZoneEntry] {
        TimeZoneCatalog.default.search(query)
            .filter { TimeZoneListRules.canAdd($0, to: store.preferences.entries) }
            .prefix(Metrics.maxResults)
            .map(\.self)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Metrics.contentSpacing) {
            TextField("Place or timezone", text: $query)
                .textFieldStyle(.roundedBorder)
                .onSubmit(addFirstResult)
            if query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Text("Search by city or IANA timezone, e.g. Tokyo or Asia/Tokyo.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else if results.isEmpty {
                Text("No addable matches")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                resultsGrid
            }
        }
    }

    private var resultsGrid: some View {
        let columns = [GridItem(.adaptive(minimum: Metrics.gridItemMinimumWidth), spacing: Metrics.gridItemSpacing)]
        return LazyVGrid(columns: columns, alignment: .leading, spacing: Metrics.gridSpacing) {
            ForEach(results) { entry in
                Button {
                    add(entry)
                } label: {
                    resultLabel(for: entry)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func resultLabel(for entry: TimeZoneEntry) -> some View {
        VStack(alignment: .leading, spacing: Metrics.resultLabelSpacing) {
            Text(entry.displayName)
                .font(.subheadline.weight(.semibold))
            Text(entry.subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(entry.timeZoneIdentifier)
                .font(.caption2.monospaced())
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Metrics.resultPadding)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: Metrics.resultCornerRadius))
    }

    private func add(_ entry: TimeZoneEntry) {
        store.addEntry(entry)
        query = ""
        onAdded()
    }

    private func addFirstResult() {
        guard let entry = results.first else { return }
        add(entry)
    }
}
