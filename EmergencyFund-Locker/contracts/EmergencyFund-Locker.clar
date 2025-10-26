;; Emergency Fund Locker - Family emergency funds with tiered approval
;; Simple smart contract for Stacks blockchain

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-member (err u101))
(define-constant err-insufficient-balance (err u102))
(define-constant err-already-approved (err u103))
(define-constant err-not-enough-approvals (err u104))
(define-constant err-request-not-found (err u105))

;; Withdrawal tiers (in microSTX)
(define-constant tier-1-limit u1000000) ;; 1 STX - needs 1 approval
(define-constant tier-2-limit u5000000) ;; 5 STX - needs 2 approvals
;; Above tier-2 needs 3 approvals

;; Data Variables
(define-data-var fund-balance uint u0)
(define-data-var request-nonce uint u0)

;; Data Maps
(define-map family-members principal bool)
(define-map withdrawal-requests
  uint
  {
    requester: principal,
    amount: uint,
    approvals: uint,
    executed: bool
  }
)
(define-map request-approvers
  {request-id: uint, approver: principal}
  bool
)

;; Initialize contract owner as first family member
(map-set family-members contract-owner true)

;; Read-only functions
(define-read-only (get-balance)
  (var-get fund-balance)
)

(define-read-only (is-family-member (member principal))
  (default-to false (map-get? family-members member))
)

(define-read-only (get-withdrawal-request (request-id uint))
  (map-get? withdrawal-requests request-id)
)

(define-read-only (has-approved (request-id uint) (approver principal))
  (default-to false (map-get? request-approvers {request-id: request-id, approver: approver}))
)

(define-read-only (get-required-approvals (amount uint))
  (if (<= amount tier-1-limit)
    u1
    (if (<= amount tier-2-limit)
      u2
      u3
    )
  )
)

;; Public functions

;; Add a family member (only owner)
(define-public (add-family-member (member principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set family-members member true))
  )
)

;; Deposit funds to the emergency fund
(define-public (deposit (amount uint))
  (begin
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (var-set fund-balance (+ (var-get fund-balance) amount))
    (ok true)
  )
)

;; Create a withdrawal request
(define-public (create-withdrawal-request (amount uint))
  (let
    (
      (request-id (var-get request-nonce))
    )
    (asserts! (is-family-member tx-sender) err-not-member)
    (asserts! (<= amount (var-get fund-balance)) err-insufficient-balance)
    
    (map-set withdrawal-requests request-id
      {
        requester: tx-sender,
        amount: amount,
        approvals: u0,
        executed: false
      }
    )
    
    (var-set request-nonce (+ request-id u1))
    (ok request-id)
  )
)

;; Approve a withdrawal request
(define-public (approve-withdrawal (request-id uint))
  (let
    (
      (request (unwrap! (map-get? withdrawal-requests request-id) err-request-not-found))
      (already-approved (has-approved request-id tx-sender))
    )
    (asserts! (is-family-member tx-sender) err-not-member)
    (asserts! (not already-approved) err-already-approved)
    (asserts! (not (get executed request)) err-request-not-found)
    
    ;; Mark as approved by this member
    (map-set request-approvers {request-id: request-id, approver: tx-sender} true)
    
    ;; Increment approval count
    (map-set withdrawal-requests request-id
      (merge request {approvals: (+ (get approvals request) u1)})
    )
    
    (ok true)
  )
)

;; Execute withdrawal after sufficient approvals
(define-public (execute-withdrawal (request-id uint))
  (let
    (
      (request (unwrap! (map-get? withdrawal-requests request-id) err-request-not-found))
      (amount (get amount request))
      (required-approvals (get-required-approvals amount))
    )
    (asserts! (is-family-member tx-sender) err-not-member)
    (asserts! (not (get executed request)) err-request-not-found)
    (asserts! (>= (get approvals request) required-approvals) err-not-enough-approvals)
    (asserts! (<= amount (var-get fund-balance)) err-insufficient-balance)
    
    ;; Transfer funds
    (try! (as-contract (stx-transfer? amount tx-sender (get requester request))))
    
    ;; Update balance
    (var-set fund-balance (- (var-get fund-balance) amount))
    
    ;; Mark as executed
    (map-set withdrawal-requests request-id
      (merge request {executed: true})
    )
    
    (ok true)
  )
)