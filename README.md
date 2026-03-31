# GLAccApproval

G/L Account Approval Workflow for Business Central.

## Overview

This extension adds G/L Account approval functionality using the standard Business Central approval and workflow framework. G/L Accounts must be approved before they are considered fully approved for business use.

## Features

- **Approval Status** field on G/L Account records: Open, Pending Approval, Approved, Rejected
- **New accounts** require approval before use
- **Material changes** to approved accounts automatically reset status to Pending Approval
- **Key fields locked** while approval is pending
- **Standard workflow template** available for administrators
- **Standard approval actions**: Send Approval Request, Cancel, Approve, Reject, Delegate
- **Approval routing** via standard Approval User Setup

## Material Change Detection

The following field changes on an approved G/L Account will automatically reset it to Pending Approval:

- No.
- Name
- Search Name
- Account Type
- Income/Balance
- Direct Posting
- Blocked
- Debit/Credit
- Gen. Posting Type
- Account Category
- Account Subcategory

## Setup

1. Install the extension in your Business Central environment
2. Open **Workflow Templates** and create a workflow from the "G/L Account Approval Workflow" template
3. Enable the workflow
4. Configure **Approval User Setup** to define approvers for each requester
5. Ensure approval notifications are configured in Business Central

## Usage

### Requester Flow

1. Create or edit a G/L Account
2. Click **Send Approval Request** from the G/L Account Card
3. The account status changes to Pending Approval and key fields are locked
4. Wait for the approver's decision

### Approver Flow

1. Receive a standard approval notification
2. Open the approval request
3. Click **Approve**, **Reject**, or **Delegate**

## Permissions

| Role | Description |
|------|-------------|
| G/L Account Approval User | Standard user - can send and cancel own requests |

## Requirements

- Business Central 2024 release wave 1 (version 25.0) or later
- Standard Business Central approval infrastructure configured

## License

MIT
