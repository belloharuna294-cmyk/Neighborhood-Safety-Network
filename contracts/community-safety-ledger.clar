;; Community Safety Ledger
;; Neighborhood safety initiatives and incident tracking system

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-EXISTS (err u102))
(define-constant ERR-INVALID-PARAMS (err u103))
(define-constant ERR-INSUFFICIENT-PERMISSIONS (err u104))
(define-constant ERR-INACTIVE-INITIATIVE (err u105))
(define-constant ERR-INVALID-STATUS (err u106))

;; Data Variables
(define-data-var next-incident-id uint u1)
(define-data-var next-initiative-id uint u1)
(define-data-var next-volunteer-id uint u1)
(define-data-var contract-admin principal CONTRACT-OWNER)

;; Data Maps

;; Safety Incidents
(define-map safety-incidents
  uint ;; incident-id
  {
    reporter: principal,
    location: (string-ascii 200),
    incident-type: (string-ascii 50), ;; "safety-concern", "emergency", "suspicious-activity", "property-damage"
    description: (string-utf8 1000),
    severity: (string-ascii 20), ;; "low", "medium", "high", "critical"
    timestamp: uint,
    status: (string-ascii 30), ;; "reported", "investigating", "resolved", "escalated"
    responders: (list 5 principal),
    resolution-notes: (optional (string-utf8 500)),
    follow-up-required: bool,
    anonymous: bool
  }
)

;; Community Safety Initiatives
(define-map safety-initiatives
  uint ;; initiative-id
  {
    coordinator: principal,
    title: (string-ascii 100),
    description: (string-utf8 500),
    initiative-type: (string-ascii 40), ;; "patrol", "safety-audit", "training", "outreach", "prevention"
    target-area: (string-ascii 150),
    start-date: uint,
    end-date: (optional uint),
    status: (string-ascii 20), ;; "planning", "active", "paused", "completed", "cancelled"
    volunteer-count: uint,
    resource-requirements: (string-ascii 300),
    impact-metrics: (string-ascii 200),
    budget-allocated: uint,
    budget-spent: uint
  }
)

;; Safety Volunteers
(define-map safety-volunteers
  principal
  {
    volunteer-id: uint,
    name: (string-ascii 80),
    skills: (string-ascii 200),
    certifications: (string-ascii 150),
    availability: (string-ascii 100),
    hours-contributed: uint,
    initiatives-participated: uint,
    background-verified: bool,
    training-completed: (list 10 (string-ascii 50)),
    emergency-contact: (string-ascii 100),
    status: (string-ascii 20) ;; "active", "inactive", "suspended"
  }
)

;; Initiative Volunteers (many-to-many relationship)
(define-map initiative-volunteers
  { initiative-id: uint, volunteer: principal }
  {
    joined-date: uint,
    role: (string-ascii 30), ;; "coordinator", "patrol-member", "trainer", "outreach"
    hours-committed: uint,
    hours-completed: uint,
    performance-notes: (optional (string-utf8 300))
  }
)

;; Safety Resources
(define-map safety-resources
  uint ;; resource-id (using initiative-id as key)
  {
    resource-type: (string-ascii 30), ;; "equipment", "funding", "training", "space"
    resource-name: (string-ascii 80),
    quantity-available: uint,
    quantity-allocated: uint,
    managed-by: principal,
    location: (string-ascii 100),
    maintenance-schedule: (optional (string-ascii 100)),
    cost-per-unit: uint
  }
)

;; Neighborhood Safety Coordinators
(define-map safety-coordinators
  principal
  {
    coordinator-id: uint,
    name: (string-ascii 80),
    neighborhoods: (list 10 (string-ascii 50)),
    phone-contact: (string-ascii 20),
    email-contact: (string-ascii 50),
    appointment-date: uint,
    term-end-date: (optional uint),
    active: bool,
    initiatives-led: uint,
    community-rating: uint ;; 1-100 rating
  }
)

