;; laundry-entropy-index
;; Scores how clean gym clothes asymptotically approach 'decorative' status

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-invalid-value (err u202))
(define-constant err-bag-not-initialized (err u203))
(define-constant err-already-initialized (err u204))

;; Maximum entropy score (fully decorative)
(define-constant max-entropy u100)

;; Freshness decay rate per day
(define-constant daily-decay-rate u3)

;; Sniff test thresholds
(define-constant fresh-threshold u20)
(define-constant questionable-threshold u50)
(define-constant decorative-threshold u80)

;; Data Variables
(define-data-var total-bags uint u0)
(define-data-var global-average-entropy uint u0)

;; Data Maps
;; Tracks gym bag contents and their entropy state
(define-map gym-bag-contents
    { user: principal, bag-id: uint }
    {
        initialization-date: uint,
        last-updated: uint,
        current-entropy: uint,
        items-count: uint,
        location: (string-ascii 50),
        last-laundry-day: uint
    }
)

;; Tracks individual clothing items in the bag
(define-map clothing-items
    { user: principal, bag-id: uint, item-id: uint }
    {
        item-type: (string-ascii 30),
        initial-freshness: uint,
        current-freshness: uint,
        days-in-bag: uint,
        sniff-test-count: uint
    }
)

;; User's bag tracking
(define-map user-bag-tracker
    { user: principal }
    { latest-bag-id: uint }
)

;; Sniff test history
(define-map sniff-test-results
    { user: principal, bag-id: uint, item-id: uint, test-id: uint }
    {
        test-date: uint,
        freshness-score: uint,
        verdict: (string-ascii 20)
    }
)

;; Laundry statistics
(define-map laundry-stats
    { user: principal }
    {
        total-bags: uint,
        total-laundry-days: uint,
        average-bag-duration: uint,
        longest-hallway-stay: uint,
        decorative-bags-count: uint
    }
)

;; Hallway location tracking
(define-map hallway-residency
    { user: principal, bag-id: uint }
    {
        placement-date: uint,
        days-in-hallway: uint,
        movement-count: uint,
        current-location: (string-ascii 50)
    }
)

;; Private Functions

;; Calculate entropy increase based on days elapsed
(define-private (calculate-entropy-increase (days-elapsed uint))
    (let
        (
            (entropy-increase (* days-elapsed daily-decay-rate))
        )
        entropy-increase
    )
)

;; Calculate freshness decay for clothing item
(define-private (calculate-freshness-decay (initial-freshness uint) (days uint))
    (let
        (
            (decay (* days daily-decay-rate))
            (current-freshness (if (> decay initial-freshness)
                u0
                (- initial-freshness decay)))
        )
        current-freshness
    )
)

;; Determine verdict based on freshness score
(define-private (get-freshness-verdict (freshness uint))
    (if (<= freshness fresh-threshold)
        "decorative"
        (if (<= freshness questionable-threshold)
            "questionable"
            "fresh"))
)

;; Update global statistics
(define-private (update-global-entropy-stats (entropy uint))
    (let
        (
            (current-total (var-get total-bags))
            (current-average (var-get global-average-entropy))
            (new-average (/ (+ (* current-average current-total) entropy) (+ current-total u1)))
        )
        (var-set total-bags (+ current-total u1))
        (var-set global-average-entropy new-average)
        true
    )
)

;; Read-Only Functions

;; Get gym bag contents
(define-read-only (get-bag-contents (user principal) (bag-id uint))
    (ok (map-get? gym-bag-contents { user: user, bag-id: bag-id }))
)

;; Get specific clothing item data
(define-read-only (get-clothing-item (user principal) (bag-id uint) (item-id uint))
    (ok (map-get? clothing-items { user: user, bag-id: bag-id, item-id: item-id }))
)

;; Get user's latest bag ID
(define-read-only (get-latest-bag-id (user principal))
    (ok (map-get? user-bag-tracker { user: user }))
)

;; Get sniff test result
(define-read-only (get-sniff-test-result (user principal) (bag-id uint) (item-id uint) (test-id uint))
    (ok (map-get? sniff-test-results { user: user, bag-id: bag-id, item-id: item-id, test-id: test-id }))
)

;; Get user's laundry statistics
(define-read-only (get-laundry-statistics (user principal))
    (ok (map-get? laundry-stats { user: user }))
)

