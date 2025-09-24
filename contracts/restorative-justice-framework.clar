;; Restorative Justice Framework
;; Community-based conflict resolution and accountability protocols

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u200))
(define-constant ERR-NOT-FOUND (err u201))
(define-constant ERR-ALREADY-EXISTS (err u202))
(define-constant ERR-INVALID-PARAMS (err u203))
(define-constant ERR-INVALID-STATUS (err u204))
(define-constant ERR-INSUFFICIENT-PERMISSIONS (err u205))
(define-constant ERR-PROCESS-CLOSED (err u206))
(define-constant ERR-NOT-PARTICIPANT (err u207))
(define-constant ERR-AGREEMENT-REQUIRED (err u208))

;; Data Variables
(define-data-var next-case-id uint u1)
(define-data-var next-circle-id uint u1)
(define-data-var next-agreement-id uint u1)
(define-data-var contract-admin principal CONTRACT-OWNER)

;; Data Maps

;; Restorative Justice Cases
(define-map justice-cases
  uint ;; case-id
  {
    case-title: (string-ascii 100),
    description: (string-utf8 1000),
    case-type: (string-ascii 40), ;; "conflict", "harm", "community-violation", "property-dispute"
    severity-level: (string-ascii 20), ;; "minor", "moderate", "serious", "severe"
    filed-by: principal,
    filed-date: uint,
    status: (string-ascii 30), ;; "filed", "mediation", "circle-process", "agreement", "monitoring", "resolved", "escalated"
    affected-parties: (list 10 principal),
    harm-caused: (string-utf8 500),
    desired-outcome: (string-utf8 500),
    facilitator: (optional principal),
    public-process: bool, ;; whether the process is open to community
    priority-level: uint ;; 1-5 priority scoring
  }
)

;; Community Healing Circles
(define-map healing-circles
  uint ;; circle-id
  {
    case-id: uint,
    circle-type: (string-ascii 30), ;; "mediation", "accountability", "healing", "decision-making"
    facilitator: principal,
    participants: (list 20 principal),
    scheduled-date: uint,
    location: (string-ascii 100),
    circle-guidelines: (string-utf8 800),
    preparation-completed: bool,
    attendance-required: (list 10 principal),
    attendance-actual: (list 10 principal),
    circle-notes: (optional (string-utf8 1500)),
    outcomes: (optional (string-utf8 1000)),
    follow-up-required: bool
  }
)

;; Accountability Agreements
(define-map accountability-agreements
  uint ;; agreement-id
  {
    case-id: uint,
    circle-id: (optional uint),
    responsible-party: principal,
    affected-parties: (list 10 principal),
    harm-acknowledgment: (string-utf8 600),
    repair-actions: (string-utf8 800),
    prevention-commitments: (string-utf8 600),
    timeline: (string-ascii 200),
    support-needed: (string-utf8 400),
    monitoring-plan: (string-utf8 400),
    agreement-date: uint,
    completion-deadline: uint,
    status: (string-ascii 30), ;; "active", "completed", "modified", "breached", "suspended"
    community-witness: (list 5 principal)
  }
)

;; Progress Tracking
(define-map agreement-progress
  uint ;; agreement-id
  {
    actions-completed: (list 20 (string-ascii 100)),
    actions-pending: (list 20 (string-ascii 100)),
    milestone-dates: (list 10 uint),
    progress-percentage: uint, ;; 0-100
    last-check-in: uint,
    next-check-in: uint,
    community-feedback: (optional (string-utf8 500)),
    challenges-noted: (optional (string-utf8 500)),
    support-provided: (optional (string-utf8 400)),
    modifications-made: uint ;; count of modifications
  }
)

;; Certified Facilitators
(define-map certified-facilitators
  principal
  {
    facilitator-id: uint,
    name: (string-ascii 80),
    specialization: (string-ascii 100), ;; areas of expertise
    certification-date: uint,
    certification-expiry: uint,
    cases-facilitated: uint,
    community-rating: uint, ;; 1-100 rating
    languages: (string-ascii 100),
    availability: (string-ascii 150),
    training-hours: uint,
    active: bool,
    background-verified: bool
  }
)

;; Community Supporters
(define-map community-supporters
  principal
  {
    supporter-id: uint,
    name: (string-ascii 80),
    support-types: (string-ascii 200), ;; "emotional", "practical", "advocacy", "mentorship"
    training-completed: (list 10 (string-ascii 50)),
    people-supported: uint,
    hours-contributed: uint,
    availability: (string-ascii 150),
    preferred-demographics: (string-ascii 100),
    languages: (string-ascii 100),
    active: bool,
    background-verified: bool
  }
)