;; Incident Response Teams
(define-map response-teams
  uint ;; team-id
  {
    team-name: (string-ascii 50),
    team-leader: principal,
    members: (list 10 principal),
    specialization: (string-ascii 40), ;; "patrol", "mediation", "emergency", "youth"
    coverage-area: (string-ascii 100),
    response-time-avg: uint, ;; average response time in minutes
    incidents-handled: uint,
    active: bool,
    emergency-contact: (string-ascii 100)
  }
)

;; Safety Metrics
(define-map neighborhood-metrics
  (string-ascii 50) ;; neighborhood-name
  {
    total-incidents: uint,
    resolved-incidents: uint,
    active-initiatives: uint,
    volunteer-count: uint,
    response-time-avg: uint,
    community-satisfaction: uint, ;; 1-100 rating
    last-updated: uint,
    safety-score: uint ;; calculated safety score 1-100
  }
)

;; Authorized Reporters (for anonymous reporting)
(define-map authorized-reporters principal bool)
(define-map incident-responders principal bool)
(define-map community-moderators principal bool)

;; Private Functions

(define-private (is-contract-admin (user principal))
  (is-eq user (var-get contract-admin))
)

(define-private (is-authorized-reporter (user principal))
  (or
    (is-contract-admin user)
    (default-to false (map-get? authorized-reporters user))
  )
)

(define-private (is-incident-responder (user principal))
  (or
    (is-contract-admin user)
    (default-to false (map-get? incident-responders user))
  )
)

(define-private (is-safety-coordinator (user principal))
  (match (map-get? safety-coordinators user)
    coordinator-info (get active coordinator-info)
    false
  )
)

(define-private (is-community-moderator (user principal))
  (or
    (is-contract-admin user)
    (default-to false (map-get? community-moderators user))
  )
)

(define-private (increment-incident-id)
  (let ((current-id (var-get next-incident-id)))
    (var-set next-incident-id (+ current-id u1))
    current-id
  )
)

(define-private (increment-initiative-id)
  (let ((current-id (var-get next-initiative-id)))
    (var-set next-initiative-id (+ current-id u1))
    current-id
  )
)

(define-private (increment-volunteer-id)
  (let ((current-id (var-get next-volunteer-id)))
    (var-set next-volunteer-id (+ current-id u1))
    current-id
  )
)

;; Public Functions

;; Report Safety Incident
(define-public (report-incident
  (location (string-ascii 200))
  (incident-type (string-ascii 50))
  (description (string-utf8 1000))
  (severity (string-ascii 20))
  (anonymous bool)
)
  (let
    (
      (incident-id (increment-incident-id))
    )
    (asserts! (> (len location) u0) ERR-INVALID-PARAMS)
    (asserts! (> (len description) u0) ERR-INVALID-PARAMS)
    
    (map-set safety-incidents incident-id {
      reporter: tx-sender,
      location: location,
      incident-type: incident-type,
      description: description,
      severity: severity,
      timestamp: stacks-block-height,
      status: "reported",
      responders: (list),
      resolution-notes: none,
      follow-up-required: (if (or (is-eq severity "high") (is-eq severity "critical")) true false),
      anonymous: anonymous
    })
    
    (ok incident-id)
  )
)

;; Create Safety Initiative
(define-public (create-initiative
  (title (string-ascii 100))
  (description (string-utf8 500))
  (initiative-type (string-ascii 40))
  (target-area (string-ascii 150))
  (end-date (optional uint))
  (resource-requirements (string-ascii 300))
  (budget-allocated uint)
)
  (let
    (
      (initiative-id (increment-initiative-id))
    )
    (asserts! (> (len title) u0) ERR-INVALID-PARAMS)
    (asserts! (> (len description) u0) ERR-INVALID-PARAMS)
    (asserts! (or
      (is-safety-coordinator tx-sender)
      (is-contract-admin tx-sender)
    ) ERR-INSUFFICIENT-PERMISSIONS)
    
    (map-set safety-initiatives initiative-id {
      coordinator: tx-sender,
      title: title,
      description: description,
      initiative-type: initiative-type,
      target-area: target-area,
      start-date: stacks-block-height,
      end-date: end-date,
      status: "planning",
      volunteer-count: u0,
      resource-requirements: resource-requirements,
      impact-metrics: "",
      budget-allocated: budget-allocated,
      budget-spent: u0
    })
    
    (ok initiative-id)
  )
)

