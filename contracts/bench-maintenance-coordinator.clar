;; title: bench-maintenance-coordinator
;; version: 1.0.0
;; summary: Smart contract for managing transit bus stop bench maintenance and repairs
;; description: Coordinates bench inspections, repair requests, maintenance tracking, and vendor management

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_BENCH_NOT_FOUND (err u101))
(define-constant ERR_INVALID_CONDITION_SCORE (err u102))
(define-constant ERR_REPAIR_NOT_FOUND (err u103))
(define-constant ERR_INVALID_PRIORITY (err u104))
(define-constant ERR_ALREADY_COMPLETED (err u105))
(define-constant ERR_VENDOR_NOT_FOUND (err u106))
(define-constant ERR_INSPECTION_NOT_FOUND (err u107))
(define-constant ERR_INVALID_STATUS (err u108))

;; Bench status constants
(define-constant STATUS_OPERATIONAL u1)
(define-constant STATUS_NEEDS_INSPECTION u2)
(define-constant STATUS_NEEDS_REPAIR u3)
(define-constant STATUS_UNDER_MAINTENANCE u4)
(define-constant STATUS_OUT_OF_SERVICE u5)

;; Priority levels
(define-constant PRIORITY_LOW u1)
(define-constant PRIORITY_MEDIUM u2)
(define-constant PRIORITY_HIGH u3)
(define-constant PRIORITY_URGENT u4)

;; Data Variables
(define-data-var bench-id-nonce uint u0)
(define-data-var inspection-id-nonce uint u0)
(define-data-var repair-id-nonce uint u0)
(define-data-var vendor-id-nonce uint u0)
(define-data-var total-maintenance-cost uint u0)

;; Data Maps

;; Bench registry
(define-map benches
  { bench-id: uint }
  {
    identifier: (string-ascii 50),
    location: (string-ascii 100),
    install-date: uint,
    capacity: uint,
    description: (string-ascii 200),
    status: uint,
    condition-score: uint,
    last-inspection: uint,
    total-repairs: uint,
    created-at: uint,
    updated-at: uint
  }
)

;; Inspection records
(define-map inspections
  { inspection-id: uint }
  {
    bench-id: uint,
    inspector: principal,
    condition-score: uint,
    notes: (string-ascii 500),
    requires-immediate-repair: bool,
    inspection-date: uint,
    created-at: uint
  }
)

;; Repair requests
(define-map repair-requests
  { repair-id: uint }
  {
    bench-id: uint,
    description: (string-ascii 500),
    priority: uint,
    status: uint,
    estimated-cost: uint,
    actual-cost: uint,
    assigned-vendor: (optional uint),
    requested-by: principal,
    requested-at: uint,
    started-at: uint,
    completed-at: uint
  }
)

;; Vendor registry
(define-map vendors
  { vendor-id: uint }
  {
    name: (string-ascii 100),
    contact: (string-ascii 100),
    specialty: (string-ascii 100),
    rating: uint,
    total-jobs: uint,
    active: bool,
    registered-at: uint
  }
)

;; Bench location lookup
(define-map bench-by-identifier
  { identifier: (string-ascii 50) }
  { bench-id: uint }
)

;; Maintenance statistics
(define-map bench-maintenance-stats
  { bench-id: uint }
  {
    total-inspections: uint,
    total-repairs: uint,
    total-cost: uint,
    average-condition: uint,
    last-maintenance: uint
  }
)

;; Public Functions

;; Register a new bench
(define-public (register-bench (identifier (string-ascii 50)) (location (string-ascii 100)) (capacity uint) (description (string-ascii 200)))
  (let
    (
      (new-bench-id (+ (var-get bench-id-nonce) u1))
      (current-time block-height)
    )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    
    (map-set benches
      { bench-id: new-bench-id }
      {
        identifier: identifier,
        location: location,
        install-date: current-time,
        capacity: capacity,
        description: description,
        status: STATUS_OPERATIONAL,
        condition-score: u10,
        last-inspection: u0,
        total-repairs: u0,
        created-at: current-time,
        updated-at: current-time
      }
    )
    
    (map-set bench-by-identifier
      { identifier: identifier }
      { bench-id: new-bench-id }
    )
    
    (map-set bench-maintenance-stats
      { bench-id: new-bench-id }
      {
        total-inspections: u0,
        total-repairs: u0,
        total-cost: u0,
        average-condition: u10,
        last-maintenance: u0
      }
    )
    
    (var-set bench-id-nonce new-bench-id)
    (ok new-bench-id)
  )
)