;; Get hallway residency information
(define-read-only (get-hallway-info (user principal) (bag-id uint))
    (ok (map-get? hallway-residency { user: user, bag-id: bag-id }))
)

;; Calculate current entropy for a bag
(define-read-only (calculate-bag-entropy (user principal) (bag-id uint) (current-date uint))
    (match (map-get? gym-bag-contents { user: user, bag-id: bag-id })
        bag
        (let
            (
                (days-elapsed (if (> current-date (get last-updated bag))
                    (- current-date (get last-updated bag))
                    u0))
                (entropy-increase (calculate-entropy-increase days-elapsed))
                (new-entropy (if (> (+ (get current-entropy bag) entropy-increase) max-entropy)
                    max-entropy
                    (+ (get current-entropy bag) entropy-increase)))
            )
            (ok new-entropy)
        )
        err-not-found
    )
)

;; Get global entropy statistics
(define-read-only (get-global-entropy-stats)
    (ok {
        total-bags: (var-get total-bags),
        global-average-entropy: (var-get global-average-entropy)
    })
)

;; Public Functions

;; Initialize a new gym bag with fresh contents
(define-public (initialize-bag-contents (location (string-ascii 50)))
    (let
        (
            (user tx-sender)
            (current-date stacks-block-height)
            (new-bag-id (match (map-get? user-bag-tracker { user: user })
                existing (+ (get latest-bag-id existing) u1)
                u1))
        )
        ;; Create new bag record
        (map-set gym-bag-contents
            { user: user, bag-id: new-bag-id }
            {
                initialization-date: current-date,
                last-updated: current-date,
                current-entropy: u0,
                items-count: u0,
                location: location,
                last-laundry-day: current-date
            }
        )
        
        ;; Update user's bag tracker
        (map-set user-bag-tracker
            { user: user }
            { latest-bag-id: new-bag-id }
        )
        
        ;; Initialize hallway residency if location is hallway
        (if (is-eq location "hallway")
            (map-set hallway-residency
                { user: user, bag-id: new-bag-id }
                {
                    placement-date: current-date,
                    days-in-hallway: u0,
                    movement-count: u0,
                    current-location: location
                }
            )
            true
        )
        
        ;; Initialize or update laundry stats
        (match (map-get? laundry-stats { user: user })
            existing-stats
            (map-set laundry-stats
                { user: user }
                (merge existing-stats {
                    total-bags: (+ (get total-bags existing-stats) u1)
                })
            )
            (map-set laundry-stats
                { user: user }
                {
                    total-bags: u1,
                    total-laundry-days: u0,
                    average-bag-duration: u0,
                    longest-hallway-stay: u0,
                    decorative-bags-count: u0
                }
            )
        )
        
        (ok new-bag-id)
    )
)

;; Add clothing item to bag
(define-public (add-clothing-item (bag-id uint) (item-type (string-ascii 30)) (freshness uint))
    (let
        (
            (user tx-sender)
        )
        (match (map-get? gym-bag-contents { user: user, bag-id: bag-id })
            bag
            (let
                (
                    (new-item-id (+ (get items-count bag) u1))
                )
                (asserts! (<= freshness u100) err-invalid-value)
                
                ;; Add clothing item
                (map-set clothing-items
                    { user: user, bag-id: bag-id, item-id: new-item-id }
                    {
                        item-type: item-type,
                        initial-freshness: freshness,
                        current-freshness: freshness,
                        days-in-bag: u0,
                        sniff-test-count: u0
                    }
                )
                
                ;; Update bag items count
                (map-set gym-bag-contents
                    { user: user, bag-id: bag-id }
                    (merge bag { items-count: new-item-id })
                )
                
                (ok new-item-id)
            )
            err-not-found
        )
    )
)

