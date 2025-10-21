;; GenZSpend - Consumer Behavior Token
;; Tracking Gen Z spending patterns, brand preferences, and digital commerce trends

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-unauthorized (err u104))

;; Data Variables
(define-data-var total-spending-tracked uint u0)
(define-data-var total-users uint u0)
(define-data-var total-brands uint u0)

;; Data Maps

;; Track user spending patterns
(define-map user-spending-data
    { user: principal }
    {
        total-spent: uint,
        transaction-count: uint,
        favorite-category: (string-ascii 50),
        loyalty-score: uint,
        active: bool
    }
)

;; Track brand data and preferences
(define-map brand-data
    { brand-id: uint }
    {
        brand-name: (string-ascii 100),
        category: (string-ascii 50),
        total-sales: uint,
        transaction-count: uint,
        average-rating: uint,
        registered-by: principal
    }
)

;; Track individual transactions
(define-map transactions
    { tx-id: uint }
    {
        user: principal,
        brand-id: uint,
        amount: uint,
        category: (string-ascii 50),
        payment-method: (string-ascii 20),
        timestamp: uint,
        rating: uint
    }
)

;; Track category trends
(define-map category-trends
    { category: (string-ascii 50) }
    {
        total-spending: uint,
        transaction-count: uint,
        unique-users: uint
    }
)

;; Track user-brand interactions
(define-map user-brand-preferences
    { user: principal, brand-id: uint }
    {
        total-spent: uint,
        purchase-count: uint,
        average-rating: uint,
        last-purchase: uint
    }
)

;; Counter for IDs
(define-data-var next-tx-id uint u0)
(define-data-var next-brand-id uint u1)

;; Public Functions

;; Register a new user in the system
(define-public (register-user (favorite-category (string-ascii 50)))
    (let
        (
            (existing-user (map-get? user-spending-data { user: tx-sender }))
        )
        (asserts! (is-none existing-user) err-already-exists)
        (map-set user-spending-data
            { user: tx-sender }
            {
                total-spent: u0,
                transaction-count: u0,
                favorite-category: favorite-category,
                loyalty-score: u0,
                active: true
            }
        )
        (var-set total-users (+ (var-get total-users) u1))
        (ok true)
    )
)

;; Register a new brand
(define-public (register-brand (brand-name (string-ascii 100)) (category (string-ascii 50)))
    (let
        (
            (brand-id (var-get next-brand-id))
        )
        (map-set brand-data
            { brand-id: brand-id }
            {
                brand-name: brand-name,
                category: category,
                total-sales: u0,
                transaction-count: u0,
                average-rating: u0,
                registered-by: tx-sender
            }
        )
        (var-set next-brand-id (+ brand-id u1))
        (var-set total-brands (+ (var-get total-brands) u1))
        (ok brand-id)
    )
)

;; Record a spending transaction
(define-public (record-transaction
    (brand-id uint)
    (amount uint)
    (category (string-ascii 50))
    (payment-method (string-ascii 20))
    (rating uint)
)
    (let
        (
            (tx-id (var-get next-tx-id))
            (user-data (unwrap! (map-get? user-spending-data { user: tx-sender }) err-not-found))
            (brand (unwrap! (map-get? brand-data { brand-id: brand-id }) err-not-found))
            (current-time block-height)
        )
        ;; Validate inputs
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (<= rating u100) err-invalid-amount)

        ;; Record transaction
        (map-set transactions
            { tx-id: tx-id }
            {
                user: tx-sender,
                brand-id: brand-id,
                amount: amount,
                category: category,
                payment-method: payment-method,
                timestamp: current-time,
                rating: rating
            }
        )

        ;; Update user spending data
        (map-set user-spending-data
            { user: tx-sender }
            (merge user-data {
                total-spent: (+ (get total-spent user-data) amount),
                transaction-count: (+ (get transaction-count user-data) u1),
                loyalty-score: (calculate-loyalty-score (+ (get transaction-count user-data) u1) (+ (get total-spent user-data) amount))
            })
        )

        ;; Update brand data
        (map-set brand-data
            { brand-id: brand-id }
            (merge brand {
                total-sales: (+ (get total-sales brand) amount),
                transaction-count: (+ (get transaction-count brand) u1),
                average-rating: (calculate-average-rating (get average-rating brand) (get transaction-count brand) rating)
            })
        )

        ;; Update category trends
        (update-category-trends category amount)

        ;; Update user-brand preferences
        (update-user-brand-preference brand-id amount rating current-time)

        ;; Update global spending tracked
        (var-set total-spending-tracked (+ (var-get total-spending-tracked) amount))
        (var-set next-tx-id (+ tx-id u1))

        (ok tx-id)
    )
)

