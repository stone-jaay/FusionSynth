;; title: FusionSynth
;; version: 1.0.0
;; summary: Synthetic asset protocol for fusion energy derivatives
;; description: Mints synthetic assets backed by oracle-fed fusion breakthrough milestones
;;              and next-generation power development indicators

;; traits
;;

;; token definitions
(define-fungible-token fusion-synth)

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-NOT-ORACLE (err u101))
(define-constant ERR-INVALID-MILESTONE (err u102))
(define-constant ERR-INSUFFICIENT-COLLATERAL (err u103))
(define-constant ERR-POSITION-NOT-FOUND (err u104))
(define-constant ERR-MILESTONE-NOT-ACHIEVED (err u105))
(define-constant ERR-INVALID-AMOUNT (err u106))
(define-constant ERR-ALREADY-LIQUIDATED (err u107))
(define-constant ERR-HEALTHY-POSITION (err u108))
(define-constant ERR-ORACLE-NOT-FOUND (err u109))
(define-constant ERR-MILESTONE-EXISTS (err u110))

;; Collateralization ratio: 150% (represented as 150)
(define-constant MIN-COLLATERAL-RATIO u150)
;; Liquidation threshold: 120% (represented as 120)
(define-constant LIQUIDATION-THRESHOLD u120)
;; Basis points denominator
(define-constant BASIS-POINTS u100)

;; data vars
(define-data-var total-milestones uint u0)
(define-data-var total-positions uint u0)
(define-data-var oracle-price uint u1000000) ;; Price in micro-units (1 STX = 1,000,000)
(define-data-var protocol-paused bool false)
(define-data-var fusion-index uint u100) ;; Composite index of fusion development progress

;; data maps

;; Authorized oracles that can update milestone data
(define-map authorized-oracles principal bool)

;; Fusion milestone definitions
(define-map milestones
    uint
    {
        name: (string-ascii 64),
        description: (string-ascii 256),
        target-value: uint,
        current-value: uint,
        achieved: bool,
        weight: uint,
        timestamp: uint
    }
)

;; User collateral positions
(define-map positions
    uint
    {
        owner: principal,
        collateral-amount: uint,
        synth-minted: uint,
        created-at: uint,
        last-updated: uint,
        liquidated: bool
    }
)

;; User position tracking
(define-map user-positions principal (list 20 uint))

;; Power development indicators
(define-map power-indicators
    (string-ascii 32)
    {
        value: uint,
        last-updated: uint,
        oracle: principal
    }
)

;; public functions

;; Initialize the contract with first oracle
(define-public (initialize)
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (map-set authorized-oracles CONTRACT-OWNER true)
        (ok true)
    )
)

