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
(define-constant ERR-BOUNTY-NOT-FOUND (err u107))
(define-constant ERR-BOUNTY-EXPIRED (err u108))
(define-constant ERR-BOUNTY-CLAIMED (err u109))
(define-constant ERR-INVALID-SUBMISSION (err u110))
(define-constant ERR-ALREADY-SUBMITTED (err u111))
(define-constant ERR-SUBMISSION-NOT-FOUND (err u112))
(define-constant ERR-BOUNTY-ACTIVE (err u113))
(define-constant ERR-METRICS-NOT-FOUND (err u114))
(define-constant ERR-INVALID-METRICS (err u115))
(define-constant ERR-METRICS-EXIST (err u116))
(define-constant ERR-UNAUTHORIZED-VALIDATOR (err u117))
(define-constant ERR-ALREADY-VALIDATED (err u118))
(define-constant ERR-INVALID-PERIOD (err u119))
(define-constant ERR-COLLECTION-NOT-FOUND (err u120))
(define-constant ERR-COLLECTION-EXISTS (err u121))
(define-constant ERR-NOT-COLLECTION-OWNER (err u122))
(define-constant ERR-NOT-COLLECTION-CONTRIBUTOR (err u123))
(define-constant ERR-PROTOCOL-NOT-IN-COLLECTION (err u124))
(define-constant ERR-PROTOCOL-ALREADY-IN-COLLECTION (err u125))
(define-constant ERR-COLLECTION-FULL (err u126))
(define-constant ERR-ALREADY-COLLECTION-CONTRIBUTOR (err u127))
(define-constant MIN-STAKE u1000000)
(define-constant VOTING-PERIOD u144)
(define-constant BOUNTY-DURATION u1008)
(define-constant METRICS-VALIDATION-PERIOD u72)
(define-constant MIN-VALIDATORS u3)
(define-constant MAX-COLLECTION-PROTOCOLS u20)
(define-constant MAX-COLLECTION-CONTRIBUTORS u10)

;; data vars
(define-data-var protocol-counter uint u0)
(define-data-var proposal-counter uint u0)
(define-data-var dao-treasury uint u0)
(define-data-var bounty-counter uint u0)
(define-data-var metrics-period-counter uint u0)
(define-data-var analytics-validator-counter uint u0)
(define-data-var collection-counter uint u0)
(define-data-var temp-protocol-id uint u0)
(define-data-var temp-collection-id uint u0)
(define-data-var temp-contributor principal tx-sender)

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

(define-map bounties
  uint
  {
    protocol-id: uint,
    creator: principal,
    title: (string-ascii 128),
    description: (string-ascii 512),
    reward-amount: uint,
    bounty-type: (string-ascii 32),
    status: (string-ascii 16),
    created-at: uint,
    expires-at: uint,
    winner: (optional principal),
    completion-proof: (optional (string-ascii 256))
  }
)

(define-map bounty-submissions
  { bounty-id: uint, submitter: principal }
  {
    submission-url: (string-ascii 256),
    description: (string-ascii 512),
    submitted-at: uint,
    status: (string-ascii 16),
    reviewed-by: (optional principal),
    review-notes: (optional (string-ascii 256))
  }
)

(define-map bounty-disputes
  uint
  {
    bounty-id: uint,
    disputer: principal,
    reason: (string-ascii 512),
    created-at: uint,
    resolved: bool,
    resolver: (optional principal),
    resolution: (optional (string-ascii 256))
  }
)

(define-map protocol-analytics
  { protocol-id: uint, period: uint }
  {
    total-value-locked: uint,
    transaction-volume: uint,
    active-users: uint,
    transaction-count: uint,
    health-score: uint,
    submitted-by: principal,
    submitted-at: uint,
    validation-count: uint,
    validated: bool,
    data-source: (string-ascii 128)
  }
)

(define-map analytics-validators
  principal
  {
    validator-id: uint,
    reputation-score: uint,
    validations-made: uint,
    accuracy-rating: uint,
    approved-by: principal,
    approved-at: uint
  }
)

(define-map analytics-validations
  { protocol-id: uint, period: uint, validator: principal }
  {
    validation-score: uint,
    accuracy-check: bool,
    notes: (string-ascii 256),
    validated-at: uint
  }
)

(define-map protocol-health-history
  { protocol-id: uint, period: uint }
  {
    calculated-score: uint,
    rank-position: uint,
    trend-direction: (string-ascii 16),
    calculated-at: uint
  }
)

