;; PropPass - Real Estate NFT Passport Contract
;; A comprehensive property certification and ownership system

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-invalid-valuation (err u105))
(define-constant err-not-authority (err u106))
(define-constant err-invalid-property (err u107))

;; Property status types
(define-constant status-active u1)
(define-constant status-pending u2)
(define-constant status-sold u3)
(define-constant status-disputed u4)
(define-constant status-inactive u5)

;; Data Variables
(define-data-var next-property-id uint u1)
(define-data-var total-properties uint u0)
(define-data-var total-transfers uint u0)
(define-data-var total-verifications uint u0)

;; Data Maps
(define-map properties
  { property-id: uint }
  {
    owner: principal,
    property-address: (string-ascii 200),
    property-type: (string-ascii 50),
    square-footage: uint,
    year-built: uint,
    current-valuation: uint,
    status: uint,
    created-at: uint,
    last-updated: uint,
    bedrooms: uint,
    bathrooms: uint,
    lot-size: uint,
    tax-id: (string-ascii 50)
  }
)

(define-map property-ownership-history
  { property-id: uint, sequence: uint }
  {
    previous-owner: principal,
    new-owner: principal,
    transfer-date: uint,
    transfer-price: uint,
    transfer-note: (string-ascii 100)
  }
)

(define-map property-transfer-count
  { property-id: uint }
  { count: uint }
)

(define-map verification-authorities
  { authority: principal }
  { 
    authorized: bool,
    authorized-at: uint,
    authority-name: (string-ascii 100)
  }
)

(define-map property-verifications
  { property-id: uint, verification-id: uint }
  {
    verified-by: principal,
    verification-date: uint,
    verification-type: (string-ascii 50),
    verification-notes: (string-ascii 200),
    verification-status: bool
  }
)

(define-map property-verification-count
  { property-id: uint }
  { count: uint }
)

(define-map owner-property-count
  { owner: principal }
  { count: uint }
)

(define-map property-valuation-history
  { property-id: uint, valuation-id: uint }
  {
    valuation: uint,
    valued-at: uint,
    valued-by: principal,
    valuation-reason: (string-ascii 100)
  }
)

(define-map property-valuation-count
  { property-id: uint }
  { count: uint }
)

;; Authorization Functions
(define-public (set-verification-authority (authority principal) (authority-name (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set verification-authorities
      { authority: authority }
      {
        authorized: true,
        authorized-at: stacks-block-height,
        authority-name: authority-name
      }
    ))
  )
)

(define-public (revoke-verification-authority (authority principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set verification-authorities
      { authority: authority }
      {
        authorized: false,
        authorized-at: stacks-block-height,
        authority-name: ""
      }
    ))
  )
)

;; Core Property Functions
(define-public (mint-property-passport
  (property-address (string-ascii 200))
  (property-type (string-ascii 50))
  (square-footage uint)
  (year-built uint)
  (initial-valuation uint)
  (bedrooms uint)
  (bathrooms uint)
  (lot-size uint)
  (tax-id (string-ascii 50))
)
  (let
    (
      (property-id (var-get next-property-id))
      (current-owner-count (default-to { count: u0 } (map-get? owner-property-count { owner: tx-sender })))
    )
    (asserts! (> initial-valuation u0) err-invalid-valuation)
    (asserts! (> square-footage u0) err-invalid-property)
    
    (map-set properties
      { property-id: property-id }
      {
        owner: tx-sender,
        property-address: property-address,
        property-type: property-type,
        square-footage: square-footage,
        year-built: year-built,
        current-valuation: initial-valuation,
        status: status-active,
        created-at: stacks-block-height,
        last-updated: stacks-block-height,
        bedrooms: bedrooms,
        bathrooms: bathrooms,
        lot-size: lot-size,
        tax-id: tax-id
      }
    )
    
    (map-set property-transfer-count
      { property-id: property-id }
      { count: u0 }
    )
    
    (map-set property-verification-count
      { property-id: property-id }
      { count: u0 }
    )
    
    (map-set property-valuation-count
      { property-id: property-id }
      { count: u1 }
    )
    
    (map-set property-valuation-history
      { property-id: property-id, valuation-id: u0 }
      {
        valuation: initial-valuation,
        valued-at: stacks-block-height,
        valued-by: tx-sender,
        valuation-reason: "Initial valuation"
      }
    )
    
    (map-set owner-property-count
      { owner: tx-sender }
      { count: (+ (get count current-owner-count) u1) }
    )
    
    (var-set next-property-id (+ property-id u1))
    (var-set total-properties (+ (var-get total-properties) u1))
    
    (ok property-id)
  )
)

(define-public (transfer-property (property-id uint) (new-owner principal) (transfer-price uint) (transfer-note (string-ascii 100)))
  (let
    (
      (property (unwrap! (map-get? properties { property-id: property-id }) err-not-found))
      (current-transfer-count (default-to { count: u0 } (map-get? property-transfer-count { property-id: property-id })))
      (current-owner-old-count (default-to { count: u0 } (map-get? owner-property-count { owner: tx-sender })))
      (current-owner-new-count (default-to { count: u0 } (map-get? owner-property-count { owner: new-owner })))
    )
    (asserts! (is-eq (get owner property) tx-sender) err-unauthorized)
    (asserts! (not (is-eq tx-sender new-owner)) err-unauthorized)
    
    (map-set property-ownership-history
      { property-id: property-id, sequence: (get count current-transfer-count) }
      {
        previous-owner: tx-sender,
        new-owner: new-owner,
        transfer-date: stacks-block-height,
        transfer-price: transfer-price,
        transfer-note: transfer-note
      }
    )
    
    (map-set property-transfer-count
      { property-id: property-id }
      { count: (+ (get count current-transfer-count) u1) }
    )
    
    (map-set properties
      { property-id: property-id }
      (merge property { owner: new-owner, last-updated: stacks-block-height, status: status-sold })
    )
    
    (map-set owner-property-count
      { owner: tx-sender }
      { count: (- (get count current-owner-old-count) u1) }
    )
    
    (map-set owner-property-count
      { owner: new-owner }
      { count: (+ (get count current-owner-new-count) u1) }
    )
    
    (var-set total-transfers (+ (var-get total-transfers) u1))
    
    (ok true)
  )
)

