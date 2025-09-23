//
//  ListView.swift
//  oneLook
//
//  Created by pan suyingao on 2025/09/18.
//

import SwiftUI
struct ListView: View {
    @ObservedObject var store: TransactionStore
    @State private var selectedMonth: Date = Date()
    @State private var sortOption: SortOption = .dateDescending
    @State private var editTransaction: Transaction? = nil
    enum SortOption: String, CaseIterable, Identifiable {
        case dateDescending = "日付（新→旧）"
        case dateAscending = "日付（旧→新）"
        case amountDescending = "金額（高→低）"
        case amountAscending = "金額（低→高）"
        var id: String { rawValue }
    }
    var body: some View {
        NavigationView {
            VStack {
                // 月度選択 DatePicker
                DatePicker("", selection: $selectedMonth, displayedComponents: [.date])
                    .datePickerStyle(.compact)
                    .labelsHidden()
                    .padding(.horizontal)
                // 並び替えメニュー
                HStack {
                    Menu {
                        ForEach(SortOption.allCases) { option in
                            Button(option.rawValue) {
                                sortOption = option
                            }
                        }
                    } label: {
                        Label("並び替え", systemImage: "arrow.up.arrow.down")
                            .padding(.horizontal)
                    }
                    Spacer()
                }
                .padding(.top, 4)
                // リスト
                List {
                    ForEach(sortedFilteredTransactions) { transaction in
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
                        }
                    }
                    .onDelete(perform: deleteTransaction)
                }
                .listStyle(.plain)
                .sheet(item: $editTransaction) { transaction in
                    EditView(transaction: transaction, store: store)
                }
            }
            .navigationTitle("記録一覧")
        }
    }
    // 月度 + ソート適用
    var sortedFilteredTransactions: [Transaction] {
        let calendar = Calendar.current
        let filtered = store.transactions.filter { transaction in
            calendar.component(.year, from: transaction.date) == calendar.component(.year, from: selectedMonth) &&
            calendar.component(.month, from: transaction.date) == calendar.component(.month, from: selectedMonth)
        }
        switch sortOption {
        case .dateDescending:
            return filtered.sorted { $0.date > $1.date }
        case .dateAscending:
            return filtered.sorted { $0.date < $1.date }
        case .amountDescending:
            return filtered.sorted { $0.amount > $1.amount }
        case .amountAscending:
            return filtered.sorted { $0.amount < $1.amount }
        }
    }
    func deleteTransaction(at offsets: IndexSet) {
        store.transactions.remove(atOffsets: offsets)
    }
}
