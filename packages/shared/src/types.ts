// Core types for FracMint platform

// Asset types
export interface Asset {
  id: string;
  name: string;
  description: string;
  totalValue: number;
  totalTokens: number;
  tokensIssued: number;
  assetType: AssetType;
  location: string;
  metadataUri: string;
  legalDocuments: string;
  isActive: boolean;
  createdAt: Date;
  updatedAt: Date;
  owner: string;
}

export enum AssetType {
  REAL_ESTATE = 'real_estate',
  COMMERCIAL_PROPERTY = 'commercial_property',
  LUXURY_VILLA = 'luxury_villa',
  COLLECTIBLE = 'collectible',
  ART = 'art',
  OTHER = 'other'
}

// Token types
export interface TokenBalance {
  assetId: string;
  holder: string;
  balance: number;
  ownershipPercentage: number;
}

export interface TokenTransfer {
  id: string;
  assetId: string;
  from: string;
  to: string;
  amount: number;
  transactionHash: string;
  timestamp: Date;
  status: TransferStatus;
}

export enum TransferStatus {
  PENDING = 'pending',
  CONFIRMED = 'confirmed',
  FAILED = 'failed'
}

// User types
export interface User {
  id: string;
  walletAddress: string;
  email?: string;
  kycStatus: KYCStatus;
  kycProvider?: string;
  kycId?: string;
  isAccredited: boolean;
  jurisdiction: string;
  createdAt: Date;
  updatedAt: Date;
}

export enum KYCStatus {
  NOT_STARTED = 'not_started',
  IN_PROGRESS = 'in_progress',
  APPROVED = 'approved',
  REJECTED = 'rejected',
  EXPIRED = 'expired'
}

// Marketplace types
export interface MarketOrder {
  id: string;
  assetId: string;
  seller: string;
  buyer?: string;
  amount: number;
  pricePerToken: number;
  totalPrice: number;
  orderType: OrderType;
  status: OrderStatus;
  expiresAt?: Date;
  createdAt: Date;
  updatedAt: Date;
}

export enum OrderType {
  MARKET = 'market',
  LIMIT = 'limit'
}

export enum OrderStatus {
  OPEN = 'open',
  PARTIALLY_FILLED = 'partially_filled',
  FILLED = 'filled',
  CANCELLED = 'cancelled',
  EXPIRED = 'expired'
}

// Income distribution types
export interface IncomeDistribution {
  id: string;
  assetId: string;
  totalAmount: number;
  distributionDate: Date;
  paymentToken: string;
  recipients: DistributionRecipient[];
  status: DistributionStatus;
  transactionHash?: string;
}

export interface DistributionRecipient {
  holder: string;
  tokenBalance: number;
  amount: number;
  paid: boolean;
  transactionHash?: string;
}

export enum DistributionStatus {
  PENDING = 'pending',
  IN_PROGRESS = 'in_progress',
  COMPLETED = 'completed',
  FAILED = 'failed'
}

// Governance types
export interface Proposal {
  id: string;
  assetId: string;
  title: string;
  description: string;
  proposer: string;
  proposalType: ProposalType;
  votingStartTime: Date;
  votingEndTime: Date;
  quorumRequired: number;
  status: ProposalStatus;
  votes: Vote[];
  createdAt: Date;
}

// On-chain governance mapping (simplified)
export interface OnChainProposal {
  proposalId: number;
  assetId: number;
  title: string;
  description: string;
  startHeight: number;
  endHeight: number;
  forVotes: number;
  againstVotes: number;
  abstainVotes: number;
  finalized: boolean;
  passed: boolean;
  quorum: number;
}

export enum ProposalType {
  ASSET_SALE = 'asset_sale',
  RENOVATION = 'renovation',
  MANAGEMENT_CHANGE = 'management_change',
  DISTRIBUTION_POLICY = 'distribution_policy',
  OTHER = 'other'
}

export enum ProposalStatus {
  DRAFT = 'draft',
  ACTIVE = 'active',
  PASSED = 'passed',
  REJECTED = 'rejected',
  EXECUTED = 'executed',
  CANCELLED = 'cancelled'
}

export interface Vote {
  id: string;
  proposalId: string;
  voter: string;
  voteType: VoteType;
  tokenWeight: number;
  timestamp: Date;
  transactionHash: string;
}

export enum VoteType {
  FOR = 'for',
  AGAINST = 'against',
  ABSTAIN = 'abstain'
}

// API response types
export interface ApiResponse<T> {
  success: boolean;
  data?: T;
  error?: string;
  message?: string;
}

export interface PaginatedResponse<T> {
  items: T[];
  total: number;
  page: number;
  limit: number;
  totalPages: number;
}

// Blockchain types
export interface ContractCall {
  contractAddress: string;
  contractName: string;
  functionName: string;
  functionArgs: any[];
  senderKey: string;
  network: string;
}

export interface TransactionResult {
  txId: string;
  success: boolean;
  error?: string;
  result?: any;
}