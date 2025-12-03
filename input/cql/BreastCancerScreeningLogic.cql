/*
 * Library: BreastCancerScreeningLogic
 *
 * Description: Clinical decision support logic for breast cancer screening
 * based on USPSTF 2024 recommendations
 *
 * Implements age-based screening recommendations with USPSTF grades:
 * - Grade B: Ages 50-74, recommend biennial screening
 * - Grade C: Ages 40-49, individual decision (discuss with patient)
 * - Grade I: Ages 75+, insufficient evidence
 *
 * Reference: https://www.uspreventiveservicestaskforce.org/uspstf/recommendation/breast-cancer-screening
 */

library BreastCancerScreeningLogic version '0.1.0'

using FHIR version '4.0.1'

include FHIRHelpers version '4.0.1'

// Value sets and code systems
codesystem "LOINC": 'http://loinc.org'
codesystem "SNOMED-CT": 'http://snomed.info/sct'
codesystem "AdministrativeGender": 'http://hl7.org/fhir/administrative-gender'

// Mammography screening codes
valueset "Mammography Screening": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.108.12.1018'

// High-risk indicators
valueset "BRCA Gene Mutations": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1476'
valueset "Personal History of Breast Cancer": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.113.12.1002'

// Context
context Patient

// ============================================================================
// INPUT CALCULATIONS
// ============================================================================

/*
 * Patient Age in Years
 */
define "Patient Age":
  AgeInYears()

/*
 * Patient is Female
 */
define "Is Female":
  Patient.gender = 'female'

/*
 * Patient is Male
 */
define "Is Male":
  Patient.gender = 'male'

/*
 * Most Recent Mammogram
 * Returns the most recent screening mammogram (not diagnostic)
 */
define "Most Recent Mammogram":
  Last(
    [DiagnosticReport: "Mammography Screening"] MammogramReport
      where MammogramReport.status in {'final', 'amended', 'corrected'}
      sort by (issued as FHIR.dateTime)
  )

/*
 * Last Mammogram Date
 */
define "Last Mammogram Date":
  "Most Recent Mammogram".issued

/*
 * Had Mammogram in Past 2 Years
 * Screening interval is biennial (every 2 years)
 */
define "Had Mammogram in Past 2 Years":
  "Last Mammogram Date" is not null
    and "Last Mammogram Date" 2 years or less before Today()

/*
 * Is High Risk
 * High-risk factors that exclude patient from average-risk screening recommendations
 */
define "Is High Risk":
  "Has BRCA Mutation"
    or "Has Personal History of Breast Cancer"
    or "Has Strong Family History"
    // Add other high-risk indicators as needed

define "Has BRCA Mutation":
  exists(
    [Observation: "BRCA Gene Mutations"] BRCATest
      where BRCATest.value as CodeableConcept is not null
        and BRCATest.status in {'final', 'amended', 'corrected'}
  )

define "Has Personal History of Breast Cancer":
  exists(
    [Condition: "Personal History of Breast Cancer"] History
      where History.clinicalStatus ~ "active"
        or History.clinicalStatus ~ "inactive"
  )

define "Has Strong Family History":
  exists(
    [FamilyMemberHistory] FamilyHistory
      where exists(
        FamilyHistory.condition Condition
          where Condition.code.coding.exists(
            C where C.system = 'http://snomed.info/sct'
              and C.code = '254837009'  // Malignant neoplasm of breast
          )
      )
      and FamilyHistory.relationship.coding.exists(
        R where R.code in {'FTH', 'MTH', 'SIS'}  // First-degree relatives
      )
  )

// ============================================================================
// DECISION LOGIC - Maps to L2 Decision Table Rows
// ============================================================================

/*
 * ROW 1: Age <40, Female, Average Risk
 * Output: No routine screening recommended
 */
define "Age Under 40 No Screening":
  "Is Female"
    and "Patient Age" < 40
    and not "Is High Risk"

define "Age Under 40 Guidance":
  'USPSTF does not recommend routine screening for women under age 40 with average risk. Women with high-risk factors should be evaluated individually.'

/*
 * ROW 2: Age 40-49, Female, Due for screening, Average Risk
 * Output: Discuss screening (individual decision) - Grade C
 */
define "Age 40-49 Discuss Screening":
  "Is Female"
    and "Patient Age" >= 40
    and "Patient Age" <= 49
    and not "Had Mammogram in Past 2 Years"
    and not "Is High Risk"

define "Age 40-49 Discuss Screening Guidance":
  'The decision to start screening before age 50 should be an individual one. Discuss the potential benefits and harms of mammography with the patient. Women who place a higher value on the potential benefit than the potential harms may choose to begin screening. (USPSTF Grade C)'

/*
 * ROW 3: Age 40-49, Female, Recently screened
 * Output: No screening needed (interval not met)
 */
define "Age 40-49 Recently Screened":
  "Is Female"
    and "Patient Age" >= 40
    and "Patient Age" <= 49
    and "Had Mammogram in Past 2 Years"
    and not "Is High Risk"

define "Age 40-49 Recently Screened Guidance":
  'Patient had recent mammogram within screening interval. Next screening due: '
    + ToString("Last Mammogram Date" + 2 years)

