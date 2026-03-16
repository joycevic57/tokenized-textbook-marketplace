;; Tokenized Digital Textbook Marketplace
;; A blockchain-based platform for buying and reselling digital textbook licenses

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-publisher (err u101))
(define-constant err-already-publisher (err u102))
(define-constant err-textbook-not-found (err u103))
(define-constant err-invalid-price (err u104))
(define-constant err-invalid-royalty (err u105))
(define-constant err-license-not-found (err u106))
(define-constant err-not-license-owner (err u107))
(define-constant err-license-already-listed (err u108))
(define-constant err-listing-not-found (err u109))
(define-constant err-insufficient-payment (err u110))
(define-constant err-transfer-failed (err u111))
(define-constant err-textbook-unavailable (err u112))
(define-constant err-invalid-listing (err u113))
(define-constant err-cannot-buy-own-listing (err u114))
(define-constant err-withdrawal-failed (err u115))

;; Data Variables
(define-data-var next-textbook-id uint u1)
(define-data-var next-license-id uint u1)
(define-data-var next-listing-id uint u1)
(define-data-var contract-owner-principal principal contract-owner)

;; Data Maps

;; Publishers map - tracks registered publishers
(define-map publishers
  principal
  {
    registered: bool,
    total-textbooks: uint,
    total-earnings: uint,
    join-block: uint
  }
)

;; Textbooks map - stores textbook information
(define-map textbooks
  uint
  {
    publisher: principal,
    title: (string-ascii 100),
    author: (string-ascii 100),
    isbn: (string-ascii 20),
    edition: uint,
    subject: (string-ascii 50),
    price: uint,
    royalty-percent: uint,
    available: bool,
    total-licenses: uint,
    created-at: uint
  }
)

;; Licenses map - tracks ownership of textbook licenses
(define-map licenses
  uint
  {
    textbook-id: uint,
    owner: principal,
    purchase-price: uint,
    purchased-at: uint,
    is-listed: bool,
    previous-owner: (optional principal)
  }
)

;; Listings map - tracks active resale listings
(define-map listings
  uint
  {
    license-id: uint,
    seller: principal,
    price: uint,
    textbook-id: uint,
    listed-at: uint,
    active: bool
  }
)

;; Publisher earnings tracking
(define-map publisher-earnings
  principal
  uint
)

;; License ownership lookup
(define-map license-owners
  uint
  principal
)

;; User licenses tracking
(define-map user-licenses
  { owner: principal, license-id: uint }
  bool
)

;; Private Functions

;; Calculate royalty amount from a price
(define-private (calculate-royalty (price uint) (royalty-percent uint))
  (/ (* price royalty-percent) u100)
)

;; Transfer STX with error handling
(define-private (transfer-stx (amount uint) (sender principal) (recipient principal))
  (if (is-eq amount u0)
    (ok true)
    (stx-transfer? amount sender recipient)
  )
)

;; Public Functions

;; Set contract owner (only current owner)
(define-public (set-contract-owner (new-owner principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner-principal)) err-owner-only)
    (var-set contract-owner-principal new-owner)
    (ok true)
  )
)

;; Register as a publisher
(define-public (register-publisher)
  (let
    (
      (existing-publisher (map-get? publishers tx-sender))
    )
    (asserts! (is-none existing-publisher) err-already-publisher)
    (map-set publishers tx-sender {
      registered: true,
      total-textbooks: u0,
      total-earnings: u0,
      join-block: stacks-block-height
    })
    (ok true)
  )
)

;; List a new textbook (publisher only)
(define-public (list-textbook 
  (title (string-ascii 100))
  (author (string-ascii 100))
  (isbn (string-ascii 20))
  (edition uint)
  (subject (string-ascii 50))
  (price uint)
  (royalty-percent uint)
)
  (let
    (
      (publisher-data (unwrap! (map-get? publishers tx-sender) err-not-publisher))
      (textbook-id (var-get next-textbook-id))
    )
    (asserts! (> price u0) err-invalid-price)
    (asserts! (<= royalty-percent u50) err-invalid-royalty)
    
    (map-set textbooks textbook-id {
      publisher: tx-sender,
      title: title,
      author: author,
      isbn: isbn,
      edition: edition,
      subject: subject,
      price: price,
      royalty-percent: royalty-percent,
      available: true,
      total-licenses: u0,
      created-at: stacks-block-height
    })
    
    (map-set publishers tx-sender 
      (merge publisher-data { total-textbooks: (+ (get total-textbooks publisher-data) u1) })
    )
    
    (var-set next-textbook-id (+ textbook-id u1))
    (ok textbook-id)
  )
)

