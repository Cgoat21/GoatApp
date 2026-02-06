import SwiftUI

struct ExploreTopicsView: View {
    @EnvironmentObject private var router: Router
    @State private var searchText: String = ""
    
    var body: some View {
        ZStack {
            AppBackground()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                Text("Explore Topics")
                    .font(.largeTitle)
                    .bold()
                    .foregroundColor(Theme.darkGreenHeading)
                    .padding(.top, 8)
                
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(Theme.darkGreenIcon)
                        .font(.system(size: 16))
                    
                    TextField("Search topics...", text: $searchText)
                        .font(.system(size: 16))
                        .foregroundColor(Theme.buttonTextDark)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Theme.whiteButtonBackground)
                )
                
                NeumorphicButton("Unlock All Topics", icon: "crown.fill") {
                    print("Premium tapped")
                    router.push(.premium)
                }
                
                NeumorphicButton("Favorites", icon: "heart.fill") {
                    print("Favorites tapped")
                    router.push(.likedFacts)
                }
                
                NeumorphicButton("Collections", icon: "folder.fill") {
                    print("Collections tapped")
                    router.push(.collections)
                }
                }
                .padding(16)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}
