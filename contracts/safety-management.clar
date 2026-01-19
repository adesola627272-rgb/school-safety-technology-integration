(define-map system-designs
  { design-id: uint }
  {
    school-principal: principal,
    design-name: (string-ascii 100),
    design-type: (string-ascii 50),
    completion-status: (string-ascii 20),
    created-date: uint,
    last-modified: uint
  }
)

(define-map equipment-inventory
  { equipment-id: uint }
  {
    design-id: uint,
    equipment-type: (string-ascii 50),
    quantity: uint,
    installation-status: (string-ascii 20),
    location: (string-ascii 100),
    last-maintenance: uint
  }
)

(define-map training-sessions
  { session-id: uint }
  {
    design-id: uint,
    trainer-principal: principal,
    training-type: (string-ascii 50),
    scheduled-date: uint,
    completed-date: uint,
    attendees: uint,
    status: (string-ascii 20)
  }
)

(define-map maintenance-schedules
  { schedule-id: uint }
  {
    equipment-id: uint,
    maintenance-type: (string-ascii 50),
    frequency-days: uint,
    last-performed: uint,
    next-scheduled: uint,
    responsible-party: principal
  }
)

(define-map incident-logs
  { incident-id: uint }
  {
    school-principal: principal,
    incident-date: uint,
    incident-type: (string-ascii 50),
    severity-level: (string-ascii 10),
    description: (string-ascii 200),
    response-taken: (string-ascii 100)
  }
)

(define-map school-safety-status
  { school-principal: principal }
  {
    total-designs: uint,
    systems-installed: uint,
    training-completed: uint,
    incident-count: uint,
    overall-safety-rating: uint
  }
)

(define-constant DESIGN-TYPE-ACCESS-CONTROL "access-control")
(define-constant DESIGN-TYPE-SURVEILLANCE "surveillance")
(define-constant DESIGN-TYPE-EMERGENCY-ALERT "emergency-alert")
(define-constant DESIGN-TYPE-INTEGRATED "integrated")
(define-constant STATUS-PLANNING "planning")
(define-constant STATUS-IN-PROGRESS "in-progress")
(define-constant STATUS-COMPLETED "completed")
(define-constant SEVERITY-LOW "low")
(define-constant SEVERITY-MEDIUM "medium")
(define-constant SEVERITY-HIGH "high")

(define-public (create-system-design
  (design-id uint)
  (school-principal principal)
  (design-name (string-ascii 100))
  (design-type (string-ascii 50))
)
  (begin
    (map-set system-designs
      { design-id: design-id }
      {
        school-principal: school-principal,
        design-name: design-name,
        design-type: design-type,
        completion-status: STATUS-PLANNING,
        created-date: u0,
        last-modified: u0
      }
    )
    (ok true)
  )
)

(define-public (add-equipment
  (equipment-id uint)
  (design-id uint)
  (equipment-type (string-ascii 50))
  (quantity uint)
  (location (string-ascii 100))
)
  (begin
    (map-set equipment-inventory
      { equipment-id: equipment-id }
      {
        design-id: design-id,
        equipment-type: equipment-type,
        quantity: quantity,
        installation-status: STATUS-PLANNING,
        location: location,
        last-maintenance: u0
      }
    )
    (ok true)
  )
)

(define-public (update-installation-status
  (equipment-id uint)
  (new-status (string-ascii 20))
)
  (let ((current-equipment (map-get? equipment-inventory { equipment-id: equipment-id })))
    (match current-equipment
      equipment (begin
        (map-set equipment-inventory
          { equipment-id: equipment-id }
          (merge equipment {
            installation-status: new-status
          })
        )
        (ok true)
      )
      (err u404)
    )
  )
)

(define-public (schedule-training
  (session-id uint)
  (design-id uint)
  (trainer-principal principal)
  (training-type (string-ascii 50))
  (scheduled-date uint)
  (attendees uint)
)
  (begin
    (map-set training-sessions
      { session-id: session-id }
      {
        design-id: design-id,
        trainer-principal: trainer-principal,
        training-type: training-type,
        scheduled-date: scheduled-date,
        completed-date: u0,
        attendees: attendees,
        status: STATUS-PLANNING
      }
    )
    (ok true)
  )
)

(define-public (complete-training (session-id uint))
  (let ((current-session (map-get? training-sessions { session-id: session-id })))
    (match current-session
      session (begin
        (map-set training-sessions
          { session-id: session-id }
          (merge session {
            status: STATUS-COMPLETED,
            completed-date: u0
          })
        )
        (ok true)
      )
      (err u404)
    )
  )
)

(define-public (schedule-maintenance
  (schedule-id uint)
  (equipment-id uint)
  (maintenance-type (string-ascii 50))
  (frequency-days uint)
  (responsible-party principal)
)
  (begin
    (map-set maintenance-schedules
      { schedule-id: schedule-id }
      {
        equipment-id: equipment-id,
        maintenance-type: maintenance-type,
        frequency-days: frequency-days,
        last-performed: u0,
        next-scheduled: u0,
        responsible-party: responsible-party
      }
    )
    (ok true)
  )
)

(define-public (log-incident
  (incident-id uint)
  (school-principal principal)
  (incident-type (string-ascii 50))
  (severity-level (string-ascii 10))
  (description (string-ascii 200))
  (response-taken (string-ascii 100))
)
  (begin
    (map-set incident-logs
      { incident-id: incident-id }
      {
        school-principal: school-principal,
        incident-date: u0,
        incident-type: incident-type,
        severity-level: severity-level,
        description: description,
        response-taken: response-taken
      }
    )
    (ok true)
  )
)

(define-public (update-school-safety-status
  (school-principal principal)
  (total-designs uint)
  (systems-installed uint)
  (training-completed uint)
  (incident-count uint)
  (safety-rating uint)
)
  (begin
    (map-set school-safety-status
      { school-principal: school-principal }
      {
        total-designs: total-designs,
        systems-installed: systems-installed,
        training-completed: training-completed,
        incident-count: incident-count,
        overall-safety-rating: safety-rating
      }
    )
    (ok true)
  )
)

(define-read-only (get-system-design (design-id uint))
  (map-get? system-designs { design-id: design-id })
)

(define-read-only (get-equipment (equipment-id uint))
  (map-get? equipment-inventory { equipment-id: equipment-id })
)

(define-read-only (get-training-session (session-id uint))
  (map-get? training-sessions { session-id: session-id })
)

(define-read-only (get-maintenance-schedule (schedule-id uint))
  (map-get? maintenance-schedules { schedule-id: schedule-id })
)

(define-read-only (get-incident-log (incident-id uint))
  (map-get? incident-logs { incident-id: incident-id })
)

(define-read-only (get-school-safety-status (school-principal principal))
  (map-get? school-safety-status { school-principal: school-principal })
)

