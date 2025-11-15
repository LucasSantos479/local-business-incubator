;; Business Development Hub Contract
;; Manages entrepreneur-mentor matching, resource sharing, funding coordination, and business education

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-not-mentor (err u105))
(define-constant err-not-entrepreneur (err u106))
(define-constant err-already-matched (err u107))

;; User types
(define-constant user-type-entrepreneur u1)
(define-constant user-type-mentor u2)
(define-constant user-type-funder u3)

;; Mentorship status
(define-constant status-pending u1)
(define-constant status-active u2)
(define-constant status-completed u3)
(define-constant status-cancelled u4)

;; Data Variables
(define-data-var entrepreneur-counter uint u0)
(define-data-var mentor-counter uint u0)
(define-data-var mentorship-counter uint u0)
(define-data-var resource-counter uint u0)
(define-data-var funding-counter uint u0)
(define-data-var event-counter uint u0)

;; Data Maps

;; Entrepreneur profiles
(define-map entrepreneurs
  { entrepreneur-id: uint }
  {
    owner: principal,
    business-name: (string-ascii 100),
    industry: (string-ascii 50),
    stage: (string-ascii 30),
    registered-at: uint,
    milestones-achieved: uint,
    reputation-score: uint,
    is-active: bool
  }
)

;; Mentor profiles
(define-map mentors
  { mentor-id: uint }
  {
    owner: principal,
    expertise: (string-ascii 100),
    industry: (string-ascii 50),
    years-experience: uint,
    registered-at: uint,
    total-mentorships: uint,
    rating: uint,
    is-verified: bool,
    is-active: bool
  }
)

;; Mentorship relationships
(define-map mentorships
  { mentorship-id: uint }
  {
    entrepreneur-id: uint,
    mentor-id: uint,
    start-date: uint,
    status: uint,
    sessions-completed: uint,
    entrepreneur-rating: uint,
    mentor-rating: uint,
    goals: (string-ascii 200)
  }
)

;; Resource library
(define-map resources
  { resource-id: uint }
  {
    title: (string-ascii 100),
    category: (string-ascii 50),
    description: (string-ascii 200),
    contributed-by: principal,
    access-count: uint,
    rating: uint,
    created-at: uint
  }
)

;; Funding opportunities
(define-map funding-opportunities
  { funding-id: uint }
  {
    title: (string-ascii 100),
    funding-type: (string-ascii 50),
    amount: uint,
    eligibility: (string-ascii 200),
    posted-by: principal,
    applications: uint,
    deadline: uint,
    is-active: bool
  }
)

;; Funding applications
(define-map funding-applications
  { application-id: uint }
  {
    funding-id: uint,
    entrepreneur-id: uint,
    applied-at: uint,
    status: (string-ascii 30),
    notes: (string-ascii 200)
  }
)

;; Networking events
(define-map events
  { event-id: uint }
  {
    title: (string-ascii 100),
    event-type: (string-ascii 50),
    description: (string-ascii 200),
    organizer: principal,
    date: uint,
    attendee-count: uint,
    max-attendees: uint
  }
)

;; Business milestones
(define-map milestones
  { milestone-id: uint }
  {
    entrepreneur-id: uint,
    title: (string-ascii 100),
    description: (string-ascii 200),
    achieved-at: uint,
    verified-by: principal
  }
)

;; Principal to entrepreneur mapping
(define-map principal-to-entrepreneur
  { owner: principal }
  { entrepreneur-id: uint }
)

;; Principal to mentor mapping
(define-map principal-to-mentor
  { owner: principal }
  { mentor-id: uint }
)

;; Read-only functions

(define-read-only (get-entrepreneur (entrepreneur-id uint))
  (map-get? entrepreneurs { entrepreneur-id: entrepreneur-id })
)

(define-read-only (get-mentor (mentor-id uint))
  (map-get? mentors { mentor-id: mentor-id })
)

(define-read-only (get-mentorship (mentorship-id uint))
  (map-get? mentorships { mentorship-id: mentorship-id })
)