;; Record an inspection
(define-public (record-inspection (bench-id uint) (condition-score uint) (notes (string-ascii 500)) (requires-immediate-repair bool))
  (let
    (
      (new-inspection-id (+ (var-get inspection-id-nonce) u1))
      (current-time block-height)
      (bench (unwrap! (map-get? benches { bench-id: bench-id }) ERR_BENCH_NOT_FOUND))
      (stats (unwrap! (map-get? bench-maintenance-stats { bench-id: bench-id }) ERR_BENCH_NOT_FOUND))
    )
    (asserts! (<= condition-score u10) ERR_INVALID_CONDITION_SCORE)
    
    (map-set inspections
      { inspection-id: new-inspection-id }
      {
        bench-id: bench-id,
        inspector: tx-sender,
        condition-score: condition-score,
        notes: notes,
        requires-immediate-repair: requires-immediate-repair,
        inspection-date: current-time,
        created-at: current-time
      }
    )
    
    (map-set benches
      { bench-id: bench-id }
      (merge bench {
        condition-score: condition-score,
        last-inspection: current-time,
        status: (if requires-immediate-repair STATUS_NEEDS_REPAIR (get status bench)),
        updated-at: current-time
      })
    )
    
    (map-set bench-maintenance-stats
      { bench-id: bench-id }
      (merge stats {
        total-inspections: (+ (get total-inspections stats) u1),
        average-condition: (/ (+ (* (get average-condition stats) (get total-inspections stats)) condition-score) (+ (get total-inspections stats) u1)),
        last-maintenance: current-time
      })
    )
    
    (var-set inspection-id-nonce new-inspection-id)
    (ok new-inspection-id)
  )
)

;; Submit a repair request
(define-public (submit-repair-request (bench-id uint) (description (string-ascii 500)) (priority uint) (estimated-cost uint))
  (let
    (
      (new-repair-id (+ (var-get repair-id-nonce) u1))
      (current-time block-height)
      (bench (unwrap! (map-get? benches { bench-id: bench-id }) ERR_BENCH_NOT_FOUND))
    )
    (asserts! (<= priority PRIORITY_URGENT) ERR_INVALID_PRIORITY)
    (asserts! (>= priority PRIORITY_LOW) ERR_INVALID_PRIORITY)
    
    (map-set repair-requests
      { repair-id: new-repair-id }
      {
        bench-id: bench-id,
        description: description,
        priority: priority,
        status: STATUS_NEEDS_REPAIR,
        estimated-cost: estimated-cost,
        actual-cost: u0,
        assigned-vendor: none,
        requested-by: tx-sender,
        requested-at: current-time,
        started-at: u0,
        completed-at: u0
      }
    )
    
    (map-set benches
      { bench-id: bench-id }
      (merge bench {
        status: STATUS_NEEDS_REPAIR,
        updated-at: current-time
      })
    )
    
    (var-set repair-id-nonce new-repair-id)
    (ok new-repair-id)
  )
)

;; Register a vendor
(define-public (register-vendor (name (string-ascii 100)) (contact (string-ascii 100)) (specialty (string-ascii 100)))
  (let
    (
      (new-vendor-id (+ (var-get vendor-id-nonce) u1))
      (current-time block-height)
    )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    
    (map-set vendors
      { vendor-id: new-vendor-id }
      {
        name: name,
        contact: contact,
        specialty: specialty,
        rating: u5,
        total-jobs: u0,
        active: true,
        registered-at: current-time
      }
    )
    
    (var-set vendor-id-nonce new-vendor-id)
    (ok new-vendor-id)
  )
)

;; Assign repair to vendor
(define-public (assign-repair (repair-id uint) (vendor-id uint))
  (let
    (
      (repair (unwrap! (map-get? repair-requests { repair-id: repair-id }) ERR_REPAIR_NOT_FOUND))
      (vendor (unwrap! (map-get? vendors { vendor-id: vendor-id }) ERR_VENDOR_NOT_FOUND))
      (bench (unwrap! (map-get? benches { bench-id: (get bench-id repair) }) ERR_BENCH_NOT_FOUND))
      (current-time block-height)
    )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (get active vendor) ERR_VENDOR_NOT_FOUND)
    
    (map-set repair-requests
      { repair-id: repair-id }
      (merge repair {
        assigned-vendor: (some vendor-id),
        status: STATUS_UNDER_MAINTENANCE,
        started-at: current-time
      })
    )
    
    (map-set benches
      { bench-id: (get bench-id repair) }
      (merge bench {
        status: STATUS_UNDER_MAINTENANCE,
        updated-at: current-time
      })
    )
    
    (ok true)
  )
)

