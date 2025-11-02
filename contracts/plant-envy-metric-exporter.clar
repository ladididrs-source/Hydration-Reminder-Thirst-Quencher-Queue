;; Plant Envy Metric Exporter Contract
;; Compares your watering cadence to the ficus; ficus wins

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-invalid-amount (err u201))
(define-constant err-plant-not-found (err u202))
(define-constant err-user-not-found (err u203))
(define-constant err-invalid-comparison (err u204))
(define-constant err-invalid-timestamp (err u205))

;; Plant care constants
(define-constant optimal-water-ml u300)
(define-constant plant-watering-frequency u72) ;; hours
(define-constant shame-threshold u150) ;; Plant hydration vs human percentage

;; Data Variables
(define-data-var total-plants uint u0)
(define-data-var total-comparisons uint u0)
(define-data-var humans-winning uint u0)
(define-data-var plants-winning uint u0)

;; Data Maps
(define-map plants
  { plant-id: uint }
  {
    name: (string-ascii 50),
    species: (string-ascii 50),
    total-water-received: uint,
    last-watered: uint,
    watering-count: uint,
    health-score: uint,
    created-at: uint
  }
)

(define-map plant-watering-log
  { plant-id: uint, log-id: uint }
  {
    timestamp: uint,
    amount-ml: uint,
    watered-by: principal
  }
)

(define-map user-vs-plant-stats
  { user: principal }
  {
    total-comparisons: uint,
    times-beaten-by-plant: uint,
    times-beat-plant: uint,
    shame-score: uint,
    motivation-level: uint,
    last-comparison: uint
  }
)

(define-map comparison-history
  { comparison-id: uint }
  {
    user: principal,
    plant-id: uint,
    user-hydration-ml: uint,
    plant-hydration-ml: uint,
    time-period-hours: uint,
    plant-won: bool,
    timestamp: uint
  }
)

(define-map leaderboard
  { rank: uint }
  {
    user: principal,
    score: uint,
    comparisons: uint
  }
)

(define-map motivation-messages
  { message-id: uint }
  {
    message: (string-ascii 200),
    severity: uint
  }
)

;; Private Functions
(define-private (calculate-plant-health (plant-id uint))
  (let
    (
      (plant (unwrap! (map-get? plants { plant-id: plant-id }) u0))
      (time-since-water (- stacks-block-height (get last-watered plant)))
      (watering-score (/ (* (get watering-count plant) u100) u10))
    )
    (if (<= time-since-water plant-watering-frequency)
      (+ watering-score u50)
      (if (> watering-score u50)
        (- watering-score u25)
        u25
      )
    )
  )
)

(define-private (calculate-shame-score (user-ml uint) (plant-ml uint))
  (if (> plant-ml user-ml)
    (/ (* (- plant-ml user-ml) u100) user-ml)
    u0
  )
)

(define-private (get-motivation-level (shame-score uint))
  (if (>= shame-score u200)
    u5 ;; Critical shame
    (if (>= shame-score u150)
      u4 ;; High shame
      (if (>= shame-score u100)
        u3 ;; Medium shame
        (if (>= shame-score u50)
          u2 ;; Low shame
          u1 ;; Doing okay
        )
      )
    )
  )
)

;; Read-only Functions
(define-read-only (get-plant (plant-id uint))
  (map-get? plants { plant-id: plant-id })
)

(define-read-only (get-plant-watering-log (plant-id uint) (log-id uint))
  (map-get? plant-watering-log { plant-id: plant-id, log-id: log-id })
)

(define-read-only (get-user-vs-plant-stats (user principal))
  (map-get? user-vs-plant-stats { user: user })
)

(define-read-only (get-comparison (comparison-id uint))
  (map-get? comparison-history { comparison-id: comparison-id })
)

(define-read-only (get-leaderboard-entry (rank uint))
  (map-get? leaderboard { rank: rank })
)

(define-read-only (get-total-plants)
  (var-get total-plants)
)

(define-read-only (get-total-comparisons)
  (var-get total-comparisons)
)

(define-read-only (get-win-stats)
  (ok {
    humans: (var-get humans-winning),
    plants: (var-get plants-winning)
  })
)

(define-read-only (get-motivation-message (message-id uint))
  (map-get? motivation-messages { message-id: message-id })
)

(define-read-only (calculate-plant-superiority (plant-id uint) (user-ml uint) (time-period uint))
  (match (map-get? plants { plant-id: plant-id })
    plant
    (let
      (
        (plant-ml (get total-water-received plant))
        (plant-avg (/ plant-ml time-period))
        (user-avg (/ user-ml time-period))
      )
      (ok {
        plant-average: plant-avg,
        user-average: user-avg,
        plant-winning: (> plant-avg user-avg),
        superiority-percentage: (if (> plant-avg user-avg)
          (/ (* (- plant-avg user-avg) u100) user-avg)
          u0
        )
      })
    )
    (ok { plant-average: u0, user-average: u0, plant-winning: false, superiority-percentage: u0 })
  )
)

