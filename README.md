# GrantStack

A decentralized bounty system for grant allocation frameworks, enabling non-profit communities to fund and organizations to implement innovative grant distribution mechanisms on the Stacks blockchain.

## Overview

GrantStack facilitates a marketplace where non-profit communities can post bounties for grant allocation frameworks they need, and organizations can submit implementations to claim those bounties. By leveraging blockchain technology, the system ensures transparent funding, verifiable submissions, and automated payment distribution.

## Features

- **Bounty Creation**: Communities can create bounties with STX rewards for specific grant allocation frameworks
- **Framework Submission**: Organizations can submit their framework implementations for review
- **Decentralized Approval**: Bounty creators have full control over approving submissions
- **Automated Payments**: Smart contract automatically transfers bounty rewards upon approval
- **Bounty Management**: Creators can cancel unclaimed bounties and receive refunds
- **Community Registry**: Organizations can register as community members
- **Transparent Tracking**: All bounties, submissions, and transactions are recorded on-chain
- **Immutable Records**: Framework implementations are permanently linked to approved bounties

## Technical Specifications

### Blockchain Platform
- **Network**: Stacks Blockchain
- **Language**: Clarity
- **Version**: 1.0.0

### Contract Architecture

#### Data Structures

**Bounties Map**
```clarity
{
  creator: principal,
  title: (string-ascii 100),
  description: (string-utf8 500),
  amount: uint,
  claimed: bool,
  claimer: (optional principal),
  framework-url: (optional (string-utf8 200)),
  created-at: uint,
  claimed-at: (optional uint)
}
```

**Submissions Map**
```clarity
{
  framework-url: (string-utf8 200),
  description: (string-utf8 500),
  submitted-at: uint,
  approved: bool
}
```

**Community Members Map**
```clarity
{
  joined-at: uint,
  active: bool
}
```

#### Error Codes