(define-public (update-property-status (property-id uint) (new-status uint))
  (let
    (
      (property (unwrap! (map-get? properties { property-id: property-id }) err-not-found))
    )
    (asserts! (is-eq (get owner property) tx-sender) err-unauthorized)
    (asserts! (<= new-status status-inactive) err-invalid-status)
    (asserts! (>= new-status status-active) err-invalid-status)
    
    (ok (map-set properties
      { property-id: property-id }
      (merge property { status: new-status, last-updated: stacks-block-height })
    ))
  )
)

(define-public (update-property-valuation (property-id uint) (new-valuation uint) (valuation-reason (string-ascii 100)))
  (let
    (
      (property (unwrap! (map-get? properties { property-id: property-id }) err-not-found))
      (current-valuation-count (default-to { count: u0 } (map-get? property-valuation-count { property-id: property-id })))
    )
    (asserts! (is-eq (get owner property) tx-sender) err-unauthorized)
    (asserts! (> new-valuation u0) err-invalid-valuation)
    
    (map-set property-valuation-history
      { property-id: property-id, valuation-id: (get count current-valuation-count) }
      {
        valuation: new-valuation,
        valued-at: stacks-block-height,
        valued-by: tx-sender,
        valuation-reason: valuation-reason
      }
    )
    
    (map-set property-valuation-count
      { property-id: property-id }
      { count: (+ (get count current-valuation-count) u1) }
    )
    
    (ok (map-set properties
      { property-id: property-id }
      (merge property { current-valuation: new-valuation, last-updated: stacks-block-height })
    ))
  )
)

(define-public (add-property-verification
  (property-id uint)
  (verification-type (string-ascii 50))
  (verification-notes (string-ascii 200))
)
  (let
    (
      (property (unwrap! (map-get? properties { property-id: property-id }) err-not-found))
      (authority (unwrap! (map-get? verification-authorities { authority: tx-sender }) err-not-authority))
      (current-verification-count (default-to { count: u0 } (map-get? property-verification-count { property-id: property-id })))
    )
    (asserts! (get authorized authority) err-not-authority)
    
    (map-set property-verifications
      { property-id: property-id, verification-id: (get count current-verification-count) }
      {
        verified-by: tx-sender,
        verification-date: stacks-block-height,
        verification-type: verification-type,
        verification-notes: verification-notes,
        verification-status: true
      }
    )
    
    (map-set property-verification-count
      { property-id: property-id }
      { count: (+ (get count current-verification-count) u1) }
    )
    
    (var-set total-verifications (+ (var-get total-verifications) u1))
    
    (ok true)
  )
)

;; Read-Only Functions
(define-read-only (get-property-details (property-id uint))
  (ok (unwrap! (map-get? properties { property-id: property-id }) err-not-found))
)

(define-read-only (get-property-owner (property-id uint))
  (ok (get owner (unwrap! (map-get? properties { property-id: property-id }) err-not-found)))
)

(define-read-only (get-property-status (property-id uint))
  (ok (get status (unwrap! (map-get? properties { property-id: property-id }) err-not-found)))
)

(define-read-only (get-property-valuation (property-id uint))
  (ok (get current-valuation (unwrap! (map-get? properties { property-id: property-id }) err-not-found)))
)

(define-read-only (get-transfer-history (property-id uint) (sequence uint))
  (ok (unwrap! (map-get? property-ownership-history { property-id: property-id, sequence: sequence }) err-not-found))
)

(define-read-only (get-transfer-count (property-id uint))
  (ok (get count (default-to { count: u0 } (map-get? property-transfer-count { property-id: property-id }))))
)

(define-read-only (get-verification (property-id uint) (verification-id uint))
  (ok (unwrap! (map-get? property-verifications { property-id: property-id, verification-id: verification-id }) err-not-found))
)

(define-read-only (get-verification-count (property-id uint))
  (ok (get count (default-to { count: u0 } (map-get? property-verification-count { property-id: property-id }))))
)

(define-read-only (get-valuation-history (property-id uint) (valuation-id uint))
  (ok (unwrap! (map-get? property-valuation-history { property-id: property-id, valuation-id: valuation-id }) err-not-found))
)

(define-read-only (get-valuation-count (property-id uint))
  (ok (get count (default-to { count: u0 } (map-get? property-valuation-count { property-id: property-id }))))
)

(define-read-only (is-verification-authority (authority principal))
  (match (map-get? verification-authorities { authority: authority })
    auth-data (ok (get authorized auth-data))
    (ok false)
  )
)

(define-read-only (get-owner-property-count (owner principal))
  (ok (get count (default-to { count: u0 } (map-get? owner-property-count { owner: owner }))))
)

(define-read-only (get-total-properties)
  (ok (var-get total-properties))
)

(define-read-only (get-total-transfers)
  (ok (var-get total-transfers))
)

(define-read-only (get-total-verifications)
  (ok (var-get total-verifications))
)

(define-read-only (get-next-property-id)
  (ok (var-get next-property-id))
)

(define-read-only (get-contract-owner)
  (ok contract-owner)
)

;; title: property-passport
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

