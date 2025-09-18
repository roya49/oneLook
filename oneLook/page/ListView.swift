//
//  ListView.swift
//  oneLook
//
//  Created by pan suyingao on 2025/09/18.
//

import SwiftUI
struct ListView: View {
    @ObservedObject var store: TransactionStore
    @State private var sortOption: SortOption = .dateDescending
    @State private var editTransaction: Transaction? = nil
    @State private var showEditSheet = false
    enum SortOption: String, CaseIterable, Identifiable {
        case dateDescending = "日付（新→旧）"
        case dateAscending = "日付（旧→新）"
        case amountDescending = "金額（高→低）"
        case amountAscending = "金額（低→高）"
        var id: String { rawValue }
    }
    var sortedTransactions: [Transaction] {
        switch sortOption {
        case .dateDescending:
            return store.transactions.sorted { $0.date > $1.date }
        case .dateAscending:
            return store.transactions.sorted { $0.date < $1.date }
        case .amountDescending:
            return store.transactions.sorted { $0.amount > $1.amount }
        case .amountAscending:
            return store.transactions.sorted { $0.amount < $1.amount }
        }
    }
    var body: some View {
        NavigationView {
            List {
                ForEach(sortedTransactions) { transaction in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(transaction.type)
                                .font(.headline)
                                .foregroundColor(transaction.type == "収入" ? .green : .red)
                            Spacer()
                            Text("¥\(Int(transaction.amount))")
                                .bold()
                        }
                        Text(transaction.category)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Text(transaction.date.formatted(date: .abbreviated, time: .omitted))
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        editTransaction = transaction
                        showEditSheet = true
                    }
                }
                .onDelete(perform: deleteTransaction)
            }
            .navigationTitle("記録一覧")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        ForEach(SortOption.allCases) { option in
                            Button(option.rawValue) {
                                sortOption = option
                            }
                        }
                    } label: {
                        Label("並び替え", systemImage: "arrow.up.arrow.down")
                    }
                }
            }
            .sheet(item: $editTransaction) { transaction in
                EditView(transaction: transaction, store: store)
            }
        }
    }
    func deleteTransaction(at offsets: IndexSet) {
        store.transactions.remove(atOffsets: offsets)
    }
}
