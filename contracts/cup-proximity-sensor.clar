;; Cup Proximity Sensor Contract
;; Infers hydration events based on coffee mug sightings

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-invalid-volume (err u101))
(define-constant err-invalid-duration (err u102))
(define-constant err-user-not-found (err u103))
(define-constant err-event-not-found (err u104))
(define-constant err-invalid-timestamp (err u105))

;; Minimum volume in ml
(define-constant min-volume u50)
;; Maximum volume in ml
(define-constant max-volume u1000)
;; Streak threshold in hours
(define-constant streak-window u24)
;; Daily goal in ml
(define-constant daily-goal u2000)

;; Data Variables
(define-data-var total-events uint u0)
(define-data-var total-volume-consumed uint u0)
(define-data-var active-users uint u0)

;; Data Maps
(define-map hydration-events
  { event-id: uint }
  {
    user: principal,
    timestamp: uint,
    volume-ml: uint,
    duration-seconds: uint,
    proximity-detected: bool
  }
)

(define-map user-profiles
  { user: principal }
  {
    total-events: uint,
    total-volume: uint,
    current-streak: uint,
    longest-streak: uint,
    last-event-time: uint,
    daily-volume: uint,
    last-reset-day: uint,
    achievements: uint
  }
)

(define-map user-daily-stats
  { user: principal, day: uint }
  {
    events-count: uint,
    total-volume: uint,
    goal-achieved: bool
  }
)

(define-map achievements
  { achievement-id: uint }
  {
    name: (string-ascii 50),
    description: (string-ascii 200),
    requirement: uint,
    reward-points: uint
  }
)

;; Private Functions
(define-private (get-current-day (timestamp uint))
  (/ timestamp u86400)
)

(define-private (calculate-streak (user principal) (current-time uint))
  (let
    (
      (profile (unwrap! (map-get? user-profiles { user: user }) u0))
      (last-time (get last-event-time profile))
      (time-diff (- current-time last-time))
    )
    (if (<= time-diff (* streak-window u3600))
      (+ (get current-streak profile) u1)
      u1
    )
  )
)

(define-private (update-longest-streak (user principal) (new-streak uint))
  (let
    (
      (profile (unwrap! (map-get? user-profiles { user: user }) u0))
      (current-longest (get longest-streak profile))
    )
    (if (> new-streak current-longest)
      new-streak
      current-longest
    )
  )
)

(define-private (reset-daily-volume-if-needed (user principal) (current-day uint))
  (let
    (
      (profile (unwrap! (map-get? user-profiles { user: user }) u0))
      (last-reset (get last-reset-day profile))
    )
    (if (> current-day last-reset)
      u0
      (get daily-volume profile)
    )
  )
)

;; Read-only Functions
(define-read-only (get-event (event-id uint))
  (map-get? hydration-events { event-id: event-id })
)

(define-read-only (get-user-profile (user principal))
  (map-get? user-profiles { user: user })
)

(define-read-only (get-user-daily-stats (user principal) (day uint))
  (map-get? user-daily-stats { user: user, day: day })
)

(define-read-only (get-total-events)
  (var-get total-events)
)

(define-read-only (get-total-volume)
  (var-get total-volume-consumed)
)

(define-read-only (get-active-users)
  (var-get active-users)
)

(define-read-only (get-achievement (achievement-id uint))
  (map-get? achievements { achievement-id: achievement-id })
)

(define-read-only (calculate-hydration-score (user principal))
  (let
    (
      (profile (unwrap! (map-get? user-profiles { user: user }) (ok u0)))
      (events (get total-events profile))
      (streak (get current-streak profile))
      (volume (get total-volume profile))
    )
    (ok (+ (* events u10) (* streak u50) (/ volume u100)))
  )
)

;; Public Functions
(define-public (record-proximity-event (volume-ml uint) (duration-seconds uint) (timestamp uint))
  (let
    (
      (event-id (+ (var-get total-events) u1))
      (user tx-sender)
      (current-day (get-current-day timestamp))
      (new-streak (calculate-streak user timestamp))
    )
    (asserts! (and (>= volume-ml min-volume) (<= volume-ml max-volume)) err-invalid-volume)
    (asserts! (> duration-seconds u0) err-invalid-duration)
    (asserts! (> timestamp u0) err-invalid-timestamp)
    
    ;; Record the event
    (map-set hydration-events
      { event-id: event-id }
      {
        user: user,
        timestamp: timestamp,
        volume-ml: volume-ml,
        duration-seconds: duration-seconds,
        proximity-detected: true
      }
    )
    
    ;; Update or create user profile
    (match (map-get? user-profiles { user: user })
      profile
      (let
        (
          (new-daily-volume (+ (reset-daily-volume-if-needed user current-day) volume-ml))
          (updated-longest (update-longest-streak user new-streak))
        )
        (map-set user-profiles
          { user: user }
          {
            total-events: (+ (get total-events profile) u1),
            total-volume: (+ (get total-volume profile) volume-ml),
            current-streak: new-streak,
            longest-streak: updated-longest,
            last-event-time: timestamp,
            daily-volume: new-daily-volume,
            last-reset-day: current-day,
            achievements: (get achievements profile)
          }
        )
      )
      ;; First time user
      (begin
        (map-set user-profiles
          { user: user }
          {
            total-events: u1,
            total-volume: volume-ml,
            current-streak: u1,
            longest-streak: u1,
            last-event-time: timestamp,
            daily-volume: volume-ml,
            last-reset-day: current-day,
            achievements: u0
          }
        )
        (var-set active-users (+ (var-get active-users) u1))
      )
    )
    
    ;; Update daily stats
    (match (map-get? user-daily-stats { user: user, day: current-day })
      daily-stat
      (map-set user-daily-stats
        { user: user, day: current-day }
        {
          events-count: (+ (get events-count daily-stat) u1),
          total-volume: (+ (get total-volume daily-stat) volume-ml),
          goal-achieved: (>= (+ (get total-volume daily-stat) volume-ml) daily-goal)
        }
      )
      (map-set user-daily-stats
        { user: user, day: current-day }
        {
          events-count: u1,
          total-volume: volume-ml,
          goal-achieved: (>= volume-ml daily-goal)
        }
      )
    )
    
    ;; Update global stats
    (var-set total-events event-id)
    (var-set total-volume-consumed (+ (var-get total-volume-consumed) volume-ml))
    
    (ok event-id)
  )
)

(define-public (award-achievement (user principal) (achievement-id uint))
  (let
    (
      (profile (unwrap! (map-get? user-profiles { user: user }) err-user-not-found))
      (achievement (unwrap! (map-get? achievements { achievement-id: achievement-id }) err-event-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set user-profiles
      { user: user }
      (merge profile { achievements: (+ (get achievements profile) u1) })
    )
    (ok true)
  )
)

(define-public (create-achievement (achievement-id uint) (name (string-ascii 50)) (description (string-ascii 200)) (requirement uint) (reward-points uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set achievements
      { achievement-id: achievement-id }
      {
        name: name,
        description: description,
        requirement: requirement,
        reward-points: reward-points
      }
    )
    (ok true)
  )
)

(define-public (reset-user-streak (user principal))
  (let
    (
      (profile (unwrap! (map-get? user-profiles { user: user }) err-user-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set user-profiles
      { user: user }
      (merge profile { current-streak: u0 })
    )
    (ok true)
  )
)

;; title: cup-proximity-sensor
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

