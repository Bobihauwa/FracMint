;; Relocated fractional ownership contract (original in src/) - unchanged logic

(impl-trait .fractional-ownership.trait)

;; FracMint Fractional Ownership Contract
;; This contract manages the tokenization and fractional ownership of real-world assets

;; NOTE: For governance integration, exposes a read-only to fetch token balances

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_INVALID_ASSET (err u101))
(define-constant ERR_INSUFFICIENT_BALANCE (err u102))
(define-constant ERR_ASSET_NOT_FOUND (err u103))
(define-constant ERR_INVALID_AMOUNT (err u104))

;; Data Variables
(define-data-var next-asset-id uint u1)

;; Data Maps
(define-map assets
  { asset-id: uint }
  {
    owner: principal,
    total-value: uint,
    total-tokens: uint,
    tokens-issued: uint,
    asset-type: (string-ascii 50),
    metadata-uri: (string-ascii 256),
    is-active: bool,
    created-at: uint
  }
)

(define-map token-balances
  { asset-id: uint, holder: principal }
  { balance: uint }
)

(define-map asset-metadata
  { asset-id: uint }
  {
    name: (string-ascii 100),
    description: (string-ascii 500),
    location: (string-ascii 200),
    legal-documents: (string-ascii 256)
  }
)

;; Public Functions

;; Create a new tokenized asset
(define-public (create-asset 
  (total-value uint)
  (total-tokens uint)
  (asset-type (string-ascii 50))
  (metadata-uri (string-ascii 256))
  (name (string-ascii 100))
  (description (string-ascii 500))
  (location (string-ascii 200))
  (legal-documents (string-ascii 256))
)
  (let
    (
      (asset-id (var-get next-asset-id))
    )
    (asserts! (> total-value u0) ERR_INVALID_AMOUNT)
    (asserts! (> total-tokens u0) ERR_INVALID_AMOUNT)
    
    ;; Store asset information
    (map-set assets
      { asset-id: asset-id }
      {
        owner: tx-sender,
        total-value: total-value,
        total-tokens: total-tokens,
        tokens-issued: u0,
        asset-type: asset-type,
        metadata-uri: metadata-uri,
        is-active: true,
        created-at: block-height
      }
    )
    
    ;; Store metadata
    (map-set asset-metadata
      { asset-id: asset-id }
      {
        name: name,
        description: description,
        location: location,
        legal-documents: legal-documents
      }
    )
    
    ;; Increment asset ID counter
    (var-set next-asset-id (+ asset-id u1))
    
    (ok asset-id)
  )
)

;; Issue tokens to investors
(define-public (issue-tokens (asset-id uint) (recipient principal) (amount uint))
  (let
    (
      (asset (unwrap! (map-get? assets { asset-id: asset-id }) ERR_ASSET_NOT_FOUND))
      (current-balance (default-to u0 (get balance (map-get? token-balances { asset-id: asset-id, holder: recipient }))))
    )
    (asserts! (is-eq tx-sender (get owner asset)) ERR_UNAUTHORIZED)
    (asserts! (get is-active asset) ERR_INVALID_ASSET)
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (asserts! (<= (+ (get tokens-issued asset) amount) (get total-tokens asset)) ERR_INSUFFICIENT_BALANCE)
    
    ;; Update token balance
    (map-set token-balances
      { asset-id: asset-id, holder: recipient }
      { balance: (+ current-balance amount) }
    )
    
    ;; Update tokens issued
    (map-set assets
      { asset-id: asset-id }
      (merge asset { tokens-issued: (+ (get tokens-issued asset) amount) })
    )
    
    (ok true)
  )
)

;; Transfer tokens between holders
(define-public (transfer-tokens (asset-id uint) (recipient principal) (amount uint))
  (let
    (
      (sender-balance (default-to u0 (get balance (map-get? token-balances { asset-id: asset-id, holder: tx-sender }))))
      (recipient-balance (default-to u0 (get balance (map-get? token-balances { asset-id: asset-id, holder: recipient }))))
    )
    (asserts! (>= sender-balance amount) ERR_INSUFFICIENT_BALANCE)
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    
    ;; Update sender balance
    (map-set token-balances
      { asset-id: asset-id, holder: tx-sender }
      { balance: (- sender-balance amount) }
    )
    
    ;; Update recipient balance
    (map-set token-balances
      { asset-id: asset-id, holder: recipient }
      { balance: (+ recipient-balance amount) }
    )
    
    (ok true)
  )
)

;; Read-only Functions

(define-read-only (get-asset (asset-id uint)) (map-get? assets { asset-id: asset-id }))
(define-read-only (get-asset-metadata (asset-id uint)) (map-get? asset-metadata { asset-id: asset-id }))
(define-read-only (get-token-balance (asset-id uint) (holder principal)) (default-to u0 (get balance (map-get? token-balances { asset-id: asset-id, holder: holder }))))
(define-read-only (get-next-asset-id) (var-get next-asset-id))
(define-read-only (get-ownership-percentage (asset-id uint) (holder principal))
  (let
    (
      (asset (unwrap! (map-get? assets { asset-id: asset-id }) (err u0)))
      (balance (get-token-balance asset-id holder))
    )
    (if (> (get total-tokens asset) u0)
      (ok (/ (* balance u10000) (get total-tokens asset)))
      (err u0)
    )
  )
)

;; Trait for governance to query balances (simplified)
(define-read-only (trait-get-balance (asset-id uint) (holder principal)) (get-token-balance asset-id holder))
