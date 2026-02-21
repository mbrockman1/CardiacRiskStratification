//
//  PreOp.swift
//  CardiacRiskStratification
//
//  Updated 20 Apr 25 – adds Step‑3B logic, medication guidance,
//  and expandable bottom‑panel summary.
//

import SwiftUI

struct PreOpView: View {

    // MARK: - Step States
    @State private var isEmergencySurgery         = false
    @State private var hasActiveCardiacConditions = false

    // MARK: - RCRI Factors
    @State private var rcriHighRiskSurgery = false
    @State private var rcriIschemicHD      = false
    @State private var rcriCHF             = false
    @State private var rcriCerebroVD       = false
    @State private var rcriDMInsulin       = false
    @State private var rcriRenal           = false

    // MARK: - Additional Risk Modifiers
    @State private var hasRiskModifiers    = false      // pulmonary HTN, OSA, anemia, etc.

    // MARK: - Functional Capacity (DASI)
    @State private var dasiScoreInput      = ""
    private var hasPoorFunctionalCapacity: Bool { (Double(dasiScoreInput) ?? 100) <= 34 }

    // MARK: - Frailty & Biomarkers
    @State private var isFrailtyPositive   = false
    @State private var furtherTestingImpactsDecision = false
    @State private var abnormalBiomarkers  = false
    @State private var ntProBNP            = ""
    @State private var hasElevatedFindings = false

    // MARK: - Medication Management
    @State private var isTakingBetaBlockers = false
    @State private var isTakingStatins      = false

    // MARK: - Surgical Risk Category
    @State private var selectedSurgeryRiskCategory = 0   // 0 low / 1 intermediate / 2 high

    // MARK: - Expandable Panel
    @State private var showSummarySheet = false

    // MARK: - Derived RCRI
    private var rcriPoints: Int {
        [rcriHighRiskSurgery, rcriIschemicHD, rcriCHF,
         rcriCerebroVD, rcriDMInsulin, rcriRenal]
        .filter { $0 }.count
    }
    private var rcriClass: String {
        switch rcriPoints {
        case 0:  return "Class I (Low)"
        case 1:  return "Class II (Moderate)"
        case 2:  return "Class III (High)"
        default: return "Class IV (Very High)"
        }
    }
    private var macePercent: Int { [1,2,6,11][min(rcriPoints,3)] }

    private var preOpSentence: String {
        let surg = ["Low", "Intermediate", "High"][selectedSurgeryRiskCategory]
        return "The patient is at \(rcriClass.uppercased()) risk for peri‑operative adverse cardiac events in a \(surg)‑risk procedure."
    }

    private var recommendations: [String] {
        var rec = [String]()
        if isEmergencySurgery {
            rec.append("Proceed directly to emergency surgery (Step 1)."); return rec
        }
        if hasActiveCardiacConditions {
            rec.append("Stabilize active cardiac condition(s) before elective surgery (Step 2)."); return rec
        }
        if isFrailtyPositive {
            rec.append("Frailty present – consider comprehensive geriatric evaluation.")
        }
        if hasRiskModifiers {
            rec.append("Additional risk modifiers present – employ enhanced monitoring or postpone if reversible.")
        }
        if hasPoorFunctionalCapacity {
            if furtherTestingImpactsDecision {
                rec.append("Poor functional capacity – consider non‑invasive testing if results will change management.")
            } else {
                rec.append("Poor functional capacity but additional testing will not alter management; proceed with risk‑mitigation strategies.")
            }
        }
        if !isTakingBetaBlockers { rec.append("Evaluate peri‑operative β‑blocker therapy per ACC/AHA 2014 focused update.") }
        if !isTakingStatins      { rec.append("Ensure statin therapy in accordance with lipid guidelines.") }
        return rec
    }

