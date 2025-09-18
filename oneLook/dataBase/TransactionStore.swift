//
//  TransactionStore.swift
//  oneLook
//
//  Created by pan suyingao on 2025/09/18.
//

import Foundation
import Combine
class TransactionStore: ObservableObject {
    @Published var transactions: [Transaction] = [] {
        didSet { save() }
    }
    private let saveKey = "transactions"
    init() { load() }
    func add(_ transaction: Transaction) {
        transactions.insert(transaction, at: 0)
    }
    func save() {
        if let encoded = try? JSONEncoder().encode(transactions) {
            UserDefaults.standard.set(encoded, forKey: saveKey)
        }
    }
    func load() {
        if let data = UserDefaults.standard.data(forKey: saveKey),
           let decoded = try? JSONDecoder().decode([Transaction].self, from: data) {
            transactions = decoded
        }
    }
}
