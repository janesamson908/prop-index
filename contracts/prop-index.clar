;; PropIndex - Real Estate Token Index Fund Contract
;; A decentralized index fund for tokenized real estate properties

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-invalid-amount (err u102))
(define-constant err-property-not-found (err u103))
(define-constant err-property-exists (err u104))
(define-constant err-insufficient-balance (err u105))
(define-constant err-fund-not-initialized (err u106))
(define-constant err-already-initialized (err u107))
(define-constant err-zero-shares (err u108))
(define-constant err-minimum-not-met (err u109))
(define-constant err-cooldown-active (err u110))
(define-constant err-invalid-property (err u111))
(define-constant err-calculation-error (err u112))
(define-constant err-no-properties (err u113))

;; Scaling factor for precision in calculations
(define-constant precision-factor u1000000)
(define-constant minimum-investment u1000000) ;; 1 STX minimum
(define-constant redemption-cooldown u144) ;; ~1 day in blocks

;; Data Variables
(define-data-var fund-manager principal contract-owner)
(define-data-var fund-initialized bool false)
(define-data-var total-shares uint u0)
(define-data-var total-fund-value uint u0)
(define-data-var property-count uint u0)
(define-data-var share-price uint u1000000) ;; Initial price 1 STX
(define-data-var management-fee-rate uint u200) ;; 2% = 200 basis points
(define-data-var last-rebalance-block uint u0)

;; Data Maps
(define-map property-tokens
  { property-id: uint }
  {
    token-address: principal,
    token-name: (string-ascii 64),
    allocation: uint,
    current-value: uint,
    total-tokens: uint,
    active: bool,
    added-at-block: uint
  }
)

(define-map property-valuations
  { property-id: uint }
  {
    valuation-per-token: uint,
    last-updated: uint,
    updated-by: principal
  }
)

(define-map investor-shares
  { investor: principal }
  {
    share-balance: uint,
    total-invested: uint,
    last-purchase-block: uint,
    last-redemption-block: uint
  }
)

(define-map investor-property-holdings
  { investor: principal, property-id: uint }
  { token-amount: uint }
)

(define-map property-address-to-id
  { token-address: principal }
  { property-id: uint }
)

;; Private Functions

(define-private (is-fund-manager (caller principal))
  (is-eq caller (var-get fund-manager))
)

(define-private (calculate-share-amount (stx-amount uint))
  (let
    (
      (current-price (var-get share-price))
    )
    (if (> current-price u0)
      (ok (/ (* stx-amount precision-factor) current-price))
      (err err-calculation-error)
    )
  )
)

(define-private (calculate-stx-value (share-amount uint))
  (let
    (
      (current-price (var-get share-price))
    )
    (ok (/ (* share-amount current-price) precision-factor))
  )
)

(define-private (update-share-price-internal)
  (let
    (
      (total-nav (calculate-total-nav))
      (current-shares (var-get total-shares))
    )
    (if (> current-shares u0)
      (begin
        (var-set share-price (/ (* total-nav precision-factor) current-shares))
        (ok (var-get share-price))
      )
      (ok (var-get share-price))
    )
  )
)

(define-private (calculate-total-nav)
  (let
    (
      (count (var-get property-count))
    )
    (fold + (map get-property-value (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10)) u0)
  )
)

(define-private (get-property-value (property-id uint))
  (match (map-get? property-tokens { property-id: property-id })
    property
    (if (get active property)
      (match (map-get? property-valuations { property-id: property-id })
        valuation
        (* (get total-tokens property) (get valuation-per-token valuation))
        u0
      )
      u0
    )
    u0
  )
)

(define-private (distribute-property-tokens (investor principal) (share-amount uint))
  (let
    (
      (total-nav (calculate-total-nav))
      (investor-portion (/ (* share-amount precision-factor) (var-get total-shares)))
    )
    (ok true)
  )
)

(define-private (validate-redemption-cooldown (investor principal))
  (match (map-get? investor-shares { investor: investor })
    shares-info
    (let
      (
        (last-redemption (get last-redemption-block shares-info))
        (current-block stacks-block-height)
      )
      (if (>= (- current-block last-redemption) redemption-cooldown)
        (ok true)
        (err err-cooldown-active)
      )
    )
    (ok true)
  )
)

