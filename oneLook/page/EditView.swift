//
//  EditView.swift
//  oneLook
//
//  Created by pan suyingao on 2025/09/18.
//

import SwiftUI
struct EditView: View {
    @Environment(\.dismiss) var dismiss
    @State var transaction: Transaction
    @ObservedObject var store: TransactionStore
    let categories = ["食費", "交通費", "娯楽費", "光熱費", "その他"]
    let types = ["収入", "支出"]
    var body: some View {
        NavigationView {
            Form {
                Picker("タイプ", selection: $transaction.type) {
                    ForEach(types, id: \.self) { Text($0) }
                }
                .pickerStyle(.segmented)
                TextField("金額", value: $transaction.amount, formatter: NumberFormatter())
                    .keyboardType(.decimalPad)
                Picker("カテゴリ", selection: $transaction.category) {
                    ForEach(categories, id: \.self) { Text($0) }
                }
                DatePicker("日付", selection: $transaction.date, displayedComponents: .date)
            }
            .navigationTitle("編集")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        if let index = store.transactions.firstIndex(where: { $0.id == transaction.id }) {
                            store.transactions[index] = transaction
                        }
                        dismiss()
                    }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }
            }
        }
    }
}
