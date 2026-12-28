//
//  ParentModeView.swift
//  MyApp
//
//  Created by Athari Alotaibi on 17/07/1448 AH.
//


import SwiftUI

struct ParentModeView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        // Replace this placeholder with the Parent Mode screen.
        VStack(spacing: 20) {
            Text("وضع الوالدين").font(.title.bold())
            Button("الرجوع للوحة") { dismiss() }
        }
        .padding(40)
    }
}
