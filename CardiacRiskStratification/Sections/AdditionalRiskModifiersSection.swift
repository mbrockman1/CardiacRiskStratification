//
//  AdditionalRiskModifiersSection.swift
//  CardiacRiskStratification
//
//  Created by Michael Brockman on 3/24/25.
//


import SwiftUI

struct AdditionalRiskModifiersSection: View {
    @Binding var hasRiskModifiers: Bool

    var body: some View {
        Section(header: Text("Step 3B: Additional Risk Modifiers")) {
            Text("Additional risk modifiers refer to risk factors not captured by the standard RCRI. Examples may include advanced age (>75 years), severe obesity (BMI >35), recent myocardial infarction, significant valvular disease, chronic obstructive pulmonary disease, or other comorbidities that could elevate perioperative risk.")
                .font(.footnote)
                .foregroundColor(.gray)
            Picker("Presence of additional risk modifiers", selection: $hasRiskModifiers) {
                Text("No").tag(false)
                Text("Yes").tag(true)
            }
            .pickerStyle(SegmentedPickerStyle())
        }
    }
}
