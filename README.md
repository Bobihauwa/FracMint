# FracMint

A blockchain-powered platform built on the Stacks blockchain that enables fractional ownership of high-value real estate and other tangible assets. FracMint democratizes access to investments traditionally reserved for institutional investors by splitting assets into small, tradable digital shares.

## Overview

FracMint leverages blockchain technology to create fractional ownership opportunities for premium assets like commercial real estate, luxury properties, and rare collectibles. Through transparent smart contracts and secure tokenization, investors can access high-value markets with lower capital requirements while maintaining liquidity through an integrated marketplace.

## Technology Stack

### Frontend
- **Framework:** Next.js 14 (App Router) with React 18
- **Styling:** Tailwind CSS + ShadCN UI + Framer Motion
- **State Management:** Zustand / Jotai
- **Wallet Integration:** Hiro Wallet SDK (Stacks)
- **Data Visualization:** Recharts, TradingView Widget

### Backend
- **Blockchain:** Stacks blockchain with Clarity smart contracts
- **API Layer:** Node.js with NestJS framework
- **Database:** PostgreSQL with Prisma ORM
- **Authentication:** JWT + SIWS (Sign-In With Stacks)
- **File Storage:** AWS S3 / Supabase Storage

### Infrastructure
- **Frontend Hosting:** Vercel
- **Backend Hosting:** AWS ECS / Fly.io
- **Monitoring:** Grafana + Prometheus
- **CI/CD:** GitHub Actions
- **Containerization:** Docker

### Integrations
- **KYC/KYB:** Onfido / Sumsub
- **Stablecoins:** USDA on Stacks
- **Price Oracles:** Chainlink oracles (via Stacks integration)

## Core Features

- **Asset Tokenization:** Convert real-world assets into fractional blockchain tokens
- **Marketplace Trading:** Secure on-chain marketplace with AMM liquidity pools
- **Income Distribution:** Automated rental yield and dividend distribution
- **Compliance Layer:** Integrated KYC/KYB and AML transaction monitoring
- **Governance & Voting:** Token-holder voting on asset management decisions

## Development Environment Setup

### Prerequisites
- Node.js 18+ and npm/yarn
- PostgreSQL 14+
- Docker and Docker Compose
- Stacks CLI
- Git

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd FracMint

# Install dependencies
npm install

# Set up environment variables
cp .env.example .env.local

# Start development services
docker-compose up -d

# Run database migrations
npm run db:migrate

# Start development server
npm run dev
```

### Environment Configuration

Copy `.env.example` to `.env.local` and configure:

- Database connection strings
- Stacks network configuration
- KYC/KYB provider API keys
- AWS S3 credentials
- JWT secrets

## Testing

### Running Tests

```bash
# Run all tests
npm test

# Run tests in watch mode
npm run test:watch

# Run integration tests
npm run test:integration

# Run smart contract tests
npm run test:contracts
```

### Test Coverage

```bash
# Generate coverage report
npm run test:coverage
```

## Smart Contract Development

### Clarity Contracts

Smart contracts are located in the `contracts/` directory and written in Clarity for the Stacks blockchain.

```bash
# Deploy contracts to testnet
npm run contracts:deploy:testnet

# Run contract tests
npm run contracts:test

# Generate contract documentation
npm run contracts:docs
```

## API Documentation

API documentation is available at `/api/docs` when running the development server.

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'feat: add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## Security

For security concerns, please review our security policy and report vulnerabilities through appropriate channels.

## Documentation

Detailed project requirements and specifications are available in the Product Requirements Document. Additional technical documentation can be found in the `/docs` directory.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support

For support and questions, please refer to the project documentation or open an issue in the repository.