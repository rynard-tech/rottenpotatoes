import SwiftUI

struct FilterSortBar: View {
    @Binding var filters: PoliticianFilters
    let availableStates: [String]

    var body: some View {
        VStack(spacing: 12) {
            Picker("Chamber", selection: $filters.chamber) {
                Text("All").tag(Chamber?.none)
                ForEach(Chamber.allCases, id: \.self) { chamber in
                    Text(chamber.rawValue.capitalized).tag(Chamber?.some(chamber))
                }
            }
            .pickerStyle(.segmented)

            HStack {
                Menu {
                    Button("All States") { filters.state = nil }
                    ForEach(availableStates, id: \.self) { state in
                        Button(state) { filters.state = state }
                    }
                } label: {
                    Label(filters.state ?? "All States", systemImage: "line.3.horizontal.decrease.circle")
                }
                .appPillLabelStyle()

                Spacer()

                Picker("Sort", selection: $filters.sort) {
                    ForEach(PoliticianSort.allCases, id: \.self) { sort in
                        Text(sort.rawValue.capitalized).tag(sort)
                    }
                }
                .pickerStyle(.menu)
                .appPillLabelStyle()
            }
            .font(.subheadline)
        }
        .padding(.vertical, 4)
    }
}
