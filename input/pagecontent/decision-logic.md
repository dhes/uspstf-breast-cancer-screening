# Decision Support Logic

This page describes the decision support logic for breast cancer screening based on the [2024 USPSTF Breast Cancer Screening Recommendations](https://www.uspreventiveservicestaskforce.org/uspstf/recommendation/breast-cancer-screening).

## Overview

The decision logic implements age-based screening recommendations with different grades of evidence:
- **Grade B**: Strong recommendation (clear benefit)
- **Grade C**: Selective offering (individual decision)
- **Grade I**: Insufficient evidence

## Decision Table: Breast Cancer Screening Eligibility

This decision table determines whether a patient should be offered breast cancer screening based on the USPSTF 2024 recommendations.

**Trigger:** Patient presents for primary care visit

**Inputs:**
- Patient age (years)
- Patient gender
- Last mammogram date (if any)
- Average risk vs. high risk status

**Outputs:**
- Screening recommendation
- USPSTF Grade
- Guidance text for clinician

---

### Table 1: Breast Cancer Screening - Age-Based Recommendations

| Row | **Age** | **Gender** | **Last Mammogram** | **Risk Status** | **→ Recommendation** | **→ Grade** | **→ Guidance** |
|-----|---------|------------|-------------------|-----------------|---------------------|-------------|----------------|
| 1 | <40 | Female | Any | Average risk | No routine screening | N/A | USPSTF does not recommend routine screening for women under age 40 with average risk. |
| 2 | 40-49 | Female | None or >2 years ago | Average risk | **Discuss screening** (individual decision) | **C** | The decision to start screening before age 50 should be an individual one. Discuss the potential benefits and harms of mammography with the patient. Women who place a higher value on the potential benefit than the potential harms may choose to begin screening. |
| 3 | 40-49 | Female | <2 years ago | Average risk | No screening needed | N/A | Patient had recent mammogram within screening interval. Next screening due: [calculated date]. |
| 4 | 50-74 | Female | None or >2 years ago | Average risk | **Recommend screening** | **B** | The USPSTF recommends biennial screening mammography for women aged 50 to 74 years. |
| 5 | 50-74 | Female | <2 years ago | Average risk | No screening needed | N/A | Patient had recent mammogram within screening interval. Next screening due: [calculated date]. |
| 6 | ≥75 | Female | Any | Average risk | Insufficient evidence | **I** | The current evidence is insufficient to assess the balance of benefits and harms of screening mammography in women 75 years or older. Consider patient's overall health, life expectancy, and individual preferences. |
| 7 | Any | Male | Any | Any | Not applicable | N/A | These screening recommendations apply to women. Men with symptoms or high risk should be evaluated individually. |
| 8 | Any | Female | Any | **High risk** | Refer to specialist | N/A | Patient has high-risk factors (BRCA1/BRCA2 mutation, strong family history, etc.). Refer to breast cancer risk specialist or genetics counseling. Screening recommendations differ for high-risk patients. |

---

## Decision Logic Details

### Input Definitions

**Age:**
- Calculated as: Current date - Birth date (in years)
- Patient's age at time of encounter

**Gender:**
- Administrative gender from Patient resource
- Values: Female, Male, Other

**Last Mammogram Date:**
- Date of most recent screening mammogram
- Excludes diagnostic mammograms
- Search for: DiagnosticReport or Procedure with mammography codes

**Risk Status:**
- **Average risk**: No known risk factors beyond gender and age
- **High risk**: Any of the following:
  - BRCA1 or BRCA2 gene mutation (patient or first-degree relative)
  - Strong family history of breast cancer
  - History of chest radiation therapy (especially before age 30)
  - Personal history of breast cancer
  - Certain genetic syndromes (Li-Fraumeni, Cowden, etc.)

### Output Definitions

**Recommendation:**
- "Discuss screening" (Grade C)
- "Recommend screening" (Grade B)
- "Insufficient evidence" (Grade I)
- "No routine screening"
- "No screening needed" (recently screened)
- "Refer to specialist" (high risk)
- "Not applicable" (male patient)

**USPSTF Grade:**
- **A**: Strong recommendation (not used in breast cancer screening)
- **B**: Recommend - high certainty of moderate to substantial benefit
- **C**: Selective offering - small net benefit, individual decision
- **D**: Recommend against (not used in breast cancer screening)
- **I**: Insufficient evidence

**Guidance Text:**
- Patient-specific recommendation text
- Includes USPSTF grade
- Provides context for shared decision-making when applicable

---

## Screening Interval

**For average-risk women ages 40-74:**
- **Recommended interval**: Every 2 years (biennial)
- Calculate next screening due date: Last mammogram date + 2 years

---

## Exclusions and Special Cases

**Not covered by these recommendations:**
1. Women with high-risk factors (see above) - need specialized guidance
2. Women with current breast symptoms - need diagnostic evaluation, not screening
3. Women with history of breast cancer - need surveillance protocols, not routine screening
4. Supplemental screening (ultrasound, MRI, tomosynthesis) - insufficient evidence for routine use

**These cases should be managed outside this decision support logic.**

---

## References

1. U.S. Preventive Services Task Force. [Screening for Breast Cancer: US Preventive Services Task Force Recommendation Statement](https://www.uspreventiveservicestaskforce.org/uspstf/recommendation/breast-cancer-screening). JAMA. 2024;331(22):1918-1930.

2. USPSTF Breast Cancer Screening Final Recommendation Statement, April 30, 2024.

---

## Implementation Notes

**For developers:**
- This decision table will be implemented as:
  - **CQL Library**: `BreastCancerScreeningLogic.cql` (computable logic)
  - **PlanDefinition**: `BreastCancerScreeningPlanDefinition` (FHIR resource)
  - **ActivityDefinitions**: Order mammogram, patient education, referral

- Each table row becomes a CQL expression
- Guidance text becomes CommunicationRequest payload
- USPSTF grades are included in resource metadata

**Testing:**
- See [Test Data](test-data.html) for example test patients covering each row
- Each row should have at least one test case

---

## Future Enhancements (Not in v0.1)

Potential additions for future versions:
- Risk calculation models (Gail model, Tyrer-Cuzick)
- Dense breast notification and supplemental screening guidance
- Family history assessment tools
- Patient decision aids integration
- Shared decision-making documentation templates
