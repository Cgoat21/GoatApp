import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

// MARK: - Model
struct FeedItem: Identifiable, Equatable {
    let id: UUID
    let text: String
    let category: String
    let author: String?
    var isLiked: Bool

    init(id: UUID = UUID(), text: String, category: String, author: String? = nil, isLiked: Bool = false) {
        self.id = id
        self.text = text
        self.category = category
        self.author = author
        self.isLiked = isLiked
    }
}

// MARK: - Sample Data
private enum SampleFeedData {
    static let items: [FeedItem] = [
        .init(text: "The only limit to our realization of tomorrow is our doubts of today.", category: "Quote", author: "Franklin D. Roosevelt"),
        .init(text: "Honey never spoils. Archaeologists have found pots of honey in ancient Egyptian tombs that are over 3,000 years old and still perfectly edible.", category: "Fun Fact"),
        .init(text: "Bananas are berries, but strawberries aren't.", category: "Science"),
        .init(text: "A day on Venus is longer than a year on Venus.", category: "Space"),
        .init(text: "You miss 100% of the shots you don't take.", category: "Quote", author: "Wayne Gretzky"),
        .init(text: "Octopuses have three hearts and blue blood.", category: "Science"),
        .init(text: "The Eiffel Tower can be 15 cm taller during hot days due to thermal expansion.", category: "Science"),
        .init(text: "A group of flamingos is called a flamboyance.", category: "Fun Fact"),
        .init(text: "Reading for six minutes a day can reduce stress by up to 68%.", category: "Health"),
        .init(text: "Sharks existed before trees.", category: "Nature"),
        .init(text: "The first oranges weren’t orange—they were green.", category: "Food"),
        .init(text: "The dot over the letter ‘i’ is called a tittle.", category: "Language"),
        .init(text: "Success is not final, failure is not fatal: It is the courage to continue that counts.", category: "Quote", author: "Winston Churchill"),
        .init(text: "There are more stars in the universe than grains of sand on Earth.", category: "Space"),
        .init(text: "Hot water freezes faster than cold water—this is known as the Mpemba effect.", category: "Science")
    ]
}

// MARK: - Navigation Routes
private enum Route: Hashable {
    case general
    case create
    case account
    case premium
}

// MARK: - HomeFeedView
struct HomeFeedView: View {
    @State private var items: [FeedItem] = SampleFeedData.items
    @State private var currentIndex: Int = 0
    @State private var path: [Route] = []

    private var currentItem: FeedItem { items[currentIndex] }

    var body: some View {
        NavigationStack(path: $path) {
            GeometryReader { geo in
                ZStack {
                    wallpaperBackground()
                        .ignoresSafeArea()

                    // Centered quote/fact content, slightly above true center
                    contentView(for: currentItem)
                        .id(currentItem.id)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                        .animation(.easeInOut(duration: 0.25), value: currentIndex)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                        .offset(y: -geo.size.height * 0.05) // 45–50% from top

                    // Top-right crown button
                    topRightCrownButton
                        .padding(.top, geo.safeAreaInsets.top + 8)
                        .padding(.trailing, 16)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)

                    // Bottom-left General pill with NEW badge
                    bottomLeftGeneral
                        .padding(.leading, 16)
                        .padding(.bottom, max(24, geo.safeAreaInsets.bottom + 24))
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)

                    // Bottom-right Create + Account with NEW badges
                    bottomRightActions
                        .padding(.trailing, 16)
                        .padding(.bottom, max(24, geo.safeAreaInsets.bottom + 24))
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)

                    // Bottom-center Share + Like row
                    bottomCenterRow
                        .padding(.bottom, geo.safeAreaInsets.bottom + 110)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)

