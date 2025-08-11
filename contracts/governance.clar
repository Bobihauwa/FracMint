;; Governance contract for FracMint
;; Provides proposal creation and token-weighted voting per asset.
;; Weight = current token balance at time of each vote (no snapshot for MVP).

(define-constant ERR_UNAUTHORIZED (err u200))
(define-constant ERR_INVALID_WINDOW (err u201))
(define-constant ERR_PROPOSAL_NOT_FOUND (err u202))
(define-constant ERR_ALREADY_VOTED (err u203))
(define-constant ERR_VOTING_CLOSED (err u204))
(define-constant ERR_VOTING_NOT_STARTED (err u205))
(define-constant ERR_ALREADY_FINALIZED (err u206))
(define-constant ERR_NO_VOTES (err u207))

(define-data-var next-proposal-id uint u1)

(define-map proposals
  { proposal-id: uint }
  {
    asset-id: uint,
    proposer: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    start-height: uint,
    end-height: uint,
    for-votes: uint,
    against-votes: uint,
    abstain-votes: uint,
    finalized: bool,
    passed: bool,
    quorum: uint ;; min total participating weight required (basis points of total supply?) simplified absolute tokens
  }
)

(define-map votes
  { proposal-id: uint, voter: principal }
  { weight: uint, choice: uint }
)

;; External fractional ownership contract interface (balance + total tokens) simplified
(define-read-only (fo-get-balance (asset-id uint) (holder principal)) (contract-call? .fractional-ownership trait-get-balance asset-id holder))
(define-read-only (fo-get-asset (asset-id uint)) (contract-call? .fractional-ownership get-asset asset-id))

;; Public: create proposal
(define-public (create-proposal (asset-id uint) (title (string-ascii 100)) (description (string-ascii 500)) (voting-start uint) (voting-end uint) (quorum uint))
  (let (
        (asset (unwrap! (fo-get-asset asset-id) ERR_PROPOSAL_NOT_FOUND))
        (pid (var-get next-proposal-id))
       )
    (asserts! (< voting-start voting-end) ERR_INVALID_WINDOW)
    (asserts! (> (- voting-end voting-start) u10) ERR_INVALID_WINDOW) ;; ensure at least 10 blocks window
    (asserts! (is-eq tx-sender (get owner asset)) ERR_UNAUTHORIZED)
    (map-set proposals { proposal-id: pid }
      {
        asset-id: asset-id,
        proposer: tx-sender,
        title: title,
        description: description,
        start-height: voting-start,
        end-height: voting-end,
        for-votes: u0,
        against-votes: u0,
        abstain-votes: u0,
        finalized: false,
        passed: false,
        quorum: quorum
      })
    (var-set next-proposal-id (+ pid u1))
    (ok pid)
  )
)

;; vote choice: 0=against 1=for 2=abstain
(define-public (vote (proposal-id uint) (choice uint))
  (let (
        (prop (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR_PROPOSAL_NOT_FOUND))
        (existing (map-get? votes { proposal-id: proposal-id, voter: tx-sender }))
       )
    (asserts! (>= block-height (get start-height prop)) ERR_VOTING_NOT_STARTED)
    (asserts! (< block-height (get end-height prop)) ERR_VOTING_CLOSED)
    (asserts! (is-none existing) ERR_ALREADY_VOTED)
    (asserts! (or (is-eq choice u0) (or (is-eq choice u1) (is-eq choice u2))) ERR_INVALID_WINDOW)
    (let ((weight (unwrap! (fo-get-balance (get asset-id prop) tx-sender) ERR_NO_VOTES)))
      (asserts! (> weight u0) ERR_NO_VOTES)
      (map-set votes { proposal-id: proposal-id, voter: tx-sender } { weight: weight, choice: choice })
      (begin
        (if (is-eq choice u1)
          (map-set proposals { proposal-id: proposal-id } (merge prop { for-votes: (+ (get for-votes prop) weight) }))
          (if (is-eq choice u0)
            (map-set proposals { proposal-id: proposal-id } (merge prop { against-votes: (+ (get against-votes prop) weight) }))
            (map-set proposals { proposal-id: proposal-id } (merge prop { abstain-votes: (+ (get abstain-votes prop) weight) }))
          )
        )
        (ok true)
      )
    )
  )
)

(define-public (finalize (proposal-id uint))
  (let ((prop (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR_PROPOSAL_NOT_FOUND)))
    (asserts! (>= block-height (get end-height prop)) ERR_VOTING_CLOSED)
    (asserts! (not (get finalized prop)) ERR_ALREADY_FINALIZED)
    (let (
          (total (+ (+ (get for-votes prop) (get against-votes prop)) (get abstain-votes prop)))
          (passed (and (>= (+ (+ (get for-votes prop) (get against-votes prop)) (get abstain-votes prop)) (get quorum prop)) (> (get for-votes prop) (get against-votes prop))))
         )
      (map-set proposals { proposal-id: proposal-id } (merge prop { finalized: true, passed: passed }))
      (ok { passed: passed, total: total })
    )
  )
)

;; Read-only
(define-read-only (get-proposal (proposal-id uint)) (map-get? proposals { proposal-id: proposal-id }))
(define-read-only (get-next-proposal-id) (var-get next-proposal-id))
(define-read-only (get-vote (proposal-id uint) (voter principal)) (map-get? votes { proposal-id: proposal-id, voter: voter }))