;; Healing Resources
(define-map healing-resources
  uint ;; resource-id
  {
    resource-type: (string-ascii 40), ;; "counseling", "mediation", "legal-aid", "financial", "housing"
    resource-name: (string-ascii 100),
    description: (string-utf8 400),
    provider: principal,
    contact-info: (string-ascii 150),
    eligibility: (string-ascii 200),
    cost: (string-ascii 50), ;; "free", "sliding-scale", "insurance", "fee"
    availability: (string-ascii 100),
    languages-supported: (string-ascii 80),
    location-served: (string-ascii 100),
    active: bool
  }
)

;; Case Participants
(define-map case-participants
  { case-id: uint, participant: principal }
  {
    role: (string-ascii 30), ;; "affected-party", "responsible-party", "community-member", "supporter"
    consent-given: bool,
    preparation-completed: bool,
    support-person: (optional principal),
    accommodation-needs: (optional (string-ascii 200)),
    participation-level: (string-ascii 20), ;; "full", "partial", "observer", "statement-only"
    safety-concerns: (optional (string-utf8 300)),
    cultural-considerations: (optional (string-ascii 200))
  }
)

;; Community Input
(define-map community-input
  { case-id: uint, community-member: principal }
  {
    input-type: (string-ascii 30), ;; "witness-statement", "character-reference", "impact-statement", "suggestion"
    input-content: (string-utf8 800),
    submitted-date: uint,
    verified: bool,
    confidential: bool,
    weight: uint ;; 1-5 importance rating
  }
)

;; Restoration Outcomes
(define-map restoration-outcomes
  uint ;; case-id
  {
    harm-acknowledged: bool,
    apology-given: bool,
    repair-completed: bool,
    relationship-restored: bool,
    community-safety-improved: bool,
    prevention-measures-implemented: bool,
    participant-satisfaction: uint, ;; 1-100 average satisfaction
    community-satisfaction: uint, ;; 1-100 community rating
    lessons-learned: (string-utf8 600),
    recommendations: (string-utf8 600),
    long-term-monitoring: bool
  }
)

;; Authorization Maps
(define-map authorized-facilitators principal bool)
(define-map community-elders principal bool)
(define-map case-coordinators principal bool)

;; Private Functions

(define-private (is-contract-admin (user principal))
  (is-eq user (var-get contract-admin))
)

(define-private (is-authorized-facilitator (user principal))
  (or
    (is-contract-admin user)
    (default-to false (map-get? authorized-facilitators user))
    (match (map-get? certified-facilitators user)
      facilitator-info (and (get active facilitator-info) (get background-verified facilitator-info))
      false
    )
  )
)

(define-private (is-community-elder (user principal))
  (or
    (is-contract-admin user)
    (default-to false (map-get? community-elders user))
  )
)

(define-private (is-case-coordinator (user principal))
  (or
    (is-contract-admin user)
    (default-to false (map-get? case-coordinators user))
  )
)

(define-private (is-case-participant (case-id uint) (user principal))
  (is-some (map-get? case-participants { case-id: case-id, participant: user }))
)

(define-private (increment-case-id)
  (let ((current-id (var-get next-case-id)))
    (var-set next-case-id (+ current-id u1))
    current-id
  )
)

(define-private (increment-circle-id)
  (let ((current-id (var-get next-circle-id)))
    (var-set next-circle-id (+ current-id u1))
    current-id
  )
)

(define-private (increment-agreement-id)
  (let ((current-id (var-get next-agreement-id)))
    (var-set next-agreement-id (+ current-id u1))
    current-id
  )
)

;; Public Functions

;; File a Restorative Justice Case
(define-public (file-case
  (case-title (string-ascii 100))
  (description (string-utf8 1000))
  (case-type (string-ascii 40))
  (severity-level (string-ascii 20))
  (affected-parties (list 10 principal))
  (harm-caused (string-utf8 500))
  (desired-outcome (string-utf8 500))
  (public-process bool)
)
  (let
    (
      (case-id (increment-case-id))
    )
    (asserts! (> (len case-title) u0) ERR-INVALID-PARAMS)
    (asserts! (> (len description) u0) ERR-INVALID-PARAMS)
    (asserts! (> (len affected-parties) u0) ERR-INVALID-PARAMS)
    
    (map-set justice-cases case-id {
      case-title: case-title,
      description: description,
      case-type: case-type,
      severity-level: severity-level,
      filed-by: tx-sender,
      filed-date: stacks-block-height,
      status: "filed",
      affected-parties: affected-parties,
      harm-caused: harm-caused,
      desired-outcome: desired-outcome,
      facilitator: none,
      public-process: public-process,
      priority-level: (if (or (is-eq severity-level "serious") (is-eq severity-level "severe")) u4 u2)
    })
    
    ;; Register the filer as a participant
    (map-set case-participants { case-id: case-id, participant: tx-sender } {
      role: "affected-party",
      consent-given: true,
      preparation-completed: false,
      support-person: none,
      accommodation-needs: none,
      participation-level: "full",
      safety-concerns: none,
      cultural-considerations: none
    })
    
    (ok case-id)
  )
)

