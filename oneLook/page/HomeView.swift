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
    var body: some View {
        NavigationView {
            ZStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        // 摘要卡片
                        HStack(spacing: 32) {
                            SummaryView(title: "収入", amount: totalIncome, color: .green)
                            SummaryView(title: "支出", amount: totalExpense, color: .red)
                            SummaryView(title: "残高", amount: totalIncome - totalExpense, color: .blue)
                        }
                        .padding()
                        // 饼图标题
                        Text("支出カテゴリ別内訳")
                            .font(.headline)
                            .padding(.leading)
                        // 分类饼图
                        Chart(categoryExpenses) {
                            SectorMark(
                                angle: .value("金額", $0.amount),
                                innerRadius: .ratio(0.5)
                            )
                            .foregroundStyle(by: .value("カテゴリ", $0.category))
                        }
                        .frame(height: 200)
                        .padding()
                        //各カテゴリ支出の明細リスト表示
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(categoryExpenses) { expense in
                                HStack {
                                    Text(expense.category)
                                        .font(.body)
                                    Spacer()
                                    Text("¥\(Int(expense.amount))")
                                        .bold()
                                }
                                .padding(.horizontal)
                            }
                        }
                        .padding(.bottom)
                    }
                }
                // 悬浮按钮
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        VStack(spacing: 16) {
                            // 跳转到记录列表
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
                            // 新增记录按钮
                            Button(action: {
                                showAddView = true
                            }) {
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
    var totalIncome: Double {
        store.transactions
            .filter { $0.type == "収入" }
            .map { $0.amount }
            .reduce(0, +)
    }
    var totalExpense: Double {
        store.transactions
            .filter { $0.type == "支出" }
            .map { $0.amount }
            .reduce(0, +)
    }
    var categoryExpenses: [Expense] {
        var result: [String: Double] = [:]
        for t in store.transactions where t.type == "支出" {
            result[t.category, default: 0] += t.amount
        }
        return result.map { Expense(category: $0.key, amount: $0.value) }
    }
}
// 金额摘要模块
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
