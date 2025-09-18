//
//  AddView.swift
//  oneLook
//
//  Created by pan suyingao on 2025/09/16.
//

import SwiftUI

struct AddView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var store: TransactionStore
    @State private var amount: String = ""
    @State private var category: String = "食費"
    @State private var type: String = "支出"
    @State private var date: Date = Date()
    let categories = ["食費", "交通費", "娯楽費", "光熱費", "その他"]
    let types = ["収入", "支出"]
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("タイプ")) {
                    Picker("タイプ", selection: $type) {
                        ForEach(types, id: \.self) { Text($0) }
                    }
                    .pickerStyle(.segmented)
                }
                Section(header: Text("金額")) {
                    TextField("¥0", text: $amount)
                        .keyboardType(.decimalPad)
                }
                Section(header: Text("カテゴリ")) {
                    Picker("カテゴリ", selection: $category) {
                        ForEach(categories, id: \.self) { Text($0) }
                    }
                }
                Section(header: Text("日付")) {
                    DatePicker("選択", selection: $date, displayedComponents: .date)
                }
            }
            .navigationTitle("新規記録")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        saveTransaction()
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
    func saveTransaction() {
        guard let amountValue = Double(amount) else { return }
        let new = Transaction(type: type, amount: amountValue, category: category, date: date)
        store.add(new)
    }
}
