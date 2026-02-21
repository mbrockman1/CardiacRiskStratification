//
//  ContentView.swift
//  CardiacRiskStratification
//
//  Created by Michael Brockman on 12/29/24.
//

import SwiftUI

struct ContentView: View {
    // MARK: - Step States
    @State private var isEmergencySurgery: Bool = false
    @State private var hasActiveCardiacConditions: Bool = false
    
    // MARK: - RCRI Factors
    @State private var rcriHighRiskSurgery: Bool = false
    @State private var rcriIschemicHD: Bool = false
    @State private var rcriCHF: Bool = false
    @State private var rcriCerebroVD: Bool = false
    @State private var rcriDMInsulin: Bool = false
    @State private var rcriRenal: Bool = false
    
    // MARK: - Additional Risk Modifiers
    @State private var hasRiskModifiers: Bool = false
    
    // MARK: - Functional Capacity
    @State private var hasPoorFunctionalCapacity: Bool = false
    
    // MARK: - Further Testing
    @State private var furtherTestingImpactsDecision: Bool = false
    
    // MARK: - Biomarker / Additional Evaluation
    @State private var abnormalBiomarkers: Bool = false
    @State private var hasElevatedFindings: Bool = false
    
    // MARK: - Surgery Risk Category
    // 0 = Low, 1 = Intermediate, 2 = High
    @State private var selectedSurgeryRiskCategory: Int = 0
    
    // MARK: - Computed RCRI Points
    private var rcriPoints: Int {
        var points = 0
        if rcriHighRiskSurgery { points += 1 }
        if rcriIschemicHD       { points += 1 }
        if rcriCHF              { points += 1 }
        if rcriCerebroVD        { points += 1 }
        if rcriDMInsulin        { points += 1 }
        if rcriRenal            { points += 1 }
        return points
    }
    
    // MARK: - RCRI Class
    private var rcriClass: String {
        switch rcriPoints {
        case 0:
            return "Class I (Low Risk)"
        case 1:
            return "Class II (Moderate Risk)"
        case 2:
            return "Class III (High Risk)"
        default:
            return "Class IV (Very High Risk)"
        }
    }
    
    // MARK: - Computed Recommendation
    private var recommendation: String {
        // Step 1: Emergency surgery
        if isEmergencySurgery {
            return "Recommendation: Proceed directly to emergency surgery."
        }
        
        // Step 2: Active cardiac conditions
        if hasActiveCardiacConditions {
            return """
            Recommendation: Manage or stabilize active cardiac condition(s) before proceeding.
            Consider deferring surgery, noninvasive treatment, or palliative options.
            """
        }
        
        // No emergency & no active conditions => consider RCRI & next steps
        if rcriPoints == 0 && !hasRiskModifiers {
            // 0 points & no modifiers => low risk
            return "Recommendation: Low RCRI risk (Class I). Proceed to surgery."
        }
        
        // For RCRI >= 1 or risk modifiers => evaluate functional capacity
        if !hasPoorFunctionalCapacity {
            // Good capacity (≥4 METs)
            return """
            Recommendation: Functional capacity appears good.
            Generally proceed with surgery unless other clinical variables suggest high risk.
            """
        } else {
            // Poor capacity (<4 METs)
            if !furtherTestingImpactsDecision {
                return """
                Recommendation: Further testing will not change management.
                Proceed to surgery or consider alternative strategies (deferral, noninvasive approach, palliation).
                """
            } else {
                // Further testing indicated
                if !abnormalBiomarkers {
                    return """
                    Recommendation: Biomarkers are normal.
                    Proceed to surgery unless other concerns arise.
                    """
                } else {
                    // Abnormal biomarkers => Additional evaluation
                    if !hasElevatedFindings {
                        return "Recommendation: Evaluation suggests low-risk findings. Proceed to surgery."
                    } else {
                        return """
                        Recommendation: Elevated-risk findings.
                        Consider deferring surgery or treating underlying issues first.
                        If proceeding, consider postoperative troponin surveillance.
                        """
                    }
                }
            }
        }
    }
    
