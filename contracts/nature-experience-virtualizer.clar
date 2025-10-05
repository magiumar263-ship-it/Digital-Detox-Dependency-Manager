;; nature-experience-virtualizer
;; Provides authentic outdoor experiences through high-definition forest sounds
;; Ensures users can experience nature while staying safely indoors
;; Tracks virtual nature sessions and their impact on well-being

;; constants
(define-constant ERR-UNAUTHORIZED (err u200))
(define-constant ERR-NOT-FOUND (err u201))
(define-constant ERR-INVALID-INPUT (err u202))
(define-constant ERR-SESSION-ACTIVE (err u203))
(define-constant ERR-NO-ACTIVE-SESSION (err u204))
(define-constant ERR-ENVIRONMENT-LOCKED (err u205))
(define-constant CONTRACT-OWNER tx-sender)
(define-constant MAX-ENVIRONMENTS u20)
(define-constant MAX-SESSION-DURATION u14400) ;; 4 hours in seconds
(define-constant WELLNESS-MULTIPLIER u10)
(define-constant PREMIUM-THRESHOLD u100)

;; Environment types and their wellness benefits
(define-constant FOREST-SOUNDS u1)
(define-constant OCEAN-WAVES u2)
(define-constant MOUNTAIN-BREEZE u3)
(define-constant RAIN-DROPS u4)
(define-constant BIRD-SONGS u5)
(define-constant STREAM-FLOWING u6)
(define-constant THUNDER-STORM u7)
(define-constant CAMPFIRE-CRACKLING u8)
(define-constant WIND-CHIMES u9)
(define-constant NATURE-SYMPHONY u10)

;; data maps and vars
(define-map users principal {
    username: (string-ascii 50),
    preferred-environment: uint,
    total-session-time: uint,
    wellness-points: uint,
    premium-status: bool,
    registered-at: uint,
    last-session: uint,
    favorite-environments: (list 10 uint)
})

(define-map nature-environments uint {
    name: (string-ascii 50),
    description: (string-ascii 200),
    wellness-benefit: uint,
    duration-bonus: uint,
    premium-required: bool,
    popularity-score: uint,
    total-sessions: uint,
    audio-quality: (string-ascii 20)
})

(define-map user-sessions {
    user: principal,
    session-id: uint
} {
    environment-id: uint,
    start-time: uint,
    end-time: uint,
    duration: uint,
    wellness-gained: uint,
    mood-before: uint,
    mood-after: uint,
    session-rating: uint,
    notes: (string-ascii 500)
})

(define-map active-sessions principal {
    session-id: uint,
    environment-id: uint,
    start-time: uint,
    expected-duration: uint,
    pause-count: uint,
    total-pause-time: uint
})

(define-map user-preferences {
    user: principal,
    preference-type: (string-ascii 30)
} {
    preference-value: (string-ascii 100),
    priority: uint,
    last-updated: uint
})

(define-map wellness-reports {
    user: principal,
    week: uint
} {
    total-sessions: uint,
    total-duration: uint,
    wellness-score: uint,
    mood-improvement: uint,
    most-used-environment: uint,
    achievement-unlocked: (string-ascii 100)
})

(define-data-var session-counter uint u0)
(define-data-var total-users uint u0)
(define-data-var global-wellness-score uint u0)
(define-data-var environment-counter uint u10) ;; Starting with predefined environments
(define-data-var daily-active-users uint u0)

;; private functions
(define-private (calculate-wellness-benefit (environment-id uint) (duration uint) (mood-improvement uint))
    (let (
        (env-data (unwrap-panic (map-get? nature-environments environment-id)))
        (base-benefit (get wellness-benefit env-data))
        (duration-bonus (get duration-bonus env-data))
        (time-factor (/ duration u60)) ;; Minutes
    )
    (* (+ base-benefit (* duration-bonus time-factor) mood-improvement) WELLNESS-MULTIPLIER))
)

(define-private (get-current-week)
    (/ stacks-block-height u604800) ;; Assuming 1 week = 604800 seconds
)

(define-private (is-user-registered (user principal))
    (is-some (map-get? users user))
)

(define-private (has-active-session (user principal))
    (is-some (map-get? active-sessions user))
)

(define-private (update-environment-popularity (environment-id uint))
    (let (
        (env-data (unwrap-panic (map-get? nature-environments environment-id)))
        (current-sessions (get total-sessions env-data))
        (new-popularity (+ (get popularity-score env-data) u1))
    )
    (map-set nature-environments environment-id (merge env-data {
        total-sessions: (+ current-sessions u1),
        popularity-score: new-popularity
    })))
)

(define-private (calculate-mood-improvement (mood-before uint) (mood-after uint))
    (if (>= mood-after mood-before)
        (- mood-after mood-before)
        u0)
)

(define-private (unlock-premium-environments (user principal))
    (let (
        (user-data (unwrap-panic (map-get? users user)))
        (wellness-points (get wellness-points user-data))
    )
    (>= wellness-points PREMIUM-THRESHOLD))
)