;; Protocol Collections maps
(define-map collections
  uint
  {
    title: (string-ascii 128),
    description: (string-ascii 512),
    creator: principal,
    created-at: uint,
    is-public: bool,
    protocol-count: uint,
    contributor-count: uint,
    votes-for: uint,
    votes-against: uint
  }
)

(define-map collection-protocols
  uint
  (list 20 uint)
)

(define-map collection-contributors
  uint
  (list 10 principal)
)

(define-map collection-votes
  { collection-id: uint, voter: principal }
  { vote: bool, amount: uint }
)

(define-map user-collections
  principal
  (list 25 uint)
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

(define-public (create-bounty 
  (protocol-id uint)
  (title (string-ascii 128))
  (description (string-ascii 512))
  (reward-amount uint)
  (bounty-type (string-ascii 32))
)
  (let (
    (bounty-id (+ (var-get bounty-counter) u1))
    (protocol (unwrap! (map-get? protocols protocol-id) ERR-PROTOCOL-NOT-FOUND))
    (user-stake (default-to u0 (map-get? user-stakes tx-sender)))
  )
    (asserts! (>= user-stake MIN-STAKE) ERR-INSUFFICIENT-STAKE)
    (asserts! (> reward-amount u0) ERR-INVALID-VOTE)
    (try! (stx-transfer? reward-amount tx-sender (as-contract tx-sender)))
    (map-set bounties bounty-id {
      protocol-id: protocol-id,
      creator: tx-sender,
      title: title,
      description: description,
      reward-amount: reward-amount,
      bounty-type: bounty-type,
      status: "active",
      created-at: stacks-block-height,
      expires-at: (+ stacks-block-height BOUNTY-DURATION),
      winner: none,
      completion-proof: none
    })
    (var-set bounty-counter bounty-id)
    (map-set user-reputation tx-sender (+ (default-to u0 (map-get? user-reputation tx-sender)) u25))
    (ok bounty-id)
  )
)

(define-public (submit-bounty-work 
  (bounty-id uint)
  (submission-url (string-ascii 256))
  (description (string-ascii 512))
)
  (let (
    (bounty (unwrap! (map-get? bounties bounty-id) ERR-BOUNTY-NOT-FOUND))
    (existing-submission (map-get? bounty-submissions { bounty-id: bounty-id, submitter: tx-sender }))
  )
    (asserts! (is-none existing-submission) ERR-ALREADY-SUBMITTED)
    (asserts! (is-eq (get status bounty) "active") ERR-BOUNTY-CLAIMED)
    (asserts! (< stacks-block-height (get expires-at bounty)) ERR-BOUNTY-EXPIRED)
    (map-set bounty-submissions { bounty-id: bounty-id, submitter: tx-sender } {
      submission-url: submission-url,
      description: description,
      submitted-at: stacks-block-height,
      status: "pending",
      reviewed-by: none,
      review-notes: none
    })
    (map-set user-reputation tx-sender (+ (default-to u0 (map-get? user-reputation tx-sender)) u20))
    (ok true)
  )
)

(define-public (approve-bounty-submission 
  (bounty-id uint)
  (submitter principal)
  (completion-proof (string-ascii 256))
)
  (let (
    (bounty (unwrap! (map-get? bounties bounty-id) ERR-BOUNTY-NOT-FOUND))
    (submission (unwrap! (map-get? bounty-submissions { bounty-id: bounty-id, submitter: submitter }) ERR-SUBMISSION-NOT-FOUND))
  )
    (asserts! (is-eq tx-sender (get creator bounty)) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status bounty) "active") ERR-BOUNTY-CLAIMED)
    (asserts! (is-eq (get status submission) "pending") ERR-INVALID-SUBMISSION)
    (try! (as-contract (stx-transfer? (get reward-amount bounty) tx-sender submitter)))
    (map-set bounties bounty-id (merge bounty {
      status: "completed",
      winner: (some submitter),
      completion-proof: (some completion-proof)
    }))
    (map-set bounty-submissions { bounty-id: bounty-id, submitter: submitter } (merge submission {
      status: "approved",
      reviewed-by: (some tx-sender),
      review-notes: (some "Approved by bounty creator")
    }))
    (map-set user-reputation submitter (+ (default-to u0 (map-get? user-reputation submitter)) u100))
    (ok true)
  )
)

