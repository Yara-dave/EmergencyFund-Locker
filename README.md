# Emergency Fund Locker - Smart Contract Documentation

## Overview

The Emergency Fund Locker is a Clarity smart contract built for the Stacks blockchain that enables families to collectively manage emergency funds with a tiered approval system. The contract ensures that larger withdrawals require more family member approvals, providing security and transparency for shared financial resources.

## Contract Purpose

This smart contract solves the problem of managing shared family emergency funds by:

- Providing a secure, blockchain-based storage system for emergency funds
- Implementing tiered approval requirements based on withdrawal amounts
- Ensuring transparency in all withdrawal requests and approvals
- Preventing unauthorized access to funds
- Creating an auditable trail of all transactions

## Key Features

### Tiered Approval System

The contract implements three tiers of withdrawal limits with corresponding approval requirements:

- **Tier 1**: Withdrawals up to 1 STX require 1 approval
- **Tier 2**: Withdrawals up to 5 STX require 2 approvals
- **Tier 3**: Withdrawals above 5 STX require 3 approvals

### Multi-Signature Security

- Multiple family members must approve larger withdrawals
- No single member can withdraw significant amounts without consensus
- Each member can only approve a request once

### Transparent Operations

- All withdrawal requests are recorded on-chain
- Approval status is publicly verifiable
- Fund balance is always visible to all members

## Contract Functions

### Public Functions

#### `add-family-member (member principal)`

Adds a new family member to the fund.

- **Permission**: Contract owner only
- **Parameters**: Principal address of the new member
- **Returns**: `(ok true)` on success

#### `deposit (amount uint)`

Deposits STX tokens into the emergency fund.

- **Permission**: Anyone can deposit
- **Parameters**: Amount in microSTX (1 STX = 1,000,000 microSTX)
- **Returns**: `(ok true)` on success

#### `create-withdrawal-request (amount uint)`

Creates a new withdrawal request.

- **Permission**: Family members only
- **Parameters**: Amount to withdraw in microSTX
- **Returns**: Request ID as `(ok uint)`
- **Requirements**: Amount must not exceed current balance

#### `approve-withdrawal (request-id uint)`

Approves an existing withdrawal request.

- **Permission**: Family members only
- **Parameters**: ID of the withdrawal request
- **Returns**: `(ok true)` on success
- **Requirements**: Member cannot approve the same request twice

#### `execute-withdrawal (request-id uint)`

Executes a withdrawal after sufficient approvals are received.

- **Permission**: Family members only
- **Parameters**: ID of the withdrawal request
- **Returns**: `(ok true)` on success
- **Requirements**: Must have required number of approvals, sufficient balance

### Read-Only Functions

#### `get-balance`

Returns the current fund balance in microSTX.

#### `is-family-member (member principal)`

Checks if an address is registered as a family member.

- **Parameters**: Principal address to check
- **Returns**: `true` or `false`

#### `get-withdrawal-request (request-id uint)`

Retrieves details of a specific withdrawal request.

- **Parameters**: Request ID
- **Returns**: Request object containing requester, amount, approvals, and execution status

#### `has-approved (request-id uint) (approver principal)`

Checks if a specific member has approved a request.

- **Parameters**: Request ID and approver's principal
- **Returns**: `true` or `false`

#### `get-required-approvals (amount uint)`

Calculates the number of approvals required for a given amount.

- **Parameters**: Amount in microSTX
- **Returns**: Number of required approvals (1, 2, or 3)

## Error Codes

- `u100` - Operation restricted to contract owner only
- `u101` - Caller is not a registered family member
- `u102` - Insufficient balance in the fund
- `u103` - Member has already approved this request
- `u104` - Request does not have enough approvals to execute
- `u105` - Withdrawal request not found or already executed

## Usage Workflow

### Initial Setup

1. Deploy the contract (deployer becomes the owner and first family member)
2. Owner adds additional family members using `add-family-member`
3. Family members deposit funds using `deposit`

### Withdrawal Process

1. A family member creates a withdrawal request using `create-withdrawal-request`
2. Other family members review and approve the request using `approve-withdrawal`
3. Once the required number of approvals is reached, any family member executes the withdrawal using `execute-withdrawal`
4. Funds are transferred to the original requester

## Example Scenarios

### Scenario 1: Small Emergency (0.5 STX)

- Member A creates a withdrawal request for 0.5 STX
- Only 1 approval is needed
- Member B approves the request
- Member A executes the withdrawal and receives 0.5 STX

### Scenario 2: Medium Emergency (3 STX)

- Member A creates a withdrawal request for 3 STX
- 2 approvals are needed
- Member B and Member C approve the request
- Member A executes the withdrawal and receives 3 STX

### Scenario 3: Large Emergency (10 STX)

- Member A creates a withdrawal request for 10 STX
- 3 approvals are needed
- Member B, Member C, and Member D approve the request
- Member A executes the withdrawal and receives 10 STX

## Security Considerations

- The contract owner has special privileges (can add members)
- All funds are held by the contract address
- Withdrawal requests cannot be modified after creation
- Each approval is permanently recorded
- Executed withdrawals cannot be reversed

## Deployment Instructions

1. Ensure you have a Stacks wallet with sufficient STX for deployment
2. Use Clarinet or another Clarity development tool to deploy the contract
3. Note the contract address after deployment
4. The deploying address automatically becomes the owner and first family member

## Testing Recommendations

Before using with real funds, test the following:

- Adding and verifying family members
- Depositing various amounts
- Creating withdrawal requests at different tier levels
- Multiple members approving the same request
- Executing withdrawals with sufficient approvals
- Attempting to execute without enough approvals
- Checking that members cannot double-approve

## Limitations

- Tier limits are fixed at deployment (1 STX and 5 STX thresholds)
- Owner cannot be changed after deployment
- Family members cannot be removed once added
- Withdrawal requests cannot be cancelled

## Future Enhancements

Potential improvements for future versions:

- Configurable tier limits
- Ability to remove family members
- Withdrawal request cancellation
- Time-locked withdrawals
- Emergency override mechanisms
- Request expiration dates

## License

This smart contract is provided as-is for educational and practical use.