(define-read-only (get-resource (resource-id uint))
  (map-get? resources { resource-id: resource-id })
)

(define-read-only (get-funding (funding-id uint))
  (map-get? funding-opportunities { funding-id: funding-id })
)

(define-read-only (get-event (event-id uint))
  (map-get? events { event-id: event-id })
)

(define-read-only (get-entrepreneur-by-principal (owner principal))
  (match (map-get? principal-to-entrepreneur { owner: owner })
    mapping (map-get? entrepreneurs { entrepreneur-id: (get entrepreneur-id mapping) })
    none
  )
)

(define-read-only (get-mentor-by-principal (owner principal))
  (match (map-get? principal-to-mentor { owner: owner })
    mapping (map-get? mentors { mentor-id: (get mentor-id mapping) })
    none
  )
)

;; Public functions

;; Register as entrepreneur
(define-public (register-entrepreneur (business-name (string-ascii 100)) (industry (string-ascii 50)) (stage (string-ascii 30)))
  (let
    (
      (new-entrepreneur-id (+ (var-get entrepreneur-counter) u1))
    )
    (asserts! (is-none (map-get? principal-to-entrepreneur { owner: tx-sender })) err-already-exists)
    
    (map-set entrepreneurs
      { entrepreneur-id: new-entrepreneur-id }
      {
        owner: tx-sender,
        business-name: business-name,
        industry: industry,
        stage: stage,
        registered-at: stacks-block-height,
        milestones-achieved: u0,
        reputation-score: u100,
        is-active: true
      }
    )
    
    (map-set principal-to-entrepreneur
      { owner: tx-sender }
      { entrepreneur-id: new-entrepreneur-id }
    )
    
    (var-set entrepreneur-counter new-entrepreneur-id)
    (ok new-entrepreneur-id)
  )
)

;; Register as mentor
(define-public (register-mentor (expertise (string-ascii 100)) (industry (string-ascii 50)) (years-experience uint))
  (let
    (
      (new-mentor-id (+ (var-get mentor-counter) u1))
    )
    (asserts! (is-none (map-get? principal-to-mentor { owner: tx-sender })) err-already-exists)
    
    (map-set mentors
      { mentor-id: new-mentor-id }
      {
        owner: tx-sender,
        expertise: expertise,
        industry: industry,
        years-experience: years-experience,
        registered-at: stacks-block-height,
        total-mentorships: u0,
        rating: u0,
        is-verified: false,
        is-active: true
      }
    )
    
    (map-set principal-to-mentor
      { owner: tx-sender }
      { mentor-id: new-mentor-id }
    )
    
    (var-set mentor-counter new-mentor-id)
    (ok new-mentor-id)
  )
)

;; Create mentorship connection
(define-public (create-mentorship (entrepreneur-id uint) (mentor-id uint) (goals (string-ascii 200)))
  (let
    (
      (entrepreneur (unwrap! (map-get? entrepreneurs { entrepreneur-id: entrepreneur-id }) err-not-found))
      (mentor (unwrap! (map-get? mentors { mentor-id: mentor-id }) err-not-found))
      (new-mentorship-id (+ (var-get mentorship-counter) u1))
    )
    (asserts! (is-eq tx-sender (get owner entrepreneur)) err-unauthorized)
    (asserts! (get is-active mentor) err-invalid-status)
    
    (map-set mentorships
      { mentorship-id: new-mentorship-id }
      {
        entrepreneur-id: entrepreneur-id,
        mentor-id: mentor-id,
        start-date: stacks-block-height,
        status: status-pending,
        sessions-completed: u0,
        entrepreneur-rating: u0,
        mentor-rating: u0,
        goals: goals
      }
    )
    
    (var-set mentorship-counter new-mentorship-id)
    (ok new-mentorship-id)
  )
)

