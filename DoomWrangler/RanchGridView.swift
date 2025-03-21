import SwiftUI

struct RanchGridView: View {
    let items: [RanchItem]
    let onItemSelected: (RanchItem) -> Void
    
    // Grid layout configuration
    private let columns = [
        GridItem(.adaptive(minimum: 80, maximum: 100), spacing: 10)
    ]
    
    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 15) {
                ForEach(items) { item in
                    RanchItemView(item: item)
                        .onTapGesture {
                            onItemSelected(item)
                        }
                }
            }
            .padding()
        }
        .background(
            WesternBackgroundGenerator(width: 400, height: 600, extraItems: false)
                .opacity(0.3)
        )
    }
}

// Preview
struct RanchGridView_Previews: PreviewProvider {
    static var previews: some View {
        RanchGridView(
            items: [
                RanchItem(id: UUID(), name: "Bessie", type: .cow),
                RanchItem(id: UUID(), name: "Thunder", type: .horse),
                RanchItem(id: UUID(), name: "Clucky", type: .chicken),
                RanchItem(id: UUID(), name: "Porky", type: .pig),
                RanchItem(id: UUID(), name: "Woolly", type: .sheep),
                RanchItem(id: UUID(), name: "Big Red", type: .barn)
            ],
            onItemSelected: { _ in }
        )
    }
} 