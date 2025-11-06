;; title: sip-intention-vs-mug-distance
;; version: 1.0.0
;; summary: Relates planned hydration to the cup nowhere near your desk
;; description: Tracks the eternal struggle between hydration intentions and the actual distance to your water source

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-distance (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-already-exists (err u104))

;; Distance thresholds in centimeters
(define-constant optimal-reach u50)
(define-constant lazy-zone u100)
(define-constant abandonment-zone u200)

;; Data Variables
(define-data-var total-users uint u0)
(define-data-var total-intentions uint u0)
(define-data-var total-sips uint u0)
(define-data-var global-procrastination-score uint u0)

;; Data Maps
(define-map user-profiles
  principal
  {
    username: (string-ascii 50),
    total-intentions: uint,
    total-sips: uint,
    average-distance: uint,
    procrastination-score: uint,
    created-at: uint
  }
)

(define-map hydration-intentions
  { user: principal, intention-id: uint }
  {
    target-amount-ml: uint,
    actual-amount-ml: uint,
    mug-distance-cm: uint,
    excuse: (string-ascii 200),
    created-at: uint,
    completed: bool
  }
)

(define-map user-intention-counter
  principal
  uint
)

(define-map sip-events
  { user: principal, sip-id: uint }
  {
    amount-ml: uint,
    distance-at-sip: uint,
    timestamp: uint,
    was-planned: bool
  }
)

(define-map user-sip-counter
  principal
  uint
)

(define-map excuse-library
  uint
  (string-ascii 200)
)

(define-data-var excuse-count uint u0)

;; Private Functions
(define-private (calculate-procrastination-factor (distance uint) (target uint) (actual uint))
  (let
    (
      (distance-penalty (if (> distance lazy-zone) u3 (if (> distance optimal-reach) u2 u1)))
      (completion-rate (if (> target u0) (/ (* actual u100) target) u0))
      (failure-rate (if (>= completion-rate u100) u0 (- u100 completion-rate)))
    )
    (* distance-penalty failure-rate)
  )
)

(define-private (update-user-stats (user principal) (distance uint))
  (let
    (
      (profile (unwrap! (map-get? user-profiles user) false))
      (current-avg (get average-distance profile))
      (total-records (+ (get total-intentions profile) (get total-sips profile)))
      (new-avg (if (> total-records u0)
                  (/ (+ (* current-avg total-records) distance) (+ total-records u1))
                  distance))
    )
    (map-set user-profiles user
      (merge profile { average-distance: new-avg })
    )
    true
  )
)

;; Public Functions
(define-public (register-user (username (string-ascii 50)))
  (let
    ((user tx-sender))
    (asserts! (is-none (map-get? user-profiles user)) err-already-exists)
    (map-set user-profiles user {
      username: username,
      total-intentions: u0,
      total-sips: u0,
      average-distance: u0,
      procrastination-score: u0,
      created-at: stacks-block-height
    })
    (map-set user-intention-counter user u0)
    (map-set user-sip-counter user u0)
    (var-set total-users (+ (var-get total-users) u1))
    (ok true)
  )
)

(define-public (set-hydration-intention (target-ml uint) (distance-cm uint) (excuse (string-ascii 200)))
  (let
    (
      (user tx-sender)
      (intention-id (default-to u0 (map-get? user-intention-counter user)))
      (profile (unwrap! (map-get? user-profiles user) err-not-found))
    )
    (asserts! (> target-ml u0) err-invalid-amount)
    (asserts! (>= distance-cm u0) err-invalid-distance)
    
    (map-set hydration-intentions
      { user: user, intention-id: intention-id }
      {
        target-amount-ml: target-ml,
        actual-amount-ml: u0,
        mug-distance-cm: distance-cm,
        excuse: excuse,
        created-at: stacks-block-height,
        completed: false
      }
    )
    
    (map-set user-intention-counter user (+ intention-id u1))
    (map-set user-profiles user
      (merge profile { total-intentions: (+ (get total-intentions profile) u1) })
    )
    (var-set total-intentions (+ (var-get total-intentions) u1))
    (update-user-stats user distance-cm)
    (ok intention-id)
  )
)

