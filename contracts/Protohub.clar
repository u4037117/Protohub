;; title: Protohub
;; version: 1.0.0
;; summary: Protocol Indexing DAO for tracking and documenting emerging protocols
;; description: A decentralized platform for protocol discovery, documentation, and community governance

;; traits

;; token definitions

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-PROTOCOL-NOT-FOUND (err u101))
(define-constant ERR-PROTOCOL-EXISTS (err u102))
(define-constant ERR-INVALID-VOTE (err u103))
(define-constant ERR-VOTING-ENDED (err u104))
(define-constant ERR-INSUFFICIENT-STAKE (err u105))
(define-constant ERR-ALREADY-VOTED (err u106))
(define-constant MIN-STAKE u1000000)
(define-constant VOTING-PERIOD u144)

;; data vars
(define-data-var protocol-counter uint u0)
(define-data-var proposal-counter uint u0)
(define-data-var dao-treasury uint u0)

;; data maps
(define-map protocols
  uint
  {
    name: (string-ascii 64),
    description: (string-ascii 256),
    category: (string-ascii 32),
    website: (string-ascii 128),
    github: (string-ascii 128),
    submitter: principal,
    status: (string-ascii 16),
    votes-for: uint,
    votes-against: uint,
    created-at: uint,
    verified: bool
  }
)

(define-map protocol-tags
  uint
  (list 10 (string-ascii 32))
)

(define-map user-stakes
  principal
  uint
)

(define-map user-reputation
  principal
  uint
)

(define-map protocol-votes
  { protocol-id: uint, voter: principal }
  { vote: bool, amount: uint }
)

(define-map proposals
  uint
  {
    title: (string-ascii 128),
    description: (string-ascii 512),
    proposer: principal,
    votes-for: uint,
    votes-against: uint,
    created-at: uint,
    ends-at: uint,
    executed: bool,
    proposal-type: (string-ascii 32)
  }
)

(define-map proposal-votes
  { proposal-id: uint, voter: principal }
  { vote: bool, amount: uint }
)

(define-map user-protocol-submissions
  principal
  (list 50 uint)
)

(define-map protocol-reviews
  { protocol-id: uint, reviewer: principal }
  {
    rating: uint,
    review: (string-ascii 512),
    created-at: uint
  }
)

;; public functions

(define-public (stake-tokens (amount uint))
  (let ((current-stake (default-to u0 (map-get? user-stakes tx-sender))))
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (map-set user-stakes tx-sender (+ current-stake amount))
    (var-set dao-treasury (+ (var-get dao-treasury) amount))
    (ok true)
  )
)

(define-public (submit-protocol 
  (name (string-ascii 64))
  (description (string-ascii 256))
  (category (string-ascii 32))
  (website (string-ascii 128))
  (github (string-ascii 128))
  (tags (list 10 (string-ascii 32)))
)
  (let (
    (protocol-id (+ (var-get protocol-counter) u1))
    (user-stake (default-to u0 (map-get? user-stakes tx-sender)))
    (current-submissions (default-to (list) (map-get? user-protocol-submissions tx-sender)))
  )
    (asserts! (>= user-stake MIN-STAKE) ERR-INSUFFICIENT-STAKE)
    (map-set protocols protocol-id {
      name: name,
      description: description,
      category: category,
      website: website,
      github: github,
      submitter: tx-sender,
      status: "pending",
      votes-for: u0,
      votes-against: u0,
      created-at: stacks-block-height,
      verified: false
    })
    (map-set protocol-tags protocol-id tags)
    (map-set user-protocol-submissions tx-sender (unwrap! (as-max-len? (append current-submissions protocol-id) u50) ERR-NOT-AUTHORIZED))
    (var-set protocol-counter protocol-id)
    (map-set user-reputation tx-sender (+ (default-to u0 (map-get? user-reputation tx-sender)) u10))
    (ok protocol-id)
  )
)

(define-public (vote-protocol (protocol-id uint) (vote bool) (amount uint))
  (let (
    (protocol (unwrap! (map-get? protocols protocol-id) ERR-PROTOCOL-NOT-FOUND))
    (user-stake (default-to u0 (map-get? user-stakes tx-sender)))
    (existing-vote (map-get? protocol-votes { protocol-id: protocol-id, voter: tx-sender }))
  )
    (asserts! (is-none existing-vote) ERR-ALREADY-VOTED)
    (asserts! (>= user-stake amount) ERR-INSUFFICIENT-STAKE)
    (asserts! (> amount u0) ERR-INVALID-VOTE)
    
    (map-set protocol-votes { protocol-id: protocol-id, voter: tx-sender } { vote: vote, amount: amount })
    
    (if vote
      (map-set protocols protocol-id (merge protocol { votes-for: (+ (get votes-for protocol) amount) }))
      (map-set protocols protocol-id (merge protocol { votes-against: (+ (get votes-against protocol) amount) }))
    )
    
    (map-set user-reputation tx-sender (+ (default-to u0 (map-get? user-reputation tx-sender)) u5))
    (ok true)
  )
)

