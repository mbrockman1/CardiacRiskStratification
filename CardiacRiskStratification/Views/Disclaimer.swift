//
//  DisclaimerView.swift
//  CardiacRiskStratification
//
//  Created by Michael Brockman on 4/20/25.
//

import SwiftUI

struct DisclaimerView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {

                Text("Always do what’s best for the patient.")
                    .font(.title2)
                    .bold()
                    .padding(.bottom, 5)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, alignment: .center)

                // MARK: - Plain English Section
                Text("In Plain English:")
                    .font(.title2)
                    .bold()
                    .padding(.bottom, 5)

                Text("""
                You're a clinician because you care about making thoughtful, evidence-based decisions. This app was built to support that mission. **Cardiac Risk Stratification** is an educational tool that helps apply the ACC/AHA guidelines for perioperative cardiac evaluation in noncardiac surgery.

                It’s **not** a replacement for sound clinical judgment, institutional policies, or patient-specific considerations. Always interpret guideline tools in the full context of your patient’s presentation.

                This app is meant to enhance—not override—your critical thinking and decision-making process. It does not diagnose, treat, or make patient-specific recommendations. Trust your training, consult your team, and use this app to inform—not dictate—clinical choices.
                """)
                .font(.body)
                .lineSpacing(4)

                Divider().padding(.vertical, 10)

                // MARK: - Official Legal Disclaimer Section
                Text("Official Legal Disclaimer")
                    .font(.title2)
                    .bold()
                    .padding(.bottom, 5)

                Text("""
                Cardiac Risk Stratification is an educational tool developed for healthcare professionals and trainees. It provides information and logic based on ACC/AHA perioperative cardiovascular guidelines but does **not** constitute medical advice.

                This application must **not** be used to make direct treatment decisions for individual patients. All clinical actions should be based on comprehensive assessment, shared decision-making, and applicable institutional protocols.

                Non-healthcare users or those with medical conditions should not rely on this tool for diagnosis or treatment. Seek formal consultation with a licensed provider for medical decision-making.

                The developers and contributors have made good faith efforts to ensure the accuracy and relevance of the guideline logic reflected here, but cannot guarantee the completeness, applicability, or timeliness of the information provided. Medical standards evolve rapidly.

                Use of this application is entirely at your own risk. Neither the developers nor content contributors are liable for clinical decisions, actions, outcomes, or adverse events that may arise from reliance on any component of this app.

                This software is intended solely for educational purposes.
                """)
                .font(.body)
                .lineSpacing(4)
            }
            .padding()
        }
        .navigationTitle("Disclaimer")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Preview
struct DisclaimerView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            DisclaimerView()
        }
    }
}