;; Assign Facilitator to Case
(define-public (assign-facilitator
  (case-id uint)
  (facilitator principal)
)
  (let
    (
      (case-data (unwrap! (map-get? justice-cases case-id) ERR-NOT-FOUND))
    )
    (asserts! (is-case-coordinator tx-sender) ERR-INSUFFICIENT-PERMISSIONS)
    (asserts! (is-authorized-facilitator facilitator) ERR-INVALID-PARAMS)
    
    (map-set justice-cases case-id
      (merge case-data {
        facilitator: (some facilitator),
        status: "mediation"
      })
    )
    
    (ok true)
  )
)

;; Schedule Healing Circle
(define-public (schedule-healing-circle
  (case-id uint)
  (circle-type (string-ascii 30))
  (participants (list 20 principal))
  (scheduled-date uint)
  (location (string-ascii 100))
  (circle-guidelines (string-utf8 800))
  (attendance-required (list 10 principal))
)
  (let
    (
      (circle-id (increment-circle-id))
      (case-data (unwrap! (map-get? justice-cases case-id) ERR-NOT-FOUND))
    )
    (asserts! (is-authorized-facilitator tx-sender) ERR-INSUFFICIENT-PERMISSIONS)
    (asserts! (> (len participants) u0) ERR-INVALID-PARAMS)
    (asserts! (> scheduled-date stacks-block-height) ERR-INVALID-PARAMS)
    
    (map-set healing-circles circle-id {
      case-id: case-id,
      circle-type: circle-type,
      facilitator: tx-sender,
      participants: participants,
      scheduled-date: scheduled-date,
      location: location,
      circle-guidelines: circle-guidelines,
      preparation-completed: false,
      attendance-required: attendance-required,
      attendance-actual: (list),
      circle-notes: none,
      outcomes: none,
      follow-up-required: true
    })
    
    ;; Update case status
    (map-set justice-cases case-id
      (merge case-data { status: "circle-process" })
    )
    
    (ok circle-id)
  )
)

;; Create Accountability Agreement
(define-public (create-accountability-agreement
  (case-id uint)
  (circle-id (optional uint))
  (responsible-party principal)
  (affected-parties (list 10 principal))
  (harm-acknowledgment (string-utf8 600))
  (repair-actions (string-utf8 800))
  (prevention-commitments (string-utf8 600))
  (timeline (string-ascii 200))
  (support-needed (string-utf8 400))
  (monitoring-plan (string-utf8 400))
  (completion-deadline uint)
  (community-witness (list 5 principal))
)
  (let
    (
      (agreement-id (increment-agreement-id))
      (case-data (unwrap! (map-get? justice-cases case-id) ERR-NOT-FOUND))
    )
    (asserts! (is-authorized-facilitator tx-sender) ERR-INSUFFICIENT-PERMISSIONS)
    (asserts! (> (len harm-acknowledgment) u0) ERR-INVALID-PARAMS)
    (asserts! (> (len repair-actions) u0) ERR-INVALID-PARAMS)
    (asserts! (> completion-deadline stacks-block-height) ERR-INVALID-PARAMS)
    
    (map-set accountability-agreements agreement-id {
      case-id: case-id,
      circle-id: circle-id,
      responsible-party: responsible-party,
      affected-parties: affected-parties,
      harm-acknowledgment: harm-acknowledgment,
      repair-actions: repair-actions,
      prevention-commitments: prevention-commitments,
      timeline: timeline,
      support-needed: support-needed,
      monitoring-plan: monitoring-plan,
      agreement-date: stacks-block-height,
      completion-deadline: completion-deadline,
      status: "active",
      community-witness: community-witness
    })
    
    ;; Initialize progress tracking
    (map-set agreement-progress agreement-id {
      actions-completed: (list),
      actions-pending: (list),
      milestone-dates: (list),
      progress-percentage: u0,
      last-check-in: stacks-block-height,
      next-check-in: (+ stacks-block-height u144), ;; roughly weekly check-ins
      community-feedback: none,
      challenges-noted: none,
      support-provided: none,
      modifications-made: u0
    })
    
    ;; Update case status
    (map-set justice-cases case-id
      (merge case-data { status: "agreement" })
    )
    
    (ok agreement-id)
  )
)

