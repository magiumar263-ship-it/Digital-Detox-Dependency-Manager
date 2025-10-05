;; mindful-screen-time-maximizer
;; Tracks digital wellness journey across 12 different apps with notification systems
;; Provides comprehensive analytics and reward mechanisms for achieving wellness goals

;; constants
(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-INVALID-INPUT (err u102))
(define-constant ERR-ALREADY-EXISTS (err u103))
(define-constant ERR-LIMIT-EXCEEDED (err u104))
(define-constant CONTRACT-OWNER tx-sender)
(define-constant MAX-APPS u12)
(define-constant SECONDS-PER-DAY u86400)
(define-constant REWARD-MULTIPLIER u100)

;; data maps and vars
(define-map users principal {
    username: (string-ascii 50),
    daily-limit: uint,
    weekly-limit: uint,
    wellness-score: uint,
    total-rewards: uint,
    registered-at: uint,
    last-active: uint
})

(define-map user-sessions {
    user: principal,
    session-id: uint
} {
    app-name: (string-ascii 50),
    start-time: uint,
    end-time: uint,
    duration: uint,
    app-category: (string-ascii 30),
    notification-count: uint,
    productivity-score: uint
})

(define-map user-apps {
    user: principal,
    app-id: uint
} {
    app-name: (string-ascii 50),
    category: (string-ascii 30),
    daily-usage: uint,
    weekly-usage: uint,
    notification-enabled: bool,
    priority-level: uint,
    last-used: uint
})

(define-map daily-stats {
    user: principal,
    day: uint
} {
    total-screen-time: uint,
    app-switches: uint,
    notification-count: uint,
    productivity-score: uint,
    goal-achieved: bool,
    reward-earned: uint
})

(define-map wellness-goals {
    user: principal,
    goal-id: uint
} {
    goal-type: (string-ascii 30),
    target-value: uint,
    current-progress: uint,
    deadline: uint,
    reward-amount: uint,
    completed: bool
})

(define-data-var session-counter uint u0)
(define-data-var goal-counter uint u0)
(define-data-var total-users uint u0)
(define-data-var global-wellness-score uint u0)

;; private functions
(define-private (calculate-wellness-score (daily-usage uint) (daily-limit uint) (notification-count uint))
    (let (
        (usage-ratio (if (> daily-limit u0) (/ (* daily-usage u100) daily-limit) u100))
        (notification-penalty (* notification-count u5))
        (base-score (if (<= usage-ratio u100) (- u100 usage-ratio) u0))
    )
    (if (>= base-score notification-penalty)
        (- base-score notification-penalty)
        u0
    ))
)

(define-private (get-current-day)
    (/ stacks-block-height SECONDS-PER-DAY)
)

(define-private (calculate-reward (wellness-score uint) (goal-achieved bool))
    (let (
        (base-reward (* wellness-score REWARD-MULTIPLIER))
        (bonus (if goal-achieved (* base-reward u2) u0))
    )
    (+ base-reward bonus))
)

(define-private (is-user-registered (user principal))
    (is-some (map-get? users user))
)

(define-private (update-global-wellness-score (user-score uint))
    (let (
        (current-global (var-get global-wellness-score))
        (total-users-count (var-get total-users))
        (new-average (if (> total-users-count u0)
            (/ (+ current-global user-score) total-users-count)
            user-score))
    )
    (var-set global-wellness-score new-average))
)

(define-private (update-daily-stats (day uint) (duration uint) (notifications uint) (productivity uint))
    (let (
        (stats-key {user: tx-sender, day: day})
        (current-stats (default-to {
            total-screen-time: u0,
            app-switches: u0,
            notification-count: u0,
            productivity-score: u0,
            goal-achieved: false,
            reward-earned: u0
        } (map-get? daily-stats stats-key)))
        (user-data (unwrap-panic (map-get? users tx-sender)))
        (daily-limit (get daily-limit user-data))
    )
    (let (
        (new-total-time (+ (get total-screen-time current-stats) duration))
        (new-notifications (+ (get notification-count current-stats) notifications))
        (wellness-score (calculate-wellness-score new-total-time daily-limit new-notifications))
        (goal-achieved (<= new-total-time daily-limit))
    )
    (map-set daily-stats stats-key {
        total-screen-time: new-total-time,
        app-switches: (+ (get app-switches current-stats) u1),
        notification-count: new-notifications,
        productivity-score: (+ (get productivity-score current-stats) productivity),
        goal-achieved: goal-achieved,
        reward-earned: u0
    })
    
    (update-global-wellness-score wellness-score)))
)

(define-private (get-user-app-count (user principal))
    (fold check-app-exists (list u0 u1 u2 u3 u4 u5 u6 u7 u8 u9 u10 u11) u0)
)

(define-private (check-app-exists (app-id uint) (count uint))
    (if (is-some (map-get? user-apps {user: tx-sender, app-id: app-id}))
        (+ count u1)
        count)
)

;; public functions
(define-public (register-user (username (string-ascii 50)) (daily-limit uint) (weekly-limit uint))
    (let (
        (current-time stacks-block-height)
    )
    (asserts! (not (is-user-registered tx-sender)) ERR-ALREADY-EXISTS)
    (asserts! (and (> (len username) u0) (<= (len username) u50)) ERR-INVALID-INPUT)
    (asserts! (and (> daily-limit u0) (> weekly-limit u0)) ERR-INVALID-INPUT)
    
    (map-set users tx-sender {
        username: username,
        daily-limit: daily-limit,
        weekly-limit: weekly-limit,
        wellness-score: u100,
        total-rewards: u0,
        registered-at: current-time,
        last-active: current-time
    })
    
    (var-set total-users (+ (var-get total-users) u1))
    (ok true))
)