- `u100` - Owner only operation
- `u101` - Resource not found
- `u102` - Resource already exists
- `u103` - Insufficient funds
- `u104` - Unauthorized access
- `u105` - Bounty already claimed
- `u106` - Bounty not active
- `u107` - Invalid amount

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v2.0.0 or higher
- [Node.js](https://nodejs.org/) v18.0.0 or higher
- [npm](https://www.npmjs.com/) or [yarn](https://yarnpkg.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd GrantStack
```

2. Install dependencies:
```bash
cd GrantStack_contract
npm install
```

3. Verify contract compilation:
```bash
clarinet check
```

4. Run tests:
```bash
npm test
```

## Usage Examples

### Creating a Bounty

Communities can create bounties by specifying a title, description, and STX amount:

```clarity
(contract-call? .GrantStack create-bounty
  "Quadratic Funding Framework"
  "We need a quadratic funding implementation for distributing grants to open-source projects"
  u1000000) ;; 1 STX = 1,000,000 microSTX
```

**Parameters:**
- `title` (string-ascii 100): Short title for the bounty
- `description` (string-utf8 500): Detailed requirements
- `amount` (uint): Bounty reward in microSTX

**Returns:** Bounty ID (uint)

### Submitting a Framework

Organizations submit their framework implementation:

```clarity
(contract-call? .GrantStack submit-framework
  u1 ;; bounty-id
  "https://github.com/org/framework"
  "Our quadratic funding implementation includes Sybil resistance and optimistic verification")
```

**Parameters:**
- `bounty-id` (uint): ID of the target bounty
- `framework-url` (string-utf8 200): URL to the implementation
- `description` (string-utf8 500): Implementation details

**Returns:** Boolean success indicator

### Approving a Submission

Bounty creators review and approve submissions:

```clarity
(contract-call? .GrantStack approve-submission
  u1 ;; bounty-id
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM) ;; organization principal
```

This action:
1. Marks the submission as approved
2. Updates the bounty as claimed
3. Transfers the bounty amount to the organization

### Canceling a Bounty

Creators can cancel unclaimed bounties:

```clarity
(contract-call? .GrantStack cancel-bounty u1)
```

This refunds the STX to the creator and prevents future submissions.

### Joining the Community

Organizations register as community members:

```clarity
(contract-call? .GrantStack join-community)
```

### Reading Bounty Information

Retrieve bounty details:

```clarity
(contract-call? .GrantStack get-bounty u1)
```

### Checking Submissions

View submission status:

```clarity
(contract-call? .GrantStack get-submission
  u1 ;; bounty-id
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM) ;; organization
```

### Getting Total Bounty Count

```clarity
(contract-call? .GrantStack get-bounty-count)
```

## Contract Functions Documentation

### Public Functions

#### create-bounty
Creates a new bounty and locks STX in the contract.

**Signature:**
```clarity
(define-public (create-bounty (title (string-ascii 100)) (description (string-utf8 500)) (amount uint)))
```

**Access:** Anyone
**Validation:** Amount must be greater than zero
**Side Effects:** Transfers STX from caller to contract

---

#### submit-framework
Submits a framework implementation for a bounty.

**Signature:**
```clarity
(define-public (submit-framework (bounty-id uint) (framework-url (string-utf8 200)) (description (string-utf8 500))))
```

**Access:** Anyone
**Validation:**
- Bounty must exist
- Bounty must not be claimed

**Side Effects:** Creates or updates submission record

---

#### approve-submission
Approves a submission and transfers the bounty to the organization.

**Signature:**
```clarity
(define-public (approve-submission (bounty-id uint) (organization principal)))
```

**Access:** Bounty creator only
**Validation:**
- Bounty must exist
- Submission must exist
- Bounty must not be claimed
- Caller must be bounty creator

**Side Effects:**
- Marks submission as approved
- Marks bounty as claimed
- Transfers STX to organization

---

#### cancel-bounty
Cancels a bounty and refunds the creator.

**Signature:**
```clarity
(define-public (cancel-bounty (bounty-id uint)))
```

**Access:** Bounty creator only
**Validation:**
- Bounty must exist
- Bounty must not be claimed
- Caller must be bounty creator

**Side Effects:**
- Marks bounty as claimed (to prevent submissions)
- Transfers STX back to creator

---

#### join-community
Registers the caller as a community member.

**Signature:**
```clarity
(define-public (join-community))
```

**Access:** Anyone
**Side Effects:** Creates or updates community member record

---

### Read-Only Functions

#### get-bounty
Returns bounty details by ID.

**Signature:**
```clarity
(define-read-only (get-bounty (bounty-id uint)))
```

**Returns:** Optional bounty record

---

#### get-submission
Returns submission details for a specific bounty and organization.

**Signature:**
```clarity
(define-read-only (get-submission (bounty-id uint) (organization principal)))
```

**Returns:** Optional submission record

---

#### get-bounty-count
Returns the total number of bounties created.

**Signature:**
```clarity
(define-read-only (get-bounty-count))
```

**Returns:** uint wrapped in response

---

#### is-community-member
Checks if an address is an active community member.

**Signature:**
```clarity
(define-read-only (is-community-member (address principal)))
```

**Returns:** Boolean

---

#### get-community-member
Returns community member details.

**Signature:**
```clarity
(define-read-only (get-community-member (address principal)))
```

**Returns:** Optional community member record

---

## Deployment Guide

### Testnet Deployment

1. Configure Clarinet settings:
```bash
cd GrantStack_contract
clarinet integrate
```

2. Update `Clarinet.toml` with network settings:
```toml
[network.testnet]
stacks_node_rpc_address = "https://api.testnet.hiro.so"
```

3. Deploy to testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p deployments/default.testnet-plan.yaml
```

### Mainnet Deployment

1. Generate mainnet deployment plan:
```bash
clarinet deployments generate --mainnet
```

2. Review the deployment plan in `deployments/default.mainnet-plan.yaml`

3. Deploy to mainnet:
```bash
clarinet deployments apply -p deployments/default.mainnet-plan.yaml
```

### Post-Deployment Verification

1. Verify contract deployment:
```bash
clarinet contracts check
```

2. Test read-only functions:
```bash
clarinet console
> (contract-call? .GrantStack get-bounty-count)
```

3. Create a test bounty to verify functionality

## Security Considerations

### Access Control
- **Bounty Approval**: Only the bounty creator can approve submissions, preventing unauthorized fund transfers
- **Bounty Cancellation**: Only the bounty creator can cancel and reclaim funds
- **Protected Funds**: All STX is locked in the contract until approval or cancellation

### Economic Security
- **No Double Claims**: Bounties can only be claimed once, enforced by the `claimed` flag
- **Atomic Operations**: Approval and payment occur in a single transaction
- **Amount Validation**: Zero or negative amounts are rejected

### Data Integrity
- **Immutable Records**: Bounty and submission data cannot be deleted, only updated
- **Block Height Tracking**: All events are timestamped with block heights
- **Optional Fields**: Framework URLs and claimer information are properly handled as optionals

### Known Limitations

1. **No Dispute Resolution**: The contract does not include a dispute mechanism if a creator refuses to approve valid submissions
2. **Single Winner**: Each bounty can only have one approved submission
3. **No Partial Payments**: Bounties cannot be split among multiple organizations
4. **No Deadline Enforcement**: Bounties do not have automatic expiration dates
5. **No Milestone Payments**: Payment is single-stage upon approval

### Best Practices

- **Due Diligence**: Bounty creators should thoroughly review submissions before approval
- **Clear Requirements**: Provide detailed descriptions to avoid misunderstandings
- **Framework Verification**: Verify framework URLs are accessible and functional
- **Amount Consideration**: Ensure bounty amounts are appropriate for the work required
- **Community Engagement**: Organizations should join the community registry for credibility

### Audit Status

This contract has not undergone a formal security audit. Users should:
- Test thoroughly on testnet before mainnet deployment
- Start with small bounty amounts to limit risk exposure
- Review all transactions carefully before signing
- Consider obtaining a professional audit for production use

## Testing

### Run Unit Tests

```bash
cd GrantStack_contract
npm test
```

### Run Tests with Coverage

```bash
npm run test:report
```

### Watch Mode for Development

```bash
npm run test:watch
```

### Test Coverage Areas

- Bounty creation with valid and invalid amounts
- Framework submission to existing and non-existing bounties
- Approval workflow with proper authorization
- Cancellation with refund verification
- Community member registration
- Read-only function responses
- Error handling for all edge cases

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with a clear description

## License

ISC

## Support

For questions, issues, or feature requests:
- Open an issue on GitHub
- Review existing documentation
- Check the Clarity language reference

## Resources

- [Stacks Blockchain](https://www.stacks.co/)
- [Clarity Language Reference](https://docs.stacks.co/clarity/)
- [Clarinet Documentation](https://docs.hiro.so/clarinet/)
- [Stacks Developer Portal](https://docs.stacks.co/)

## Acknowledgments

Built with Clarity on the Stacks blockchain, enabling decentralized coordination for grant allocation innovation.
