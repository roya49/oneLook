//
//  Transaction.swift
//  oneLook
//
//  Created by pan suyingao on 2025/09/18.
//

import Foundation

struct Transaction: Identifiable, Codable {
    var id = UUID()
    var type: String
    var amount: Double
    var category: String
    var date: Date
}
