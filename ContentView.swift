//
//  ContentView.swift
//  CartViewModel
//
//  Created by Praveen V on 21/06/26.
//

import SwiftUI
import Observation
import Combine

struct Product: Identifiable {
    let id = UUID()
    let name: String
    let price: Double
}

class CartViewModel: ObservableObject {
    
    @Published var items: [Product] = []

    var total: Double {
        items.reduce(0) { $0 + $1.price }
    }

    var itemCount: Int {
        items.count
    }

    func add(_ product: Product) {
        items.append(product)
    }

    func remove(_ product: Product) {
        items.removeAll { $0.id == product.id }
    }

    func clear() {
        items.removeAll()
    }
}

// MARK: - Modern approach using the @Observable macro

@Observable
class CartViewModelModern {
    var items: [Product] = []   // no @Published needed — tracked automatically

    var total: Double {
        items.reduce(0) { $0 + $1.price }
    }

    func add(_ product: Product) {
        items.append(product)
    }

    func remove(_ product: Product) {
        items.removeAll { $0.id == product.id }
    }
}

struct ProductListView: View {
    // @StateObject = THIS view OWNS the instance; survives view re-creation
    @EnvironmentObject var cart: CartViewModel

    let products = [
        Product(name: "Coffee Beans", price: 12.99),
        Product(name: "Mug", price: 8.50),
        Product(name: "Filter Papers", price: 4.25)
    ]

    var body: some View {
        NavigationStack {
            List {
                ForEach(products) { product in
                    HStack {
                        Text(product.name)
                        Spacer()
                        Text("$\(product.price, specifier: "%.2f")")
                            .foregroundStyle(.secondary)
                        Button("Add") {
                            cart.add(product)
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
            }
            .navigationTitle("Shop")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        CartView()
                    } label: {
                        Label("Cart (\(cart.itemCount))", systemImage: "cart")
                    }
                }
            }
        }
    }
}

struct CartView: View {
    // @ObservedObject = this view does NOT own it, just observes
    // It's passed in or pulled from environment — doesn't survive if THIS view recreates the object
    @EnvironmentObject var cart: CartViewModel

    var body: some View {
        VStack {
            if cart.items.isEmpty {
                ContentUnavailableView("Cart is empty", systemImage: "cart")
            } else {
                List {
                    ForEach(cart.items) { item in
                        HStack {
                            Text(item.name)
                            Spacer()
                            Text("$\(item.price, specifier: "%.2f")")
                        }
                    }
                    .onDelete { indexSet in
                        indexSet.forEach { cart.remove(cart.items[$0]) }
                    }
                }

                HStack {
                    Text("Total")
                        .font(.headline)
                    Spacer()
                    Text("$\(cart.total, specifier: "%.2f")")
                        .font(.headline)
                }
                .padding()

                Button("Clear Cart", role: .destructive) {
                    cart.clear()
                }
                .padding(.bottom)
            }
        }
        .navigationTitle("Your Cart")
    }
}

// Demonstrates passing a reference explicitly rather than through environment
struct CartBadgeView: View {
    @ObservedObject var cart: CartViewModel  // passed in, not owned here

    var body: some View {
        Text("\(cart.itemCount) items — $\(cart.total, specifier: "%.2f")")
            .font(.caption)
            .padding(6)
            .background(.thinMaterial, in: Capsule())
    }
}

#Preview {
    ProductListView()
}
