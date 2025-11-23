;; title: SteakChain
;; version: 1.0.0
;; summary: Tracks meat product provenance and quality using on-chain records
;; description: Creates a verifiable digital twin for meat products to ensure safety assurance
;;              and transparency throughout the supply chain

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-status (err u104))

;; data vars
(define-data-var product-nonce uint u0)

;; data maps
(define-map products
    { product-id: uint }
    {
        producer: principal,
        product-type: (string-ascii 50),
        origin: (string-ascii 100),
        production-date: uint,
        weight-kg: uint,
        quality-grade: (string-ascii 20),
        status: (string-ascii 20),
        current-handler: principal,
        created-at: uint
    }
)

(define-map quality-records
    { product-id: uint, record-id: uint }
    {
        inspector: principal,
        temperature-celsius: int,
        ph-level: uint,
        inspection-date: uint,
        notes: (string-ascii 200),
        passed: bool
    }
)

(define-map product-quality-count
    { product-id: uint }
    { count: uint }
)

(define-map supply-chain-events
    { product-id: uint, event-id: uint }
    {
        event-type: (string-ascii 50),
        handler: principal,
        location: (string-ascii 100),
        timestamp: uint,
        notes: (string-ascii 200)
    }
)

(define-map product-event-count
    { product-id: uint }
    { count: uint }
)

(define-map authorized-handlers
    { handler: principal }
    { authorized: bool }
)

;; Authorization functions
(define-public (authorize-handler (handler principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-handlers { handler: handler } { authorized: true }))
    )
)

(define-public (revoke-handler (handler principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-handlers { handler: handler } { authorized: false }))
    )
)

(define-read-only (is-authorized (handler principal))
    (default-to false (get authorized (map-get? authorized-handlers { handler: handler })))
)

;; Product registration
(define-public (register-product
    (product-type (string-ascii 50))
    (origin (string-ascii 100))
    (production-date uint)
    (weight-kg uint)
    (quality-grade (string-ascii 20)))
    (let
        (
            (product-id (var-get product-nonce))
        )
        (asserts! (or (is-eq tx-sender contract-owner) (is-authorized tx-sender)) err-unauthorized)
        (asserts! (is-none (map-get? products { product-id: product-id })) err-already-exists)

        (map-set products
            { product-id: product-id }
            {
                producer: tx-sender,
                product-type: product-type,
                origin: origin,
                production-date: production-date,
                weight-kg: weight-kg,
                quality-grade: quality-grade,
                status: "registered",
                current-handler: tx-sender,
                created-at: stacks-block-height
            }
        )

        (map-set product-quality-count { product-id: product-id } { count: u0 })
        (map-set product-event-count { product-id: product-id } { count: u0 })

        (var-set product-nonce (+ product-id u1))
        (ok product-id)
    )
)

;; Add quality inspection record
(define-public (add-quality-record
    (product-id uint)
    (temperature-celsius int)
    (ph-level uint)
    (inspection-date uint)
    (notes (string-ascii 200))
    (passed bool))
    (let
        (
            (product (unwrap! (map-get? products { product-id: product-id }) err-not-found))
            (record-count (default-to u0 (get count (map-get? product-quality-count { product-id: product-id }))))
        )
        (asserts! (or (is-eq tx-sender contract-owner) (is-authorized tx-sender)) err-unauthorized)

        (map-set quality-records
            { product-id: product-id, record-id: record-count }
            {
                inspector: tx-sender,
                temperature-celsius: temperature-celsius,
                ph-level: ph-level,
                inspection-date: inspection-date,
                notes: notes,
                passed: passed
            }
        )

        (map-set product-quality-count
            { product-id: product-id }
            { count: (+ record-count u1) }
        )

        (ok record-count)
    )
)

;; Transfer product to new handler
(define-public (transfer-product
    (product-id uint)
    (new-handler principal)
    (location (string-ascii 100))
    (notes (string-ascii 200)))
    (let
        (
            (product (unwrap! (map-get? products { product-id: product-id }) err-not-found))
            (event-count (default-to u0 (get count (map-get? product-event-count { product-id: product-id }))))
        )
        (asserts! (is-eq tx-sender (get current-handler product)) err-unauthorized)

        ;; Update product handler
        (map-set products
            { product-id: product-id }
            (merge product { current-handler: new-handler })
        )

        ;; Record supply chain event
        (map-set supply-chain-events
            { product-id: product-id, event-id: event-count }
            {
                event-type: "transfer",
                handler: new-handler,
                location: location,
                timestamp: stacks-block-height,
                notes: notes
            }
        )

        (map-set product-event-count
            { product-id: product-id }
            { count: (+ event-count u1) }
        )

        (ok true)
    )
)

;; Update product status
(define-public (update-product-status
    (product-id uint)
    (new-status (string-ascii 20)))
    (let
        (
            (product (unwrap! (map-get? products { product-id: product-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get current-handler product)) err-unauthorized)

        (map-set products
            { product-id: product-id }
            (merge product { status: new-status })
        )

        (ok true)
    )
)

;; Add supply chain event
(define-public (add-supply-chain-event
    (product-id uint)
    (event-type (string-ascii 50))
    (location (string-ascii 100))
    (notes (string-ascii 200)))
    (let
        (
            (product (unwrap! (map-get? products { product-id: product-id }) err-not-found))
            (event-count (default-to u0 (get count (map-get? product-event-count { product-id: product-id }))))
        )
        (asserts! (or
            (is-eq tx-sender (get current-handler product))
            (is-eq tx-sender contract-owner)
            (is-authorized tx-sender))
            err-unauthorized)

        (map-set supply-chain-events
            { product-id: product-id, event-id: event-count }
            {
                event-type: event-type,
                handler: tx-sender,
                location: location,
                timestamp: stacks-block-height,
                notes: notes
            }
        )

        (map-set product-event-count
            { product-id: product-id }
            { count: (+ event-count u1) }
        )

        (ok event-count)
    )
)

;; Read-only functions
(define-read-only (get-product (product-id uint))
    (ok (unwrap! (map-get? products { product-id: product-id }) err-not-found))
)

(define-read-only (get-quality-record (product-id uint) (record-id uint))
    (ok (unwrap! (map-get? quality-records { product-id: product-id, record-id: record-id }) err-not-found))
)

(define-read-only (get-quality-record-count (product-id uint))
    (ok (default-to u0 (get count (map-get? product-quality-count { product-id: product-id }))))
)

(define-read-only (get-supply-chain-event (product-id uint) (event-id uint))
    (ok (unwrap! (map-get? supply-chain-events { product-id: product-id, event-id: event-id }) err-not-found))
)

(define-read-only (get-event-count (product-id uint))
    (ok (default-to u0 (get count (map-get? product-event-count { product-id: product-id }))))
)

(define-read-only (get-product-count)
    (ok (var-get product-nonce))
)

(define-read-only (get-contract-owner)
    (ok contract-owner)
)
