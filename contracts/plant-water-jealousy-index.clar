;; title: plant-water-jealousy-index
;; version: 1.0.0
;; summary: Compares plant watering regularity to your own
;; description: Quantifies the disparity between how often you water your plants versus yourself

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-invalid-amount (err u202))
(define-constant err-invalid-plant (err u203))
(define-constant err-already-registered (err u204))
(define-constant err-not-registered (err u205))

;; Jealousy thresholds
(define-constant mild-jealousy u2)
(define-constant moderate-jealousy u5)
(define-constant severe-jealousy u10)

;; Data Variables
(define-data-var total-users uint u0)
(define-data-var total-plants uint u0)
(define-data-var total-plant-waterings uint u0)
(define-data-var total-self-hydrations uint u0)
(define-data-var global-jealousy-index uint u0)

;; Data Maps
(define-map user-hydration-profiles
  principal
  {
    username: (string-ascii 50),
    total-self-hydrations: uint,
    total-plant-waterings: uint,
    jealousy-score: uint,
    favoritism-ratio: uint,
    last-self-hydration: uint,
    last-plant-watering: uint,
    registered-at: uint
  }
)

(define-map plant-registry
  { owner: principal, plant-id: uint }
  {
    plant-name: (string-ascii 100),
    plant-type: (string-ascii 50),
    water-count: uint,
    last-watered: uint,
    created-at: uint,
    thriving: bool
  }
)

(define-map user-plant-counter
  principal
  uint
)

(define-map self-hydration-events
  { user: principal, event-id: uint }
  {
    amount-ml: uint,
    timestamp: uint,
    guilt-level: uint
  }
)

(define-map user-hydration-counter
  principal
  uint
)

(define-map plant-watering-events
  { owner: principal, plant-id: uint, watering-id: uint }
  {
    amount-ml: uint,
    timestamp: uint,
    love-level: uint
  }
)

(define-map plant-watering-counter
  { owner: principal, plant-id: uint }
  uint
)

(define-map comparative-analysis
  principal
  {
    self-care-score: uint,
    plant-care-score: uint,
    bias-indicator: (string-ascii 50),
    recommendation: (string-ascii 200)
  }
)

;; Private Functions
(define-private (calculate-jealousy-factor (plant-count uint) (self-count uint))
  (if (is-eq self-count u0)
    (if (> plant-count u0) u100 u0)
    (let
      ((ratio (/ plant-count self-count)))
      (if (>= ratio severe-jealousy)
        (* ratio u10)
        (if (>= ratio moderate-jealousy)
          (* ratio u5)
          (if (>= ratio mild-jealousy)
            (* ratio u2)
            u0)))
    )
  )
)

(define-private (calculate-favoritism-ratio (plant-waterings uint) (self-hydrations uint))
  (if (is-eq self-hydrations u0)
    (if (> plant-waterings u0) u999 u0)
    (/ (* plant-waterings u100) self-hydrations)
  )
)

(define-private (determine-bias (ratio uint))
  (if (>= ratio u200)
    "extreme-plant-favoritism"
    (if (>= ratio u150)
      "strong-plant-favoritism"
      (if (>= ratio u110)
        "moderate-plant-favoritism"
        (if (>= ratio u90)
          "balanced"
          "self-care-focus"))))
)

(define-private (generate-recommendation (ratio uint))
  (if (>= ratio u200)
    "URGENT: Your plants are better hydrated than you. Drink water immediately!"
    (if (>= ratio u150)
      "Warning: You're watering plants more than yourself. Time for self-care."
      (if (>= ratio u110)
        "Notice: Slight plant favoritism detected. Balance recommended."
        (if (>= ratio u90)
          "Great job! You're maintaining hydration balance."
          "Consider checking on your plants more often."))))
)

(define-private (update-comparative-analysis (user principal))
  (let
    (
      (profile (unwrap! (map-get? user-hydration-profiles user) false))
      (plant-score (get total-plant-waterings profile))
      (self-score (get total-self-hydrations profile))
      (ratio (calculate-favoritism-ratio plant-score self-score))
    )
    (map-set comparative-analysis user {
      self-care-score: self-score,
      plant-care-score: plant-score,
      bias-indicator: (determine-bias ratio),
      recommendation: (generate-recommendation ratio)
    })
    true
  )
)

;; Public Functions
(define-public (register-user (username (string-ascii 50)))
  (let
    ((user tx-sender))
    (asserts! (is-none (map-get? user-hydration-profiles user)) err-already-registered)
    (map-set user-hydration-profiles user {
      username: username,
      total-self-hydrations: u0,
      total-plant-waterings: u0,
      jealousy-score: u0,
      favoritism-ratio: u0,
      last-self-hydration: u0,
      last-plant-watering: u0,
      registered-at: stacks-block-height
    })
    (map-set user-hydration-counter user u0)
    (map-set user-plant-counter user u0)
    (var-set total-users (+ (var-get total-users) u1))
    (ok true)
  )
)

(define-public (register-plant (plant-name (string-ascii 100)) (plant-type (string-ascii 50)))
  (let
    (
      (owner tx-sender)
      (plant-id (default-to u0 (map-get? user-plant-counter owner)))
    )
    (asserts! (is-some (map-get? user-hydration-profiles owner)) err-not-registered)
    
    (map-set plant-registry
      { owner: owner, plant-id: plant-id }
      {
        plant-name: plant-name,
        plant-type: plant-type,
        water-count: u0,
        last-watered: u0,
        created-at: stacks-block-height,
        thriving: true
      }
    )
    
    (map-set plant-watering-counter { owner: owner, plant-id: plant-id } u0)
    (map-set user-plant-counter owner (+ plant-id u1))
    (var-set total-plants (+ (var-get total-plants) u1))
    (ok plant-id)
  )
)

