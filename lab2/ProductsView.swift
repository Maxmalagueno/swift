import SwiftUI

struct ProductsView: View {
    @EnvironmentObject var appState: AppState
    
    @State private var orangeProducts: [Product] = []
    @State private var greenProducts: [Product] = []
    @State private var searchText: String = ""
    @State private var isAscending: Bool = StorageManager.shared.isSortedAscending
    
    @State private var isLoading: Bool = true
    @State private var errorMessage: String?
    
    private var filteredOrangeProducts: [Product] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if query.isEmpty { return orangeProducts }
        return orangeProducts.filter { $0.title.localizedCaseInsensitiveContains(query) }
    }
    
    private var sortedGreenProducts: [Product] {
        greenProducts.sorted {
            if isAscending {
                return $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending
            } else {
                return $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedDescending
            }
        }
    }
    
    var body: some View {
        NavigationStack {
            Group {
                if isLoading {
                    VStack(spacing: 12) {
                        ProgressView()
                            .scaleEffect(1.3)
                        Text("Загрузка...")
                            .foregroundColor(.secondary)
                    }
                } else if let errorMessage {
                    VStack(spacing: 16) {
                        Text(errorMessage)
                            .foregroundColor(.red)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                        
                        Button("Загрузить еще раз") {
                            Task { await loadData() }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                } else {
                    ScrollView(.vertical) {
                        VStack(alignment: .leading, spacing: 16) {
                            // Оранжевая секция с горизонтальным скроллом (1-й запрос)
                            ScrollView(.horizontal, showsIndicators: false) {
                                LazyHStack(spacing: 12) {
                                    ForEach(filteredOrangeProducts) { product in
                                        ProductCard(product: product, isOrange: true)
                                            .frame(width: 160, height: 120)
                                    }
                                }
                                .padding(.horizontal, 16)
                            }
                            
                            // Зелёная секция с вертикальным списком (2-й запрос)
                            LazyVStack(spacing: 12) {
                                ForEach(sortedGreenProducts) { product in
                                    ProductCard(product: product, isOrange: false)
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                        .padding(.vertical, 12)
                    }
                    .searchable(text: $searchText, prompt: "Поиск")
                }
            }
            .toolbar {
                // Слева: при загрузке/ошибке -> Выход со сбросом; когда загружено -> Переход в профиль
                ToolbarItem(placement: .topBarLeading) {
                    if isLoading || errorMessage != nil {
                        Button {
                            appState.resetRegistration()
                        } label: {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                        }
                    } else {
                        NavigationLink {
                            ProfileView()
                        } label: {
                            Image(systemName: "person.crop.circle")
                        }
                    }
                }
                
                // Справа: кнопка сортировки (только когда данные загружены)
                ToolbarItem(placement: .topBarTrailing) {
                    if !isLoading && errorMessage == nil {
                        Button {
                            isAscending.toggle()
                            StorageManager.shared.isSortedAscending = isAscending
                        } label: {
                            Image(systemName: isAscending ? "arrow.up" : "arrow.down")
                        }
                    }
                }
            }
            .task {
                if orangeProducts.isEmpty && greenProducts.isEmpty {
                    await loadData()
                }
            }
        }
    }
    
    private func loadData() async {
        isLoading = true
        errorMessage = nil
        
        do {
            async let firstRequest: [Product] = fetchProducts(from: "https://fakestoreapi.com")
            async let secondRequest: [Product] = fetchProducts(from: "https://fakestoreapi.com")
            
            let (firstResult, secondResult) = try await (firstRequest, secondRequest)
            self.orangeProducts = firstResult
            self.greenProducts = secondResult
            self.isLoading = false
        } catch {
            self.errorMessage = "Ошибка загрузки: \(error.localizedDescription)"
            self.isLoading = false
        }
    }
    
    private func fetchProducts(from urlString: String) async throws -> [Product] {
        guard let url = URL(string: urlString) else { throw URLError(.badURL) }
        let (data, _) = try await URLSession.shared.data(from: url)
        return try JSONDecoder().decode([Product].self, from: data)
    }
}

struct ProductCard: View {
    let product: Product
    let isOrange: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(product.title)
                .font(.subheadline.weight(.semibold))
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Spacer(minLength: 0)
            
            Text(String(format: "$%.2f", product.price))
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(12)
        .background((isOrange ? Color.orange : Color.green).opacity(0.15))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(isOrange ? Color.orange : Color.green, lineWidth: 1.5)
        )
        .cornerRadius(10)
    }
}
