//
//  ReferenceGuidelinesView.swift
//  VentXplorer
//
//  Created by Michael Brockman on 3/14/25.
//

//
//  ReferenceGuidelinesView.swift
//  VentXplorer
//
//  Created by Michael Brockman on 3/14/25.
//

import SwiftUI

struct ReferenceItem: Identifiable {
    let id = UUID()
    let title: String
    let source: String
    let url: URL? // Optional URL for external links
    let description: String? // Optional brief description
}

struct ClinicalGuideline {
    let title: String
    let bodyText: String // Could be markdown or plain text

    // Example Guidelines (Populate with actual summaries)
    static let ats = ClinicalGuideline(title: "ATS Guidelines", bodyText: "Full ATS guidelines content goes here...")
    static let accp = ClinicalGuideline(title: "ACCP Guidelines", bodyText: "Full ACCP guidelines content goes here...")
    static let sccm = ClinicalGuideline(title: "SCCM Guidelines", bodyText: "Full SCCM guidelines content goes here...")
}

struct ReferenceView: View {
    // Structure for a reference item
    // --- Definition is here ---
    // -------------------------

    // Central list of core references (Expand and verify links)
    let coreReferences: [ReferenceItem] = [
        ReferenceItem(
            title: "Guideline Update for Perioperative Cardiovascular Evaluation for Noncardiac Surgery",
            source: "ACC/AHA",
            url: URL(string: "https://www.ahajournals.org/doi/10.1161/circ.105.10.1257"),
            description: "The 2002 ACC/AHA guideline provides a stepwise, evidence-based approach to evaluating and managing perioperative cardiovascular risk in patients undergoing noncardiac surgery, emphasizing individualized assessment based on clinical predictors, functional capacity, and surgical urgency."
        ),
        ReferenceItem(
            title: "2022 ESC Guidelines on cardiovascular assessment and management of patients undergoing non cardiac surgery : Cardiovascular Assessment and Management",
            source: "European Society of Cardiology",
            url: URL(string: "https://www.escardio.org/Guidelines/Clinical-Practice-Guidelines/ESC-Guidelines-on-non-cardiac-surgery-cardiovascular-assessment-and-managem"),
            description: "The European guideline complements ACC/AHA recommendations with insights into perioperative cardiovascular management, including newer risk models and international perspectives."
        ),

        ReferenceItem(
            title: "Perioperative myocardial injury and infarction after noncardiac surgery: a review of pathophysiology, diagnosis, and management",
            source: "Frontiers in Cardiovascular Medicine",
            url: URL(string: "https://www.frontiersin.org/journals/cardiovascular-medicine/articles/10.3389/fcvm.2024.1323425/full"),
            description: "This study reviews the pathophysiology, diagnosis, and management of perioperative myocardial injury and infarction after noncardiac surgery."
        ),
        ReferenceItem(
            title: "Perioperative Myocardial Infarction",
            source: "Circulation",
            url: URL(string: "https://www.ahajournals.org/doi/full/10.1161/CIRCULATIONAHA.108.828228"),
            description: "This 2009 ACCF/AHA focused update provides revised recommendations on perioperative β-blocker therapy, emphasizing their selective use in high-risk patients rather than routine administration for all undergoing noncardiac surgery."
        ),
        ReferenceItem(
             title: "Derivation and prospective validation of a simple index for prediction of cardiac risk of major noncardiac surgery",
             source: "Circulation",
             url: URL(string: "https://pubmed.ncbi.nlm.nih.gov/10477528/"),
             description: "The original paper detailing the Revised Cardiac Risk Index (RCRI), identifying six independent predictors for major cardiac complications after noncardiac surgery."
         ),
        ReferenceItem(
            title: "A brief self-administered questionnaire to determine functional capacity (the Duke Activity Status Index) ",
            source: "American Journal of Cardiology",
            url: URL(string: "https://doi.org/10.1016/0002-9149(89)90496-7"),
            description: "This 1989 study introduces the Duke Activity Status Index (DASI), a self-administered tool that estimates a patient’s functional capacity in metabolic equivalents (METs) based on daily activity."
        ),
         ReferenceItem(
             title: "Development and Validation of a Risk Calculator for Prediction of Cardiac Risk After Surgery",
             source: "Circulation",
             url: URL(string: "https://www.ahajournals.org/doi/10.1161/circulationaha.110.015701"),
             description: "Introduces the Gupta Perioperative Cardiac Risk calculator (MICA), derived from the NSQIP database, predicting myocardial infarction or cardiac arrest using five predictors."
         ),
         ReferenceItem(
             title: "ACS NSQIP Surgical Risk Calculator",
             source: "American College of Surgeons",
             url: URL(string: "https://riskcalculator.facs.org/RiskCalculator/"),
             description: "An interactive tool from the American College of Surgeons National Surgical Quality Improvement Program (ACS NSQIP) that estimates patient-specific postoperative complication risks for various surgeries."
         )
    ]

    // Placeholder for dynamically fetched research updates
    var body: some View {
        NavigationView {
            List {
                // Section for Core References & Textbooks
                Section(header: Text("References & Further Reading").font(.headline)) {
                    // This ForEach uses ReferenceItem
                    ForEach(coreReferences) { item in
                        // ReferenceRow expects a ReferenceItem
                        ReferenceRow(item: item) // This is line ~105 in the fetched file
                    }
                }
                Section(header: Text("Legal").font(.headline)){
                    NavigationLink("Disclaimer", destination: DisclaimerView())
                }
            }
            .navigationTitle("The Label")
            .listStyle(InsetGroupedListStyle()) // Use modern inset grouped style
        }
    }
}

// MARK: - Helper Views

// Row view for displaying a reference item
struct ReferenceRow: View {
    // This expects a ReferenceItem
    let item: ReferenceItem

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            // If URL exists, make the title a Link
            if let url = item.url {
                Link(destination: url) {
                    // Add icon to indicate it's an external link
                    Label {
                        Text(item.title).font(.headline)
                    } icon: {
                         Image(systemName: "arrow.up.right.square")
                             .foregroundColor(.blue) // Indicate external link
                    }
                }
                 // Ensure the whole label is tappable and styled as a link
                .buttonStyle(.plain) // Use plain button style for better link appearance in List

            } else {
                Text(item.title).font(.headline) // Non-link title
            }

            Text(item.source)
                .font(.subheadline)
                .foregroundColor(.gray)

            if let description = item.description {
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.top, 2)
            }
        }
        .padding(.vertical, 5) // Add padding within the row for better spacing
    }
}


// Guideline Detail View (Uses ClinicalGuideline from Models)
struct GuidelineDetailView: View {
    // This struct comes from VentilatorModel.swift
    let guideline: ClinicalGuideline // Assumes ClinicalGuideline struct is available

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(guideline.title)
                    .font(.title)
                    .bold()
                    .padding(.bottom, 5)

                // Display the body text, allowing it to wrap
                Text(guideline.bodyText)
                     .font(.body)
                     .lineSpacing(5) // Improve readability of longer text

            }
            .padding() // Padding around the content
        }
        .navigationTitle("Guideline Summary") // Generic title
        .navigationBarTitleDisplayMode(.inline) // Keep title inline
    }
}

// MARK: - Preview Provider
struct ReferenceGuidelinesView_Previews: PreviewProvider {
    static var previews: some View {
        ReferenceView()
    }
}