    // MARK: - Body
    var body: some View {
        NavigationView {
            Form {
                // STEP 1: Urgency of Surgery
                Section(header: Text("Step 1: Urgency of Surgery")) {
                    Picker("Is it emergency surgery?", selection: $isEmergencySurgery) {
                        Text("No").tag(false)
                        Text("Yes").tag(true)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }
                
                // STEP 2: Active Cardiac Conditions
                if !isEmergencySurgery {
                    Section(header: Text("Step 2: Active Cardiac Conditions")) {
                        Picker("Any active cardiac conditions?", selection: $hasActiveCardiacConditions) {
                            Text("No").tag(false)
                            Text("Yes").tag(true)
                        }
                        .pickerStyle(SegmentedPickerStyle())
                    }
                }
                
                // STEP 3: RCRI (only if not emergency & no active conditions)
                if !isEmergencySurgery && !hasActiveCardiacConditions {
                    // 3A
                    Section(header: Text("Step 3A: Revised Cardiac Risk Index (RCRI)")) {
                        Text("""
                        Class I (Low Risk): 0 points
                        Class II (Moderate Risk): 1 point
                        Class III (High Risk): 2 points
                        Class IV (Very High Risk): 3+ points

                        Factors (1 point each):
                        - High-risk surgery (intraperitoneal, intrathoracic, or suprainguinal vascular)
                        - Ischemic heart disease
                        - Congestive heart failure
                        - Cerebrovascular disease
                        - Diabetes on insulin
                        - Renal insufficiency (Cr >2 mg/dL or dialysis)
                        """)
                        .font(.footnote)
                        
                        // Each factor is a yes/no
                        Picker("High-risk surgery?", selection: $rcriHighRiskSurgery) {
                            Text("No").tag(false)
                            Text("Yes").tag(true)
                        }
                        .pickerStyle(SegmentedPickerStyle())
                        
                        Picker("Ischemic heart disease?", selection: $rcriIschemicHD) {
                            Text("No").tag(false)
                            Text("Yes").tag(true)
                        }
                        .pickerStyle(SegmentedPickerStyle())
                        
                        Picker("Congestive heart failure?", selection: $rcriCHF) {
                            Text("No").tag(false)
                            Text("Yes").tag(true)
                        }
                        .pickerStyle(SegmentedPickerStyle())
                        
                        Picker("Cerebrovascular disease?", selection: $rcriCerebroVD) {
                            Text("No").tag(false)
                            Text("Yes").tag(true)
                        }
                        .pickerStyle(SegmentedPickerStyle())
                        
                        Picker("Diabetes on insulin?", selection: $rcriDMInsulin) {
                            Text("No").tag(false)
                            Text("Yes").tag(true)
                        }
                        .pickerStyle(SegmentedPickerStyle())
                        
                        Picker("Renal insufficiency?", selection: $rcriRenal) {
                            Text("No").tag(false)
                            Text("Yes").tag(true)
                        }
                        .pickerStyle(SegmentedPickerStyle())
                        
                        // Display the computed points & class
                        Text("RCRI Points: \(rcriPoints)")
                            .bold()
                        Text("RCRI Classification: \(rcriClass)")
                            .font(.subheadline)
                            .foregroundColor(.blue)
                    }
                    
                    // 3B: Additional Risk Modifiers
                    Section(header: Text("Step 3B: Additional Risk Modifiers")) {
                        Picker("Any additional risk modifiers?", selection: $hasRiskModifiers) {
                            Text("No").tag(false)
                            Text("Yes").tag(true)
                        }
                        .pickerStyle(SegmentedPickerStyle())
                    }
                }
                
                // STEP 5: Functional Capacity
                if !isEmergencySurgery && !hasActiveCardiacConditions {
                    Section(header: Text("Step 5: Assess Functional Capacity")) {
                        Picker("Poor (<4 METs) or unknown capacity?", selection: $hasPoorFunctionalCapacity) {
                            Text("No").tag(false)
                            Text("Yes").tag(true)
                        }
                        .pickerStyle(SegmentedPickerStyle())
                    }
                }
                
                // STEP 6: Additional Testing Utility
                if hasPoorFunctionalCapacity {
                    Section(header: Text("Step 6: Additional Testing Utility")) {
                        Picker("Will further testing change management?", selection: $furtherTestingImpactsDecision) {
                            Text("No").tag(false)
                            Text("Yes").tag(true)
                        }
                        .pickerStyle(SegmentedPickerStyle())
                    }
                }
                
                // STEP 7: Biomarkers
                if hasPoorFunctionalCapacity && furtherTestingImpactsDecision {
                    Section(header: Text("Step 7: Biomarkers")) {
                        Picker("Abnormal biomarkers?", selection: $abnormalBiomarkers) {
                            Text("No").tag(false)
                            Text("Yes").tag(true)
                        }
                        .pickerStyle(SegmentedPickerStyle())
                    }
                }
                
                // STEP 8: Additional Evaluation
                if hasPoorFunctionalCapacity && furtherTestingImpactsDecision && abnormalBiomarkers {
                    Section(header: Text("Step 8: Additional Evaluation Results")) {
                        Picker("Elevated-risk findings?", selection: $hasElevatedFindings) {
                            Text("No").tag(false)
                            Text("Yes").tag(true)
                        }
                        .pickerStyle(SegmentedPickerStyle())
                    }
                }
                
                // SURGERY RISK CATEGORIES
                Section(header: Text("Surgical Risk Classification")) {
                    Picker("Type of Surgery (Select One)", selection: $selectedSurgeryRiskCategory) {
                        Text("Low-Risk (<1%)").tag(0)
                        Text("Intermediate-Risk (1–5%)").tag(1)
                        Text("High-Risk (>5%)").tag(2)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    
                    // Display bullet points based on selection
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
            .navigationTitle("Periop CV Risk")
            // Float the recommendation at the bottom using safeAreaInset
            .safeAreaInset(edge: .bottom) {
                // A background view with the dynamic recommendation
                VStack {
                    Divider()
                    Text(recommendation)
                        .foregroundColor(.blue)
                        .font(.body)
                        .padding()
                }
                .frame(maxWidth: .infinity)
                .background(.thinMaterial) // or Color(UIColor.systemBackground)
            }
        }
    }
}

#Preview {
    ContentView()
}
