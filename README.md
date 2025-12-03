# Breast Cancer Screening Clinical Decision Support

A FHIR Implementation Guide (IG) providing computable breast cancer screening recommendations for point-of-care clinical decision support.

## About

This IG implements the [2024 USPSTF Breast Cancer Screening Recommendations](https://www.uspreventiveservicestaskforce.org/uspstf/recommendation/breast-cancer-screening) using:
- **FHIR R4** (Fast Healthcare Interoperability Resources)
- **CPG-on-FHIR** (Clinical Practice Guidelines on FHIR)
- **CQL** (Clinical Quality Language)

**Status:** Early development (v0.1.0)
**Publisher:** Dan Heslinga, MD
**License:** CC0-1.0 (Public Domain)

> **Disclaimer:** This is an independent implementation of USPSTF recommendations and is not officially endorsed by the U.S. Preventive Services Task Force.

## Purpose

Currently, USPSTF recommendations exist only in narrative form. This project makes them **computable** and **executable** so that:
- EHR systems can provide real-time screening alerts
- Clinical decision support systems can evaluate patient eligibility
- Quality measurement can be automated
- Recommendations can be tested and validated

## What's Included

- **PlanDefinitions** - Decision logic for screening recommendations
- **CQL Libraries** - Age-based and risk-stratified logic
- **ActivityDefinitions** - Actionable recommendations (order mammogram, discuss risks, etc.)
- **Test Patients** - Example scenarios for validation
- **Documentation** - Implementation guidance and examples

## USPSTF 2024 Recommendations Implemented

| Age Group | Recommendation | Grade |
|-----------|---------------|-------|
| 40-49 years | Shared decision-making (individual choice) | C |
| 50-74 years | Biennial screening mammography | B |
| 75+ years | Insufficient evidence | I |

## Quick Start

Coming soon - deployment guide for HAPI FHIR and CDS Hooks integration.

## Building the IG

```bash
# Update the IG publisher
./_updatePublisher.sh  # or .bat on Windows

# Build the IG
./_genonce.sh  # or .bat on Windows
```

## Contributing

This is an open-source project welcoming contributions. See [issues](https://github.com/dhes/uspstf-breast-cancer-screening/issues) for current work.

## Contact

- **GitHub:** https://github.com/dhes/uspstf-breast-cancer-screening
- **Issues:** https://github.com/dhes/uspstf-breast-cancer-screening/issues

## Acknowledgments

Based on USPSTF breast cancer screening recommendations and inspired by the WHO SMART Guidelines methodology.
