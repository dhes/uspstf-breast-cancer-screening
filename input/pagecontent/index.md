<div>
<p>This implementation guide is in early development (v0.1.0).</p>
<p>Content is for demonstration and testing purposes only.</p>
<p><strong>This is an independent implementation and is not officially endorsed by the U.S. Preventive Services Task Force.</strong></p>
</div>{:.stu-note}


### Summary

This implementation guide provides a computable, FHIR-based representation of the [2024 USPSTF Breast Cancer Screening Recommendations](https://www.uspreventiveservicestaskforce.org/uspstf/recommendation/breast-cancer-screening) for point-of-care clinical decision support.

**Purpose:** Enable real-time screening recommendations in EHR systems using standards-based clinical decision support.

**Guideline Source:** U.S. Preventive Services Task Force (USPSTF) Breast Cancer Screening Recommendation Statement (April 2024)

**Scope:** Age-based screening recommendations for average-risk women ages 40-74 years.

### Key Recommendations Implemented

| Age Group | Recommendation | Grade |
|-----------|---------------|-------|
| **40-49 years** | The decision to start screening before age 50 should be an individual one. Discuss benefits and harms with the patient. | **C** |
| **50-74 years** | Recommend biennial screening mammography. | **B** |
| **75+ years** | Current evidence is insufficient to assess the balance of benefits and harms. | **I** |

### What This IG Provides

**Computable Artifacts:**
- **PlanDefinitions** - Age-based screening logic using CPG-on-FHIR patterns
- **CQL Libraries** - Clinical Quality Language decision logic
- **ActivityDefinitions** - Actionable recommendations (order mammogram, patient education)
- **Test Patients** - Example scenarios for validation

**Standards Used:**
- FHIR R4 (Fast Healthcare Interoperability Resources)
- CPG-on-FHIR (Clinical Practice Guidelines)
- CQL (Clinical Quality Language)

### About this Implementation Guide

This implementation guide follows [HL7 CPG knowledge representation levels](https://hl7.org/fhir/uv/cpg/documentation-approach-06-01-levels-of-knowledge-representation.html):

- **L1: Narrative** - USPSTF 2024 Recommendation Statement
- **L2: Semi-structured** - Decision tables (see [Decision Logic](decision-logic.html))
- **L3: Structured/Computable** - FHIR PlanDefinitions and CQL (this IG)
- **L4: Executable** - Deployment guides and reference implementations

**Navigation:**
- [Decision Logic](decision-logic.html) - Decision tables and screening algorithms
- [Test Data](test-data.html) - Example test patients
- [Artifacts](artifacts.html) - All FHIR resources (PlanDefinitions, Libraries, etc.)
- [Downloads](downloads.html) - Complete offline copy

### Deployment

This IG is designed to integrate with:
- **FHIR Servers** via PlanDefinition `$apply` operation
- **CDS Hooks** for EHR integration
- **SMART on FHIR** apps for patient-facing tools

See [Testing](testing.html) for deployment examples with HAPI FHIR.

### Disclaimer

This is an independent, open-source implementation of published USPSTF recommendations. It is provided "as-is" for research, testing, and implementation purposes. This implementation guide is not officially endorsed by the U.S. Preventive Services Task Force.

Clinical users should always refer to the [official USPSTF recommendation](https://www.uspreventiveservicestaskforce.org/uspstf/recommendation/breast-cancer-screening) and use clinical judgment.

### Dependencies

{% include dependency-table-short.xhtml %}

### Cross Version Analysis

{% include cross-version-analysis.xhtml %}

### Global Profiles

{% include globals-table.xhtml %}

### IP Statements

{% include ip-statements.xhtml %}
