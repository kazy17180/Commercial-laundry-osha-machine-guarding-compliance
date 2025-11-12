;; Machine Guarding Inspector
;; Smart contract for OSHA compliance management in commercial laundry facilities
;; Tracks equipment guards, inspections, training, hazards, and ensures workplace safety

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-unauthorized (err u101))
(define-constant err-not-found (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-equipment-inactive (err u105))
(define-constant err-training-expired (err u106))
(define-constant err-hazard-open (err u107))

;; Access level constants
(define-constant access-none u0)
(define-constant access-worker u1)
(define-constant access-supervisor u2)
(define-constant access-safety-manager u3)
(define-constant access-admin u4)

;; Inspection result constants
(define-constant status-compliant u1)
(define-constant status-non-compliant u2)
(define-constant status-needs-repair u3)

;; Hazard severity constants
(define-constant severity-low u1)
(define-constant severity-medium u2)
(define-constant severity-high u3)
(define-constant severity-critical u4)

;; Hazard status constants
(define-constant hazard-open u1)
(define-constant hazard-in-progress u2)
(define-constant hazard-resolved u3)

;; Data Variables
(define-data-var equipment-nonce uint u0)
(define-data-var inspection-nonce uint u0)
(define-data-var training-nonce uint u0)
(define-data-var hazard-nonce uint u0)

;; Data Maps

;; Equipment registry
(define-map equipment
    { equipment-id: uint }
    {
        machine-type: (string-ascii 100),
        location: (string-ascii 100),
        guard-required: bool,
        active: bool,
        registered-by: principal,
        registered-at: uint
    }
)

;; Inspection records
(define-map inspections
    { inspection-id: uint }
    {
        equipment-id: uint,
        inspector: principal,
        compliance-status: uint,
        findings: (string-ascii 300),
        timestamp: uint
    }
)

;; Training certifications
(define-map training-records
    { training-id: uint }
    {
        worker: principal,
        course-type: (string-ascii 100),
        completed-at: uint,
        expires-at: uint,
        certified-by: principal
    }
)

;; Hazard tracking
(define-map hazards
    { hazard-id: uint }
    {
        equipment-id: uint,
        severity: uint,
        description: (string-ascii 500),
        status: uint,
        reported-by: principal,
        reported-at: uint,
        resolved-by: (optional principal),
        resolved-at: (optional uint)
    }
)

;; Access control
(define-map user-access
    { user: principal }
    { access-level: uint }
)

;; Equipment inspection count
(define-map equipment-inspection-count
    { equipment-id: uint }
    { count: uint }
)

;; Worker training count
(define-map worker-training-count
    { worker: principal }
    { count: uint }
)

;; Private Functions

(define-private (is-authorized (required-level uint))
    (let ((user-level (default-to access-none (get access-level (map-get? user-access { user: tx-sender })))))
        (>= user-level required-level)
    )
)

(define-private (increment-equipment-inspection (equipment-id uint))
    (let ((current-count (default-to u0 (get count (map-get? equipment-inspection-count { equipment-id: equipment-id })))))
        (map-set equipment-inspection-count
            { equipment-id: equipment-id }
            { count: (+ current-count u1) }
        )
    )
)

(define-private (increment-worker-training (worker principal))
    (let ((current-count (default-to u0 (get count (map-get? worker-training-count { worker: worker })))))
        (map-set worker-training-count
            { worker: worker }
            { count: (+ current-count u1) }
        )
    )
)

;; Public Functions

;; Initialize contract owner with admin access
(define-public (initialize)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set user-access
            { user: contract-owner }
            { access-level: access-admin }
        ))
    )
)

;; Grant access to user
(define-public (grant-access (user principal) (level uint))
    (begin
        (asserts! (is-authorized access-admin) err-unauthorized)
        (asserts! (<= level access-admin) err-invalid-input)
        (ok (map-set user-access
            { user: user }
            { access-level: level }
        ))
    )
)

;; Revoke access from user
(define-public (revoke-access (user principal))
    (begin
        (asserts! (is-authorized access-admin) err-unauthorized)
        (ok (map-set user-access
            { user: user }
            { access-level: access-none }
        ))
    )
)

;; Register new equipment
(define-public (register-equipment (machine-type (string-ascii 100)) (location (string-ascii 100)) (guard-required bool))
    (let ((new-equipment-id (+ (var-get equipment-nonce) u1)))
        (asserts! (is-authorized access-supervisor) err-unauthorized)
        (var-set equipment-nonce new-equipment-id)
        (ok (map-set equipment
            { equipment-id: new-equipment-id }
            {
                machine-type: machine-type,
                location: location,
                guard-required: guard-required,
                active: true,
                registered-by: tx-sender,
                registered-at: block-height
            }
        ))
    )
)

;; Deactivate equipment
(define-public (deactivate-equipment (equipment-id uint))
    (let ((equipment-data (unwrap! (map-get? equipment { equipment-id: equipment-id }) err-not-found)))
        (asserts! (is-authorized access-supervisor) err-unauthorized)
        (ok (map-set equipment
            { equipment-id: equipment-id }
            (merge equipment-data { active: false })
        ))
    )
)