;; Public Functions

(define-public (initialize-fund (manager principal) (initial-fee-rate uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (var-get fund-initialized)) err-already-initialized)
    (var-set fund-manager manager)
    (var-set management-fee-rate initial-fee-rate)
    (var-set fund-initialized true)
    (var-set last-rebalance-block stacks-block-height)
    (print { event: "fund-initialized", manager: manager, fee-rate: initial-fee-rate })
    (ok true)
  )
)

(define-public (add-property-token 
  (token-address principal) 
  (token-name (string-ascii 64))
  (initial-allocation uint)
  (initial-valuation uint)
  (token-count uint)
)
  (let
    (
      (new-property-id (+ (var-get property-count) u1))
    )
    (asserts! (var-get fund-initialized) err-fund-not-initialized)
    (asserts! (is-fund-manager tx-sender) err-not-authorized)
    (asserts! (is-none (map-get? property-address-to-id { token-address: token-address })) err-property-exists)
    (asserts! (> initial-valuation u0) err-invalid-amount)
    (asserts! (> token-count u0) err-invalid-amount)
    
    (map-set property-tokens
      { property-id: new-property-id }
      {
        token-address: token-address,
        token-name: token-name,
        allocation: initial-allocation,
        current-value: (* token-count initial-valuation),
        total-tokens: token-count,
        active: true,
        added-at-block: stacks-block-height
      }
    )
    
    (map-set property-valuations
      { property-id: new-property-id }
      {
        valuation-per-token: initial-valuation,
        last-updated: stacks-block-height,
        updated-by: tx-sender
      }
    )
    
    (map-set property-address-to-id
      { token-address: token-address }
      { property-id: new-property-id }
    )
    
    (var-set property-count new-property-id)
    (var-set total-fund-value (+ (var-get total-fund-value) (* token-count initial-valuation)))
    
    (print { 
      event: "property-added", 
      property-id: new-property-id, 
      token-address: token-address,
      token-name: token-name,
      valuation: initial-valuation 
    })
    (ok new-property-id)
  )
)

(define-public (update-property-valuation (property-id uint) (new-valuation uint))
  (let
    (
      (property-result (unwrap! (map-get? property-tokens { property-id: property-id }) err-property-not-found))
    )
    (asserts! (var-get fund-initialized) err-fund-not-initialized)
    (asserts! (is-fund-manager tx-sender) err-not-authorized)
    (asserts! (> new-valuation u0) err-invalid-amount)
    
    (map-set property-valuations
      { property-id: property-id }
      {
        valuation-per-token: new-valuation,
        last-updated: stacks-block-height,
        updated-by: tx-sender
      }
    )
    
    (map-set property-tokens
      { property-id: property-id }
      (merge property-result { current-value: (* (get total-tokens property-result) new-valuation) })
    )
    
    (print { event: "valuation-updated", property-id: property-id, new-valuation: new-valuation })
    (update-share-price-internal)
  )
)

(define-public (purchase-shares (stx-amount uint))
  (let
    (
      (current-price (var-get share-price))
      (shares-to-mint (if (> current-price u0)
                        (/ (* stx-amount precision-factor) current-price)
                        u0))
    )
    (asserts! (var-get fund-initialized) err-fund-not-initialized)
    (asserts! (>= stx-amount minimum-investment) err-minimum-not-met)
    (asserts! (> (var-get property-count) u0) err-no-properties)
    (asserts! (> shares-to-mint u0) err-zero-shares)
    
    (match (map-get? investor-shares { investor: tx-sender })
      existing-shares
      (map-set investor-shares
        { investor: tx-sender }
        {
          share-balance: (+ (get share-balance existing-shares) shares-to-mint),
          total-invested: (+ (get total-invested existing-shares) stx-amount),
          last-purchase-block: stacks-block-height,
          last-redemption-block: (get last-redemption-block existing-shares)
        }
      )
      (map-set investor-shares
        { investor: tx-sender }
        {
          share-balance: shares-to-mint,
          total-invested: stx-amount,
          last-purchase-block: stacks-block-height,
          last-redemption-block: u0
        }
      )
    )
    
    (var-set total-shares (+ (var-get total-shares) shares-to-mint))
    (var-set total-fund-value (+ (var-get total-fund-value) stx-amount))
    
    (print { 
      event: "shares-purchased", 
      investor: tx-sender, 
      stx-amount: stx-amount, 
      shares: shares-to-mint 
    })
    (ok shares-to-mint)
  )
)

