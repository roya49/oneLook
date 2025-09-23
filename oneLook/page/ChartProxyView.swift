//
//  ChartProxyView.swift
//  oneLook
//
//  Created by pan suyingao on 2025/09/23.
//

import SwiftUI
import Charts
struct ChartProxyView: View {
    let categoryExpenses: [Expense]
    let filteredTransactions: [Transaction]
    @Environment(\.colorScheme) var colorScheme
    var body: some View {
        VStack(spacing: 10) {
            ForEach(categoryExpenses) { expense in
                NavigationLink(destination: CategoryDetailView(category: expense.category, allTransactions: filteredTransactions)) {
                    HStack {
                        Circle()
                            .fill(colorForCategory(expense.category))
                            .frame(width: 10, height: 10)
                        Text(expense.category)
                        Spacer()
                        Text("¥\(Int(expense.amount))")
                            .bold()
                        Image(systemName: "chevron.right")
                            .foregroundColor(.gray)
                    }
                }
                .padding(.horizontal)
            }
        }
    }
    func colorForCategory(_ category: String) -> Color {
        // Chart による自動色にできるだけ近づけるため一貫性維持（手動も可能）
        let hash = abs(category.hashValue)
        let colors: [Color] = [.orange, .blue, .purple, .red, .gray, .pink, .teal, .green, .brown, .mint]
        return colors[hash % colors.count]
    }
}
