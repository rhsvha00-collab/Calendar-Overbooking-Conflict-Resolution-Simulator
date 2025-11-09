;; Polite Cancel Template Orchestrator
;; A smart contract for managing and tracking vague yet apologetic cancellation templates

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-unauthorized (err u104))

;; Data Variables
(define-data-var template-counter uint u0)
(define-data-var total-uses uint u0)

;; Data Maps
(define-map templates
    { template-id: uint }
    {
        message: (string-ascii 500),
        category: (string-ascii 50),
        creator: principal,
        created-at: uint,
        use-count: uint,
        is-active: bool
    }
)

(define-map user-templates
    { user: principal, template-id: uint }
    { created: bool }
)

(define-map category-stats
    { category: (string-ascii 50) }
    { total-templates: uint, total-uses: uint }
)

(define-map user-cancellation-history
    { user: principal, cancellation-id: uint }
    {
        template-id: uint,
        cancelled-at: uint,
        notes: (string-ascii 200)
    }
)

(define-map user-cancellation-counter
    { user: principal }
    { count: uint }
)

;; Read-only functions

(define-read-only (get-template (template-id uint))
    (map-get? templates { template-id: template-id })
)

(define-read-only (get-template-counter)
    (var-get template-counter)
)

(define-read-only (get-total-uses)
    (var-get total-uses)
)

(define-read-only (get-category-stats (category (string-ascii 50)))
    (map-get? category-stats { category: category })
)

(define-read-only (get-user-cancellation-count (user principal))
    (default-to 
        { count: u0 }
        (map-get? user-cancellation-counter { user: user })
    )
)

(define-read-only (get-user-cancellation (user principal) (cancellation-id uint))
    (map-get? user-cancellation-history 
        { user: user, cancellation-id: cancellation-id }
    )
)

(define-read-only (is-template-owner (template-id uint) (user principal))
    (match (map-get? templates { template-id: template-id })
        template (is-eq (get creator template) user)
        false
    )
)

;; Public functions

(define-public (create-template (message (string-ascii 500)) (category (string-ascii 50)))
    (let
        (
            (new-id (+ (var-get template-counter) u1))
        )
        (asserts! (> (len message) u0) err-invalid-input)
        (asserts! (> (len category) u0) err-invalid-input)
        
        (map-set templates
            { template-id: new-id }
            {
                message: message,
                category: category,
                creator: tx-sender,
                created-at: stacks-block-height,
                use-count: u0,
                is-active: true
            }
        )
        
        (map-set user-templates
            { user: tx-sender, template-id: new-id }
            { created: true }
        )
        
        (update-category-stats category true)
        
        (var-set template-counter new-id)
        (ok new-id)
    )
)

(define-public (use-template (template-id uint) (notes (string-ascii 200)))
    (let
        (
            (template (unwrap! (map-get? templates { template-id: template-id }) err-not-found))
            (user-cancel-count (get count (get-user-cancellation-count tx-sender)))
            (new-cancellation-id (+ user-cancel-count u1))
        )
        (asserts! (get is-active template) err-invalid-input)
        
        (map-set templates
            { template-id: template-id }
            (merge template { use-count: (+ (get use-count template) u1) })
        )
        
        (map-set user-cancellation-history
            { user: tx-sender, cancellation-id: new-cancellation-id }
            {
                template-id: template-id,
                cancelled-at: stacks-block-height,
                notes: notes
            }
        )
        
        (map-set user-cancellation-counter
            { user: tx-sender }
            { count: new-cancellation-id }
        )
        
        (update-category-use (get category template))
        
        (var-set total-uses (+ (var-get total-uses) u1))
        (ok new-cancellation-id)
    )
)

(define-public (update-template (template-id uint) (message (string-ascii 500)) (is-active bool))
    (let
        (
            (template (unwrap! (map-get? templates { template-id: template-id }) err-not-found))
        )
        (asserts! (is-eq (get creator template) tx-sender) err-unauthorized)
        (asserts! (> (len message) u0) err-invalid-input)
        
        (map-set templates
            { template-id: template-id }
            (merge template { 
                message: message,
                is-active: is-active
            })
        )
        (ok true)
    )
)

(define-public (deactivate-template (template-id uint))
    (let
        (
            (template (unwrap! (map-get? templates { template-id: template-id }) err-not-found))
        )
        (asserts! (is-eq (get creator template) tx-sender) err-unauthorized)
        
        (map-set templates
            { template-id: template-id }
            (merge template { is-active: false })
        )
        (ok true)
    )
)

;; Private functions

(define-private (update-category-stats (category (string-ascii 50)) (increment-templates bool))
    (let
        (
            (current-stats (default-to 
                { total-templates: u0, total-uses: u0 }
                (map-get? category-stats { category: category })
            ))
        )
        (map-set category-stats
            { category: category }
            {
                total-templates: (if increment-templates 
                    (+ (get total-templates current-stats) u1)
                    (get total-templates current-stats)
                ),
                total-uses: (get total-uses current-stats)
            }
        )
        true
    )
)

(define-private (update-category-use (category (string-ascii 50)))
    (let
        (
            (current-stats (default-to 
                { total-templates: u0, total-uses: u0 }
                (map-get? category-stats { category: category })
            ))
        )
        (map-set category-stats
            { category: category }
            {
                total-templates: (get total-templates current-stats),
                total-uses: (+ (get total-uses current-stats) u1)
            }
        )
        true
    )
)