(define-public (redeem-shares (share-amount uint))
  (let
    (
      (investor-info (unwrap! (map-get? investor-shares { investor: tx-sender }) err-insufficient-balance))
      (investor-balance (get share-balance investor-info))
      (last-redemption (get last-redemption-block investor-info))
      (current-price (var-get share-price))
      (stx-value (/ (* share-amount current-price) precision-factor))
    )
    (asserts! (var-get fund-initialized) err-fund-not-initialized)
    (asserts! (> share-amount u0) err-invalid-amount)
    (asserts! (>= investor-balance share-amount) err-insufficient-balance)
    (asserts! (>= (- stacks-block-height last-redemption) redemption-cooldown) err-cooldown-active)
    
    (map-set investor-shares
      { investor: tx-sender }
      (merge investor-info {
        share-balance: (- investor-balance share-amount),
        last-redemption-block: stacks-block-height
      })
    )
    
    (var-set total-shares (- (var-get total-shares) share-amount))
    (var-set total-fund-value (- (var-get total-fund-value) stx-value))
    
    (print { 
      event: "shares-redeemed", 
      investor: tx-sender, 
      shares: share-amount, 
      stx-value: stx-value 
    })
    (ok stx-value)
  )
)

(define-public (set-fund-manager (new-manager principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set fund-manager new-manager)
    (print { event: "manager-changed", new-manager: new-manager })
    (ok true)
  )
)

(define-public (toggle-property-status (property-id uint) (active bool))
  (let
    (
      (property (unwrap! (map-get? property-tokens { property-id: property-id }) err-property-not-found))
    )
    (asserts! (var-get fund-initialized) err-fund-not-initialized)
    (asserts! (is-fund-manager tx-sender) err-not-authorized)
    
    (map-set property-tokens
      { property-id: property-id }
      (merge property { active: active })
    )
    (print { event: "property-status-changed", property-id: property-id, active: active })
    (ok true)
  )
)

(define-public (update-management-fee (new-fee-rate uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-fee-rate u1000) err-invalid-amount) ;; Max 10%
    (var-set management-fee-rate new-fee-rate)
    (print { event: "fee-updated", new-fee-rate: new-fee-rate })
    (ok true)
  )
)

;; Read-only Functions

(define-read-only (get-share-price)
  (ok (var-get share-price))
)

(define-read-only (get-investor-balance (investor principal))
  (ok (map-get? investor-shares { investor: investor }))
)

(define-read-only (get-property-token-info (property-id uint))
  (ok (map-get? property-tokens { property-id: property-id }))
)

(define-read-only (get-property-valuation (property-id uint))
  (ok (map-get? property-valuations { property-id: property-id }))
)

(define-read-only (get-total-fund-value)
  (ok (calculate-total-nav))
)

(define-read-only (get-total-shares)
  (ok (var-get total-shares))
)

(define-read-only (get-property-count)
  (ok (var-get property-count))
)

(define-read-only (get-fund-manager)
  (ok (var-get fund-manager))
)

(define-read-only (is-fund-initialized)
  (ok (var-get fund-initialized))
)

(define-read-only (get-management-fee-rate)
  (ok (var-get management-fee-rate))
)

(define-read-only (calculate-shares-for-stx (stx-amount uint))
  (calculate-share-amount stx-amount)
)

(define-read-only (calculate-stx-for-shares (share-amount uint))
  (calculate-stx-value share-amount)
)

(define-read-only (get-investor-share-percentage (investor principal))
  (match (map-get? investor-shares { investor: investor })
    shares-info
    (let
      (
        (investor-share-count (get share-balance shares-info))
        (total (var-get total-shares))
      )
      (if (> total u0)
        (ok (/ (* investor-share-count u10000) total)) ;; Returns basis points
        (ok u0)
      )
    )
    (ok u0)
  )
)

(define-read-only (get-property-by-address (token-address principal))
  (match (map-get? property-address-to-id { token-address: token-address })
    id-info
    (ok (map-get? property-tokens { property-id: (get property-id id-info) }))
    (ok none)
  )
)

