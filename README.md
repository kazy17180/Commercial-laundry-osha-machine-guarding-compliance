# Commercial Laundry OSHA Machine Guarding Compliance

A blockchain-based industrial safety platform built on Stacks that verifies equipment guards, trains workers, documents hazards, and prevents mechanical hazard injuries in commercial laundry facilities.

## Overview

Commercial laundries operate dangerous machinery including industrial washers, dryers, ironers, and folders that present serious mechanical hazards. This smart contract system provides comprehensive OSHA compliance management for machine guarding requirements under 29 CFR 1910.212, enabling:

- Equipment guard inspection tracking
- Worker safety training certification
- Hazard documentation and remediation
- Compliance audit trails
- Injury prevention workflows

## Problem Statement

Commercial laundry facilities face critical machine guarding compliance challenges:

1. **Mechanical Hazards**: Nip points, rotating parts, and moving machinery present amputation risks
2. **Inspection Gaps**: Inconsistent or incomplete guard verification processes
3. **Training Deficiencies**: Inadequate documentation of worker safety training
4. **Compliance Violations**: OSHA citations for missing or inadequate machine guards
5. **Injury Risk**: Worker injuries from unguarded or improperly guarded equipment

## Solution

This smart contract platform provides:

- **Immutable Inspection Records**: Every equipment check recorded on-chain
- **Training Certification**: Verifiable worker safety training completion
- **Hazard Tracking**: Document and remediate identified safety issues
- **Compliance Dashboard**: Real-time visibility into facility safety status
- **Audit Trail**: Complete history for OSHA inspections and investigations

## Features

### Core Functionality

- **Equipment Registration**: Initialize machinery with guard requirements
- **Inspection Logging**: Record guard verification checks with findings
- **Training Management**: Track worker safety training and certifications
- **Hazard Documentation**: Flag and monitor safety issues until resolved
- **Compliance Reporting**: Generate audit-ready documentation
- **Remediation Tracking**: Monitor corrective action completion

### Safety Features

- Role-based access control (worker, supervisor, safety manager, admin)
- Automated hazard alerting for critical issues
- Training expiration tracking
- Equipment lockout/tagout integration
- Injury prevention metrics

### Compliance Support

- OSHA 29 CFR 1910.212 (Machine Guarding)
- OSHA 29 CFR 1910.147 (Lockout/Tagout)
- State workplace safety regulations
- Industry best practices (ANSI B11 standards)

## Architecture

### Smart Contract Components

- **Equipment Registry**: Machine inventory and guard requirements
- **Inspection Ledger**: Complete guard verification history
- **Training Records**: Worker certification tracking
- **Hazard Tracker**: Safety issue identification and resolution
- **Access Control**: Permission management system

### Data Structures

- **Equipment Records**: Machine type, guard requirements, location, status
- **Inspection Logs**: Inspector, findings, compliance status, timestamp
- **Training Certificates**: Worker, course type, completion date, expiration
- **Hazard Reports**: Severity, description, remediation status

## Use Cases

### 1. Daily Equipment Inspection
Safety supervisors perform pre-shift guard checks, recording compliance status on-chain for each machine.

### 2. Worker Training Certification
New employees complete machine guarding training, with certification recorded immutably on blockchain.

### 3. Hazard Identification and Remediation
Inspector identifies missing guard, logs hazard, maintenance remediates issue, supervisor verifies and closes.

### 4. OSHA Compliance Audit
Auditors access complete inspection and training records demonstrating ongoing compliance program.

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Token Standard**: None (compliance tracking only)
- **Access Control**: Principal-based permissions

## Contract Functions

### Public Functions
- `register-equipment`: Initialize new machinery
- `record-inspection`: Log guard verification check
- `certify-training`: Record worker training completion
- `flag-hazard`: Report safety issue
- `remediate-hazard`: Mark corrective action complete
- `grant-access`: Assign user permissions
- `deactivate-equipment`: Remove machine from service

### Read-Only Functions
- `get-equipment-info`: Retrieve machine metadata
- `get-inspection-history`: Query verification logs
- `get-training-status`: Check worker certifications
- `get-hazard-details`: View safety issue information
- `get-access-level`: Check user permissions
- `is-equipment-compliant`: Verify guard status

## Installation

```bash
# Clone repository
git clone https://github.com/[username]/Commercial-laundry-osha-machine-guarding-compliance.git

# Navigate to project
cd Commercial-laundry-osha-machine-guarding-compliance

# Install dependencies
npm install

# Run tests
npm test
```

## Development

### Prerequisites
- Clarinet CLI
- Node.js 16+
- Stacks wallet

### Local Testing

```bash
# Check contract syntax
clarinet check

# Run test suite
clarinet test

# Start local devnet
clarinet integrate
```

## Deployment

### Testnet
```bash
clarinet deployment generate --testnet
clarinet deployment apply --testnet
```

### Mainnet
```bash
clarinet deployment generate --mainnet
clarinet deployment apply --mainnet
```

## Security Considerations

- **Data Privacy**: No PII stored on-chain, only worker IDs
- **Access Control**: Strict role-based permissions required
- **Audit Integrity**: Immutable logs prevent tampering
- **Key Management**: Secure principal/wallet handling essential

## Regulatory Compliance

This system supports compliance with:

- **OSHA 29 CFR 1910.212**: Machine guarding requirements
- **OSHA 29 CFR 1910.147**: Control of hazardous energy (lockout/tagout)
- **ANSI B11 Standards**: Machine tool safety
- **State Regulations**: Workplace safety requirements

## Roadmap

- [ ] Integration with lockout/tagout systems
- [ ] Mobile app for field inspections
- [ ] Automated training expiration alerts
- [ ] Photo/video evidence attachment via IPFS
- [ ] Predictive maintenance integration

## Contributing

Contributions welcome! Please review our contributing guidelines and submit pull requests for review.

## License

MIT License - see LICENSE file for details

## Support

For questions or issues:
- GitHub Issues: [Project Issues](https://github.com/[username]/Commercial-laundry-osha-machine-guarding-compliance/issues)
- Email: support@example.com

## Disclaimer

This software is provided for informational purposes. Users are responsible for ensuring compliance with all applicable OSHA regulations, state laws, and organizational policies. Not intended as legal or regulatory advice.

---

**Built with Clarity on Stacks** | **Protecting Industrial Workers**
