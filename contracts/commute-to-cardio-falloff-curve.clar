;; commute-to-cardio-falloff-curve
;; Models motivation decay between office exit and gym entrance

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-motivation (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-time (err u104))

;; Maximum motivation level
(define-constant max-motivation u100)

;; Decay rate per time unit (higher = faster decay)
(define-constant base-decay-rate u5)

;; Data Variables
(define-data-var total-records uint u0)
(define-data-var global-average-decay uint u0)

;; Data Maps
;; Stores individual motivation records
(define-map motivation-records
    { user: principal, record-id: uint }
    {
        initial-motivation: uint,
        current-motivation: uint,
        departure-time: uint,
        last-updated: uint,
        excuse-count: uint,
        gym-attended: bool
    }
)

;; Tracks user's latest record ID
(define-map user-latest-record
    { user: principal }
    { record-id: uint }
)

;; Stores excuse types and their impact on motivation
(define-map excuse-tracker
    { user: principal, excuse-type: (string-ascii 50) }
    { 
        usage-count: uint,
        total-impact: uint
    }
)

;; Historical decay patterns for analytics
(define-map decay-statistics
    { user: principal }
    {
        total-sessions: uint,
        successful-gym-visits: uint,
        average-decay-rate: uint,
        highest-motivation: uint,
        lowest-motivation: uint
    }
)

;; Private Functions

;; Calculate motivation decay based on time elapsed
(define-private (calculate-decay (initial-motivation uint) (time-elapsed uint))
    (let
        (
            (decay-amount (* time-elapsed base-decay-rate))
            (decayed-motivation (if (> decay-amount initial-motivation)
                u0
                (- initial-motivation decay-amount)))
        )
        decayed-motivation
    )
)

;; Update global statistics
(define-private (update-global-stats (decay-rate uint))
    (let
        (
            (current-total (var-get total-records))
            (current-average (var-get global-average-decay))
            (new-average (/ (+ (* current-average current-total) decay-rate) (+ current-total u1)))
        )
        (var-set total-records (+ current-total u1))
        (var-set global-average-decay new-average)
        true
    )
)

;; Read-Only Functions

;; Get motivation record for a specific user and record ID
(define-read-only (get-motivation-record (user principal) (record-id uint))
    (ok (map-get? motivation-records { user: user, record-id: record-id }))
)

;; Get user's latest record ID
(define-read-only (get-latest-record-id (user principal))
    (ok (map-get? user-latest-record { user: user }))
)

;; Get excuse tracking data
(define-read-only (get-excuse-data (user principal) (excuse-type (string-ascii 50)))
    (ok (map-get? excuse-tracker { user: user, excuse-type: excuse-type }))
)

;; Get user's decay statistics
(define-read-only (get-user-statistics (user principal))
    (ok (map-get? decay-statistics { user: user }))
)

;; Calculate current motivation based on time
(define-read-only (calculate-current-motivation (user principal) (record-id uint) (current-time uint))
    (match (map-get? motivation-records { user: user, record-id: record-id })
        record
        (let
            (
                (time-elapsed (if (> current-time (get last-updated record))
                    (- current-time (get last-updated record))
                    u0))
                (new-motivation (calculate-decay (get current-motivation record) time-elapsed))
            )
            (ok new-motivation)
        )
        err-not-found
    )
)

;; Get global statistics
(define-read-only (get-global-statistics)
    (ok {
        total-records: (var-get total-records),
        global-average-decay: (var-get global-average-decay)
    })
)

;; Public Functions