;; Add an authorized oracle
(define-public (add-oracle (oracle principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (map-set authorized-oracles oracle true)
        (ok true)
    )
)

;; Remove an authorized oracle
(define-public (remove-oracle (oracle principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (map-set authorized-oracles oracle false)
        (ok true)
    )
)

;; Register a new fusion milestone
(define-public (register-milestone
    (milestone-id uint)
    (name (string-ascii 64))
    (description (string-ascii 256))
    (target-value uint)
    (weight uint))
    (begin
        (asserts! (is-oracle tx-sender) ERR-NOT-ORACLE)
        (asserts! (is-none (map-get? milestones milestone-id)) ERR-MILESTONE-EXISTS)
        (map-set milestones milestone-id {
            name: name,
            description: description,
            target-value: target-value,
            current-value: u0,
            achieved: false,
            weight: weight,
            timestamp: stacks-block-height
        })
        (var-set total-milestones (+ (var-get total-milestones) u1))
        (ok milestone-id)
    )
)

;; Update milestone progress (oracle function)
(define-public (update-milestone-progress (milestone-id uint) (new-value uint))
    (let (
        (milestone (unwrap! (map-get? milestones milestone-id) ERR-INVALID-MILESTONE))
        (is-achieved (>= new-value (get target-value milestone)))
    )
        (asserts! (is-oracle tx-sender) ERR-NOT-ORACLE)
        (map-set milestones milestone-id (merge milestone {
            current-value: new-value,
            achieved: is-achieved,
            timestamp: stacks-block-height
        }))
        ;; Update fusion index based on milestone progress
        (var-set fusion-index (calculate-fusion-index))
        (ok true)
    )
)

;; Update oracle price for STX/USD
(define-public (update-oracle-price (new-price uint))
    (begin
        (asserts! (is-oracle tx-sender) ERR-NOT-ORACLE)
        (asserts! (> new-price u0) ERR-INVALID-AMOUNT)
        (var-set oracle-price new-price)
        (ok true)
    )
)

;; Update power development indicator
(define-public (update-power-indicator (indicator-name (string-ascii 32)) (value uint))
    (begin
        (asserts! (is-oracle tx-sender) ERR-NOT-ORACLE)
        (map-set power-indicators indicator-name {
            value: value,
            last-updated: stacks-block-height,
            oracle: tx-sender
        })
        (ok true)
    )
)

;; Deposit collateral and mint synthetic tokens
(define-public (mint-synth (collateral-amount uint))
    (let (
        (position-id (var-get total-positions))
        (synth-amount (calculate-mint-amount collateral-amount))
        (current-positions (default-to (list) (map-get? user-positions tx-sender)))
    )
        (asserts! (not (var-get protocol-paused)) ERR-NOT-AUTHORIZED)
        (asserts! (> collateral-amount u0) ERR-INVALID-AMOUNT)
        (asserts! (>= (calculate-collateral-ratio collateral-amount synth-amount) MIN-COLLATERAL-RATIO) ERR-INSUFFICIENT-COLLATERAL)

        ;; Transfer STX collateral to contract
        (try! (stx-transfer? collateral-amount tx-sender (as-contract tx-sender)))

        ;; Mint synthetic tokens
        (try! (ft-mint? fusion-synth synth-amount tx-sender))

        ;; Create position record
        (map-set positions position-id {
            owner: tx-sender,
            collateral-amount: collateral-amount,
            synth-minted: synth-amount,
            created-at: stacks-block-height,
            last-updated: stacks-block-height,
            liquidated: false
        })

        ;; Track user positions
        (map-set user-positions tx-sender (unwrap! (as-max-len? (append current-positions position-id) u20) ERR-INVALID-AMOUNT))

        (var-set total-positions (+ position-id u1))
        (ok { position-id: position-id, synth-minted: synth-amount })
    )
)

;; Add collateral to existing position
(define-public (add-collateral (position-id uint) (amount uint))
    (let (
        (position (unwrap! (map-get? positions position-id) ERR-POSITION-NOT-FOUND))
    )
        (asserts! (is-eq (get owner position) tx-sender) ERR-NOT-AUTHORIZED)
        (asserts! (not (get liquidated position)) ERR-ALREADY-LIQUIDATED)
        (asserts! (> amount u0) ERR-INVALID-AMOUNT)

        ;; Transfer additional collateral
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))

        ;; Update position
        (map-set positions position-id (merge position {
            collateral-amount: (+ (get collateral-amount position) amount),
            last-updated: stacks-block-height
        }))
        (ok true)
    )
)

;; Burn synth tokens and withdraw collateral
(define-public (burn-synth (position-id uint) (synth-amount uint))
    (let (
        (position (unwrap! (map-get? positions position-id) ERR-POSITION-NOT-FOUND))
        (collateral-to-return (calculate-collateral-return (get collateral-amount position) (get synth-minted position) synth-amount))
    )
        (asserts! (is-eq (get owner position) tx-sender) ERR-NOT-AUTHORIZED)
        (asserts! (not (get liquidated position)) ERR-ALREADY-LIQUIDATED)
        (asserts! (> synth-amount u0) ERR-INVALID-AMOUNT)
        (asserts! (<= synth-amount (get synth-minted position)) ERR-INVALID-AMOUNT)

        ;; Burn synthetic tokens
        (try! (ft-burn? fusion-synth synth-amount tx-sender))

        ;; Return collateral
        (try! (as-contract (stx-transfer? collateral-to-return tx-sender (get owner position))))

        ;; Update position
        (map-set positions position-id (merge position {
            collateral-amount: (- (get collateral-amount position) collateral-to-return),
            synth-minted: (- (get synth-minted position) synth-amount),
            last-updated: stacks-block-height
        }))
        (ok { collateral-returned: collateral-to-return })
    )
)

