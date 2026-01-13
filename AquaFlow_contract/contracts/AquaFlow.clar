;; title: AquaFlow
;; version: 1.0.0
;; summary: Water crisis synthetic protocol tokenizing desalination tech, aquifer management, and freshwater resources
;; description: A comprehensive protocol for managing and trading water resource assets including
;;              desalination facilities, aquifer rights, and freshwater scarcity credits on-chain

;; traits
;;

;; token definitions
;; SIP-010 fungible token for Water Credits (WATER)
(define-fungible-token water-credits)

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-insufficient-balance (err u102))
(define-constant err-asset-not-found (err u103))
(define-constant err-asset-already-exists (err u104))
(define-constant err-invalid-amount (err u105))
(define-constant err-asset-inactive (err u106))
(define-constant err-insufficient-credits (err u107))
(define-constant err-trade-not-found (err u108))
(define-constant err-trade-already-executed (err u109))

;; Asset types
(define-constant asset-type-desalination u1)
(define-constant asset-type-aquifer u2)
(define-constant asset-type-scarcity-credit u3)

;; data vars
;;
(define-data-var total-assets uint u0)
(define-data-var total-trades uint u0)
(define-data-var water-credit-price uint u1000000) ;; Price in microSTX per WATER token

;; data maps
;;
;; Water resource assets (desalination facilities, aquifers, etc.)
(define-map assets
    { asset-id: uint }
    {
        owner: principal,
        asset-type: uint,
        capacity: uint, ;; Capacity in liters or credits
        location: (string-ascii 100),
        valuation: uint, ;; Valuation in WATER tokens
        active: bool,
        created-at: uint
    }
)

;; Aquifer management data
(define-map aquifer-metrics
    { asset-id: uint }
    {
        water-level: uint, ;; Current water level percentage (0-100)
        recharge-rate: uint, ;; Annual recharge rate in liters
        extraction-rate: uint, ;; Current extraction rate in liters
        quality-score: uint ;; Water quality score (0-100)
    }
)

;; Desalination facility data
(define-map desalination-metrics
    { asset-id: uint }
    {
        daily-output: uint, ;; Daily water output in liters
        energy-efficiency: uint, ;; Efficiency score (0-100)
        operational-cost: uint, ;; Cost in WATER tokens per liter
        technology-tier: uint ;; Technology tier (1-5)
    }
)

;; Scarcity credits tracking
(define-map scarcity-credits
    { asset-id: uint }
    {
        region: (string-ascii 50),
        severity-index: uint, ;; Scarcity severity (0-100)
        credit-multiplier: uint, ;; Multiplier for credit value
        expiry-block: uint
    }
)

;; Trade orders
(define-map trade-orders
    { trade-id: uint }
    {
        seller: principal,
        asset-id: uint,
        price: uint, ;; Price in WATER tokens
        executed: bool,
        created-at: uint
    }
)

;; User balances of water credits
(define-map credit-balances
    { user: principal }
    { balance: uint }
)

;; public functions
;;