;; Record initial departure motivation from office
(define-public (record-departure-motivation (motivation-level uint))
    (let
        (
            (user tx-sender)
            (current-time stacks-block-height)
            (new-record-id (match (map-get? user-latest-record { user: user })
                existing-record (+ (get record-id existing-record) u1)
                u1))
        )
        ;; Validate motivation level
        (asserts! (<= motivation-level max-motivation) err-invalid-motivation)
        
        ;; Create new motivation record
        (map-set motivation-records
            { user: user, record-id: new-record-id }
            {
                initial-motivation: motivation-level,
                current-motivation: motivation-level,
                departure-time: current-time,
                last-updated: current-time,
                excuse-count: u0,
                gym-attended: false
            }
        )
        
        ;; Update user's latest record
        (map-set user-latest-record
            { user: user }
            { record-id: new-record-id }
        )
        
        ;; Initialize or update statistics
        (match (map-get? decay-statistics { user: user })
            existing-stats
            (map-set decay-statistics
                { user: user }
                {
                    total-sessions: (+ (get total-sessions existing-stats) u1),
                    successful-gym-visits: (get successful-gym-visits existing-stats),
                    average-decay-rate: (get average-decay-rate existing-stats),
                    highest-motivation: (if (> motivation-level (get highest-motivation existing-stats))
                        motivation-level
                        (get highest-motivation existing-stats)),
                    lowest-motivation: (get lowest-motivation existing-stats)
                }
            )
            (map-set decay-statistics
                { user: user }
                {
                    total-sessions: u1,
                    successful-gym-visits: u0,
                    average-decay-rate: u0,
                    highest-motivation: motivation-level,
                    lowest-motivation: motivation-level
                }
            )
        )
        
        (ok new-record-id)
    )
)

;; Update motivation level at a checkpoint
(define-public (update-motivation-level (record-id uint) (current-time uint))
    (let
        (
            (user tx-sender)
        )
        (match (map-get? motivation-records { user: user, record-id: record-id })
            record
            (let
                (
                    (time-elapsed (if (> current-time (get last-updated record))
                        (- current-time (get last-updated record))
                        u0))
                    (new-motivation (calculate-decay (get current-motivation record) time-elapsed))
                )
                (asserts! (> current-time (get last-updated record)) err-invalid-time)
                
                ;; Update record with new motivation
                (map-set motivation-records
                    { user: user, record-id: record-id }
                    (merge record {
                        current-motivation: new-motivation,
                        last-updated: current-time
                    })
                )
                
                (ok new-motivation)
            )
            err-not-found
        )
    )
)

;; Record an excuse and its impact
(define-public (add-excuse (record-id uint) (excuse-type (string-ascii 50)) (impact uint))
    (let
        (
            (user tx-sender)
        )
        (match (map-get? motivation-records { user: user, record-id: record-id })
            record
            (let
                (
                    (reduced-motivation (if (> impact (get current-motivation record))
                        u0
                        (- (get current-motivation record) impact)))
                )
                ;; Update motivation record
                (map-set motivation-records
                    { user: user, record-id: record-id }
                    (merge record {
                        current-motivation: reduced-motivation,
                        excuse-count: (+ (get excuse-count record) u1)
                    })
                )
                
                ;; Track excuse usage
                (match (map-get? excuse-tracker { user: user, excuse-type: excuse-type })
                    existing-excuse
                    (map-set excuse-tracker
                        { user: user, excuse-type: excuse-type }
                        {
                            usage-count: (+ (get usage-count existing-excuse) u1),
                            total-impact: (+ (get total-impact existing-excuse) impact)
                        }
                    )
                    (map-set excuse-tracker
                        { user: user, excuse-type: excuse-type }
                        {
                            usage-count: u1,
                            total-impact: impact
                        }
                    )
                )
                
                (ok reduced-motivation)
            )
            err-not-found
        )
    )
)

;; Mark gym as attended
(define-public (mark-gym-attended (record-id uint))
    (let
        (
            (user tx-sender)
        )
        (match (map-get? motivation-records { user: user, record-id: record-id })
            record
            (begin
                ;; Update record
                (map-set motivation-records
                    { user: user, record-id: record-id }
                    (merge record { gym-attended: true })
                )
                
                ;; Update statistics
                (match (map-get? decay-statistics { user: user })
                    stats
                    (begin
                        (map-set decay-statistics
                            { user: user }
                            (merge stats {
                                successful-gym-visits: (+ (get successful-gym-visits stats) u1)
                            })
                        )
                        (ok true)
                    )
                    err-not-found
                )
            )
            err-not-found
        )
    )
)

