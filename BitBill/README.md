# BitBill

**A decentralized Bitcoin invoice system built on Stacks**

BitBill enables businesses and freelancers to create, manage, and receive Bitcoin payments through fast, secure invoices powered by the Stacks blockchain. Leverage faster confirmation times and smart contract automation while maintaining Bitcoin's security and decentralization.

## 🚀 Features

- **Create Invoices**: Generate Bitcoin invoices with custom amounts, descriptions, and due dates
- **Fast Payments**: Benefit from Stacks Layer 2 speed with Bitcoin security
- **Smart Escrow**: Automatic payment verification and fund transfer through smart contracts
- **Customer Management**: Optional customer assignment for B2B invoicing
- **Invoice Tracking**: Monitor pending, paid, and cancelled invoices
- **Expiration Handling**: Automatic enforcement of payment deadlines
- **Cancellation Support**: Merchants can cancel unpaid invoices

## 📋 Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) for testnet/mainnet deployment

## 🛠️ Installation

```bash
# Clone the repository
git clone https://github.com/GbuduchiLIN/bitbill.git
cd bitbill

# Install Clarinet (if not already installed)
# Follow instructions at: https://docs.hiro.so/clarinet/installation

# Check Clarinet installation
clarinet --version
```

## 🧪 Testing

```bash
# Run all tests
clarinet test

# Check contract syntax
clarinet check

# Open Clarinet console for interactive testing
clarinet console
```

## 📝 Smart Contract Functions

### Public Functions

#### `create-invoice`
Create a new invoice with specified parameters.

```clarity
(contract-call? .bitbill create-invoice 
  u1000000  ;; amount in microSTX (1 STX = 1,000,000 microSTX)
  "Web design services - Project X"  ;; description
  u1000  ;; due date (block height)
  (some 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM))  ;; optional customer
```

#### `pay-invoice`
Pay a pending invoice by transferring STX to the merchant.

```clarity
(contract-call? .bitbill pay-invoice u1)  ;; invoice-id
```

#### `cancel-invoice`
Cancel a pending invoice (merchant only).

```clarity
(contract-call? .bitbill cancel-invoice u1)  ;; invoice-id
```

#### `update-invoice-due-date`
Update the due date of a pending invoice (merchant only).

```clarity
(contract-call? .bitbill update-invoice-due-date u1 u2000)  ;; invoice-id, new-due-date
```

### Read-Only Functions

#### `get-invoice`
Retrieve invoice details by ID.

```clarity
(contract-call? .bitbill get-invoice u1)
```

#### `is-invoice-paid`
Check if an invoice has been paid.

```clarity
(contract-call? .bitbill is-invoice-paid u1)
```

#### `is-invoice-expired`
Check if an invoice has passed its due date.

```clarity
(contract-call? .bitbill is-invoice-expired u1)
```

## 🏗️ Architecture

BitBill consists of three main components:

1. **Smart Contract** (`bitbill.clar`) - Core invoice logic on Stacks blockchain
2. **Frontend Interface** (Coming soon) - React-based user interface
3. **API Service** (Coming soon) - Backend for notifications and analytics

### Data Structure

Each invoice contains:
- Merchant address (principal)
- Optional customer address (principal)
- Amount in microSTX (uint)
- Description (string)
- Status (pending/paid/cancelled)
- Creation timestamp
- Due date
- Payment details (timestamp, payer)

## 💡 Use Cases

- **Freelancers**: Invoice clients for services with automatic payment tracking
- **E-commerce**: Generate payment requests for products
- **Subscription Services**: Create recurring invoice workflows
- **B2B Transactions**: Manage business-to-business payments with transparency
- **International Payments**: Accept borderless Bitcoin payments without intermediaries

## 🔐 Security

- All payments are handled by audited Clarity smart contracts
- Funds are transferred atomically - no escrow risk
- Only authorized parties can cancel or modify invoices
- Expiration logic prevents late payments on outdated invoices

## 🗺️ Roadmap

- [x] Core smart contract functionality
- [ ] Web interface for invoice creation
- [ ] Email notifications for invoice events
- [ ] Invoice templates and branding
- [ ] Multi-currency display (BTC, USD, EUR)
- [ ] sBTC integration for direct Bitcoin payments
- [ ] Mobile app (iOS/Android)
- [ ] API for third-party integrations
- [ ] Recurring invoice support
- [ ] Analytics dashboard

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request
