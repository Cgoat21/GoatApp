import SwiftUI

struct CategoriesView: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var appState: AppState
    
    var body: some View {
        ZStack {
            AppBackground()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                Text("Categories")
                    .font(.largeTitle)
                    .bold()
                    .foregroundColor(Theme.darkGreenHeading)
                    .padding(.top, 8)
                
                Text("Browse topics by category")
                    .font(.body)
                    .foregroundColor(Theme.darkGreenBody)
                
                NeumorphicButton("Science") {
                    print("Science tapped")
                    appState.setFeedFilter(topicID: "science", subtopicID: nil)
                    router.popToRoot()
                }
                
                NeumorphicButton("Technology") {
                    print("Technology tapped")
                    appState.setFeedFilter(topicID: "technology", subtopicID: nil)
                    router.popToRoot()
                }
                
                NeumorphicButton("Nature") {
                    print("Nature tapped")
                    appState.setFeedFilter(topicID: "nature", subtopicID: nil)
                    router.popToRoot()
                }
                
                NeumorphicButton("History") {
                    print("History tapped")
                    appState.setFeedFilter(topicID: "history", subtopicID: nil)
                    router.popToRoot()
                }
                }
                .padding(16)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}