(define-public (verify-protocol (protocol-id uint))
  (let ((protocol (unwrap! (map-get? protocols protocol-id) ERR-PROTOCOL-NOT-FOUND)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set protocols protocol-id (merge protocol { 
      verified: true,
      status: "verified"
    }))
    (let ((submitter-rep (default-to u0 (map-get? user-reputation (get submitter protocol)))))
      (map-set user-reputation (get submitter protocol) (+ submitter-rep u50))
    )
    (ok true)
  )
)

(define-public (create-proposal 
  (title (string-ascii 128))
  (description (string-ascii 512))
  (proposal-type (string-ascii 32))
)
  (let (
    (proposal-id (+ (var-get proposal-counter) u1))
    (user-stake (default-to u0 (map-get? user-stakes tx-sender)))
  )
    (asserts! (>= user-stake MIN-STAKE) ERR-INSUFFICIENT-STAKE)
    (map-set proposals proposal-id {
      title: title,
      description: description,
      proposer: tx-sender,
      votes-for: u0,
      votes-against: u0,
      created-at: stacks-block-height,
      ends-at: (+ stacks-block-height VOTING-PERIOD),
      executed: false,
      proposal-type: proposal-type
    })
    (var-set proposal-counter proposal-id)
    (ok proposal-id)
  )
)

(define-public (vote-proposal (proposal-id uint) (vote bool) (amount uint))
  (let (
    (proposal (unwrap! (map-get? proposals proposal-id) ERR-PROTOCOL-NOT-FOUND))
    (user-stake (default-to u0 (map-get? user-stakes tx-sender)))
    (existing-vote (map-get? proposal-votes { proposal-id: proposal-id, voter: tx-sender }))
  )
    (asserts! (is-none existing-vote) ERR-ALREADY-VOTED)
    (asserts! (< stacks-block-height (get ends-at proposal)) ERR-VOTING-ENDED)
    (asserts! (>= user-stake amount) ERR-INSUFFICIENT-STAKE)
    (asserts! (> amount u0) ERR-INVALID-VOTE)
    
    (map-set proposal-votes { proposal-id: proposal-id, voter: tx-sender } { vote: vote, amount: amount })
    
    (if vote
      (map-set proposals proposal-id (merge proposal { votes-for: (+ (get votes-for proposal) amount) }))
      (map-set proposals proposal-id (merge proposal { votes-against: (+ (get votes-against proposal) amount) }))
    )
    
    (ok true)
  )
)

(define-public (add-protocol-review 
  (protocol-id uint)
  (rating uint)
  (review (string-ascii 512))
)
  (let ((protocol (unwrap! (map-get? protocols protocol-id) ERR-PROTOCOL-NOT-FOUND)))
    (asserts! (<= rating u5) ERR-INVALID-VOTE)
    (asserts! (> rating u0) ERR-INVALID-VOTE)
    (map-set protocol-reviews { protocol-id: protocol-id, reviewer: tx-sender } {
      rating: rating,
      review: review,
      created-at: stacks-block-height
    })
    (map-set user-reputation tx-sender (+ (default-to u0 (map-get? user-reputation tx-sender)) u15))
    (ok true)
  )
)

(define-public (unstake-tokens (amount uint))
  (let ((current-stake (default-to u0 (map-get? user-stakes tx-sender))))
    (asserts! (>= current-stake amount) ERR-INSUFFICIENT-STAKE)
    (try! (as-contract (stx-transfer? amount tx-sender tx-sender)))
    (map-set user-stakes tx-sender (- current-stake amount))
    (var-set dao-treasury (- (var-get dao-treasury) amount))
    (ok true)
  )
)

;; read only functions

(define-read-only (get-protocol (protocol-id uint))
  (map-get? protocols protocol-id)
)

(define-read-only (get-protocol-tags (protocol-id uint))
  (map-get? protocol-tags protocol-id)
)

(define-read-only (get-user-stake (user principal))
  (default-to u0 (map-get? user-stakes user))
)

(define-read-only (get-user-reputation (user principal))
  (default-to u0 (map-get? user-reputation user))
)

(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals proposal-id)
)

(define-read-only (get-protocol-vote (protocol-id uint) (voter principal))
  (map-get? protocol-votes { protocol-id: protocol-id, voter: voter })
)

(define-read-only (get-proposal-vote (proposal-id uint) (voter principal))
  (map-get? proposal-votes { proposal-id: proposal-id, voter: voter })
)

(define-read-only (get-user-submissions (user principal))
  (default-to (list) (map-get? user-protocol-submissions user))
)

(define-read-only (get-protocol-review (protocol-id uint) (reviewer principal))
  (map-get? protocol-reviews { protocol-id: protocol-id, reviewer: reviewer })
)

(define-read-only (get-protocol-counter)
  (var-get protocol-counter)
)

(define-read-only (get-proposal-counter)
  (var-get proposal-counter)
)

(define-read-only (get-dao-treasury)
  (var-get dao-treasury)
)

;; TODO: private functions