;; Update bag entropy based on elapsed time
(define-public (calculate-daily-entropy (bag-id uint) (current-date uint))
    (let
        (
            (user tx-sender)
        )
        (match (map-get? gym-bag-contents { user: user, bag-id: bag-id })
            bag
            (let
                (
                    (days-elapsed (if (> current-date (get last-updated bag))
                        (- current-date (get last-updated bag))
                        u0))
                    (entropy-increase (calculate-entropy-increase days-elapsed))
                    (new-entropy (if (> (+ (get current-entropy bag) entropy-increase) max-entropy)
                        max-entropy
                        (+ (get current-entropy bag) entropy-increase)))
                )
                ;; Update bag with new entropy
                (map-set gym-bag-contents
                    { user: user, bag-id: bag-id }
                    (merge bag {
                        current-entropy: new-entropy,
                        last-updated: current-date
                    })
                )
                
                ;; Update global stats
                (update-global-entropy-stats new-entropy)
                
                ;; Update decorative count if threshold reached
                (if (>= new-entropy decorative-threshold)
                    (match (map-get? laundry-stats { user: user })
                        stats
                        (map-set laundry-stats
                            { user: user }
                            (merge stats {
                                decorative-bags-count: (+ (get decorative-bags-count stats) u1)
                            })
                        )
                        true
                    )
                    true
                )
                
                (ok new-entropy)
            )
            err-not-found
        )
    )
)

;; Perform sniff test on clothing item
(define-public (perform-sniff-test (bag-id uint) (item-id uint) (current-date uint))
    (let
        (
            (user tx-sender)
        )
        (match (map-get? clothing-items { user: user, bag-id: bag-id, item-id: item-id })
            item
            (let
                (
                    (current-freshness (calculate-freshness-decay 
                        (get initial-freshness item) 
                        (get days-in-bag item)))
                    (verdict (get-freshness-verdict current-freshness))
                    (test-id (+ (get sniff-test-count item) u1))
                )
                ;; Record sniff test result
                (map-set sniff-test-results
                    { user: user, bag-id: bag-id, item-id: item-id, test-id: test-id }
                    {
                        test-date: current-date,
                        freshness-score: current-freshness,
                        verdict: verdict
                    }
                )
                
                ;; Update item with new freshness and test count
                (map-set clothing-items
                    { user: user, bag-id: bag-id, item-id: item-id }
                    (merge item {
                        current-freshness: current-freshness,
                        sniff-test-count: test-id
                    })
                )
                
                (ok { freshness: current-freshness, verdict: verdict })
            )
            err-not-found
        )
    )
)

;; Move bag to hallway
(define-public (move-to-hallway (bag-id uint) (location (string-ascii 50)))
    (let
        (
            (user tx-sender)
            (current-date stacks-block-height)
        )
        (match (map-get? gym-bag-contents { user: user, bag-id: bag-id })
            bag
            (begin
                ;; Update bag location
                (map-set gym-bag-contents
                    { user: user, bag-id: bag-id }
                    (merge bag { location: location })
                )
                
                ;; Update or create hallway residency
                (match (map-get? hallway-residency { user: user, bag-id: bag-id })
                    existing-residency
                    (map-set hallway-residency
                        { user: user, bag-id: bag-id }
                        (merge existing-residency {
                            movement-count: (+ (get movement-count existing-residency) u1),
                            current-location: location
                        })
                    )
                    (map-set hallway-residency
                        { user: user, bag-id: bag-id }
                        {
                            placement-date: current-date,
                            days-in-hallway: u0,
                            movement-count: u1,
                            current-location: location
                        }
                    )
                )
                
                (ok true)
            )
            err-not-found
        )
    )
)

;; Record laundry day (resets bag)
(define-public (record-laundry-day (bag-id uint))
    (let
        (
            (user tx-sender)
            (current-date stacks-block-height)
        )
        (match (map-get? gym-bag-contents { user: user, bag-id: bag-id })
            bag
            (let
                (
                    (bag-duration (- current-date (get initialization-date bag)))
                )
                ;; Reset bag entropy and update laundry date
                (map-set gym-bag-contents
                    { user: user, bag-id: bag-id }
                    (merge bag {
                        current-entropy: u0,
                        last-laundry-day: current-date,
                        last-updated: current-date
                    })
                )
                
                ;; Update laundry statistics
                (match (map-get? laundry-stats { user: user })
                    stats
                    (begin
                        (map-set laundry-stats
                            { user: user }
                            (merge stats {
                                total-laundry-days: (+ (get total-laundry-days stats) u1),
                                average-bag-duration: (/ (+ (* (get average-bag-duration stats) 
                                    (get total-laundry-days stats)) bag-duration) 
                                    (+ (get total-laundry-days stats) u1))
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