(define-private (initialize-default-environments)
    (begin
        (map-set nature-environments FOREST-SOUNDS {
            name: "Enchanted Forest",
            description: "Deep forest sounds with rustling leaves and distant wildlife",
            wellness-benefit: u8,
            duration-bonus: u2,
            premium-required: false,
            popularity-score: u0,
            total-sessions: u0,
            audio-quality: "HD"
        })
        (map-set nature-environments OCEAN-WAVES {
            name: "Peaceful Ocean",
            description: "Gentle waves lapping against the shore with seagull calls",
            wellness-benefit: u7,
            duration-bonus: u3,
            premium-required: false,
            popularity-score: u0,
            total-sessions: u0,
            audio-quality: "HD"
        })
        (map-set nature-environments MOUNTAIN-BREEZE {
            name: "Alpine Retreat",
            description: "Mountain winds with distant echoes and serene atmosphere",
            wellness-benefit: u9,
            duration-bonus: u2,
            premium-required: true,
            popularity-score: u0,
            total-sessions: u0,
            audio-quality: "Ultra HD"
        })
        (map-set nature-environments RAIN-DROPS {
            name: "Gentle Rain",
            description: "Soft rainfall on leaves with distant thunder rumbles",
            wellness-benefit: u6,
            duration-bonus: u4,
            premium-required: false,
            popularity-score: u0,
            total-sessions: u0,
            audio-quality: "HD"
        })
        true)
)

;; public functions
(define-public (register-user (username (string-ascii 50)))
    (let (
        (current-time stacks-block-height)
    )
    (asserts! (not (is-user-registered tx-sender)) ERR-UNAUTHORIZED)
    (asserts! (and (> (len username) u0) (<= (len username) u50)) ERR-INVALID-INPUT)
    
    (map-set users tx-sender {
        username: username,
        preferred-environment: FOREST-SOUNDS,
        total-session-time: u0,
        wellness-points: u0,
        premium-status: false,
        registered-at: current-time,
        last-session: u0,
        favorite-environments: (list FOREST-SOUNDS OCEAN-WAVES)
    })
    
    (var-set total-users (+ (var-get total-users) u1))
    (ok true))
)

(define-public (start-nature-session (environment-id uint) (expected-duration uint) (current-mood uint))
    (let (
        (session-id (var-get session-counter))
        (env-data (unwrap! (map-get? nature-environments environment-id) ERR-NOT-FOUND))
    )
    (asserts! (is-user-registered tx-sender) ERR-UNAUTHORIZED)
    (asserts! (not (has-active-session tx-sender)) ERR-SESSION-ACTIVE)
    (asserts! (<= expected-duration MAX-SESSION-DURATION) ERR-INVALID-INPUT)
    (asserts! (<= current-mood u10) ERR-INVALID-INPUT)
    
    ;; Check premium requirement
    (if (get premium-required env-data)
        (asserts! (unlock-premium-environments tx-sender) ERR-ENVIRONMENT-LOCKED)
        true
    )
    
    (map-set active-sessions tx-sender {
        session-id: session-id,
        environment-id: environment-id,
        start-time: stacks-block-height,
        expected-duration: expected-duration,
        pause-count: u0,
        total-pause-time: u0
    })
    
    (update-environment-popularity environment-id)
    (var-set session-counter (+ session-id u1))
    (var-set daily-active-users (+ (var-get daily-active-users) u1))
    (ok session-id))
)

(define-public (end-nature-session (mood-after uint) (rating uint) (notes (string-ascii 500)))
    (let (
        (active-session (unwrap! (map-get? active-sessions tx-sender) ERR-NO-ACTIVE-SESSION))
        (session-id (get session-id active-session))
        (environment-id (get environment-id active-session))
        (start-time (get start-time active-session))
        (duration (- stacks-block-height start-time))
        (user-data (unwrap-panic (map-get? users tx-sender)))
    )
    (asserts! (<= mood-after u10) ERR-INVALID-INPUT)
    (asserts! (<= rating u5) ERR-INVALID-INPUT)
    
    ;; Calculate wellness benefit (using mood before as u5 for calculation)
    (let (
        (mood-improvement (calculate-mood-improvement u5 mood-after))
        (wellness-gained (calculate-wellness-benefit environment-id duration mood-improvement))
    )
    
    ;; Record the session
    (map-set user-sessions {
        user: tx-sender,
        session-id: session-id
    } {
        environment-id: environment-id,
        start-time: start-time,
        end-time: stacks-block-height,
        duration: duration,
        wellness-gained: wellness-gained,
        mood-before: u5,
        mood-after: mood-after,
        session-rating: rating,
        notes: notes
    })
    
    ;; Update user stats
    (map-set users tx-sender (merge user-data {
        total-session-time: (+ (get total-session-time user-data) duration),
        wellness-points: (+ (get wellness-points user-data) wellness-gained),
        premium-status: (unlock-premium-environments tx-sender),
        last-session: stacks-block-height
    }))
    
    ;; Clear active session
    (map-delete active-sessions tx-sender)
    
    ;; Update weekly report
    (update-weekly-report (get-current-week) duration wellness-gained environment-id)
    
    (ok {
        session-id: session-id,
        duration: duration,
        wellness-gained: wellness-gained,
        new-wellness-total: (+ (get wellness-points user-data) wellness-gained)
    })))
)

