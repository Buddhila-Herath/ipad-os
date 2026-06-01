//
//  ContentView.swift
//  kidsapp
//
//  Created by Supun Liyanage on 3/20/26.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @State private var selectedChild: Child?
    @State private var selectedTab: Int = 0

    var body: some View {
        NavigationSplitView {
            MyChildrenSidebar(selectedChild: $selectedChild)
                .navigationTitle("My Children")
        } content: {
            if let child = selectedChild {
                VStack {
                    Picker("View", selection: $selectedTab) {
                        Text("Daily Diary").tag(0)
                        Text("Milestones").tag(1)
                        Text("Analytics").tag(2)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)

                    switch selectedTab {
                    case 0:
                        ChildDiaryView(child: child)
                    case 1:
                        MilestoneListView(child: child)
                    case 2:
                        AnalyticsDashboardView(child: child)
                    default:
                        EmptyView()
                    }
                }
            } else {
                ContentUnavailableView(
                    "Select a Child",
                    systemImage: "person.circle",
                    description: Text("Choose a child from the sidebar")
                )
            }
        } detail: {
            if let child = selectedChild {
                QuickActionsView(child: child)
            } else {
                VStack {
                    Spacer()
                    Text("Quick Actions")
                        .foregroundColor(.secondary)
                    Spacer()
                }
            }
        }
        .navigationSplitViewStyle(.balanced)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Child.self, inMemory: true)
}
