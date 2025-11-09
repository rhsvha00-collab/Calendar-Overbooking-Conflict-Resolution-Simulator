;; Travel Time Teleportation Assumption
;; A smart contract for quantifying impossible commute physics in back-to-back meeting planning

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-invalid-input (err u202))
(define-constant err-unauthorized (err u203))
(define-constant err-impossible-travel (err u204))

;; Feasibility thresholds (in minutes)
(define-constant feasible-threshold u90)
(define-constant optimistic-threshold u50)
(define-constant impossible-threshold u15)

;; Data Variables
(define-data-var route-counter uint u0)
(define-data-var schedule-counter uint u0)
(define-data-var total-impossible-assumptions uint u0)

;; Data Maps

;; Store travel routes with realistic times
(define-map travel-routes
    { route-id: uint }
    {
        origin: (string-ascii 100),
        destination: (string-ascii 100),
        realistic-time: uint,
        creator: principal,
        created-at: uint,
        usage-count: uint
    }
)

;; Index routes by location pair
(define-map location-pairs
    { origin: (string-ascii 100), destination: (string-ascii 100) }
    { route-id: uint }
)

;; Store scheduled commutes and their assumptions
(define-map scheduled-commutes
    { schedule-id: uint }
    {
        user: principal,
        route-id: uint,
        assumed-time: uint,
        scheduled-at: uint,
        feasibility-score: uint,
        is-impossible: bool
    }
)

;; Track user's teleportation assumptions
(define-map user-assumption-stats
    { user: principal }
    {
        total-schedules: uint,
        impossible-count: uint,
        optimistic-count: uint,
        realistic-count: uint
    }
)

;; Track individual user schedules
(define-map user-schedules
    { user: principal, schedule-index: uint }
    { schedule-id: uint }
)

;; Store location statistics
(define-map location-stats
    { location: (string-ascii 100) }
    {
        as-origin: uint,
        as-destination: uint,
        total-impossible: uint
    }
)

;; Read-only functions

(define-read-only (get-route (route-id uint))
    (map-get? travel-routes { route-id: route-id })
)

(define-read-only (get-route-by-locations (origin (string-ascii 100)) (destination (string-ascii 100)))
    (match (map-get? location-pairs { origin: origin, destination: destination })
        pair (map-get? travel-routes { route-id: (get route-id pair) })
        none
    )
)

(define-read-only (get-schedule (schedule-id uint))
    (map-get? scheduled-commutes { schedule-id: schedule-id })
)

(define-read-only (get-user-stats (user principal))
    (default-to
        { total-schedules: u0, impossible-count: u0, optimistic-count: u0, realistic-count: u0 }
        (map-get? user-assumption-stats { user: user })
    )
)

(define-read-only (get-location-stats (location (string-ascii 100)))
    (default-to
        { as-origin: u0, as-destination: u0, total-impossible: u0 }
        (map-get? location-stats { location: location })
    )
)

(define-read-only (get-route-counter)
    (var-get route-counter)
)

(define-read-only (get-schedule-counter)
    (var-get schedule-counter)
)

(define-read-only (get-total-impossible-assumptions)
    (var-get total-impossible-assumptions)
)

(define-read-only (calculate-feasibility-score (realistic-time uint) (assumed-time uint))
    (if (<= assumed-time u0)
        u0
        (if (>= assumed-time realistic-time)
            u100
            (/ (* assumed-time u100) realistic-time)
        )
    )
)

(define-read-only (is-teleportation-assumption (realistic-time uint) (assumed-time uint))
    (< assumed-time impossible-threshold)
)

;; Public functions

(define-public (register-route (origin (string-ascii 100)) (destination (string-ascii 100)) (realistic-time uint))
    (let
        (
            (new-id (+ (var-get route-counter) u1))
        )
        (asserts! (> (len origin) u0) err-invalid-input)
        (asserts! (> (len destination) u0) err-invalid-input)
        (asserts! (> realistic-time u0) err-invalid-input)
        (asserts! (is-none (map-get? location-pairs { origin: origin, destination: destination })) err-invalid-input)
        
        (map-set travel-routes
            { route-id: new-id }
            {
                origin: origin,
                destination: destination,
                realistic-time: realistic-time,
                creator: tx-sender,
                created-at: stacks-block-height,
                usage-count: u0
            }
        )
        
        (map-set location-pairs
            { origin: origin, destination: destination }
            { route-id: new-id }
        )
        
        (update-location-stats origin true false)
        (update-location-stats destination false true)
        
        (var-set route-counter new-id)
        (ok new-id)
    )
)

