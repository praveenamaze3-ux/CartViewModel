//
//  CartViewModelApp.swift
//  CartViewModel
//
//  Created by Praveen V on 21/06/26.
//

import SwiftUI

@main
struct CartViewModelApp: App {
    @StateObject private var cart = CartViewModel()
    var body: some Scene {
        WindowGroup {
            ProductListView()
                .environmentObject(cart)
        }
    }
}