;; Initialize contract and mint initial water credits to contract owner
(define-public (initialize (initial-supply uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (try! (ft-mint? water-credits initial-supply tx-sender))
        (ok true)
    )
)

;; Register a new water resource asset
(define-public (register-asset (asset-type-id uint) (capacity uint) (location (string-ascii 100)) (valuation uint))
    (let
        (
            (new-asset-id (+ (var-get total-assets) u1))
        )
        (asserts! (> capacity u0) err-invalid-amount)
        (asserts! (> valuation u0) err-invalid-amount)

        (map-set assets
            { asset-id: new-asset-id }
            {
                owner: tx-sender,
                asset-type: asset-type-id,
                capacity: capacity,
                location: location,
                valuation: valuation,
                active: true,
                created-at: stacks-block-height
            }
        )

        (var-set total-assets new-asset-id)
        (ok new-asset-id)
    )
)

;; Register desalination facility metrics
(define-public (register-desalination-metrics (asset-id uint) (daily-output uint) (energy-efficiency uint) (operational-cost uint) (technology-tier uint))
    (let
        (
            (asset (unwrap! (map-get? assets { asset-id: asset-id }) err-asset-not-found))
        )
        (asserts! (is-eq (get owner asset) tx-sender) err-not-authorized)
        (asserts! (is-eq (get asset-type asset) asset-type-desalination) err-not-authorized)

        (map-set desalination-metrics
            { asset-id: asset-id }
            {
                daily-output: daily-output,
                energy-efficiency: energy-efficiency,
                operational-cost: operational-cost,
                technology-tier: technology-tier
            }
        )
        (ok true)
    )
)

;; Register aquifer metrics
(define-public (register-aquifer-metrics (asset-id uint) (water-level uint) (recharge-rate uint) (extraction-rate uint) (quality-score uint))
    (let
        (
            (asset (unwrap! (map-get? assets { asset-id: asset-id }) err-asset-not-found))
        )
        (asserts! (is-eq (get owner asset) tx-sender) err-not-authorized)
        (asserts! (is-eq (get asset-type asset) asset-type-aquifer) err-not-authorized)

        (map-set aquifer-metrics
            { asset-id: asset-id }
            {
                water-level: water-level,
                recharge-rate: recharge-rate,
                extraction-rate: extraction-rate,
                quality-score: quality-score
            }
        )
        (ok true)
    )
)

;; Register scarcity credits
(define-public (register-scarcity-credit (asset-id uint) (region (string-ascii 50)) (severity-index uint) (credit-multiplier uint) (expiry-blocks uint))
    (let
        (
            (asset (unwrap! (map-get? assets { asset-id: asset-id }) err-asset-not-found))
        )
        (asserts! (is-eq (get owner asset) tx-sender) err-not-authorized)
        (asserts! (is-eq (get asset-type asset) asset-type-scarcity-credit) err-not-authorized)

        (map-set scarcity-credits
            { asset-id: asset-id }
            {
                region: region,
                severity-index: severity-index,
                credit-multiplier: credit-multiplier,
                expiry-block: (+ stacks-block-height expiry-blocks)
            }
        )
        (ok true)
    )
)

;; Create a trade order for an asset
(define-public (create-trade-order (asset-id uint) (price uint))
    (let
        (
            (asset (unwrap! (map-get? assets { asset-id: asset-id }) err-asset-not-found))
            (new-trade-id (+ (var-get total-trades) u1))
        )
        (asserts! (is-eq (get owner asset) tx-sender) err-not-authorized)
        (asserts! (get active asset) err-asset-inactive)
        (asserts! (> price u0) err-invalid-amount)

        (map-set trade-orders
            { trade-id: new-trade-id }
            {
                seller: tx-sender,
                asset-id: asset-id,
                price: price,
                executed: false,
                created-at: stacks-block-height
            }
        )

        (var-set total-trades new-trade-id)
        (ok new-trade-id)
    )
)

;; Execute a trade order
(define-public (execute-trade (trade-id uint))
    (let
        (
            (trade (unwrap! (map-get? trade-orders { trade-id: trade-id }) err-trade-not-found))
            (asset (unwrap! (map-get? assets { asset-id: (get asset-id trade) }) err-asset-not-found))
            (buyer-balance (ft-get-balance water-credits tx-sender))
        )
        (asserts! (not (get executed trade)) err-trade-already-executed)
        (asserts! (>= buyer-balance (get price trade)) err-insufficient-credits)
        (asserts! (get active asset) err-asset-inactive)

        ;; Transfer water credits from buyer to seller
        (try! (ft-transfer? water-credits (get price trade) tx-sender (get seller trade)))

        ;; Transfer asset ownership
        (map-set assets
            { asset-id: (get asset-id trade) }
            (merge asset { owner: tx-sender })
        )

        ;; Mark trade as executed
        (map-set trade-orders
            { trade-id: trade-id }
            (merge trade { executed: true })
        )

        (ok true)
    )
)

;; Mint water credits (owner only)
(define-public (mint-credits (amount uint) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> amount u0) err-invalid-amount)
        (try! (ft-mint? water-credits amount recipient))
        (ok true)
    )
)