    // MARK: - View
    var body: some View {
        NavigationView {
            Form {

                // STEP 1 – Urgency
                Section("Step 1: Emergency Surgery?") {
                    Picker("Emergency surgery?", selection: $isEmergencySurgery) {
                        Text("No").tag(false); Text("Yes").tag(true)
                    }.pickerStyle(.segmented)
                }

                // STEP 2 – Active conditions
                if !isEmergencySurgery {
                    Section("Step 2: Active Cardiac Conditions(e.g. ACS, CHF)?") {
                        Picker("Active cardiac conditions present?", selection: $hasActiveCardiacConditions) {
                            Text("No").tag(false); Text("Yes").tag(true)
                        }.pickerStyle(.segmented)
                    }
                }

                // STEP 3A – RCRI
                if !isEmergencySurgery && !hasActiveCardiacConditions {
                    Section("Step 3A: Revised Cardiac Risk Index (RCRI)") {
                        Toggle("High‑risk surgery",                isOn: $rcriHighRiskSurgery)
                        Toggle("Ischemic heart disease",           isOn: $rcriIschemicHD)
                        Toggle("Congestive heart failure",         isOn: $rcriCHF)
                        Toggle("Cerebrovascular disease",          isOn: $rcriCerebroVD)
                        Toggle("Diabetes requiring insulin",       isOn: $rcriDMInsulin)
                        Toggle("Renal insufficiency (Cr>2 mg/dL)", isOn: $rcriRenal)

                        Text("RCRI Points: \(rcriPoints)").bold()
                        Text("Classification: \(rcriClass)")
                            .font(.subheadline).foregroundColor(.blue)
                    }

                    // STEP 3B – Additional Risk Modifiers
                    AdditionalRiskModifiersSection(hasRiskModifiers: $hasRiskModifiers)
                }

                // STEP 4 – Frailty
                if !isEmergencySurgery && !hasActiveCardiacConditions {
                    Section("Step 4: Frailty Assessment") {
                        Picker("Frailty present?", selection: $isFrailtyPositive) {
                            Text("No").tag(false); Text("Yes").tag(true)
                        }.pickerStyle(.segmented)
                    }
                }

                // STEP 5 – Functional Capacity
                if !isEmergencySurgery && !hasActiveCardiacConditions {
                    Section("Step 5: DASI Functional Capacity") {
                        TextField("Enter DASI score", text: $dasiScoreInput)
                            .keyboardType(.decimalPad)
                    }
                }

                // Steps 6‑8 – Testing & Biomarkers
                if hasPoorFunctionalCapacity {
                    Section("Step 6: Additional Testing Utility") {
                        Picker("Would testing change management?", selection: $furtherTestingImpactsDecision) {
                            Text("No").tag(false); Text("Yes").tag(true)
                        }.pickerStyle(.segmented)
                    }
                }
                if hasPoorFunctionalCapacity && furtherTestingImpactsDecision {
                    Section("Step 7: Biomarkers") {
                        TextField("NT‑proBNP", text: $ntProBNP).keyboardType(.decimalPad)
                        Picker("Abnormal biomarkers?", selection: $abnormalBiomarkers) {
                            Text("No").tag(false); Text("Yes").tag(true)
                        }.pickerStyle(.segmented)
                    }
                }
                if hasPoorFunctionalCapacity && furtherTestingImpactsDecision && abnormalBiomarkers {
                    Section("Step 8: Additional Evaluation") {
                        Picker("Elevated‑risk findings?", selection: $hasElevatedFindings) {
                            Text("No").tag(false); Text("Yes").tag(true)
                        }.pickerStyle(.segmented)
                    }
                }

                // Medication Management
                Section("Medication Management") {
                    Toggle("On β‑blocker", isOn: $isTakingBetaBlockers)
                    Toggle("On statin",    isOn: $isTakingStatins)
                }

                // Surgery Risk Category
                surgeryRiskSection
            }
            .navigationTitle("Peri‑op CV Risk")
            // Bottom expandable panel
            .safeAreaInset(edge: .bottom) {
                // Mini bar that can be dragged upward to reveal full guideline panel
                HStack {
                    Text("Guideline Recommendations")
                        .fontWeight(.semibold)
                    Spacer()
                    Image(systemName: "chevron.up")
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(.thinMaterial)
                .onTapGesture { showSummarySheet = true }
            }
            .sheet(isPresented: $showSummarySheet) {
                SummarySheet(rcriPoints: rcriPoints,
                             rcriClass: rcriClass,
                             macePercent: macePercent,
                             preOpSentence: preOpSentence,
                             recommendations: recommendations,
                             hideDetails: isEmergencySurgery || hasActiveCardiacConditions)
                    .presentationDetents([.medium, .large]) // draggable sheet
            }
        }
    }

    // MARK: - Surgery Risk Section
    private var surgeryRiskSection: some View {
        Section(header: Text("Surgical Risk Classification")) {
                            Picker("Type of Surgery (Select One)", selection: $selectedSurgeryRiskCategory) {
                                Text("Low-Risk (<1%)").tag(0)
                                Text("Intermediate-Risk (1–5%)").tag(1)
                                Text("High-Risk (>5%)").tag(2)
                            }
                            .pickerStyle(SegmentedPickerStyle())
                            
                            if selectedSurgeryRiskCategory == 0 {
                                Text("""
                                **Low-Risk Surgeries (<1%)**:
                                - Breast surgeries
                                - Dental procedures
                                - Endocrine (e.g. thyroid)
                                - Eye surgeries
                                - Asymptomatic carotid surgeries
                                - Minor gynecological
                                - Minor orthopedic
                                - Minor urological (e.g. TURP)
                                - Reconstructive
                                - Superficial surgeries
                                """)
                                .font(.footnote)
                            } else if selectedSurgeryRiskCategory == 1 {
                                Text("""
                                **Intermediate-Risk Surgeries (1–5%)**:
                                - Endovascular aneurysm repair
                                - Head and neck surgeries
                                - Renal transplant
                                - Non-major intrathoracic
                                - Major orthopedic
                                - Major neurological
                                - Major gynecological
                                - Major urological
                                - Intra-peritoneal (e.g. splenectomy, cholecystectomy)
                                - Symptomatic carotid surgeries
                                """)
                                .font(.footnote)
                            } else if selectedSurgeryRiskCategory == 2 {
                                Text("""
                                **High-Risk Surgeries (>5%)**:
                                - Aortic surgeries
                                - Major vascular procedures
                                - Duodeno-pancreatic surgeries
                                - Liver resection
                                - Esophagectomy
                                - Bowel perforation repair
                                - Adrenal resection
                                - Cystectomy
                                - Lung or liver transplants
                                - Pneumonectomy
                                """)
                                .font(.footnote)
                            }
                        }
    }

    // MARK: - Bottom Sheet
    private struct SummarySheet: View {
        let rcriPoints: Int
        let rcriClass: String
        let macePercent: Int
        let preOpSentence: String
        let recommendations: [String]
        let hideDetails: Bool

        var body: some View {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if !hideDetails {
                        Text("Risk of MACE Based on Combined Clinical and Surgical Risk")
                            .font(.headline)
                        Text("RCI: \(rcriPoints) points, \(rcriClass). Approximate \(macePercent)% 30‑day risk of death, MI, or cardiac arrest.")

                        Text("Pre‑Operative Summary")
                            .font(.headline)
                        Text(preOpSentence)
                    }

                    Text("Recommendations (guideline‑based)")
                        .font(.headline)
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(recommendations, id: \.self) { Text("• \($0)") }
                    }
                }
                .padding()
            }
        }
    }
}