;; Update Agreement Progress
(define-public (update-agreement-progress
  (agreement-id uint)
  (actions-completed (list 20 (string-ascii 100)))
  (progress-percentage uint)
  (community-feedback (optional (string-utf8 500)))
  (challenges-noted (optional (string-utf8 500)))
  (support-provided (optional (string-utf8 400)))
)
  (let
    (
      (agreement-data (unwrap! (map-get? accountability-agreements agreement-id) ERR-NOT-FOUND))
      (progress-data (unwrap! (map-get? agreement-progress agreement-id) ERR-NOT-FOUND))
    )
    (asserts! (or
      (is-eq tx-sender (get responsible-party agreement-data))
      (is-authorized-facilitator tx-sender)
      (is-case-coordinator tx-sender)
    ) ERR-INSUFFICIENT-PERMISSIONS)
    (asserts! (<= progress-percentage u100) ERR-INVALID-PARAMS)
    
    (map-set agreement-progress agreement-id
      (merge progress-data {
        actions-completed: actions-completed,
        progress-percentage: progress-percentage,
        last-check-in: stacks-block-height,
        next-check-in: (+ stacks-block-height u144),
        community-feedback: community-feedback,
        challenges-noted: challenges-noted,
        support-provided: support-provided
      })
    )
    
    ;; Update agreement status if completed
    (if (is-eq progress-percentage u100)
      (map-set accountability-agreements agreement-id
        (merge agreement-data { status: "completed" })
      )
      true
    )
    
    (ok true)
  )
)

;; Register as Certified Facilitator
(define-public (register-facilitator
  (name (string-ascii 80))
  (specialization (string-ascii 100))
  (certification-expiry uint)
  (languages (string-ascii 100))
  (availability (string-ascii 150))
  (training-hours uint)
)
  (begin
    (asserts! (> (len name) u0) ERR-INVALID-PARAMS)
    (asserts! (> certification-expiry stacks-block-height) ERR-INVALID-PARAMS)
    (asserts! (is-none (map-get? certified-facilitators tx-sender)) ERR-ALREADY-EXISTS)
    
    (map-set certified-facilitators tx-sender {
      facilitator-id: (var-get next-case-id), ;; using case ID counter for simplicity
      name: name,
      specialization: specialization,
      certification-date: stacks-block-height,
      certification-expiry: certification-expiry,
      cases-facilitated: u0,
      community-rating: u50, ;; starting rating
      languages: languages,
      availability: availability,
      training-hours: training-hours,
      active: true,
      background-verified: false
    })
    
    (ok true)
  )
)

;; Register as Community Supporter
(define-public (register-community-supporter
  (name (string-ascii 80))
  (support-types (string-ascii 200))
  (availability (string-ascii 150))
  (preferred-demographics (string-ascii 100))
  (languages (string-ascii 100))
)
  (begin
    (asserts! (> (len name) u0) ERR-INVALID-PARAMS)
    (asserts! (is-none (map-get? community-supporters tx-sender)) ERR-ALREADY-EXISTS)
    
    (map-set community-supporters tx-sender {
      supporter-id: (var-get next-case-id), ;; using case ID counter for simplicity
      name: name,
      support-types: support-types,
      training-completed: (list),
      people-supported: u0,
      hours-contributed: u0,
      availability: availability,
      preferred-demographics: preferred-demographics,
      languages: languages,
      active: true,
      background-verified: false
    })
    
    (ok true)
  )
)

;; Submit Community Input
(define-public (submit-community-input
  (case-id uint)
  (input-type (string-ascii 30))
  (input-content (string-utf8 800))
  (confidential bool)
)
  (let
    (
      (case-data (unwrap! (map-get? justice-cases case-id) ERR-NOT-FOUND))
    )
    (asserts! (> (len input-content) u0) ERR-INVALID-PARAMS)
    (asserts! (get public-process case-data) ERR-INSUFFICIENT-PERMISSIONS) ;; only for public processes
    
    (map-set community-input { case-id: case-id, community-member: tx-sender } {
      input-type: input-type,
      input-content: input-content,
      submitted-date: stacks-block-height,
      verified: false,
      confidential: confidential,
      weight: u1 ;; default weight
    })
    
    (ok true)
  )
)