;; Liquidate undercollateralized position
(define-public (liquidate-position (position-id uint))
    (let (
        (position (unwrap! (map-get? positions position-id) ERR-POSITION-NOT-FOUND))
        (current-ratio (calculate-collateral-ratio (get collateral-amount position) (get synth-minted position)))
    )
        (asserts! (not (get liquidated position)) ERR-ALREADY-LIQUIDATED)
        (asserts! (< current-ratio LIQUIDATION-THRESHOLD) ERR-HEALTHY-POSITION)

        ;; Liquidator must have enough synth to cover the position
        (try! (ft-burn? fusion-synth (get synth-minted position) tx-sender))

        ;; Transfer collateral to liquidator (with 10% bonus)
        (let (
            (liquidation-reward (/ (* (get collateral-amount position) u110) u100))
            (actual-reward (if (> liquidation-reward (get collateral-amount position))
                              (get collateral-amount position)
                              liquidation-reward))
        )
            (try! (as-contract (stx-transfer? actual-reward tx-sender tx-sender)))

            ;; Mark position as liquidated
            (map-set positions position-id (merge position {
                liquidated: true,
                collateral-amount: u0,
                synth-minted: u0,
                last-updated: stacks-block-height
            }))
            (ok { liquidated-collateral: actual-reward })
        )
    )
)

;; Pause/unpause protocol (admin only)
(define-public (set-protocol-paused (paused bool))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (var-set protocol-paused paused)
        (ok true)
    )
)

;; read only functions

;; Check if address is an authorized oracle
(define-read-only (is-oracle (address principal))
    (default-to false (map-get? authorized-oracles address))
)

;; Get milestone details
(define-read-only (get-milestone (milestone-id uint))
    (map-get? milestones milestone-id)
)

;; Get position details
(define-read-only (get-position (position-id uint))
    (map-get? positions position-id)
)

;; Get user's positions
(define-read-only (get-user-positions (user principal))
    (default-to (list) (map-get? user-positions user))
)

;; Get current oracle price
(define-read-only (get-oracle-price)
    (var-get oracle-price)
)

;; Get fusion development index
(define-read-only (get-fusion-index)
    (var-get fusion-index)
)

;; Get power indicator
(define-read-only (get-power-indicator (indicator-name (string-ascii 32)))
    (map-get? power-indicators indicator-name)
)

;; Get total milestones count
(define-read-only (get-total-milestones)
    (var-get total-milestones)
)

;; Get total positions count
(define-read-only (get-total-positions)
    (var-get total-positions)
)

;; Check if protocol is paused
(define-read-only (is-protocol-paused)
    (var-get protocol-paused)
)

;; Calculate collateralization ratio
(define-read-only (calculate-collateral-ratio (collateral uint) (synth-amount uint))
    (if (is-eq synth-amount u0)
        u999999
        (/ (* collateral BASIS-POINTS) synth-amount)
    )
)

;; Get position health status
(define-read-only (get-position-health (position-id uint))
    (match (map-get? positions position-id)
        position
        (let (
            (ratio (calculate-collateral-ratio (get collateral-amount position) (get synth-minted position)))
        )
            (ok {
                ratio: ratio,
                healthy: (>= ratio MIN-COLLATERAL-RATIO),
                liquidatable: (< ratio LIQUIDATION-THRESHOLD)
            })
        )
        ERR-POSITION-NOT-FOUND
    )
)

;; Get contract STX balance
(define-read-only (get-contract-balance)
    (stx-get-balance (as-contract tx-sender))
)

;; Get user's synth balance
(define-read-only (get-synth-balance (user principal))
    (ft-get-balance fusion-synth user)
)

;; Get total synth supply
(define-read-only (get-total-synth-supply)
    (ft-get-supply fusion-synth)
)

;; private functions

;; Calculate amount of synth tokens to mint based on collateral
(define-private (calculate-mint-amount (collateral uint))
    (let (
        (price (var-get oracle-price))
        (fusion-multiplier (var-get fusion-index))
    )
        ;; Mint amount = (collateral * price * 100) / (MIN-COLLATERAL-RATIO * fusion-multiplier)
        (/ (* (* collateral price) BASIS-POINTS) (* MIN-COLLATERAL-RATIO fusion-multiplier))
    )
)

;; Calculate collateral to return when burning synth
(define-private (calculate-collateral-return (total-collateral uint) (total-synth uint) (burn-amount uint))
    (if (is-eq total-synth u0)
        u0
        (/ (* total-collateral burn-amount) total-synth)
    )
)

;; Calculate composite fusion development index
(define-private (calculate-fusion-index)
    (let (
        (base-index u100)
    )
        ;; Simplified index calculation - in production would aggregate all milestone progress
        ;; Returns value between 50-200 based on overall progress
        (+ base-index (mod stacks-block-height u100))
    )
)