;; Update textbook information (publisher only)
(define-public (update-textbook
  (textbook-id uint)
  (price uint)
  (available bool)
)
  (let
    (
      (textbook (unwrap! (map-get? textbooks textbook-id) err-textbook-not-found))
    )
    (asserts! (is-eq tx-sender (get publisher textbook)) err-not-publisher)
    (asserts! (> price u0) err-invalid-price)
    
    (map-set textbooks textbook-id (merge textbook {
      price: price,
      available: available
    }))
    (ok true)
  )
)

;; Purchase a textbook license from publisher
(define-public (purchase-license (textbook-id uint))
  (let
    (
      (textbook (unwrap! (map-get? textbooks textbook-id) err-textbook-not-found))
      (license-id (var-get next-license-id))
      (price (get price textbook))
      (publisher (get publisher textbook))
    )
    (asserts! (get available textbook) err-textbook-unavailable)
    (asserts! (>= (stx-get-balance tx-sender) price) err-insufficient-payment)
    
    ;; Transfer payment to publisher
    (try! (transfer-stx price tx-sender publisher))
    
    ;; Create license
    (map-set licenses license-id {
      textbook-id: textbook-id,
      owner: tx-sender,
      purchase-price: price,
      purchased-at: stacks-block-height,
      is-listed: false,
      previous-owner: none
    })
    
    ;; Update ownership tracking
    (map-set license-owners license-id tx-sender)
    (map-set user-licenses { owner: tx-sender, license-id: license-id } true)
    
    ;; Update textbook stats
    (map-set textbooks textbook-id 
      (merge textbook { total-licenses: (+ (get total-licenses textbook) u1) })
    )
    
    ;; Update publisher earnings
    (let
      (
        (current-earnings (default-to u0 (map-get? publisher-earnings publisher)))
      )
      (map-set publisher-earnings publisher (+ current-earnings price))
    )
    
    (var-set next-license-id (+ license-id u1))
    (ok license-id)
  )
)

;; List a license for resale
(define-public (list-license-for-resale (license-id uint) (resale-price uint))
  (let
    (
      (license (unwrap! (map-get? licenses license-id) err-license-not-found))
      (listing-id (var-get next-listing-id))
    )
    (asserts! (is-eq tx-sender (get owner license)) err-not-license-owner)
    (asserts! (not (get is-listed license)) err-license-already-listed)
    (asserts! (> resale-price u0) err-invalid-price)
    
    ;; Create listing
    (map-set listings listing-id {
      license-id: license-id,
      seller: tx-sender,
      price: resale-price,
      textbook-id: (get textbook-id license),
      listed-at: stacks-block-height,
      active: true
    })
    
    ;; Mark license as listed
    (map-set licenses license-id (merge license { is-listed: true }))
    
    (var-set next-listing-id (+ listing-id u1))
    (ok listing-id)
  )
)

;; Cancel a listing
(define-public (cancel-listing (listing-id uint))
  (let
    (
      (listing (unwrap! (map-get? listings listing-id) err-listing-not-found))
      (license (unwrap! (map-get? licenses (get license-id listing)) err-license-not-found))
    )
    (asserts! (is-eq tx-sender (get seller listing)) err-not-license-owner)
    (asserts! (get active listing) err-invalid-listing)
    
    ;; Deactivate listing
    (map-set listings listing-id (merge listing { active: false }))
    
    ;; Unmark license as listed
    (map-set licenses (get license-id listing) (merge license { is-listed: false }))
    
    (ok true)
  )
)

