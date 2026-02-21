//
//  CalculatorsView.swift
//  CardiacRiskStratification
//
//  Created by Michael Brockman on 4/20/25.
//

import SwiftUI

struct CalculatorsView: View {
    var body: some View {
        NavigationView {
            List {
                Section("Preoperative Calculators") {
                    NavigationLink("Revised Cardiac Risk Index (RCRI) Calculator",
                                   destination: RciCalculatorView())
                    NavigationLink("Gupta (MICA) Perioperative Cardiac Risk Calculator",
                                   destination: GuptaCalculatorView())
                    NavigationLink("Duke Activity Status Index (DASI) Calculator",
                                   destination: DasiCalculatorView())
                }
                
                Section("External Tools") {
                    Link("ACS NSQIP Surgical Risk Calculator",
                         destination: URL(string: "https://riskcalculator.facs.org/RiskCalculator/")!)
                }
            }
            .navigationTitle("Calculators")
            .listStyle(.insetGrouped)
        }
    }
}

// MARK: – Placeholder Calculator Views

struct RciCalculatorView: View {
    @State private var factors: [Bool] = Array(repeating: false, count: 6)
    private let labels = [
        "High-risk surgery",
        "Ischemic heart disease",
        "Congestive heart failure",
        "Cerebrovascular disease",
        "Diabetes on insulin",
        "Renal insufficiency (Cr >2 mg/dL)"
    ]

    private var score: Int { factors.filter { $0 }.count }
    private var classification: String {
        switch score {
        case 0: return "Class I (Low)"
        case 1: return "Class II (Moderate)"
        case 2: return "Class III (High)"
        default: return "Class IV (Very High)"
        }
    }

    var body: some View {
        Form {
            ForEach(labels.indices, id: \ .self) { idx in
                Toggle(labels[idx], isOn: $factors[idx])
            }
            Section("Result") {
                Text("RCRI Points: \(score)")
                Text("Classification: \(classification)")
            }
        }
        .navigationTitle("RCRI Calculator")
    }
}

struct GuptaCalculatorView: View {
    @State private var age: String = ""
    @State private var dependentStatus: Bool = false
    @State private var asaClass: Int = 1
    @State private var emergency: Bool = false
    @State private var creatinine: String = ""

    @State private var risk: Double? = nil

    private func computeRisk() {
        // MDCalc MICA coefficients
        let a = Double(age) ?? 0
        let cr = Double(creatinine) ?? 0
        let intercept = -7.604
        let ageCoef = 0.041
        let depCoef = 0.954
        let asa3Coef = 0.776
        let asa4Coef = 1.091
        let emergCoef = 1.267
        let crCoef = 0.919

        let x_age = ageCoef * a
        let x_dep = dependentStatus ? depCoef : 0
        let x_asa = (asaClass == 3) ? asa3Coef : (asaClass >= 4 ? asa4Coef : 0)
        let x_emg = emergency ? emergCoef : 0
        let x_cr  = (cr > 1.5) ? crCoef : 0

        let logit = intercept + x_age + x_dep + x_asa + x_emg + x_cr
        let odds = exp(logit)
        risk = odds / (1 + odds)
    }

    var body: some View {
        Form {
            Section("Patient Factors") {
                TextField("Age (years)", text: $age)
                    .keyboardType(.numberPad)
                Toggle("Dependent functional status", isOn: $dependentStatus)
                Picker("ASA Class", selection: $asaClass) {
                    ForEach(1..<6) { Text("\($0)").tag($0) }
                }.pickerStyle(.segmented)
                Toggle("Emergency surgery", isOn: $emergency)
                TextField("Serum creatinine (mg/dL)", text: $creatinine)
                    .keyboardType(.decimalPad)
            }
            Button("Calculate Risk") { computeRisk() }
            if let r = risk {
                Section("30-day Risk of MI or Cardiac Arrest") {
                    Text(String(format: "%.1f%%", r * 100))
                }
            }
        }
        .navigationTitle("MICA Calculator")
    }
}

// MARK: - DASI Calculator
struct DasiCalculatorView: View {
    // Question list and associated DASI scores
    private let items: [(question: String, score: Double)] = [
        ("Can you take care of yourself (eat, dress, use toilet)?", 1.0),
        ("Can you walk indoors, like around the house?", 1.5),
        ("Can you walk a block or two on level ground?", 2.75),
        ("Can you climb a flight of stairs or walk uphill?", 4.0),
        ("Can you do light household work (dusting, washing dishes)?", 2.5),
        ("Can you do heavy work around the house (scrubbing floors)?", 5.0),
        ("Can you participate in moderate recreational activities (golf, bowling)?", 4.5),
        ("Can you participate in strenuous sports (swimming, singles tennis)?", 7.0),
        ("Can you run a short distance?", 5.5),
        ("Can you do yardwork requiring moderate effort?", 4.0),
        ("Can you walk on level ground at 4 mph (6.4 km/h)?", 7.0),
        ("Can you lift objects weighing over 25 lbs (11 kg)?", 4.0)
    ]

    @State private var selections: [Bool]

    init() {
        _selections = State(initialValue: Array(repeating: false, count: items.count))
    }

    private var totalScore: Double {
        zip(items, selections).reduce(0) { sum, pair in
            sum + (pair.1 ? pair.0.score : 0)
        }
    }

    private var mets: Double {
        (0.43 * totalScore) / 3.5
    }

    private var category: String {
        switch mets {
        case _ where mets >= 10: return "Excellent (≥10 METs)"
        case _ where mets >= 4:  return "Moderate (4–9 METs)"
        default:                 return "Poor (<4 METs)"
        }
    }

    var body: some View {
        Form {
            Section("DASI Questionnaire") {
                ForEach(items.indices, id: \.self) { idx in
                    Toggle(items[idx].question, isOn: $selections[idx])
                }
            }
            Section("Results") {
                Text(String(format: "DASI Score: %.1f", totalScore))
                Text(String(format: "Estimated METs: %.1f", mets))
                Text("Category: \(category)")
            }
        }
        .navigationTitle("DASI Calculator")
    }
}

// MARK: – Preview

struct CalculatorsView_Previews: PreviewProvider {
    static var previews: some View {
        CalculatorsView()
    }
}