;; Accept mentorship (mentor only)
(define-public (accept-mentorship (mentorship-id uint))
  (let
    (
      (mentorship (unwrap! (map-get? mentorships { mentorship-id: mentorship-id }) err-not-found))
      (mentor (unwrap! (map-get? mentors { mentor-id: (get mentor-id mentorship) }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get owner mentor)) err-unauthorized)
    (asserts! (is-eq (get status mentorship) status-pending) err-invalid-status)
    
    (map-set mentorships
      { mentorship-id: mentorship-id }
      (merge mentorship { status: status-active })
    )
    
    (map-set mentors
      { mentor-id: (get mentor-id mentorship) }
      (merge mentor { total-mentorships: (+ (get total-mentorships mentor) u1) })
    )
    
    (ok true)
  )
)

;; Complete mentorship session
(define-public (complete-session (mentorship-id uint))
  (let
    (
      (mentorship (unwrap! (map-get? mentorships { mentorship-id: mentorship-id }) err-not-found))
      (mentor (unwrap! (map-get? mentors { mentor-id: (get mentor-id mentorship) }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get owner mentor)) err-unauthorized)
    (asserts! (is-eq (get status mentorship) status-active) err-invalid-status)
    
    (map-set mentorships
      { mentorship-id: mentorship-id }
      (merge mentorship { sessions-completed: (+ (get sessions-completed mentorship) u1) })
    )
    
    (ok true)
  )
)

;; Add resource to library
(define-public (add-resource (title (string-ascii 100)) (category (string-ascii 50)) (description (string-ascii 200)))
  (let
    (
      (new-resource-id (+ (var-get resource-counter) u1))
    )
    (map-set resources
      { resource-id: new-resource-id }
      {
        title: title,
        category: category,
        description: description,
        contributed-by: tx-sender,
        access-count: u0,
        rating: u0,
        created-at: stacks-block-height
      }
    )
    
    (var-set resource-counter new-resource-id)
    (ok new-resource-id)
  )
)

;; Access resource (increments counter)
(define-public (access-resource (resource-id uint))
  (let
    (
      (resource (unwrap! (map-get? resources { resource-id: resource-id }) err-not-found))
    )
    (map-set resources
      { resource-id: resource-id }
      (merge resource { access-count: (+ (get access-count resource) u1) })
    )
    (ok true)
  )
)

;; Post funding opportunity
(define-public (post-funding (title (string-ascii 100)) (funding-type (string-ascii 50)) 
                             (amount uint) (eligibility (string-ascii 200)) (deadline uint))
  (let
    (
      (new-funding-id (+ (var-get funding-counter) u1))
    )
    (map-set funding-opportunities
      { funding-id: new-funding-id }
      {
        title: title,
        funding-type: funding-type,
        amount: amount,
        eligibility: eligibility,
        posted-by: tx-sender,
        applications: u0,
        deadline: deadline,
        is-active: true
      }
    )
    
    (var-set funding-counter new-funding-id)
    (ok new-funding-id)
  )
)

;; Create networking event
(define-public (create-event (title (string-ascii 100)) (event-type (string-ascii 50)) 
                             (description (string-ascii 200)) (date uint) (max-attendees uint))
  (let
    (
      (new-event-id (+ (var-get event-counter) u1))
    )
    (map-set events
      { event-id: new-event-id }
      {
        title: title,
        event-type: event-type,
        description: description,
        organizer: tx-sender,
        date: date,
        attendee-count: u0,
        max-attendees: max-attendees
      }
    )
    
    (var-set event-counter new-event-id)
    (ok new-event-id)
  )
)

;; Verify mentor (owner only)
(define-public (verify-mentor (mentor-id uint))
  (let
    (
      (mentor (unwrap! (map-get? mentors { mentor-id: mentor-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set mentors
      { mentor-id: mentor-id }
      (merge mentor { is-verified: true })
    )
    (ok true)
  )
)

;; Update entrepreneur reputation
(define-public (update-entrepreneur-reputation (entrepreneur-id uint) (new-score uint))
  (let
    (
      (entrepreneur (unwrap! (map-get? entrepreneurs { entrepreneur-id: entrepreneur-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set entrepreneurs
      { entrepreneur-id: entrepreneur-id }
      (merge entrepreneur { reputation-score: new-score })
    )
    (ok true)
  )
)