;; Register as Safety Volunteer
(define-public (register-volunteer
  (name (string-ascii 80))
  (skills (string-ascii 200))
  (certifications (string-ascii 150))
  (availability (string-ascii 100))
  (emergency-contact (string-ascii 100))
)
  (let
    (
      (volunteer-id (increment-volunteer-id))
    )
    (asserts! (> (len name) u0) ERR-INVALID-PARAMS)
    (asserts! (is-none (map-get? safety-volunteers tx-sender)) ERR-ALREADY-EXISTS)
    
    (map-set safety-volunteers tx-sender {
      volunteer-id: volunteer-id,
      name: name,
      skills: skills,
      certifications: certifications,
      availability: availability,
      hours-contributed: u0,
      initiatives-participated: u0,
      background-verified: false,
      training-completed: (list),
      emergency-contact: emergency-contact,
      status: "active"
    })
    
    (ok volunteer-id)
  )
)

;; Join Initiative as Volunteer
(define-public (join-initiative
  (initiative-id uint)
  (role (string-ascii 30))
  (hours-committed uint)
)
  (let
    (
      (initiative-data (unwrap! (map-get? safety-initiatives initiative-id) ERR-NOT-FOUND))
      (volunteer-data (unwrap! (map-get? safety-volunteers tx-sender) ERR-NOT-FOUND))
    )
    (asserts! (is-eq (get status initiative-data) "active") ERR-INACTIVE-INITIATIVE)
    (asserts! (is-none (map-get? initiative-volunteers { initiative-id: initiative-id, volunteer: tx-sender })) ERR-ALREADY-EXISTS)
    
    ;; Add volunteer to initiative
    (map-set initiative-volunteers { initiative-id: initiative-id, volunteer: tx-sender } {
      joined-date: stacks-block-height,
      role: role,
      hours-committed: hours-committed,
      hours-completed: u0,
      performance-notes: none
    })
    
    ;; Update initiative volunteer count
    (map-set safety-initiatives initiative-id
      (merge initiative-data {
        volunteer-count: (+ (get volunteer-count initiative-data) u1)
      })
    )
    
    ;; Update volunteer participation count
    (map-set safety-volunteers tx-sender
      (merge volunteer-data {
        initiatives-participated: (+ (get initiatives-participated volunteer-data) u1)
      })
    )
    
    (ok true)
  )
)

;; Update Incident Status
(define-public (update-incident-status
  (incident-id uint)
  (new-status (string-ascii 30))
  (resolution-notes (optional (string-utf8 500)))
)
  (let
    (
      (incident-data (unwrap! (map-get? safety-incidents incident-id) ERR-NOT-FOUND))
    )
    (asserts! (is-incident-responder tx-sender) ERR-INSUFFICIENT-PERMISSIONS)
    
    (map-set safety-incidents incident-id
      (merge incident-data {
        status: new-status,
        resolution-notes: resolution-notes,
        responders: (unwrap-panic (as-max-len? (append (get responders incident-data) tx-sender) u5))
      })
    )
    
    (ok true)
  )
)

;; Update Initiative Status
(define-public (update-initiative-status
  (initiative-id uint)
  (new-status (string-ascii 20))
  (impact-metrics (string-ascii 200))
  (budget-spent uint)
)
  (let
    (
      (initiative-data (unwrap! (map-get? safety-initiatives initiative-id) ERR-NOT-FOUND))
    )
    (asserts! (or
      (is-eq tx-sender (get coordinator initiative-data))
      (is-contract-admin tx-sender)
    ) ERR-INSUFFICIENT-PERMISSIONS)
    
    (map-set safety-initiatives initiative-id
      (merge initiative-data {
        status: new-status,
        impact-metrics: impact-metrics,
        budget-spent: budget-spent
      })
    )
    
    (ok true)
  )
)