(define-public (record-sip (intention-id uint) (amount-ml uint) (current-distance uint))
  (let
    (
      (user tx-sender)
      (intention (unwrap! (map-get? hydration-intentions { user: user, intention-id: intention-id }) err-not-found))
      (sip-id (default-to u0 (map-get? user-sip-counter user)))
      (profile (unwrap! (map-get? user-profiles user) err-not-found))
      (new-actual (+ (get actual-amount-ml intention) amount-ml))
    )
    (asserts! (> amount-ml u0) err-invalid-amount)
    
    ;; Update intention
    (map-set hydration-intentions
      { user: user, intention-id: intention-id }
      (merge intention {
        actual-amount-ml: new-actual,
        completed: (>= new-actual (get target-amount-ml intention))
      })
    )
    
    ;; Record sip event
    (map-set sip-events
      { user: user, sip-id: sip-id }
      {
        amount-ml: amount-ml,
        distance-at-sip: current-distance,
        timestamp: stacks-block-height,
        was-planned: true
      }
    )
    
    (map-set user-sip-counter user (+ sip-id u1))
    (map-set user-profiles user
      (merge profile { total-sips: (+ (get total-sips profile) u1) })
    )
    (var-set total-sips (+ (var-get total-sips) u1))
    (update-user-stats user current-distance)
    (ok sip-id)
  )
)

(define-public (record-unplanned-sip (amount-ml uint) (distance uint))
  (let
    (
      (user tx-sender)
      (sip-id (default-to u0 (map-get? user-sip-counter user)))
      (profile (unwrap! (map-get? user-profiles user) err-not-found))
    )
    (asserts! (> amount-ml u0) err-invalid-amount)
    
    (map-set sip-events
      { user: user, sip-id: sip-id }
      {
        amount-ml: amount-ml,
        distance-at-sip: distance,
        timestamp: stacks-block-height,
        was-planned: false
      }
    )
    
    (map-set user-sip-counter user (+ sip-id u1))
    (map-set user-profiles user
      (merge profile { total-sips: (+ (get total-sips profile) u1) })
    )
    (var-set total-sips (+ (var-get total-sips) u1))
    (ok sip-id)
  )
)

(define-public (update-procrastination-score (user principal) (intention-id uint))
  (let
    (
      (intention (unwrap! (map-get? hydration-intentions { user: user, intention-id: intention-id }) err-not-found))
      (profile (unwrap! (map-get? user-profiles user) err-not-found))
      (proc-factor (calculate-procrastination-factor 
                     (get mug-distance-cm intention)
                     (get target-amount-ml intention)
                     (get actual-amount-ml intention)))
      (new-score (+ (get procrastination-score profile) proc-factor))
    )
    (map-set user-profiles user
      (merge profile { procrastination-score: new-score })
    )
    (var-set global-procrastination-score (+ (var-get global-procrastination-score) proc-factor))
    (ok new-score)
  )
)

;; Read-Only Functions
(define-read-only (get-user-profile (user principal))
  (ok (map-get? user-profiles user))
)

(define-read-only (get-intention (user principal) (intention-id uint))
  (ok (map-get? hydration-intentions { user: user, intention-id: intention-id }))
)

(define-read-only (get-sip-event (user principal) (sip-id uint))
  (ok (map-get? sip-events { user: user, sip-id: sip-id }))
)

(define-read-only (get-user-intention-count (user principal))
  (ok (default-to u0 (map-get? user-intention-counter user)))
)

(define-read-only (get-user-sip-count (user principal))
  (ok (default-to u0 (map-get? user-sip-counter user)))
)

(define-read-only (get-global-stats)
  (ok {
    total-users: (var-get total-users),
    total-intentions: (var-get total-intentions),
    total-sips: (var-get total-sips),
    global-procrastination-score: (var-get global-procrastination-score)
  })
)

(define-read-only (calculate-excuse-score (distance uint))
  (ok (if (>= distance abandonment-zone)
        u10
        (if (>= distance lazy-zone)
          u5
          (if (>= distance optimal-reach)
            u2
            u0))))
)

(define-read-only (get-distance-category (distance uint))
  (ok (if (>= distance abandonment-zone)
        "abandoned"
        (if (>= distance lazy-zone)
          "lazy-zone"
          (if (>= distance optimal-reach)
            "sub-optimal"
            "optimal"))))
)
