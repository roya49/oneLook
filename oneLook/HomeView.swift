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
    let totalIncome: Double = 8000
    let totalExpense: Double = 5000
    let expenses: [Expense] = [
        Expense(category: "食費", amount: 1500),
        Expense(category: "交通費", amount: 800),
        Expense(category: "娯楽費", amount: 1200),
        Expense(category: "光熱費", amount: 1000),
        Expense(category: "その他", amount: 500)
    ]
    var body: some View {
        NavigationView {
            ZStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        HStack(spacing: 32) {
                            SummaryView(title: "収入", amount: totalIncome, color: .green)
                            SummaryView(title: "支出", amount: totalExpense, color: .red)
                            SummaryView(title: "残高", amount: totalIncome - totalExpense, color: .blue)
                        }
                        .padding()
                        Text("支出カテゴリ別内訳")
                            .font(.headline)
                            .padding(.leading)
                        Chart(expenses) {
                            SectorMark(
                                angle: .value("Amount", $0.amount),
                                innerRadius: .ratio(0.5),
                                angularInset: 1.5
                            )
                            .foregroundStyle(by: .value("Category", $0.category))
                        }
                        .frame(height: 200)
                        .padding()
                    }
                }
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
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
                        .padding()
                        .sheet(isPresented: $showAddView) {
                            AddView()
                        }
                    }
                }
            }
            .navigationTitle("家計簿")
        }
    }
}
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
