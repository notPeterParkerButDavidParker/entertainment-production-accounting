# Entertainment Production Accounting

A Clarity smart contract for comprehensive entertainment production financial management. This contract implements budget tracking across multiple cost categories with real-time expense monitoring and reporting capabilities.

## Core Features

The contract handles full production accounting workflows with support for multiple budget categories, expense recording with department attribution, and real-time budget status queries. It maintains detailed line-item tracking for audit purposes and prevents overspending through built-in validation.

## Key Capabilities

- **Budget Initialization**: Set total production budget at contract deployment
- **Category Management**: Create and manage separate budget allocations for different cost categories
- **Expense Tracking**: Record expenses with descriptions and department attribution
- **Real-time Reporting**: Query budget status and category utilization at any time

## Technical Implementation

Uses Clarity maps for efficient storage of budget categories and line items, with proper error handling for invalid operations. Contract enforces owner-based access control and validates all monetary amounts before state changes.