(define-public (pause-session)
    (let (
        (active-session (unwrap! (map-get? active-sessions tx-sender) ERR-NO-ACTIVE-SESSION))
    )
    (map-set active-sessions tx-sender (merge active-session {
        pause-count: (+ (get pause-count active-session) u1)
    }))
    (ok true))
)

(define-public (select-environment (environment-id uint))
    (let (
        (user-data (unwrap! (map-get? users tx-sender) ERR-UNAUTHORIZED))
        (env-data (unwrap! (map-get? nature-environments environment-id) ERR-NOT-FOUND))
    )
    ;; Check premium requirement
    (if (get premium-required env-data)
        (asserts! (get premium-status user-data) ERR-ENVIRONMENT-LOCKED)
        true
    )
    
    (map-set users tx-sender (merge user-data {
        preferred-environment: environment-id
    }))
    (ok environment-id))
)

(define-public (update-preferences (preference-type (string-ascii 30)) (preference-value (string-ascii 100)) (priority uint))
    (begin
        (asserts! (is-user-registered tx-sender) ERR-UNAUTHORIZED)
        (asserts! (<= priority u5) ERR-INVALID-INPUT)
        
        (map-set user-preferences {
            user: tx-sender,
            preference-type: preference-type
        } {
            preference-value: preference-value,
            priority: priority,
            last-updated: stacks-block-height
        })
        (ok true))
)

(define-public (create-custom-environment (name (string-ascii 50)) (description (string-ascii 200)) (wellness-benefit uint))
    (let (
        (env-id (var-get environment-counter))
    )
    (asserts! (is-user-registered tx-sender) ERR-UNAUTHORIZED)
    (asserts! (and (> (len name) u0) (<= wellness-benefit u10)) ERR-INVALID-INPUT)
    
    (map-set nature-environments env-id {
        name: name,
        description: description,
        wellness-benefit: wellness-benefit,
        duration-bonus: u1,
        premium-required: true,
        popularity-score: u0,
        total-sessions: u0,
        audio-quality: "Custom"
    })
    
    (var-set environment-counter (+ env-id u1))
    (ok env-id))
)

;; private helper functions continued
(define-private (update-weekly-report (week uint) (session-duration uint) (wellness-gained uint) (environment-id uint))
    (let (
        (report-key {user: tx-sender, week: week})
        (current-report (default-to {
            total-sessions: u0,
            total-duration: u0,
            wellness-score: u0,
            mood-improvement: u0,
            most-used-environment: environment-id,
            achievement-unlocked: ""
        } (map-get? wellness-reports report-key)))
    )
    (map-set wellness-reports report-key {
        total-sessions: (+ (get total-sessions current-report) u1),
        total-duration: (+ (get total-duration current-report) session-duration),
        wellness-score: (+ (get wellness-score current-report) wellness-gained),
        mood-improvement: (get mood-improvement current-report),
        most-used-environment: environment-id,
        achievement-unlocked: (if (>= (+ (get total-sessions current-report) u1) u7)
            "Nature Enthusiast - 7 sessions this week!"
            (get achievement-unlocked current-report))
    }))
)

;; read-only functions
(define-read-only (get-user-profile (user principal))
    (map-get? users user)
)

(define-read-only (get-environment-info (environment-id uint))
    (map-get? nature-environments environment-id)
)

(define-read-only (get-session-info (user principal) (session-id uint))
    (map-get? user-sessions {user: user, session-id: session-id})
)

(define-read-only (get-active-session (user principal))
    (map-get? active-sessions user)
)

(define-read-only (get-user-preferences (user principal) (preference-type (string-ascii 30)))
    (map-get? user-preferences {user: user, preference-type: preference-type})
)

(define-read-only (get-weekly-report (user principal) (week uint))
    (map-get? wellness-reports {user: user, week: week})
)

(define-read-only (get-popular-environments)
    (list 
        {id: FOREST-SOUNDS, popularity: (default-to u0 (get popularity-score (map-get? nature-environments FOREST-SOUNDS)))}
        {id: OCEAN-WAVES, popularity: (default-to u0 (get popularity-score (map-get? nature-environments OCEAN-WAVES)))}
        {id: MOUNTAIN-BREEZE, popularity: (default-to u0 (get popularity-score (map-get? nature-environments MOUNTAIN-BREEZE)))}
        {id: RAIN-DROPS, popularity: (default-to u0 (get popularity-score (map-get? nature-environments RAIN-DROPS)))}
    )
)

(define-read-only (get-global-stats)
    {
        total-users: (var-get total-users),
        global-wellness-score: (var-get global-wellness-score),
        total-sessions: (var-get session-counter),
        daily-active-users: (var-get daily-active-users),
        available-environments: (var-get environment-counter)
    }
)

;; Initialize default environments on contract deployment
(initialize-default-environments)