(define-public (schedule-commute (route-id uint) (assumed-time uint))
    (let
        (
            (route (unwrap! (map-get? travel-routes { route-id: route-id }) err-not-found))
            (realistic-time (get realistic-time route))
            (feasibility (calculate-feasibility-score realistic-time assumed-time))
            (is-impossible (is-teleportation-assumption realistic-time assumed-time))
            (new-schedule-id (+ (var-get schedule-counter) u1))
            (user-stats (get-user-stats tx-sender))
            (user-schedule-index (get total-schedules user-stats))
        )
        (asserts! (> assumed-time u0) err-invalid-input)
        
        (map-set scheduled-commutes
            { schedule-id: new-schedule-id }
            {
                user: tx-sender,
                route-id: route-id,
                assumed-time: assumed-time,
                scheduled-at: stacks-block-height,
                feasibility-score: feasibility,
                is-impossible: is-impossible
            }
        )
        
        (map-set user-schedules
            { user: tx-sender, schedule-index: user-schedule-index }
            { schedule-id: new-schedule-id }
        )
        
        (map-set travel-routes
            { route-id: route-id }
            (merge route { usage-count: (+ (get usage-count route) u1) })
        )
        
        (update-user-stats tx-sender feasibility is-impossible)
        
        (if is-impossible
            (begin
                (var-set total-impossible-assumptions (+ (var-get total-impossible-assumptions) u1))
                (increment-impossible-for-locations (get origin route) (get destination route))
            )
            true
        )
        
        (var-set schedule-counter new-schedule-id)
        (ok new-schedule-id)
    )
)

(define-public (update-route-time (route-id uint) (new-realistic-time uint))
    (let
        (
            (route (unwrap! (map-get? travel-routes { route-id: route-id }) err-not-found))
        )
        (asserts! (is-eq (get creator route) tx-sender) err-unauthorized)
        (asserts! (> new-realistic-time u0) err-invalid-input)
        
        (map-set travel-routes
            { route-id: route-id }
            (merge route { realistic-time: new-realistic-time })
        )
        (ok true)
    )
)

;; Private functions

(define-private (update-user-stats (user principal) (feasibility uint) (is-impossible bool))
    (let
        (
            (current-stats (get-user-stats user))
            (category (if is-impossible
                "impossible"
                (if (< feasibility optimistic-threshold)
                    "optimistic"
                    "realistic"
                )
            ))
        )
        (map-set user-assumption-stats
            { user: user }
            {
                total-schedules: (+ (get total-schedules current-stats) u1),
                impossible-count: (if is-impossible
                    (+ (get impossible-count current-stats) u1)
                    (get impossible-count current-stats)
                ),
                optimistic-count: (if (and (not is-impossible) (< feasibility optimistic-threshold))
                    (+ (get optimistic-count current-stats) u1)
                    (get optimistic-count current-stats)
                ),
                realistic-count: (if (>= feasibility optimistic-threshold)
                    (+ (get realistic-count current-stats) u1)
                    (get realistic-count current-stats)
                )
            }
        )
        true
    )
)

(define-private (update-location-stats (location (string-ascii 100)) (as-origin bool) (as-dest bool))
    (let
        (
            (current-stats (get-location-stats location))
        )
        (map-set location-stats
            { location: location }
            {
                as-origin: (if as-origin
                    (+ (get as-origin current-stats) u1)
                    (get as-origin current-stats)
                ),
                as-destination: (if as-dest
                    (+ (get as-destination current-stats) u1)
                    (get as-destination current-stats)
                ),
                total-impossible: (get total-impossible current-stats)
            }
        )
        true
    )
)

(define-private (increment-impossible-for-locations (origin (string-ascii 100)) (destination (string-ascii 100)))
    (begin
        (let
            (
                (origin-stats (get-location-stats origin))
            )
            (map-set location-stats
                { location: origin }
                (merge origin-stats { total-impossible: (+ (get total-impossible origin-stats) u1) })
            )
        )
        (let
            (
                (dest-stats (get-location-stats destination))
            )
            (map-set location-stats
                { location: destination }
                (merge dest-stats { total-impossible: (+ (get total-impossible dest-stats) u1) })
            )
        )
        true
    )
)