;; Record Volunteer Hours
(define-public (record-volunteer-hours
  (initiative-id uint)
  (volunteer principal)
  (hours-worked uint)
)
  (let
    (
      (initiative-volunteer-data (unwrap! (map-get? initiative-volunteers { initiative-id: initiative-id, volunteer: volunteer }) ERR-NOT-FOUND))
      (volunteer-data (unwrap! (map-get? safety-volunteers volunteer) ERR-NOT-FOUND))
      (initiative-data (unwrap! (map-get? safety-initiatives initiative-id) ERR-NOT-FOUND))
    )
    (asserts! (or
      (is-eq tx-sender (get coordinator initiative-data))
      (is-eq tx-sender volunteer)
      (is-contract-admin tx-sender)
    ) ERR-INSUFFICIENT-PERMISSIONS)
    
    ;; Update initiative volunteer hours
    (map-set initiative-volunteers { initiative-id: initiative-id, volunteer: volunteer }
      (merge initiative-volunteer-data {
        hours-completed: (+ (get hours-completed initiative-volunteer-data) hours-worked)
      })
    )
    
    ;; Update total volunteer hours
    (map-set safety-volunteers volunteer
      (merge volunteer-data {
        hours-contributed: (+ (get hours-contributed volunteer-data) hours-worked)
      })
    )
    
    (ok true)
  )
)

;; Authorize Reporter (admin only)
(define-public (authorize-reporter (reporter principal))
  (begin
    (asserts! (is-contract-admin tx-sender) ERR-UNAUTHORIZED)
    (map-set authorized-reporters reporter true)
    (ok true)
  )
)

;; Authorize Incident Responder (admin only)
(define-public (authorize-responder (responder principal))
  (begin
    (asserts! (is-contract-admin tx-sender) ERR-UNAUTHORIZED)
    (map-set incident-responders responder true)
    (ok true)
  )
)

;; Authorize Community Moderator (admin only)
(define-public (authorize-moderator (moderator principal))
  (begin
    (asserts! (is-contract-admin tx-sender) ERR-UNAUTHORIZED)
    (map-set community-moderators moderator true)
    (ok true)
  )
)

;; Read-Only Functions

;; Get Incident Info
(define-read-only (get-incident (incident-id uint))
  (map-get? safety-incidents incident-id)
)

;; Get Initiative Info
(define-read-only (get-initiative (initiative-id uint))
  (map-get? safety-initiatives initiative-id)
)

;; Get Volunteer Info
(define-read-only (get-volunteer (volunteer principal))
  (map-get? safety-volunteers volunteer)
)

;; Get Initiative Volunteer Info
(define-read-only (get-initiative-volunteer (initiative-id uint) (volunteer principal))
  (map-get? initiative-volunteers { initiative-id: initiative-id, volunteer: volunteer })
)

;; Get Safety Coordinator Info
(define-read-only (get-safety-coordinator (coordinator principal))
  (map-get? safety-coordinators coordinator)
)

;; Get Response Team Info
(define-read-only (get-response-team (team-id uint))
  (map-get? response-teams team-id)
)

;; Get Neighborhood Metrics
(define-read-only (get-neighborhood-metrics (neighborhood (string-ascii 50)))
  (map-get? neighborhood-metrics neighborhood)
)

;; Get Safety Resource Info
(define-read-only (get-safety-resource (resource-id uint))
  (map-get? safety-resources resource-id)
)

;; Check Authorization Status
(define-read-only (is-authorized-reporter-check (user principal))
  (is-authorized-reporter user)
)

(define-read-only (is-incident-responder-check (user principal))
  (is-incident-responder user)
)

(define-read-only (is-safety-coordinator-check (user principal))
  (is-safety-coordinator user)
)

(define-read-only (is-community-moderator-check (user principal))
  (is-community-moderator user)
)

;; Get Contract Admin
(define-read-only (get-contract-admin)
  (var-get contract-admin)
)

;; Get Next IDs
(define-read-only (get-next-incident-id)
  (var-get next-incident-id)
)

(define-read-only (get-next-initiative-id)
  (var-get next-initiative-id)
)

(define-read-only (get-next-volunteer-id)
  (var-get next-volunteer-id)
)