;; Transfer water credits
(define-public (transfer-credits (amount uint) (recipient principal))
    (begin
        (asserts! (> amount u0) err-invalid-amount)
        (try! (ft-transfer? water-credits amount tx-sender recipient))
        (ok true)
    )
)

;; Update asset status
(define-public (update-asset-status (asset-id uint) (active bool))
    (let
        (
            (asset (unwrap! (map-get? assets { asset-id: asset-id }) err-asset-not-found))
        )
        (asserts! (is-eq (get owner asset) tx-sender) err-not-authorized)

        (map-set assets
            { asset-id: asset-id }
            (merge asset { active: active })
        )
        (ok true)
    )
)

;; Update water credit price (owner only)
(define-public (update-credit-price (new-price uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> new-price u0) err-invalid-amount)
        (var-set water-credit-price new-price)
        (ok true)
    )
)

;; Update aquifer water level
(define-public (update-aquifer-level (asset-id uint) (new-level uint))
    (let
        (
            (asset (unwrap! (map-get? assets { asset-id: asset-id }) err-asset-not-found))
            (metrics (unwrap! (map-get? aquifer-metrics { asset-id: asset-id }) err-asset-not-found))
        )
        (asserts! (is-eq (get owner asset) tx-sender) err-not-authorized)
        (asserts! (<= new-level u100) err-invalid-amount)

        (map-set aquifer-metrics
            { asset-id: asset-id }
            (merge metrics { water-level: new-level })
        )
        (ok true)
    )
)

;; read only functions
;;

;; Get asset details
(define-read-only (get-asset (asset-id uint))
    (ok (map-get? assets { asset-id: asset-id }))
)

;; Get desalination metrics
(define-read-only (get-desalination-metrics (asset-id uint))
    (ok (map-get? desalination-metrics { asset-id: asset-id }))
)

;; Get aquifer metrics
(define-read-only (get-aquifer-metrics (asset-id uint))
    (ok (map-get? aquifer-metrics { asset-id: asset-id }))
)

;; Get scarcity credits
(define-read-only (get-scarcity-credits (asset-id uint))
    (ok (map-get? scarcity-credits { asset-id: asset-id }))
)

;; Get trade order
(define-read-only (get-trade-order (trade-id uint))
    (ok (map-get? trade-orders { trade-id: trade-id }))
)

;; Get total assets count
(define-read-only (get-total-assets)
    (ok (var-get total-assets))
)

;; Get total trades count
(define-read-only (get-total-trades)
    (ok (var-get total-trades))
)

;; Get water credit balance
(define-read-only (get-credit-balance (user principal))
    (ok (ft-get-balance water-credits user))
)

;; Get water credit price
(define-read-only (get-credit-price)
    (ok (var-get water-credit-price))
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (ok contract-owner)
)

;; Calculate asset value based on metrics
(define-read-only (calculate-asset-value (asset-id uint))
    (let
        (
            (asset (unwrap! (map-get? assets { asset-id: asset-id }) err-asset-not-found))
        )
        (if (is-eq (get asset-type asset) asset-type-desalination)
            (match (map-get? desalination-metrics { asset-id: asset-id })
                metrics (ok (* (get daily-output metrics) (get technology-tier metrics)))
                err-asset-not-found
            )
            (if (is-eq (get asset-type asset) asset-type-aquifer)
                (match (map-get? aquifer-metrics { asset-id: asset-id })
                    metrics (ok (* (get capacity asset) (/ (get water-level metrics) u100)))
                    err-asset-not-found
                )
                (ok (get valuation asset))
            )
        )
    )
)

;; private functions
;;

;; Helper function to verify asset ownership
(define-private (is-asset-owner (asset-id uint) (user principal))
    (match (map-get? assets { asset-id: asset-id })
        asset (is-eq (get owner asset) user)
        false
    )
)