;; Purchase a resale license
(define-public (purchase-resale-license (listing-id uint))
  (let
    (
      (listing (unwrap! (map-get? listings listing-id) err-listing-not-found))
      (license (unwrap! (map-get? licenses (get license-id listing)) err-license-not-found))
      (textbook (unwrap! (map-get? textbooks (get textbook-id license)) err-textbook-not-found))
      (price (get price listing))
      (seller (get seller listing))
      (publisher (get publisher textbook))
      (royalty-amount (calculate-royalty price (get royalty-percent textbook)))
      (seller-amount (- price royalty-amount))
      (license-id (get license-id listing))
    )
    (asserts! (get active listing) err-invalid-listing)
    (asserts! (not (is-eq tx-sender seller)) err-cannot-buy-own-listing)
    (asserts! (>= (stx-get-balance tx-sender) price) err-insufficient-payment)
    
    ;; Transfer royalty to publisher
    (if (> royalty-amount u0)
      (try! (transfer-stx royalty-amount tx-sender publisher))
      true
    )
    
    ;; Transfer payment to seller
    (try! (transfer-stx seller-amount tx-sender seller))
    
    ;; Update license ownership
    (map-set licenses license-id {
      textbook-id: (get textbook-id license),
      owner: tx-sender,
      purchase-price: price,
      purchased-at: stacks-block-height,
      is-listed: false,
      previous-owner: (some seller)
    })
    
    ;; Update ownership tracking
    (map-delete user-licenses { owner: seller, license-id: license-id })
    (map-set license-owners license-id tx-sender)
    (map-set user-licenses { owner: tx-sender, license-id: license-id } true)
    
    ;; Update publisher earnings with royalty
    (let
      (
        (current-earnings (default-to u0 (map-get? publisher-earnings publisher)))
      )
      (map-set publisher-earnings publisher (+ current-earnings royalty-amount))
    )
    
    ;; Deactivate listing
    (map-set listings listing-id (merge listing { active: false }))
    
    (ok true)
  )
)

;; Withdraw publisher earnings
(define-public (withdraw-earnings)
  (let
    (
      (publisher-data (unwrap! (map-get? publishers tx-sender) err-not-publisher))
      (earnings (default-to u0 (map-get? publisher-earnings tx-sender)))
    )
    (asserts! (> earnings u0) err-withdrawal-failed)
    
    ;; Reset earnings to 0
    (map-set publisher-earnings tx-sender u0)
    
    ;; Note: In a real implementation, this would transfer from contract balance
    ;; For this simplified version, earnings are already with the publisher
    
    (ok earnings)
  )
)

;; Read-Only Functions

;; Get textbook information
(define-read-only (get-textbook (textbook-id uint))
  (ok (map-get? textbooks textbook-id))
)

;; Get license information
(define-read-only (get-license (license-id uint))
  (ok (map-get? licenses license-id))
)

;; Get listing information
(define-read-only (get-listing (listing-id uint))
  (ok (map-get? listings listing-id))
)

;; Get publisher information
(define-read-only (get-publisher (publisher principal))
  (ok (map-get? publishers publisher))
)

;; Check if address is a publisher
(define-read-only (is-publisher (address principal))
  (is-some (map-get? publishers address))
)

;; Get publisher earnings
(define-read-only (get-publisher-earnings (publisher principal))
  (ok (default-to u0 (map-get? publisher-earnings publisher)))
)

;; Get license owner
(define-read-only (get-license-owner (license-id uint))
  (ok (map-get? license-owners license-id))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok (var-get contract-owner-principal))
)

;; Get next textbook ID
(define-read-only (get-next-textbook-id)
  (ok (var-get next-textbook-id))
)

;; Get next license ID
(define-read-only (get-next-license-id)
  (ok (var-get next-license-id))
)

;; Get next listing ID
(define-read-only (get-next-listing-id)
  (ok (var-get next-listing-id))
)

;; Check if user owns license
(define-read-only (user-owns-license (owner principal) (license-id uint))
  (default-to false (map-get? user-licenses { owner: owner, license-id: license-id }))
)

;; Get textbook price
(define-read-only (get-textbook-price (textbook-id uint))
  (match (map-get? textbooks textbook-id)
    textbook (ok (get price textbook))
    err-textbook-not-found
  )
)

;; Get textbook availability
(define-read-only (get-textbook-availability (textbook-id uint))
  (match (map-get? textbooks textbook-id)
    textbook (ok (get available textbook))
    err-textbook-not-found
  )
)

;; Get license listing status
(define-read-only (is-license-listed (license-id uint))
  (match (map-get? licenses license-id)
    license (ok (get is-listed license))
    err-license-not-found
  )
)

;; Get listing active status
(define-read-only (is-listing-active (listing-id uint))
  (match (map-get? listings listing-id)
    listing (ok (get active listing))
    err-listing-not-found
  )
)

;; title: textbook-marketplace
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