;; Update user's favorite category
(define-public (update-favorite-category (new-category (string-ascii 50)))
    (let
        (
            (user-data (unwrap! (map-get? user-spending-data { user: tx-sender }) err-not-found))
        )
        (map-set user-spending-data
            { user: tx-sender }
            (merge user-data { favorite-category: new-category })
        )
        (ok true)
    )
)

;; Read-only Functions

;; Get user spending data
(define-read-only (get-user-data (user principal))
    (map-get? user-spending-data { user: user })
)

;; Get brand data
(define-read-only (get-brand-data (brand-id uint))
    (map-get? brand-data { brand-id: brand-id })
)

;; Get transaction details
(define-read-only (get-transaction (tx-id uint))
    (map-get? transactions { tx-id: tx-id })
)

;; Get category trends
(define-read-only (get-category-trends (category (string-ascii 50)))
    (map-get? category-trends { category: category })
)

;; Get user-brand preferences
(define-read-only (get-user-brand-preference (user principal) (brand-id uint))
    (map-get? user-brand-preferences { user: user, brand-id: brand-id })
)

;; Get platform statistics
(define-read-only (get-platform-stats)
    (ok {
        total-spending: (var-get total-spending-tracked),
        total-users: (var-get total-users),
        total-brands: (var-get total-brands),
        total-transactions: (var-get next-tx-id)
    })
)

;; Private Functions

;; Calculate loyalty score based on transaction count and total spent
(define-private (calculate-loyalty-score (tx-count uint) (total-spent uint))
    (+
        (* tx-count u10)
        (/ total-spent u1000)
    )
)

;; Calculate average rating
(define-private (calculate-average-rating (current-avg uint) (tx-count uint) (new-rating uint))
    (if (is-eq tx-count u0)
        new-rating
        (/ (+ (* current-avg tx-count) new-rating) (+ tx-count u1))
    )
)

;; Update category trends
(define-private (update-category-trends (category (string-ascii 50)) (amount uint))
    (let
        (
            (current-trend (default-to
                { total-spending: u0, transaction-count: u0, unique-users: u0 }
                (map-get? category-trends { category: category })
            ))
        )
        (map-set category-trends
            { category: category }
            {
                total-spending: (+ (get total-spending current-trend) amount),
                transaction-count: (+ (get transaction-count current-trend) u1),
                unique-users: (get unique-users current-trend)
            }
        )
        true
    )
)

;; Update user-brand preference
(define-private (update-user-brand-preference (brand-id uint) (amount uint) (rating uint) (timestamp uint))
    (let
        (
            (current-pref (default-to
                { total-spent: u0, purchase-count: u0, average-rating: u0, last-purchase: u0 }
                (map-get? user-brand-preferences { user: tx-sender, brand-id: brand-id })
            ))
        )
        (map-set user-brand-preferences
            { user: tx-sender, brand-id: brand-id }
            {
                total-spent: (+ (get total-spent current-pref) amount),
                purchase-count: (+ (get purchase-count current-pref) u1),
                average-rating: (calculate-average-rating (get average-rating current-pref) (get purchase-count current-pref) rating),
                last-purchase: timestamp
            }
        )
        true
    )
)
