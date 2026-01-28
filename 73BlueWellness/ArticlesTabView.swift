import SwiftUI

struct ArticlesTabView: View {
    @StateObject private var viewModel = ArticleViewModel()
    @State private var selectedArticle: Article?

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        NavigationView {
            ZStack {
                BWColor.background.ignoresSafeArea()

                ScrollView {
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(viewModel.articles) { article in
                            ArticleCard(article: article)
                                .onTapGesture {
                                    selectedArticle = article
                                }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Articles")
            .sheet(item: $selectedArticle) { article in
                ArticleDetailView(article: article)
            }
        }
    }
}

struct ArticleCard: View {
    let article: Article

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(article.associatedPhoto.imageName)
                .resizable()
                .scaledToFill()
                .frame(height: 110)
                .clipped()
                .cornerRadius(12)

            Text(article.category.uppercased())
                .font(.caption2.weight(.semibold))
                .foregroundColor(BWColor.accentSecondary)

            Text(article.title)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.primary)
                .lineLimit(2)

            Text("\(article.readTimeMinutes) min read")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(10)
        .background(Color.white)
        .cornerRadius(16)
        .withVolume(radius: 8, y: 4)
    }
}

struct ArticleDetailView: View {
    let article: Article
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Image(article.associatedPhoto.imageName)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .ignoresSafeArea(edges: [.top, .bottom])
                .blur(radius: 12)

            Color.black.opacity(0.35)
                .ignoresSafeArea(edges: [.top, .bottom])

            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Spacer().frame(height: 32)

                        Text(article.title)
                            .font(.title2.weight(.bold))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.leading)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        Text("\(article.readTimeMinutes) min read · \(formattedDate(article.publishDate))")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.85))
                            .frame(maxWidth: .infinity, alignment: .leading)

                        Text(article.content)
                            .font(.body)
                            .foregroundColor(.primary)
                            .padding()
                            .background(.ultraThinMaterial)
                            .cornerRadius(18)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        Spacer()
                            .frame(height: 40)
                    }
                    .padding(.horizontal, 20)
                }
                .scrollIndicators(.hidden)
            }
        }
        .safeAreaInset(edge: .top) {
            Color.clear.frame(height: 12)
        }
        .overlay(alignment: .topLeading) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.title)
                    .foregroundColor(.white)
                    .shadow(radius: 4)
                    .padding()
            }
        }
    }

    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
}

