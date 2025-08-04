# Blockchain-Based Supply Chain Transparency for Conflict Minerals

A comprehensive system of Clarity smart contracts designed to ensure transparency and accountability in the supply chain of conflict minerals (gold, tin, tantalum, and tungsten), preventing the funding of armed conflicts.

## System Overview

This system consists of five interconnected smart contracts that work together to create an immutable record of mineral sourcing, processing, and distribution:

### 1. Mine Origin Verification Contract (\`mine-origin.clar\`)
- Records the geographical source of minerals
- Verifies mine certification status
- Tracks extraction dates and quantities
- Ensures minerals are not from conflict zones

### 2. Due Diligence Tracking Contract (\`due-diligence.clar\`)
- Verifies company compliance with due diligence requirements
- Records audit results and certifications
- Tracks remediation actions for non-compliant sources
- Maintains company responsibility records

### 3. Smelter Certification Contract (\`smelter-certification.clar\`)
- Certifies smelters as responsible and ethical
- Records smelter audit results
- Tracks certification expiration dates
- Maintains smelter compliance history

### 4. Chain of Custody Tracking Contract (\`chain-of-custody.clar\`)
- Tracks mineral movement through the supply chain
- Records transfers between entities
- Maintains custody chain integrity
- Links minerals to their origins

### 5. Public Reporting Contract (\`public-reporting.clar\`)
- Provides consumer-facing information
- Generates transparency reports
- Allows public verification of mineral origins
- Maintains product-to-source mappings

## Key Features

- **Immutable Records**: All data is stored on the blockchain, ensuring tamper-proof records
- **Transparency**: Public access to mineral origin and supply chain information
- **Compliance Tracking**: Automated verification of due diligence requirements
- **Real-time Updates**: Live tracking of minerals through the supply chain
- **Consumer Access**: Easy verification of product mineral sources

## Mineral Types Supported

- **Gold (AU)**: Precious metal commonly used in electronics and jewelry
- **Tin (SN)**: Essential for soldering in electronics manufacturing
- **Tantalum (TA)**: Critical for capacitors in electronic devices
- **Tungsten (W)**: Used in various industrial applications

## Data Structures

### Mine Record
- Mine ID and location coordinates
- Certification status and authority
- Mineral types and quantities
- Extraction dates and compliance status

### Company Record
- Company registration and contact information
- Due diligence certification status
- Audit history and compliance scores
- Remediation actions and timelines

### Smelter Record
- Smelter identification and location
- Certification status and expiration
- Processing capacity and mineral types
- Audit results and compliance history

### Custody Record
- Unique batch identifiers
- Transfer timestamps and parties
- Quantity and quality measurements
- Chain of custody verification

## Usage Scenarios

1. **Mining Companies**: Register mines and record mineral extractions
2. **Smelters**: Obtain certification and record processing activities
3. **Manufacturers**: Verify mineral sources and maintain compliance
4. **Consumers**: Check product mineral origins and ethical sourcing
5. **Regulators**: Monitor industry compliance and investigate violations

## Compliance Standards

The system supports compliance with:
- Dodd-Frank Act Section 1502
- EU Conflict Minerals Regulation
- OECD Due Diligence Guidance
- Responsible Minerals Initiative (RMI) standards

## Getting Started

1. Deploy all five contracts to the Stacks blockchain
2. Register authorized entities (mines, smelters, companies)
3. Begin recording mineral extractions and transfers
4. Use public reporting functions for transparency

## Testing

The system includes comprehensive tests using Vitest to ensure:
- Contract functionality and edge cases
- Data integrity and validation
- Access control and permissions
- Integration between contract functions

## Security Considerations

- Only authorized entities can update records
- All transactions are logged and immutable
- Multi-signature requirements for critical operations
- Regular audit trails and compliance checks