                    // Mid-right handle pill
                    midRightHandle
                        .padding(.trailing, 6)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .trailing)
                }
                .contentShape(Rectangle())
                .gesture(dragGesture)
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .general:
                    GeneralHubView()
                case .create:
                    CreateQuoteFactView()
                case .account:
                    AccountView()
                case .premium:
                    PremiumView()
                }
            }
        }
    }

    // MARK: - Subviews
    private func contentView(for item: FeedItem) -> some View {
        VStack(spacing: 12) {
            Text(item.text)
                .font(.system(size: 30, weight: .semibold, design: .serif))
                .multilineTextAlignment(.center)
                .foregroundColor(.black.opacity(0.75))
                .lineSpacing(6)
                .padding(.horizontal, 28)

            if let author = item.author, !author.isEmpty {
                Text("— \(author)")
                    .font(.system(size: 16, weight: .regular, design: .serif))
                    .foregroundColor(.black.opacity(0.55))
                    .padding(.top, 2)
            }
        }
    }

    private var topRightCrownButton: some View {
        RoundedSquareButton(systemName: "crown") {
            path.append(.premium)
        }
        .accessibilityLabel("Premium / Featured")
    }

    private var bottomLeftGeneral: some View {
        ZStack(alignment: .topTrailing) {
            Button {
                path.append(.general)
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "square.grid.2x2")
                    Text("General")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                }
                .padding(.vertical, 10)
                .padding(.horizontal, 14)
                .background(.ultraThinMaterial, in: Capsule())
            }
            .buttonStyle(.plain)

            NewBadge()
                .offset(y: -14)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("General. New")
    }

    private var bottomRightActions: some View {
        HStack(spacing: 12) {
            ZStack(alignment: .topTrailing) {
                RoundedSquareButton(systemName: "wand.and.stars") {
                    path.append(.create)
                }
                NewBadge()
                    .offset(y: -14)
            }
            ZStack(alignment: .topTrailing) {
                RoundedSquareButton(systemName: "person") {
                    path.append(.account)
                }
                NewBadge()
                    .offset(y: -14)
            }
        }
        .accessibilityElement(children: .contain)
    }

    private var bottomCenterRow: some View {
        HStack(spacing: 40) {
            ShareLink(item: shareText) {
                IconCircle(systemName: "square.and.arrow.up")
            }
            .accessibilityLabel("Share")

            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    items[currentIndex].isLiked.toggle()
                }
            } label: {
                IconCircle(systemName: items[currentIndex].isLiked ? "heart.fill" : "heart")
                    .foregroundStyle(items[currentIndex].isLiked ? .red : .primary)
            }
            .accessibilityLabel(items[currentIndex].isLiked ? "Unlike" : "Like")
        }
    }

    private var midRightHandle: some View {
        Button(action: { /* no-op MVP */ }) {
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .frame(width: 36, height: 60)
                Image(systemName: "chevron.left")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.secondary)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Open side panel")
    }

    // MARK: - Background
    private func wallpaperBackground() -> some View {
        Group {
            if wallpaperImageAvailable() {
                Image("homeWallpaper")
                    .resizable()
                    .scaledToFill()
                    .overlay(
                        LinearGradient(
                            colors: [
                                Color.black.opacity(0.0),
                                Color.black.opacity(0.15)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            } else {
                LinearGradient(
                    colors: [
                        Color(red: 0.88, green: 0.93, blue: 0.98), // soft blue/gray top
                        Color(red: 1.00, green: 0.92, blue: 0.84)  // warm beige/orange bottom
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        }
    }

    private func wallpaperImageAvailable() -> Bool {
        #if canImport(UIKit)
        return UIImage(named: "homeWallpaper") != nil
        #elseif canImport(AppKit)
        return NSImage(named: "homeWallpaper") != nil
        #else
        return false
        #endif
    }

    // MARK: - Share text
    private var shareText: String {
        if let author = currentItem.author, !author.isEmpty {
            return "\"\(currentItem.text)\" — \(author)"
        } else {
            return currentItem.text
        }
    }

    // MARK: - Gesture
    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 20)
            .onEnded { value in
                if value.translation.height < -60 { // swipe up
                    nextItem()
                }
            }
    }

    private func nextItem() {
        guard !items.isEmpty else { return }
        withAnimation(.easeInOut(duration: 0.25)) {
            currentIndex = (currentIndex + 1) % items.count
        }
    }
}

// MARK: - Reusable UI Bits
private struct RoundedSquareButton: View {
    let systemName: String
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.primary)
                .frame(width: 52, height: 52)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
        .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 3)
    }
}

private struct IconCircle: View {
    let systemName: String

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: 20, weight: .semibold))
            .frame(width: 52, height: 52)
            .background(.ultraThinMaterial, in: Circle())
    }
}

private struct NewBadge: View {
    var body: some View {
        Text("NEW")
            .font(.system(size: 11, weight: .bold, design: .rounded))
            .foregroundColor(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                Capsule()
                    .fill(Color.pink)
            )
            .shadow(color: .black.opacity(0.12), radius: 4, x: 0, y: 2)
    }
}

// MARK: - Placeholder Destinations
struct GeneralHubView: View {
    var body: some View {
        VStack(spacing: 12) {
            Text("General Hub")
                .font(.title2.bold())
            Text("Browse categories and create content here.")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }
}

struct CreateQuoteFactView: View {
    @State private var text: String = ""
    @State private var category: String = "Quote"
    @State private var author: String = ""

    var body: some View {
        Form {
            Section("Content") {
                TextField("Text", text: $text, axis: .vertical)
                TextField("Category", text: $category)
                TextField("Author (optional)", text: $author)
            }
            Section {
                Button("Submit") {}
                Button("Cancel", role: .cancel) {}
            }
        }
        .navigationTitle("Create")
    }
}

struct AccountView: View {
    var body: some View {
        VStack(spacing: 12) {
            Text("Account")
                .font(.title.bold())
            Text("Basic account info and activity.")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }
}

struct PremiumView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "crown.fill")
                .font(.largeTitle)
                .foregroundStyle(.yellow)
            Text("Premium / Featured")
                .font(.title2.bold())
            Text("This is a placeholder for premium content.")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }
}

#Preview {
    HomeFeedView()
}