;; Complete repair
(define-public (complete-repair (repair-id uint) (actual-cost uint))
  (let
    (
      (repair (unwrap! (map-get? repair-requests { repair-id: repair-id }) ERR_REPAIR_NOT_FOUND))
      (bench (unwrap! (map-get? benches { bench-id: (get bench-id repair) }) ERR_BENCH_NOT_FOUND))
      (stats (unwrap! (map-get? bench-maintenance-stats { bench-id: (get bench-id repair) }) ERR_BENCH_NOT_FOUND))
      (vendor-id (unwrap! (get assigned-vendor repair) ERR_VENDOR_NOT_FOUND))
      (vendor (unwrap! (map-get? vendors { vendor-id: vendor-id }) ERR_VENDOR_NOT_FOUND))
      (current-time block-height)
    )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get status repair) STATUS_UNDER_MAINTENANCE) ERR_ALREADY_COMPLETED)
    
    (map-set repair-requests
      { repair-id: repair-id }
      (merge repair {
        status: STATUS_OPERATIONAL,
        actual-cost: actual-cost,
        completed-at: current-time
      })
    )
    
    (map-set benches
      { bench-id: (get bench-id repair) }
      (merge bench {
        status: STATUS_OPERATIONAL,
        total-repairs: (+ (get total-repairs bench) u1),
        condition-score: u10,
        updated-at: current-time
      })
    )
    
    (map-set bench-maintenance-stats
      { bench-id: (get bench-id repair) }
      (merge stats {
        total-repairs: (+ (get total-repairs stats) u1),
        total-cost: (+ (get total-cost stats) actual-cost),
        last-maintenance: current-time
      })
    )
    
    (map-set vendors
      { vendor-id: vendor-id }
      (merge vendor {
        total-jobs: (+ (get total-jobs vendor) u1)
      })
    )
    
    (var-set total-maintenance-cost (+ (var-get total-maintenance-cost) actual-cost))
    (ok true)
  )
)

;; Update bench status
(define-public (update-bench-status (bench-id uint) (new-status uint))
  (let
    (
      (bench (unwrap! (map-get? benches { bench-id: bench-id }) ERR_BENCH_NOT_FOUND))
      (current-time block-height)
    )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (<= new-status STATUS_OUT_OF_SERVICE) ERR_INVALID_STATUS)
    (asserts! (>= new-status STATUS_OPERATIONAL) ERR_INVALID_STATUS)
    
    (map-set benches
      { bench-id: bench-id }
      (merge bench {
        status: new-status,
        updated-at: current-time
      })
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get bench details
(define-read-only (get-bench (bench-id uint))
  (ok (map-get? benches { bench-id: bench-id }))
)

;; Get bench by identifier
(define-read-only (get-bench-by-identifier (identifier (string-ascii 50)))
  (match (map-get? bench-by-identifier { identifier: identifier })
    lookup (ok (map-get? benches { bench-id: (get bench-id lookup) }))
    (ok none)
  )
)

;; Get inspection details
(define-read-only (get-inspection (inspection-id uint))
  (ok (map-get? inspections { inspection-id: inspection-id }))
)

;; Get repair request details
(define-read-only (get-repair-request (repair-id uint))
  (ok (map-get? repair-requests { repair-id: repair-id }))
)

;; Get vendor details
(define-read-only (get-vendor (vendor-id uint))
  (ok (map-get? vendors { vendor-id: vendor-id }))
)

;; Get bench maintenance statistics
(define-read-only (get-bench-stats (bench-id uint))
  (ok (map-get? bench-maintenance-stats { bench-id: bench-id }))
)

;; Get total maintenance cost
(define-read-only (get-total-maintenance-cost)
  (ok (var-get total-maintenance-cost))
)

;; Get current bench count
(define-read-only (get-bench-count)
  (ok (var-get bench-id-nonce))
)

;; Get current inspection count
(define-read-only (get-inspection-count)
  (ok (var-get inspection-id-nonce))
)

;; Get current repair count
(define-read-only (get-repair-count)
  (ok (var-get repair-id-nonce))
)

;; Get vendor count
(define-read-only (get-vendor-count)
  (ok (var-get vendor-id-nonce))
)