;; Public Functions
(define-public (register-plant (name (string-ascii 50)) (species (string-ascii 50)))
  (let
    (
      (plant-id (+ (var-get total-plants) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set plants
      { plant-id: plant-id }
      {
        name: name,
        species: species,
        total-water-received: u0,
        last-watered: stacks-block-height,
        watering-count: u0,
        health-score: u100,
        created-at: stacks-block-height
      }
    )
    
    (var-set total-plants plant-id)
    (ok plant-id)
  )
)

(define-public (water-plant (plant-id uint) (amount-ml uint) (timestamp uint))
  (let
    (
      (plant (unwrap! (map-get? plants { plant-id: plant-id }) err-plant-not-found))
      (log-id (+ (get watering-count plant) u1))
    )
    (asserts! (and (> amount-ml u0) (<= amount-ml u1000)) err-invalid-amount)
    (asserts! (> timestamp u0) err-invalid-timestamp)
    
    ;; Update plant record
    (map-set plants
      { plant-id: plant-id }
      {
        name: (get name plant),
        species: (get species plant),
        total-water-received: (+ (get total-water-received plant) amount-ml),
        last-watered: timestamp,
        watering-count: log-id,
        health-score: (calculate-plant-health plant-id),
        created-at: (get created-at plant)
      }
    )
    
    ;; Log the watering event
    (map-set plant-watering-log
      { plant-id: plant-id, log-id: log-id }
      {
        timestamp: timestamp,
        amount-ml: amount-ml,
        watered-by: tx-sender
      }
    )
    
    (ok true)
  )
)

(define-public (compare-hydration (plant-id uint) (user-hydration-ml uint) (time-period-hours uint))
  (let
    (
      (plant (unwrap! (map-get? plants { plant-id: plant-id }) err-plant-not-found))
      (comparison-id (+ (var-get total-comparisons) u1))
      (user tx-sender)
      (plant-ml (get total-water-received plant))
      (plant-wins (> plant-ml user-hydration-ml))
      (shame-amount (calculate-shame-score user-hydration-ml plant-ml))
    )
    (asserts! (> user-hydration-ml u0) err-invalid-amount)
    (asserts! (> time-period-hours u0) err-invalid-comparison)
    
    ;; Record comparison
    (map-set comparison-history
      { comparison-id: comparison-id }
      {
        user: user,
        plant-id: plant-id,
        user-hydration-ml: user-hydration-ml,
        plant-hydration-ml: plant-ml,
        time-period-hours: time-period-hours,
        plant-won: plant-wins,
        timestamp: stacks-block-height
      }
    )
    
    ;; Update user stats
    (match (map-get? user-vs-plant-stats { user: user })
      stats
      (map-set user-vs-plant-stats
        { user: user }
        {
          total-comparisons: (+ (get total-comparisons stats) u1),
          times-beaten-by-plant: (if plant-wins
            (+ (get times-beaten-by-plant stats) u1)
            (get times-beaten-by-plant stats)
          ),
          times-beat-plant: (if plant-wins
            (get times-beat-plant stats)
            (+ (get times-beat-plant stats) u1)
          ),
          shame-score: (+ (get shame-score stats) shame-amount),
          motivation-level: (get-motivation-level (+ (get shame-score stats) shame-amount)),
          last-comparison: stacks-block-height
        }
      )
      ;; First comparison
      (map-set user-vs-plant-stats
        { user: user }
        {
          total-comparisons: u1,
          times-beaten-by-plant: (if plant-wins u1 u0),
          times-beat-plant: (if plant-wins u0 u1),
          shame-score: shame-amount,
          motivation-level: (get-motivation-level shame-amount),
          last-comparison: stacks-block-height
        }
      )
    )
    
    ;; Update global stats
    (var-set total-comparisons comparison-id)
    (if plant-wins
      (var-set plants-winning (+ (var-get plants-winning) u1))
      (var-set humans-winning (+ (var-get humans-winning) u1))
    )
    
    (ok {
      comparison-id: comparison-id,
      plant-won: plant-wins,
      shame-score: shame-amount,
      motivation-level: (get-motivation-level shame-amount)
    })
  )
)

(define-public (update-leaderboard (rank uint) (user principal) (score uint) (comparisons uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set leaderboard
      { rank: rank }
      {
        user: user,
        score: score,
        comparisons: comparisons
      }
    )
    (ok true)
  )
)

(define-public (create-motivation-message (message-id uint) (message (string-ascii 200)) (severity uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set motivation-messages
      { message-id: message-id }
      {
        message: message,
        severity: severity
      }
    )
    (ok true)
  )
)

(define-public (reset-user-stats (user principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-delete user-vs-plant-stats { user: user })
    (ok true)
  )
)

;; title: plant-envy-metric-exporter
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

