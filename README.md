# GenZSpend

A Clarity smart contract for tracking Gen Z consumer behavior, spending patterns, brand preferences, and digital commerce trends on the Stacks blockchain.

## Overview

GenZSpend is a decentralized consumer behavior analytics platform that enables transparent tracking and analysis of spending patterns among Gen Z consumers. The contract facilitates data collection on user spending habits, brand performance metrics, and category trends while maintaining user privacy and data integrity through blockchain technology.

## Features

- **User Registration and Management**: Register users with preferred categories and track their spending behavior over time
- **Brand Registry**: Decentralized brand registration system with category classification
- **Transaction Recording**: Comprehensive transaction tracking including amount, category, payment method, and user ratings
- **Loyalty Scoring**: Automatic calculation of user loyalty scores based on transaction frequency and spending volume
- **Brand Analytics**: Track brand performance including total sales, transaction counts, and average ratings
- **Category Trends**: Aggregate spending data across different product/service categories
- **User-Brand Preferences**: Track individual user preferences and interactions with specific brands
- **Platform Statistics**: Real-time access to platform-wide metrics including total spending, users, and brands

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Clarity Version**: 2
- **Epoch**: 2.5
- **Contract Name**: GenZSpend

### Data Structures

#### User Spending Data
```clarity
{
    total-spent: uint,
    transaction-count: uint,
    favorite-category: (string-ascii 50),
    loyalty-score: uint,
    active: bool
}
```

#### Brand Data
```clarity
{
    brand-name: (string-ascii 100),
    category: (string-ascii 50),
    total-sales: uint,
    transaction-count: uint,
    average-rating: uint,
    registered-by: principal
}
```

#### Transaction Data
```clarity
{
    user: principal,
    brand-id: uint,
    amount: uint,
    category: (string-ascii 50),
    payment-method: (string-ascii 20),
    timestamp: uint,
    rating: uint
}
```

#### Category Trends
```clarity
{
    total-spending: uint,
    transaction-count: uint,
    unique-users: uint
}
```

#### User-Brand Preferences
```clarity
{
    total-spent: uint,
    purchase-count: uint,
    average-rating: uint,
    last-purchase: uint
}
```

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) for testnet/mainnet deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd GenZSpend
```

2. Navigate to the contract directory:
```bash
cd GenZSpend_contract
```

3. Install dependencies (if applicable):
```bash
npm install
```

4. Verify the contract:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Register as a User

```clarity
(contract-call? .GenZSpend register-user "fashion")
```

### Register a Brand

```clarity
(contract-call? .GenZSpend register-brand "CoolBrand" "electronics")
;; Returns: (ok u1) - brand-id
```

### Record a Transaction

```clarity
(contract-call? .GenZSpend record-transaction
    u1                    ;; brand-id
    u50000                ;; amount (in smallest unit)
    "electronics"         ;; category
    "credit-card"         ;; payment-method
    u85                   ;; rating (0-100)
)
;; Returns: (ok u0) - transaction-id
```

### Update Favorite Category

```clarity
(contract-call? .GenZSpend update-favorite-category "gaming")
```

### Query User Data

```clarity
(contract-call? .GenZSpend get-user-data tx-sender)
```

### Query Brand Data

```clarity
(contract-call? .GenZSpend get-brand-data u1)
```

### Get Platform Statistics

```clarity
(contract-call? .GenZSpend get-platform-stats)
;; Returns: { total-spending, total-users, total-brands, total-transactions }
```

### Get Category Trends

```clarity
(contract-call? .GenZSpend get-category-trends "electronics")
```

### Get User-Brand Preferences

```clarity
(contract-call? .GenZSpend get-user-brand-preference tx-sender u1)
```

## Contract Functions Documentation

### Public Functions

#### `register-user`
Registers a new user in the system.

**Parameters:**
- `favorite-category` (string-ascii 50): User's preferred shopping category

**Returns:** `(response bool uint)`

**Errors:**
- `err-already-exists (u102)`: User is already registered

---

#### `register-brand`
Registers a new brand in the system.

**Parameters:**
- `brand-name` (string-ascii 100): Name of the brand
- `category` (string-ascii 50): Brand's primary category

**Returns:** `(response uint uint)` - Returns the assigned brand-id

**Errors:** None

---

#### `record-transaction`
Records a spending transaction with full details.

**Parameters:**
- `brand-id` (uint): ID of the brand where purchase was made
- `amount` (uint): Transaction amount
- `category` (string-ascii 50): Transaction category
- `payment-method` (string-ascii 20): Payment method used
- `rating` (uint): User rating (0-100)

**Returns:** `(response uint uint)` - Returns the transaction-id

**Errors:**
- `err-not-found (u101)`: User or brand not found
- `err-invalid-amount (u103)`: Amount is zero or rating exceeds 100

---

#### `update-favorite-category`
Updates user's favorite category preference.

**Parameters:**
- `new-category` (string-ascii 50): New favorite category

**Returns:** `(response bool uint)`

**Errors:**
- `err-not-found (u101)`: User not registered

---

### Read-Only Functions

#### `get-user-data`
Retrieves spending data for a specific user.

**Parameters:**
- `user` (principal): User's principal address

**Returns:** `(optional user-spending-data)`

---

#### `get-brand-data`
Retrieves data for a specific brand.

**Parameters:**
- `brand-id` (uint): Brand identifier

**Returns:** `(optional brand-data)`

---

#### `get-transaction`
Retrieves details of a specific transaction.

**Parameters:**
- `tx-id` (uint): Transaction identifier

**Returns:** `(optional transaction-data)`

---

#### `get-category-trends`
Retrieves spending trends for a category.

**Parameters:**
- `category` (string-ascii 50): Category name

**Returns:** `(optional category-trends)`

---

#### `get-user-brand-preference`
Retrieves user's interaction history with a specific brand.

**Parameters:**
- `user` (principal): User's principal address
- `brand-id` (uint): Brand identifier

**Returns:** `(optional user-brand-preferences)`

---

#### `get-platform-stats`
Retrieves overall platform statistics.

**Parameters:** None

**Returns:** `(response { total-spending, total-users, total-brands, total-transactions } uint)`

---

### Private Functions

#### `calculate-loyalty-score`
Calculates user loyalty score based on transaction count and total spending.

Formula: `(transaction-count * 10) + (total-spent / 1000)`

---

#### `calculate-average-rating`
Calculates running average of ratings.

---

#### `update-category-trends`
Updates aggregate spending data for a category.

---

#### `update-user-brand-preference`
Updates user's preference data for a specific brand.

---

## Deployment Guide

### Local Development (Clarinet Console)

1. Start the Clarinet console:
```bash
clarinet console
```

2. Deploy and interact with the contract in the REPL environment.

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments apply -p testnet
```