(define-public (add-app (app-name (string-ascii 50)) (category (string-ascii 30)) (priority-level uint))
    (let (
        (user-app-count (get-user-app-count tx-sender))
    )
    (asserts! (is-user-registered tx-sender) ERR-UNAUTHORIZED)
    (asserts! (< user-app-count MAX-APPS) ERR-LIMIT-EXCEEDED)
    (asserts! (and (> (len app-name) u0) (<= (len app-name) u50)) ERR-INVALID-INPUT)
    (asserts! (<= priority-level u5) ERR-INVALID-INPUT)
    
    (map-set user-apps {
        user: tx-sender,
        app-id: user-app-count
    } {
        app-name: app-name,
        category: category,
        daily-usage: u0,
        weekly-usage: u0,
        notification-enabled: true,
        priority-level: priority-level,
        last-used: stacks-block-height
    })
    (ok user-app-count))
)

(define-public (log-session (app-id uint) (duration uint) (notification-count uint) (productivity-score uint))
    (let (
        (session-id (var-get session-counter))
        (current-day (get-current-day))
        (app-info (get-app-info tx-sender app-id))
    )
    (asserts! (is-user-registered tx-sender) ERR-UNAUTHORIZED)
    (asserts! (is-some app-info) ERR-NOT-FOUND)
    (asserts! (and (> duration u0) (<= productivity-score u10)) ERR-INVALID-INPUT)
    
    (let (
        (app-data (unwrap-panic app-info))
        (app-name (get app-name app-data))
        (category (get category app-data))
    )
    (map-set user-sessions {
        user: tx-sender,
        session-id: session-id
    } {
        app-name: app-name,
        start-time: (- stacks-block-height duration),
        end-time: stacks-block-height,
        duration: duration,
        app-category: category,
        notification-count: notification-count,
        productivity-score: productivity-score
    })
    
    ;; Update app usage
    (map-set user-apps {
        user: tx-sender,
        app-id: app-id
    } (merge app-data {
        daily-usage: (+ (get daily-usage app-data) duration),
        weekly-usage: (+ (get weekly-usage app-data) duration),
        last-used: stacks-block-height
    }))
    
    ;; Update daily stats
    (update-daily-stats current-day duration notification-count productivity-score)
    
    (var-set session-counter (+ session-id u1))
    (ok session-id)))
)

(define-public (set-daily-limit (new-limit uint))
    (let (
        (user-data (unwrap! (map-get? users tx-sender) ERR-NOT-FOUND))
    )
    (asserts! (> new-limit u0) ERR-INVALID-INPUT)
    
    (map-set users tx-sender (merge user-data {
        daily-limit: new-limit
    }))
    (ok true))
)

(define-public (toggle-app-notifications (app-id uint))
    (let (
        (app-key {user: tx-sender, app-id: app-id})
        (app-data (unwrap! (map-get? user-apps app-key) ERR-NOT-FOUND))
    )
    (map-set user-apps app-key (merge app-data {
        notification-enabled: (not (get notification-enabled app-data))
    }))
    (ok (not (get notification-enabled app-data))))
)

(define-public (create-wellness-goal (goal-type (string-ascii 30)) (target-value uint) (days-duration uint) (reward-amount uint))
    (let (
        (goal-id (var-get goal-counter))
        (deadline (+ stacks-block-height (* days-duration SECONDS-PER-DAY)))
    )
    (asserts! (is-user-registered tx-sender) ERR-UNAUTHORIZED)
    (asserts! (and (> target-value u0) (> days-duration u0)) ERR-INVALID-INPUT)
    
    (map-set wellness-goals {
        user: tx-sender,
        goal-id: goal-id
    } {
        goal-type: goal-type,
        target-value: target-value,
        current-progress: u0,
        deadline: deadline,
        reward-amount: reward-amount,
        completed: false
    })
    
    (var-set goal-counter (+ goal-id u1))
    (ok goal-id))
)

(define-public (claim-rewards)
    (let (
        (user-data (unwrap! (map-get? users tx-sender) ERR-NOT-FOUND))
        (current-day (get-current-day))
        (daily-data (get-daily-stats tx-sender current-day))
    )
    (match daily-data
        some-stats (
            let (
                (wellness-score (get productivity-score some-stats))
                (goal-achieved (get goal-achieved some-stats))
                (reward (calculate-reward wellness-score goal-achieved))
            )
            (begin
                (map-set users tx-sender (merge user-data {
                    total-rewards: (+ (get total-rewards user-data) reward),
                    wellness-score: wellness-score
                }))
                (ok reward)))
        (ok u0)))
)

;; read-only functions
(define-read-only (get-user-profile (user principal))
    (map-get? users user)
)

(define-read-only (get-app-info (user principal) (app-id uint))
    (map-get? user-apps {user: user, app-id: app-id})
)

(define-read-only (get-session-info (user principal) (session-id uint))
    (map-get? user-sessions {user: user, session-id: session-id})
)

(define-read-only (get-daily-stats (user principal) (day uint))
    (map-get? daily-stats {user: user, day: day})
)

(define-read-only (get-wellness-goal (user principal) (goal-id uint))
    (map-get? wellness-goals {user: user, goal-id: goal-id})
)

(define-read-only (get-global-stats)
    {
        total-users: (var-get total-users),
        global-wellness-score: (var-get global-wellness-score),
        total-sessions: (var-get session-counter),
        total-goals: (var-get goal-counter)
    }
)