(define-public (reject-bounty-submission 
  (bounty-id uint)
  (submitter principal)
  (review-notes (string-ascii 256))
)
  (let (
    (bounty (unwrap! (map-get? bounties bounty-id) ERR-BOUNTY-NOT-FOUND))
    (submission (unwrap! (map-get? bounty-submissions { bounty-id: bounty-id, submitter: submitter }) ERR-SUBMISSION-NOT-FOUND))
  )
    (asserts! (is-eq tx-sender (get creator bounty)) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status submission) "pending") ERR-INVALID-SUBMISSION)
    (map-set bounty-submissions { bounty-id: bounty-id, submitter: submitter } (merge submission {
      status: "rejected",
      reviewed-by: (some tx-sender),
      review-notes: (some review-notes)
    }))
    (ok true)
  )
)

(define-public (cancel-bounty (bounty-id uint))
  (let ((bounty (unwrap! (map-get? bounties bounty-id) ERR-BOUNTY-NOT-FOUND)))
    (asserts! (is-eq tx-sender (get creator bounty)) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status bounty) "active") ERR-BOUNTY-CLAIMED)
    (try! (as-contract (stx-transfer? (get reward-amount bounty) tx-sender (get creator bounty))))
    (map-set bounties bounty-id (merge bounty { status: "cancelled" }))
    (ok true)
  )
)

(define-public (claim-expired-bounty (bounty-id uint))
  (let ((bounty (unwrap! (map-get? bounties bounty-id) ERR-BOUNTY-NOT-FOUND)))
    (asserts! (is-eq tx-sender (get creator bounty)) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status bounty) "active") ERR-BOUNTY-CLAIMED)
    (asserts! (>= stacks-block-height (get expires-at bounty)) ERR-BOUNTY-ACTIVE)
    (try! (as-contract (stx-transfer? (get reward-amount bounty) tx-sender (get creator bounty))))
    (map-set bounties bounty-id (merge bounty { status: "expired" }))
    (ok true)
  )
)

(define-public (create-bounty-dispute 
  (bounty-id uint)
  (reason (string-ascii 512))
)
  (let (
    (bounty (unwrap! (map-get? bounties bounty-id) ERR-BOUNTY-NOT-FOUND))
    (dispute-id (+ (var-get bounty-counter) u1000))
    (user-stake (default-to u0 (map-get? user-stakes tx-sender)))
  )
    (asserts! (>= user-stake MIN-STAKE) ERR-INSUFFICIENT-STAKE)
    (asserts! (is-eq (get status bounty) "completed") ERR-BOUNTY-ACTIVE)
    (map-set bounty-disputes dispute-id {
      bounty-id: bounty-id,
      disputer: tx-sender,
      reason: reason,
      created-at: stacks-block-height,
      resolved: false,
      resolver: none,
      resolution: none
    })
    (ok dispute-id)
  )
)

(define-public (resolve-bounty-dispute 
  (dispute-id uint)
  (resolution (string-ascii 256))
  (favor-submitter bool)
)
  (let (
    (dispute (unwrap! (map-get? bounty-disputes dispute-id) ERR-BOUNTY-NOT-FOUND))
    (bounty (unwrap! (map-get? bounties (get bounty-id dispute)) ERR-BOUNTY-NOT-FOUND))
  )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (not (get resolved dispute)) ERR-INVALID-SUBMISSION)
    (map-set bounty-disputes dispute-id (merge dispute {
      resolved: true,
      resolver: (some tx-sender),
      resolution: (some resolution)
    }))
    (if favor-submitter
      (map-set user-reputation (get disputer dispute) (+ (default-to u0 (map-get? user-reputation (get disputer dispute))) u50))
      (map-set user-reputation (get creator bounty) (+ (default-to u0 (map-get? user-reputation (get creator bounty))) u50))
    )
    (ok true)
  )
)