/*
 * ROW 4: Age 50-74, Female, Due for screening, Average Risk
 * Output: Recommend screening - Grade B
 */
define "Age 50-74 Recommend Screening":
  "Is Female"
    and "Patient Age" >= 50
    and "Patient Age" <= 74
    and not "Had Mammogram in Past 2 Years"
    and not "Is High Risk"

define "Age 50-74 Recommend Screening Guidance":
  'The USPSTF recommends biennial screening mammography for women aged 50 to 74 years. (USPSTF Grade B)'

/*
 * ROW 5: Age 50-74, Female, Recently screened
 * Output: No screening needed (interval not met)
 */
define "Age 50-74 Recently Screened":
  "Is Female"
    and "Patient Age" >= 50
    and "Patient Age" <= 74
    and "Had Mammogram in Past 2 Years"
    and not "Is High Risk"

define "Age 50-74 Recently Screened Guidance":
  'Patient had recent mammogram within screening interval. Next screening due: '
    + ToString("Last Mammogram Date" + 2 years)

/*
 * ROW 6: Age 75+, Female
 * Output: Insufficient evidence - Grade I
 */
define "Age 75 Plus Insufficient Evidence":
  "Is Female"
    and "Patient Age" >= 75

define "Age 75 Plus Guidance":
  'The current evidence is insufficient to assess the balance of benefits and harms of screening mammography in women 75 years or older. Consider the patient\'s overall health, life expectancy, and individual preferences. (USPSTF Grade I)'

/*
 * ROW 7: Male patient
 * Output: Not applicable
 */
define "Male Patient Not Applicable":
  "Is Male"

define "Male Patient Guidance":
  'These screening recommendations apply to women. Men with breast symptoms or high-risk factors should be evaluated individually.'

/*
 * ROW 8: High-risk patient
 * Output: Refer to specialist
 */
define "High Risk Refer to Specialist":
  "Is Female"
    and "Is High Risk"

define "High Risk Guidance":
  'Patient has high-risk factors (BRCA1/BRCA2 mutation, strong family history, personal history of breast cancer, etc.). Refer to breast cancer risk specialist or genetics counseling. Screening recommendations differ for high-risk patients.'

// ============================================================================
// PRIMARY OUTPUT - Determines which recommendation applies
// ============================================================================

/*
 * Screening Recommendation
 * Returns the applicable recommendation for this patient
 */
define "Recommendation":
  case
    when "High Risk Refer to Specialist" then 'Refer to specialist'
    when "Male Patient Not Applicable" then 'Not applicable'
    when "Age 50-74 Recommend Screening" then 'Recommend screening (Grade B)'
    when "Age 50-74 Recently Screened" then 'No screening needed (recently screened)'
    when "Age 40-49 Discuss Screening" then 'Discuss screening (Grade C)'
    when "Age 40-49 Recently Screened" then 'No screening needed (recently screened)'
    when "Age 75 Plus Insufficient Evidence" then 'Insufficient evidence (Grade I)'
    when "Age Under 40 No Screening" then 'No routine screening'
    else 'No recommendation'
  end

/*
 * Guidance Text
 * Returns patient-specific guidance text
 */
define "Guidance":
  case
    when "High Risk Refer to Specialist" then "High Risk Guidance"
    when "Male Patient Not Applicable" then "Male Patient Guidance"
    when "Age 50-74 Recommend Screening" then "Age 50-74 Recommend Screening Guidance"
    when "Age 50-74 Recently Screened" then "Age 50-74 Recently Screened Guidance"
    when "Age 40-49 Discuss Screening" then "Age 40-49 Discuss Screening Guidance"
    when "Age 40-49 Recently Screened" then "Age 40-49 Recently Screened Guidance"
    when "Age 75 Plus Insufficient Evidence" then "Age 75 Plus Guidance"
    when "Age Under 40 No Screening" then "Age Under 40 Guidance"
    else ''
  end

/*
 * Has Recommendation
 * Boolean indicating whether a recommendation is available
 */
define "Has Recommendation":
  "Recommendation" is not null and "Recommendation" != 'No recommendation'

/*
 * USPSTF Grade
 * Returns the applicable USPSTF grade
 */
define "USPSTF Grade":
  case
    when "Age 50-74 Recommend Screening" then 'B'
    when "Age 40-49 Discuss Screening" then 'C'
    when "Age 75 Plus Insufficient Evidence" then 'I'
    else null
  end

/*
 * Should Order Mammogram
 * Boolean indicating whether to generate mammogram order
 */
define "Should Order Mammogram":
  "Age 50-74 Recommend Screening"

/*
 * Should Provide Patient Education
 * Boolean indicating whether to provide decision aid
 */
define "Should Provide Patient Education":
  "Age 40-49 Discuss Screening"

/*
 * Should Refer to Specialist
 * Boolean indicating whether to generate referral
 */
define "Should Refer to Specialist":
  "High Risk Refer to Specialist"

// ============================================================================
// HELPER FUNCTIONS
// ============================================================================

/*
 * Next Screening Due Date
 * Calculates when next screening is due (2 years from last)
 */
define "Next Screening Due Date":
  if "Last Mammogram Date" is not null
  then "Last Mammogram Date" + 2 years
  else null
