import SwiftUI
import SwiftData

struct MyChildrenSidebar: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Child.name) private var children: [Child]
    @State private var viewModel: ChildViewModel?
    @Binding var selectedChild: Child?
    @State private var searchText = ""

    var body: some View {
        List(filteredChildren, selection: $selectedChild) { child in
            ChildRow(child: child, hasAlert: viewModel?.hasMissingEntry(for: child) ?? false)
                .tag(child)
        }
        .searchable(text: $searchText)
        .overlay {
            if filteredChildren.isEmpty {
                ContentUnavailableView("No Children", systemImage: "person.slash", description: Text("No children assigned"))
            }
        }
        .onAppear {
            if viewModel == nil {
                viewModel = ChildViewModel(modelContext: modelContext)
            }
            viewModel?.searchText = searchText
        }
        .onChange(of: searchText) { _, newValue in
            viewModel?.searchText = newValue
        }
    }

    private var filteredChildren: [Child] {
        viewModel?.filteredChildren(children) ?? children
    }
}