;; Complete Restorative Process
(define-public (complete-restoration-process
  (case-id uint)
  (harm-acknowledged bool)
  (apology-given bool)
  (repair-completed bool)
  (relationship-restored bool)
  (community-safety-improved bool)
  (prevention-measures-implemented bool)
  (participant-satisfaction uint)
  (community-satisfaction uint)
  (lessons-learned (string-utf8 600))
  (recommendations (string-utf8 600))
  (long-term-monitoring bool)
)
  (let
    (
      (case-data (unwrap! (map-get? justice-cases case-id) ERR-NOT-FOUND))
    )
    (asserts! (is-authorized-facilitator tx-sender) ERR-INSUFFICIENT-PERMISSIONS)
    (asserts! (<= participant-satisfaction u100) ERR-INVALID-PARAMS)
    (asserts! (<= community-satisfaction u100) ERR-INVALID-PARAMS)
    
    (map-set restoration-outcomes case-id {
      harm-acknowledged: harm-acknowledged,
      apology-given: apology-given,
      repair-completed: repair-completed,
      relationship-restored: relationship-restored,
      community-safety-improved: community-safety-improved,
      prevention-measures-implemented: prevention-measures-implemented,
      participant-satisfaction: participant-satisfaction,
      community-satisfaction: community-satisfaction,
      lessons-learned: lessons-learned,
      recommendations: recommendations,
      long-term-monitoring: long-term-monitoring
    })
    
    ;; Update case status to resolved
    (map-set justice-cases case-id
      (merge case-data { status: "resolved" })
    )
    
    (ok true)
  )
)

;; Authorize Facilitator (admin only)
(define-public (authorize-facilitator (facilitator principal))
  (begin
    (asserts! (is-contract-admin tx-sender) ERR-UNAUTHORIZED)
    (map-set authorized-facilitators facilitator true)
    (ok true)
  )
)

;; Authorize Community Elder (admin only)
(define-public (authorize-elder (elder principal))
  (begin
    (asserts! (is-contract-admin tx-sender) ERR-UNAUTHORIZED)
    (map-set community-elders elder true)
    (ok true)
  )
)

;; Authorize Case Coordinator (admin only)
(define-public (authorize-case-coordinator (coordinator principal))
  (begin
    (asserts! (is-contract-admin tx-sender) ERR-UNAUTHORIZED)
    (map-set case-coordinators coordinator true)
    (ok true)
  )
)

;; Read-Only Functions

;; Get Justice Case Info
(define-read-only (get-justice-case (case-id uint))
  (map-get? justice-cases case-id)
)

;; Get Healing Circle Info
(define-read-only (get-healing-circle (circle-id uint))
  (map-get? healing-circles circle-id)
)

;; Get Accountability Agreement Info
(define-read-only (get-accountability-agreement (agreement-id uint))
  (map-get? accountability-agreements agreement-id)
)

;; Get Agreement Progress Info
(define-read-only (get-agreement-progress (agreement-id uint))
  (map-get? agreement-progress agreement-id)
)

;; Get Certified Facilitator Info
(define-read-only (get-certified-facilitator (facilitator principal))
  (map-get? certified-facilitators facilitator)
)

;; Get Community Supporter Info
(define-read-only (get-community-supporter (supporter principal))
  (map-get? community-supporters supporter)
)

;; Get Healing Resource Info
(define-read-only (get-healing-resource (resource-id uint))
  (map-get? healing-resources resource-id)
)

;; Get Case Participant Info
(define-read-only (get-case-participant (case-id uint) (participant principal))
  (map-get? case-participants { case-id: case-id, participant: participant })
)

;; Get Community Input Info
(define-read-only (get-community-input (case-id uint) (community-member principal))
  (map-get? community-input { case-id: case-id, community-member: community-member })
)

;; Get Restoration Outcomes Info
(define-read-only (get-restoration-outcomes (case-id uint))
  (map-get? restoration-outcomes case-id)
)

;; Check Authorization Status
(define-read-only (is-authorized-facilitator-check (user principal))
  (is-authorized-facilitator user)
)

(define-read-only (is-community-elder-check (user principal))
  (is-community-elder user)
)

(define-read-only (is-case-coordinator-check (user principal))
  (is-case-coordinator user)
)

(define-read-only (is-case-participant-check (case-id uint) (user principal))
  (is-case-participant case-id user)
)

;; Get Contract Admin
(define-read-only (get-contract-admin)
  (var-get contract-admin)
)

;; Get Next IDs
(define-read-only (get-next-case-id)
  (var-get next-case-id)
)

(define-read-only (get-next-circle-id)
  (var-get next-circle-id)
)

(define-read-only (get-next-agreement-id)
  (var-get next-agreement-id)
)

