//
//  RootView.swift
//  CardiacRiskStratification
//
//  Created by Michael Brockman on 4/20/25.
//
import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            PreOpView()
                .tabItem {
                    Label("PreOp Eval", systemImage: "heart.text.square")
                }
            CalculatorsView()
                .tabItem {
                    Label("Calculators", systemImage: "plus.slash.minus")
                }
            ReferenceView()
                .tabItem {
                    Label("References", systemImage: "doc.text")
                }
        }
    }
}