(define-public (register-analytics-validator (validator principal))
  (let ((validator-id (+ (var-get analytics-validator-counter) u1)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set analytics-validators validator {
      validator-id: validator-id,
      reputation-score: u100,
      validations-made: u0,
      accuracy-rating: u100,
      approved-by: tx-sender,
      approved-at: stacks-block-height
    })
    (var-set analytics-validator-counter validator-id)
    (ok validator-id)
  )
)

(define-public (submit-protocol-metrics 
  (protocol-id uint)
  (total-value-locked uint)
  (transaction-volume uint)
  (active-users uint)
  (transaction-count uint)
  (data-source (string-ascii 128))
)
  (let (
    (protocol (unwrap! (map-get? protocols protocol-id) ERR-PROTOCOL-NOT-FOUND))
    (current-period (+ (var-get metrics-period-counter) u1))
    (user-stake (default-to u0 (map-get? user-stakes tx-sender)))
    (existing-metrics (map-get? protocol-analytics { protocol-id: protocol-id, period: current-period }))
  )
    (asserts! (>= user-stake MIN-STAKE) ERR-INSUFFICIENT-STAKE)
    (asserts! (is-none existing-metrics) ERR-METRICS-EXIST)
    (asserts! (and (> total-value-locked u0) (> transaction-volume u0) (> active-users u0)) ERR-INVALID-METRICS)
    (let ((calculated-health-score (calculate-health-score total-value-locked transaction-volume active-users transaction-count)))
      (map-set protocol-analytics { protocol-id: protocol-id, period: current-period } {
        total-value-locked: total-value-locked,
        transaction-volume: transaction-volume,
        active-users: active-users,
        transaction-count: transaction-count,
        health-score: calculated-health-score,
        submitted-by: tx-sender,
        submitted-at: stacks-block-height,
        validation-count: u0,
        validated: false,
        data-source: data-source
      })
      (var-set metrics-period-counter current-period)
      (map-set user-reputation tx-sender (+ (default-to u0 (map-get? user-reputation tx-sender)) u30))
      (ok current-period)
    )
  )
)

(define-public (validate-protocol-metrics 
  (protocol-id uint)
  (period uint)
  (validation-score uint)
  (accuracy-check bool)
  (notes (string-ascii 256))
)
  (let (
    (metrics (unwrap! (map-get? protocol-analytics { protocol-id: protocol-id, period: period }) ERR-METRICS-NOT-FOUND))
    (validator (unwrap! (map-get? analytics-validators tx-sender) ERR-UNAUTHORIZED-VALIDATOR))
    (existing-validation (map-get? analytics-validations { protocol-id: protocol-id, period: period, validator: tx-sender }))
  )
    (asserts! (is-none existing-validation) ERR-ALREADY-VALIDATED)
    (asserts! (< stacks-block-height (+ (get submitted-at metrics) METRICS-VALIDATION-PERIOD)) ERR-INVALID-PERIOD)
    (asserts! (<= validation-score u100) ERR-INVALID-METRICS)
    (map-set analytics-validations { protocol-id: protocol-id, period: period, validator: tx-sender } {
      validation-score: validation-score,
      accuracy-check: accuracy-check,
      notes: notes,
      validated-at: stacks-block-height
    })
    (let ((new-validation-count (+ (get validation-count metrics) u1)))
      (map-set protocol-analytics { protocol-id: protocol-id, period: period } (merge metrics {
        validation-count: new-validation-count,
        validated: (>= new-validation-count MIN-VALIDATORS)
      }))
      (map-set analytics-validators tx-sender (merge validator {
        validations-made: (+ (get validations-made validator) u1)
      }))
      (if accuracy-check
        (map-set user-reputation tx-sender (+ (default-to u0 (map-get? user-reputation tx-sender)) u40))
        (map-set user-reputation tx-sender (+ (default-to u0 (map-get? user-reputation tx-sender)) u20))
      )
      (ok true)
    )
  )
)

(define-public (calculate-protocol-health-score 
  (protocol-id uint)
  (period uint)
)
  (let (
    (metrics (unwrap! (map-get? protocol-analytics { protocol-id: protocol-id, period: period }) ERR-METRICS-NOT-FOUND))
    (previous-period-metrics (map-get? protocol-analytics { protocol-id: protocol-id, period: (- period u1) }))
  )
    (asserts! (get validated metrics) ERR-INVALID-METRICS)
    (let (
      (health-score (get health-score metrics))
      (trend-direction (if (is-some previous-period-metrics)
        (if (> health-score (get health-score (unwrap-panic previous-period-metrics)))
          "up"
          (if (< health-score (get health-score (unwrap-panic previous-period-metrics)))
            "down"
            "stable"
          )
        )
        "new"
      ))
    )
      (map-set protocol-health-history { protocol-id: protocol-id, period: period } {
        calculated-score: health-score,
        rank-position: u0,
        trend-direction: trend-direction,
        calculated-at: stacks-block-height
      })
      (ok health-score)
    )
  )
)

(define-public (update-protocol-rankings (period uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (let ((protocol-count (var-get protocol-counter)))
      (fold update-single-protocol-rank (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10) { period: period, current-rank: u1 })
      (ok true)
    )
  )
)

(define-public (challenge-metrics-accuracy 
  (protocol-id uint)
  (period uint)
  (challenge-reason (string-ascii 512))
)
  (let (
    (metrics (unwrap! (map-get? protocol-analytics { protocol-id: protocol-id, period: period }) ERR-METRICS-NOT-FOUND))
    (user-stake (default-to u0 (map-get? user-stakes tx-sender)))
  )
    (asserts! (>= user-stake MIN-STAKE) ERR-INSUFFICIENT-STAKE)
    (asserts! (get validated metrics) ERR-INVALID-METRICS)
    (map-set protocol-analytics { protocol-id: protocol-id, period: period } (merge metrics {
      validated: false,
      validation-count: u0
    }))
    (map-set user-reputation tx-sender (+ (default-to u0 (map-get? user-reputation tx-sender)) u15))
    (ok true)
  )
)

;; Protocol Collections functions
(define-public (create-collection 
  (title (string-ascii 128))
  (description (string-ascii 512))
  (is-public bool)
)
  (let (
    (collection-id (+ (var-get collection-counter) u1))
    (user-stake (default-to u0 (map-get? user-stakes tx-sender)))
    (current-user-collections (default-to (list) (map-get? user-collections tx-sender)))
  )
    (asserts! (>= user-stake MIN-STAKE) ERR-INSUFFICIENT-STAKE)
    (map-set collections collection-id {
      title: title,
      description: description,
      creator: tx-sender,
      created-at: stacks-block-height,
      is-public: is-public,
      protocol-count: u0,
      contributor-count: u0,
      votes-for: u0,
      votes-against: u0
    })
    (map-set collection-protocols collection-id (list))
    (map-set collection-contributors collection-id (list))
    (map-set user-collections tx-sender (unwrap! (as-max-len? (append current-user-collections collection-id) u25) ERR-NOT-AUTHORIZED))
    (var-set collection-counter collection-id)
    (map-set user-reputation tx-sender (+ (default-to u0 (map-get? user-reputation tx-sender)) u20))
    (ok collection-id)
  )
)

(define-public (add-protocol-to-collection 
  (collection-id uint)
  (protocol-id uint)
)
  (let (
    (collection-data (unwrap! (map-get? collections collection-id) ERR-COLLECTION-NOT-FOUND))
    (protocol (unwrap! (map-get? protocols protocol-id) ERR-PROTOCOL-NOT-FOUND))
    (current-protocols (default-to (list) (map-get? collection-protocols collection-id)))
    (contributors (default-to (list) (map-get? collection-contributors collection-id)))
  )
    (asserts! (or 
      (is-eq tx-sender (get creator collection-data))
      (is-some (index-of contributors tx-sender))
    ) ERR-NOT-COLLECTION-CONTRIBUTOR)
    (asserts! (is-none (index-of current-protocols protocol-id)) ERR-PROTOCOL-ALREADY-IN-COLLECTION)
    (asserts! (< (len current-protocols) MAX-COLLECTION-PROTOCOLS) ERR-COLLECTION-FULL)
    (let ((new-protocols (unwrap! (as-max-len? (append current-protocols protocol-id) u20) ERR-COLLECTION-FULL)))
      (map-set collection-protocols collection-id new-protocols)
      (map-set collections collection-id (merge collection-data {
        protocol-count: (+ (get protocol-count collection-data) u1)
      }))
      (map-set user-reputation tx-sender (+ (default-to u0 (map-get? user-reputation tx-sender)) u10))
      (ok true)
    )
  )
)

(define-public (remove-protocol-from-collection 
  (collection-id uint)
  (protocol-id uint)
)
  (let (
    (collection-data (unwrap! (map-get? collections collection-id) ERR-COLLECTION-NOT-FOUND))
    (current-protocols (default-to (list) (map-get? collection-protocols collection-id)))
    (contributors (default-to (list) (map-get? collection-contributors collection-id)))
  )
    (asserts! (or 
      (is-eq tx-sender (get creator collection-data))
      (is-some (index-of contributors tx-sender))
    ) ERR-NOT-COLLECTION-CONTRIBUTOR)
    (asserts! (is-some (index-of current-protocols protocol-id)) ERR-PROTOCOL-NOT-IN-COLLECTION)
    (let ((new-protocols (filter remove-protocol-helper current-protocols)))
      (map-set collection-protocols collection-id new-protocols)
      (map-set collections collection-id (merge collection-data {
        protocol-count: (- (get protocol-count collection-data) u1)
      }))
      (var-set temp-protocol-id protocol-id)
      (ok true)
    )
  )
)

(define-public (delete-collection (collection-id uint))
  (let (
    (collection-data (unwrap! (map-get? collections collection-id) ERR-COLLECTION-NOT-FOUND))
    (user-collection-list (default-to (list) (map-get? user-collections tx-sender)))
  )
    (asserts! (is-eq tx-sender (get creator collection-data)) ERR-NOT-COLLECTION-OWNER)
    (map-delete collections collection-id)
    (map-delete collection-protocols collection-id)
    (map-delete collection-contributors collection-id)
    (let ((new-user-collections (filter remove-collection-helper user-collection-list)))
      (map-set user-collections tx-sender new-user-collections)
      (var-set temp-collection-id collection-id)
      (ok true)
    )
  )
)

(define-public (add-collection-contributor 
  (collection-id uint)
  (contributor principal)
)
  (let (
    (collection-data (unwrap! (map-get? collections collection-id) ERR-COLLECTION-NOT-FOUND))
    (current-contributors (default-to (list) (map-get? collection-contributors collection-id)))
    (user-stake (default-to u0 (map-get? user-stakes contributor)))
  )
    (asserts! (is-eq tx-sender (get creator collection-data)) ERR-NOT-COLLECTION-OWNER)
    (asserts! (>= user-stake MIN-STAKE) ERR-INSUFFICIENT-STAKE)
    (asserts! (is-none (index-of current-contributors contributor)) ERR-ALREADY-COLLECTION-CONTRIBUTOR)
    (asserts! (< (len current-contributors) MAX-COLLECTION-CONTRIBUTORS) ERR-COLLECTION-FULL)
    (let ((new-contributors (unwrap! (as-max-len? (append current-contributors contributor) u10) ERR-COLLECTION-FULL)))
      (map-set collection-contributors collection-id new-contributors)
      (map-set collections collection-id (merge collection-data {
        contributor-count: (+ (get contributor-count collection-data) u1)
      }))
      (map-set user-reputation contributor (+ (default-to u0 (map-get? user-reputation contributor)) u15))
      (ok true)
    )
  )
)

(define-public (remove-collection-contributor 
  (collection-id uint)
  (contributor principal)
)
  (let (
    (collection-data (unwrap! (map-get? collections collection-id) ERR-COLLECTION-NOT-FOUND))
    (current-contributors (default-to (list) (map-get? collection-contributors collection-id)))
  )
    (asserts! (is-eq tx-sender (get creator collection-data)) ERR-NOT-COLLECTION-OWNER)
    (asserts! (is-some (index-of current-contributors contributor)) ERR-NOT-COLLECTION-CONTRIBUTOR)
    (let ((new-contributors (filter remove-contributor-helper current-contributors)))
      (map-set collection-contributors collection-id new-contributors)
      (map-set collections collection-id (merge collection-data {
        contributor-count: (- (get contributor-count collection-data) u1)
      }))
      (var-set temp-contributor contributor)
      (ok true)
    )
  )
)

(define-public (vote-collection 
  (collection-id uint)
  (vote bool)
  (amount uint)
)
  (let (
    (collection-data (unwrap! (map-get? collections collection-id) ERR-COLLECTION-NOT-FOUND))
    (user-stake (default-to u0 (map-get? user-stakes tx-sender)))
    (existing-vote (map-get? collection-votes { collection-id: collection-id, voter: tx-sender }))
  )
    (asserts! (get is-public collection-data) ERR-NOT-AUTHORIZED)
    (asserts! (is-none existing-vote) ERR-ALREADY-VOTED)
    (asserts! (>= user-stake amount) ERR-INSUFFICIENT-STAKE)
    (asserts! (> amount u0) ERR-INVALID-VOTE)
    (map-set collection-votes { collection-id: collection-id, voter: tx-sender } { vote: vote, amount: amount })
    (if vote
      (map-set collections collection-id (merge collection-data { votes-for: (+ (get votes-for collection-data) amount) }))
      (map-set collections collection-id (merge collection-data { votes-against: (+ (get votes-against collection-data) amount) }))
    )
    (map-set user-reputation tx-sender (+ (default-to u0 (map-get? user-reputation tx-sender)) u5))
    (ok true)
  )
)

(define-private (calculate-health-score 
  (total-value-locked uint)
  (transaction-volume uint)
  (active-users uint)
  (transaction-count uint)
)
  (let (
    (tvl-weight u40)
    (volume-weight u30)
    (users-weight u20)
    (tx-weight u10)
    (normalized-tvl (/ total-value-locked u1000000))
    (normalized-volume (/ transaction-volume u100000))
    (normalized-users (/ active-users u1000))
    (normalized-tx (/ transaction-count u10000))
  )
    (+ 
      (* normalized-tvl tvl-weight)
      (* normalized-volume volume-weight)
      (* normalized-users users-weight)
      (* normalized-tx tx-weight)
    )
  )
)

(define-private (update-single-protocol-rank 
  (protocol-id uint)
  (acc { period: uint, current-rank: uint })
)
  (let (
    (metrics (map-get? protocol-analytics { protocol-id: protocol-id, period: (get period acc) }))
    (current-rank (get current-rank acc))
  )
    (if (is-some metrics)
      (begin
        (map-set protocol-health-history { protocol-id: protocol-id, period: (get period acc) } 
          (merge (default-to { calculated-score: u0, rank-position: u0, trend-direction: "new", calculated-at: u0 } 
                 (map-get? protocol-health-history { protocol-id: protocol-id, period: (get period acc) }))
                 { rank-position: current-rank }))
        { period: (get period acc), current-rank: (+ current-rank u1) }
      )
      acc
    )
  )
)

(define-private (remove-protocol-helper (item uint))
  (not (is-eq item (var-get temp-protocol-id)))
)

(define-private (remove-collection-helper (item uint))
  (not (is-eq item (var-get temp-collection-id)))
)

(define-private (remove-contributor-helper (item principal))
  (not (is-eq item (var-get temp-contributor)))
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

(define-read-only (get-bounty (bounty-id uint))
  (map-get? bounties bounty-id)
)

(define-read-only (get-bounty-submission (bounty-id uint) (submitter principal))
  (map-get? bounty-submissions { bounty-id: bounty-id, submitter: submitter })
)

(define-read-only (get-bounty-dispute (dispute-id uint))
  (map-get? bounty-disputes dispute-id)
)

(define-read-only (get-bounty-counter)
  (var-get bounty-counter)
)

(define-read-only (get-active-bounties-for-protocol (protocol-id uint))
  (let ((counter (var-get bounty-counter)))
    (fold check-bounty-for-protocol (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10 u11 u12 u13 u14 u15 u16 u17 u18 u19 u20) (list))
  )
)

(define-read-only (check-bounty-for-protocol (bounty-id uint) (acc (list 20 uint)))
  (let ((bounty (map-get? bounties bounty-id)))
    (if (and (is-some bounty) (is-eq (get status (unwrap-panic bounty)) "active"))
      (unwrap! (as-max-len? (append acc bounty-id) u20) acc)
      acc
    )
  )
)

(define-read-only (get-protocol-analytics (protocol-id uint) (period uint))
  (map-get? protocol-analytics { protocol-id: protocol-id, period: period })
)

(define-read-only (get-analytics-validator (validator principal))
  (map-get? analytics-validators validator)
)

(define-read-only (get-analytics-validation (protocol-id uint) (period uint) (validator principal))
  (map-get? analytics-validations { protocol-id: protocol-id, period: period, validator: validator })
)

(define-read-only (get-protocol-health-history (protocol-id uint) (period uint))
  (map-get? protocol-health-history { protocol-id: protocol-id, period: period })
)

(define-read-only (get-metrics-period-counter)
  (var-get metrics-period-counter)
)

(define-read-only (get-analytics-validator-counter)
  (var-get analytics-validator-counter)
)

(define-read-only (get-protocol-current-health-score (protocol-id uint))
  (let ((current-period (var-get metrics-period-counter)))
    (match (map-get? protocol-analytics { protocol-id: protocol-id, period: current-period })
      analytics (some (get health-score analytics))
      none
    )
  )
)

(define-read-only (get-top-protocols-by-health (period uint))
  (let ((protocol-count (var-get protocol-counter)))
    (fold check-protocol-health (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10) { period: period, results: (list) })
  )
)

(define-read-only (check-protocol-health 
  (protocol-id uint) 
  (acc { period: uint, results: (list 10 { protocol-id: uint, health-score: uint }) })
)
  (let (
    (period (get period acc))
    (results (get results acc))
    (analytics (map-get? protocol-analytics { protocol-id: protocol-id, period: period }))
  )
    (if (and (is-some analytics) (get validated (unwrap-panic analytics)))
      (match (as-max-len? (append results { protocol-id: protocol-id, health-score: (get health-score (unwrap-panic analytics)) }) u10)
        new-results { period: period, results: new-results }
        acc
      )
      acc
    )
  )
)

(define-read-only (get-protocol-trend (protocol-id uint) (current-period uint))
  (let (
    (current-health (map-get? protocol-health-history { protocol-id: protocol-id, period: current-period }))
    (previous-health (map-get? protocol-health-history { protocol-id: protocol-id, period: (- current-period u1) }))
  )
    (if (and (is-some current-health) (is-some previous-health))
      (some (get trend-direction (unwrap-panic current-health)))
      none
    )
  )
)

;; Protocol Collections read-only functions
(define-read-only (get-collection (collection-id uint))
  (map-get? collections collection-id)
)

(define-read-only (get-collection-protocols (collection-id uint))
  (default-to (list) (map-get? collection-protocols collection-id))
)

(define-read-only (get-collection-contributors (collection-id uint))
  (default-to (list) (map-get? collection-contributors collection-id))
)

(define-read-only (get-collection-vote (collection-id uint) (voter principal))
  (map-get? collection-votes { collection-id: collection-id, voter: voter })
)

(define-read-only (get-user-collections (user principal))
  (default-to (list) (map-get? user-collections user))
)

(define-read-only (get-collection-counter)
  (var-get collection-counter)
)

(define-read-only (get-public-collections)
  (let ((counter (var-get collection-counter)))
    (fold check-public-collection (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10 u11 u12 u13 u14 u15 u16 u17 u18 u19 u20) (list))
  )
)

(define-read-only (check-public-collection (collection-id uint) (acc (list 20 uint)))
  (let ((collection-data (map-get? collections collection-id)))
    (if (and (is-some collection-data) (get is-public (unwrap-panic collection-data)))
      (unwrap! (as-max-len? (append acc collection-id) u20) acc)
      acc
    )
  )
)

(define-read-only (get-popular-collections)
  (let ((counter (var-get collection-counter)))
    (fold check-collection-popularity (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10) { results: (list), min-votes: u10000 })
  )
)

(define-read-only (check-collection-popularity 
  (collection-id uint) 
  (acc { results: (list 10 { collection-id: uint, votes-for: uint }), min-votes: uint })
)
  (let (
    (results (get results acc))
    (min-votes (get min-votes acc))
    (collection-data (map-get? collections collection-id))
  )
    (if (and 
         (is-some collection-data) 
         (get is-public (unwrap-panic collection-data))
         (> (get votes-for (unwrap-panic collection-data)) min-votes)
       )
      (match (as-max-len? (append results { collection-id: collection-id, votes-for: (get votes-for (unwrap-panic collection-data)) }) u10)
        new-results { results: new-results, min-votes: min-votes }
        acc
      )
      acc
    )
  )
)

(define-read-only (get-collection-stats (collection-id uint))
  (let ((collection-data (map-get? collections collection-id)))
    (if (is-some collection-data)
      (some {
        protocol-count: (get protocol-count (unwrap-panic collection-data)),
        contributor-count: (get contributor-count (unwrap-panic collection-data)),
        votes-for: (get votes-for (unwrap-panic collection-data)),
        votes-against: (get votes-against (unwrap-panic collection-data)),
        net-votes: (- (get votes-for (unwrap-panic collection-data)) (get votes-against (unwrap-panic collection-data))),
        created-at: (get created-at (unwrap-panic collection-data)),
        is-public: (get is-public (unwrap-panic collection-data))
      })
      none
    )
  )
)

(define-read-only (is-collection-contributor (collection-id uint) (user principal))
  (let (
    (collection-data (map-get? collections collection-id))
    (contributors (default-to (list) (map-get? collection-contributors collection-id)))
  )
    (if (is-some collection-data)
      (or 
        (is-eq user (get creator (unwrap-panic collection-data)))
        (is-some (index-of contributors user))
      )
      false
    )
  )
)

(define-read-only (get-collections-by-category (category (string-ascii 32)))
  (let ((counter (var-get collection-counter)))
    (fold check-collection-category (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10) { category: category, results: (list) })
  )
)

(define-read-only (check-collection-category 
  (collection-id uint) 
  (acc { category: (string-ascii 32), results: (list 10 uint) })
)
  (let (
    (category (get category acc))
    (results (get results acc))
    (collection-data (map-get? collections collection-id))
    (protocols-in-collection (default-to (list) (map-get? collection-protocols collection-id)))
  )
    (if (and 
         (is-some collection-data)
         (get is-public (unwrap-panic collection-data))
         (> (len protocols-in-collection) u0)
       )
      (let ((first-protocol-id (unwrap-panic (element-at protocols-in-collection u0))))
        (let ((protocol-info (map-get? protocols first-protocol-id)))
          (if (and 
               (is-some protocol-info)
               (is-eq (get category (unwrap-panic protocol-info)) category)
             )
            (match (as-max-len? (append results collection-id) u10)
              new-results { category: category, results: new-results }
              acc
            )
            acc
          )
        )
      )
      acc
    )
  )
)