3. Verify the deployment on [Stacks Explorer](https://explorer.stacks.co/?chain=testnet)

### Mainnet Deployment

1. Configure your mainnet settings in `settings/Mainnet.toml`

2. Ensure thorough testing has been completed on testnet

3. Deploy to mainnet:
```bash
clarinet deployments apply -p mainnet
```

4. Verify the deployment on [Stacks Explorer](https://explorer.stacks.co/)

### Deployment Checklist

- [ ] All unit tests passing
- [ ] Contract security audit completed
- [ ] Testnet deployment verified
- [ ] Integration tests completed
- [ ] Documentation updated
- [ ] Deployment parameters configured
- [ ] Wallet funded with sufficient STX for deployment

## Security Notes

### Contract Design

- **Immutable Contract Owner**: The contract owner is set at deployment and cannot be changed
- **Input Validation**: All public functions validate inputs before processing
- **Access Control**: Users can only modify their own data; no unauthorized access patterns
- **No Token Transfers**: Contract does not handle STX or token transfers, reducing attack surface

### Best Practices

1. **User Registration**: Users must register before recording transactions
2. **Brand Registration**: Anyone can register a brand; consider implementing access control for production
3. **Data Integrity**: All calculations are performed on-chain ensuring transparency
4. **Rating Validation**: Ratings are capped at 100 to prevent invalid data
5. **Amount Validation**: Zero-amount transactions are rejected

### Known Considerations

- **Privacy**: All transaction data is public on the blockchain; consider privacy implications
- **Brand Registration**: Current implementation allows anyone to register brands; may need moderation
- **Data Storage**: On-chain storage is expensive; consider data volume and scaling strategies
- **Unique Users in Categories**: The `unique-users` field in category trends is not automatically updated
- **Loyalty Score Calculation**: Current formula is simple; may need refinement based on business requirements

### Error Codes

- `u100`: Owner-only operation (not currently used)
- `u101`: Resource not found (user, brand, or transaction)
- `u102`: Resource already exists
- `u103`: Invalid amount or rating
- `u104`: Unauthorized access (not currently used)

## Use Cases

- **Consumer Insights**: Brands can analyze Gen Z spending patterns and preferences
- **Trend Analysis**: Track emerging categories and shifting consumer behaviors
- **Loyalty Programs**: Build loyalty rewards based on on-chain loyalty scores
- **Market Research**: Decentralized data collection for market analysis
- **Brand Performance**: Compare brand performance within categories
- **Payment Trends**: Analyze preferred payment methods among Gen Z consumers

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with a clear description

## License

Please refer to the LICENSE file in the repository.

## Support

For questions, issues, or suggestions:
- Open an issue on the repository
- Review existing documentation
- Check the Stacks documentation at [docs.stacks.co](https://docs.stacks.co)

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language. Special thanks to the Stacks and Clarity communities for their tools and documentation.