(define-public (record-plant-watering (plant-id uint) (amount-ml uint) (love-level uint))
  (let
    (
      (owner tx-sender)
      (plant (unwrap! (map-get? plant-registry { owner: owner, plant-id: plant-id }) err-not-found))
      (profile (unwrap! (map-get? user-hydration-profiles owner) err-not-registered))
      (watering-id (default-to u0 (map-get? plant-watering-counter { owner: owner, plant-id: plant-id })))
    )
    (asserts! (> amount-ml u0) err-invalid-amount)
    
    ;; Record watering event
    (map-set plant-watering-events
      { owner: owner, plant-id: plant-id, watering-id: watering-id }
      {
        amount-ml: amount-ml,
        timestamp: stacks-block-height,
        love-level: love-level
      }
    )
    
    ;; Update plant
    (map-set plant-registry
      { owner: owner, plant-id: plant-id }
      (merge plant {
        water-count: (+ (get water-count plant) u1),
        last-watered: stacks-block-height
      })
    )
    
    ;; Update profile
    (map-set user-hydration-profiles owner
      (merge profile {
        total-plant-waterings: (+ (get total-plant-waterings profile) u1),
        last-plant-watering: stacks-block-height
      })
    )
    
    (map-set plant-watering-counter { owner: owner, plant-id: plant-id } (+ watering-id u1))
    (var-set total-plant-waterings (+ (var-get total-plant-waterings) u1))
    (update-comparative-analysis owner)
    (ok watering-id)
  )
)

(define-public (record-self-hydration (amount-ml uint) (guilt-level uint))
  (let
    (
      (user tx-sender)
      (profile (unwrap! (map-get? user-hydration-profiles user) err-not-registered))
      (event-id (default-to u0 (map-get? user-hydration-counter user)))
    )
    (asserts! (> amount-ml u0) err-invalid-amount)
    
    (map-set self-hydration-events
      { user: user, event-id: event-id }
      {
        amount-ml: amount-ml,
        timestamp: stacks-block-height,
        guilt-level: guilt-level
      }
    )
    
    (map-set user-hydration-profiles user
      (merge profile {
        total-self-hydrations: (+ (get total-self-hydrations profile) u1),
        last-self-hydration: stacks-block-height
      })
    )
    
    (map-set user-hydration-counter user (+ event-id u1))
    (var-set total-self-hydrations (+ (var-get total-self-hydrations) u1))
    (update-comparative-analysis user)
    (ok event-id)
  )
)

(define-public (calculate-jealousy-index (user principal))
  (let
    (
      (profile (unwrap! (map-get? user-hydration-profiles user) err-not-found))
      (plant-count (get total-plant-waterings profile))
      (self-count (get total-self-hydrations profile))
      (jealousy (calculate-jealousy-factor plant-count self-count))
      (ratio (calculate-favoritism-ratio plant-count self-count))
    )
    (map-set user-hydration-profiles user
      (merge profile {
        jealousy-score: jealousy,
        favoritism-ratio: ratio
      })
    )
    (var-set global-jealousy-index (+ (var-get global-jealousy-index) jealousy))
    (ok { jealousy-score: jealousy, favoritism-ratio: ratio })
  )
)

;; Read-Only Functions
(define-read-only (get-user-profile (user principal))
  (ok (map-get? user-hydration-profiles user))
)

(define-read-only (get-plant-info (owner principal) (plant-id uint))
  (ok (map-get? plant-registry { owner: owner, plant-id: plant-id }))
)

(define-read-only (get-user-plant-count (user principal))
  (ok (default-to u0 (map-get? user-plant-counter user)))
)

(define-read-only (get-self-hydration-event (user principal) (event-id uint))
  (ok (map-get? self-hydration-events { user: user, event-id: event-id }))
)

(define-read-only (get-plant-watering-event (owner principal) (plant-id uint) (watering-id uint))
  (ok (map-get? plant-watering-events { owner: owner, plant-id: plant-id, watering-id: watering-id }))
)

(define-read-only (get-comparative-analysis (user principal))
  (ok (map-get? comparative-analysis user))
)

(define-read-only (get-global-stats)
  (ok {
    total-users: (var-get total-users),
    total-plants: (var-get total-plants),
    total-plant-waterings: (var-get total-plant-waterings),
    total-self-hydrations: (var-get total-self-hydrations),
    global-jealousy-index: (var-get global-jealousy-index)
  })
)

(define-read-only (evaluate-care-balance (user principal))
  (let
    (
      (profile (unwrap! (map-get? user-hydration-profiles user) err-not-found))
      (plant-count (get total-plant-waterings profile))
      (self-count (get total-self-hydrations profile))
      (ratio (calculate-favoritism-ratio plant-count self-count))
    )
    (ok {
      plant-waterings: plant-count,
      self-hydrations: self-count,
      favoritism-ratio: ratio,
      bias: (determine-bias ratio),
      recommendation: (generate-recommendation ratio)
    })
  )
)

(define-read-only (get-jealousy-level (jealousy-score uint))
  (ok (if (>= jealousy-score u100)
        "extreme"
        (if (>= jealousy-score (* severe-jealousy u5))
          "severe"
          (if (>= jealousy-score (* moderate-jealousy u5))
            "moderate"
            (if (>= jealousy-score (* mild-jealousy u5))
              "mild"
              "none")))))
)