;; Record inspection
(define-public (record-inspection 
    (equipment-id uint) 
    (compliance-status uint) 
    (findings (string-ascii 300)))
    (let (
        (new-inspection-id (+ (var-get inspection-nonce) u1))
        (equipment-data (unwrap! (map-get? equipment { equipment-id: equipment-id }) err-not-found))
    )
        (asserts! (is-authorized access-supervisor) err-unauthorized)
        (asserts! (get active equipment-data) err-equipment-inactive)
        (asserts! (or (is-eq compliance-status status-compliant) (is-eq compliance-status status-non-compliant) (is-eq compliance-status status-needs-repair)) err-invalid-input)
        
        (var-set inspection-nonce new-inspection-id)
        (map-set inspections
            { inspection-id: new-inspection-id }
            {
                equipment-id: equipment-id,
                inspector: tx-sender,
                compliance-status: compliance-status,
                findings: findings,
                timestamp: block-height
            }
        )
        (increment-equipment-inspection equipment-id)
        (ok new-inspection-id)
    )
)

;; Certify worker training
(define-public (certify-training 
    (worker principal) 
    (course-type (string-ascii 100))
    (expiration-blocks uint))
    (let ((new-training-id (+ (var-get training-nonce) u1)))
        (asserts! (is-authorized access-safety-manager) err-unauthorized)
        (asserts! (> expiration-blocks u0) err-invalid-input)
        
        (var-set training-nonce new-training-id)
        (map-set training-records
            { training-id: new-training-id }
            {
                worker: worker,
                course-type: course-type,
                completed-at: block-height,
                expires-at: (+ block-height expiration-blocks),
                certified-by: tx-sender
            }
        )
        (increment-worker-training worker)
        (ok new-training-id)
    )
)

;; Flag hazard
(define-public (flag-hazard 
    (equipment-id uint) 
    (severity uint) 
    (description (string-ascii 500)))
    (let (
        (new-hazard-id (+ (var-get hazard-nonce) u1))
        (equipment-data (unwrap! (map-get? equipment { equipment-id: equipment-id }) err-not-found))
    )
        (asserts! (is-authorized access-worker) err-unauthorized)
        (asserts! (or (is-eq severity severity-low) (is-eq severity severity-medium) (is-eq severity severity-high) (is-eq severity severity-critical)) err-invalid-input)
        
        (var-set hazard-nonce new-hazard-id)
        (ok (map-set hazards
            { hazard-id: new-hazard-id }
            {
                equipment-id: equipment-id,
                severity: severity,
                description: description,
                status: hazard-open,
                reported-by: tx-sender,
                reported-at: block-height,
                resolved-by: none,
                resolved-at: none
            }
        ))
    )
)

;; Remediate hazard
(define-public (remediate-hazard (hazard-id uint) (new-status uint))
    (let ((hazard-data (unwrap! (map-get? hazards { hazard-id: hazard-id }) err-not-found)))
        (asserts! (is-authorized access-supervisor) err-unauthorized)
        (asserts! (or (is-eq new-status hazard-in-progress) (is-eq new-status hazard-resolved)) err-invalid-input)
        
        (ok (map-set hazards
            { hazard-id: hazard-id }
            (merge hazard-data {
                status: new-status,
                resolved-by: (if (is-eq new-status hazard-resolved) (some tx-sender) (get resolved-by hazard-data)),
                resolved-at: (if (is-eq new-status hazard-resolved) (some block-height) (get resolved-at hazard-data))
            })
        ))
    )
)

;; Read-Only Functions

;; Get equipment info
(define-read-only (get-equipment-info (equipment-id uint))
    (ok (map-get? equipment { equipment-id: equipment-id }))
)

;; Get inspection details
(define-read-only (get-inspection (inspection-id uint))
    (ok (map-get? inspections { inspection-id: inspection-id }))
)

;; Get training record
(define-read-only (get-training-record (training-id uint))
    (ok (map-get? training-records { training-id: training-id }))
)

;; Get hazard details
(define-read-only (get-hazard (hazard-id uint))
    (ok (map-get? hazards { hazard-id: hazard-id }))
)

;; Get user access level
(define-read-only (get-access-level (user principal))
    (ok (default-to access-none (get access-level (map-get? user-access { user: user }))))
)

;; Get equipment inspection count
(define-read-only (get-equipment-inspection-count (equipment-id uint))
    (ok (default-to u0 (get count (map-get? equipment-inspection-count { equipment-id: equipment-id }))))
)

;; Get worker training count
(define-read-only (get-worker-training-count (worker principal))
    (ok (default-to u0 (get count (map-get? worker-training-count { worker: worker }))))
)

;; Get current nonces
(define-read-only (get-equipment-nonce)
    (ok (var-get equipment-nonce))
)

(define-read-only (get-inspection-nonce)
    (ok (var-get inspection-nonce))
)

(define-read-only (get-training-nonce)
    (ok (var-get training-nonce))
)

(define-read-only (get-hazard-nonce)
    (ok (var-get hazard-nonce))
)

;; Check if equipment is active
(define-read-only (is-equipment-active (equipment-id uint))
    (ok (default-to false (get active (map-get? equipment { equipment-id: equipment-id }))))
)

;; Check if user has minimum access level
(define-read-only (has-access (user principal) (required-level uint))
    (let ((user-level (default-to access-none (get access-level (map-get? user-access { user: user })))))
        (ok (>= user-level required-level))
    )
)

;; Check if training is valid
(define-read-only (is-training-valid (training-id uint))
    (match (map-get? training-records { training-id: training-id })
        training-data (ok (>= (get expires-at training-data) block-height))
        (ok false)
    )
)

