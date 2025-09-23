//
//  CategoryDetailView.swift
//  oneLook
//
//  Created by pan suyingao on 2025/09/23.
//

import SwiftUI
import Charts
struct CategoryDetailView: View {
    let category: String
    let allTransactions: [Transaction]
    var body: some View {
        VStack(alignment: .leading) {
            Text("\(category)の過去6ヶ月支出")
                .font(.headline)
                .padding(.top)
            Chart(monthlyTotals) { item in
                BarMark(
                    x: .value("月", item.label),
                    y: .value("合計", item.total)
                )
            }
            .frame(height: 200)
            .padding()
            Divider()
            List(categoryTransactions) { transaction in
                VStack(alignment: .leading) {
                    HStack {
                        Text(transaction.date.formatted(date: .abbreviated, time: .omitted))
                        Spacer()
                        Text("¥\(Int(transaction.amount))")
                    }
                }
            }
        }
        .padding(.horizontal)
        .navigationTitle("\(category) 詳細")
    }
    var categoryTransactions: [Transaction] {
        allTransactions.filter { $0.category == category }
    }
    var monthlyTotals: [MonthTotal] {
        let calendar = Calendar.current
        let now = Date()
        let sixMonths = (0..<6).compactMap { offset -> Date? in
            calendar.date(byAdding: .month, value: -offset, to: now)
        }
        var result: [String: Double] = [:]
        for date in sixMonths {
            let key = monthLabel(for: date)
            result[key] = 0
        }
        for t in categoryTransactions {
            let key = monthLabel(for: t.date)
            if result[key] != nil {
                result[key]! += t.amount
            }
        }
        return sixMonths.map { MonthTotal(label: monthLabel(for: $0), total: result[monthLabel(for: $0)] ?? 0) }
            .reversed()
    }
    func monthLabel(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy/MM"
        return formatter.string(from: date)
    }
    struct MonthTotal: Identifiable {
        let id = UUID()
        let label: String
        let total: Double
    }
}
