//
//  ContentView.swift
//  oneLook
//
//  Created by pan suyingao on 2025/09/16.
//

import SwiftUI
import Charts
struct Expense: Identifiable {
    var id = UUID()
    var category: String
    var amount: Double
}
struct HomeView: View {
    @State private var showAddView = false
    @State private var showListView = false
    @StateObject private var store = TransactionStore()
    @State private var selectedMonth = Date()
    var body: some View {
        NavigationView {
            ZStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        // 月度フィルター
                        DatePicker("対象月", selection: $selectedMonth, displayedComponents: [.date])
                            .datePickerStyle(.compact)
                            .labelsHidden()
                            .padding([.horizontal, .top])
                        // サマリーカード
                        HStack(spacing: 32) {
                            SummaryView(title: "収入", amount: totalIncome, color: .green)
                            SummaryView(title: "支出", amount: totalExpense, color: .red)
                            SummaryView(title: "残高", amount: totalIncome - totalExpense, color: .blue)
                        }
                        .padding()
                        // タイトル
                        Text("支出カテゴリ別内訳")
                            .font(.headline)
                            .padding(.leading)
                        // :パイ: 支出カテゴリ円グラフ
                        Chart(categoryExpenses, id: \.category) { expense in
                            SectorMark(
                                angle: .value("金額", expense.amount),
                                innerRadius: .ratio(0.5)
                            )
                            .foregroundStyle(by: .value("カテゴリ", expense.category))
                        }
                        .frame(height: 200)
                        .padding()
                        // :リンク: 凡例 + タップ遷移
                        ChartProxyView(
                            categoryExpenses: categoryExpenses,
                            filteredTransactions: filteredTransactions
                        )
                    }
                }
                // :太字のプラス記号: フローティングボタン
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        VStack(spacing: 16) {
                            Button {
                                showListView = true
                            } label: {
                                Image(systemName: "list.bullet")
                                    .font(.system(size: 22))
                                    .padding()
                                    .background(Color.gray.opacity(0.9))
                                    .foregroundColor(.white)
                                    .clipShape(Circle())
                                    .shadow(radius: 3)
                            }
                            Button {
                                showAddView = true
                            } label: {
                                Image(systemName: "plus")
                                    .font(.system(size: 24))
                                    .foregroundColor(.white)
                                    .padding()
                                    .background(Color.blue)
                                    .clipShape(Circle())
                                    .shadow(radius: 5)
                            }
                        }
                        .padding(.trailing)
                        .padding(.bottom)
                    }
                }
            }
            .navigationTitle("家計簿")
            .sheet(isPresented: $showAddView) {
                AddView(store: store)
            }
            .sheet(isPresented: $showListView) {
                ListView(store: store)
            }
        }
    }
    // 月別フィルタ
    var filteredTransactions: [Transaction] {
        store.transactions.filter { transaction in
            let calendar = Calendar.current
            return calendar.component(.year, from: transaction.date) == calendar.component(.year, from: selectedMonth) &&
                   calendar.component(.month, from: transaction.date) == calendar.component(.month, from: selectedMonth)
        }
    }
    // サマリー集計
    var totalIncome: Double {
        filteredTransactions.filter { $0.type == "収入" }.map { $0.amount }.reduce(0, +)
    }
    var totalExpense: Double {
        filteredTransactions.filter { $0.type == "支出" }.map { $0.amount }.reduce(0, +)
    }
    // カテゴリごとの支出合計
    var categoryExpenses: [Expense] {
        var result: [String: Double] = [:]
        for t in filteredTransactions where t.type == "支出" {
            result[t.category, default: 0] += t.amount
        }
        return result.map { Expense(category: $0.key, amount: $0.value) }
    }
}
//サマリービュー
struct SummaryView: View {
    var title: String
    var amount: Double
    var color: Color
    var body: some View {
        VStack {
            Text(title)
                .font(.subheadline)
                .foregroundColor(color)
            Text("¥\(Int(amount))")
                .font(.title3.bold())
                .foregroundColor(color)
        }
    }
}
