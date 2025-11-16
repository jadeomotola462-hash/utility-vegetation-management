(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u1001))
(define-constant ERR_INVALID_ID (err u1002))
(define-constant ERR_OPERATION_FAILED (err u1003))

(define-map trimming-operations
  { operation-id: uint }
  {
    location: (string-ascii 128),
    tree-count: uint,
    trimming-type: (string-ascii 64),
    hazard-level: uint
  }
)

(define-map growth-monitoring-records
  { record-id: uint }
  {
    location: (string-ascii 128),
    tree-height-cm: uint,
    branch-spread-cm: uint,
    health-score: uint
  }
)

(define-map outage-prevention-activities
  { activity-id: uint }
  {
    line-section: (string-ascii 64),
    vegetation-removed: uint,
    completion-date: uint
  }
)

(define-map environmental-compliance-records
  { compliance-id: uint }
  {
    certification-type: (string-ascii 64),
    compliance-status: bool,
    verified-date: uint
  }
)

(define-data-var next-operation-id uint u0)
(define-data-var next-record-id uint u0)
(define-data-var next-activity-id uint u0)
(define-data-var next-compliance-id uint u0)
(define-data-var total-trees-trimmed uint u0)
(define-data-var total-hazards-mitigated uint u0)

(define-public (record-trimming-operation (location (string-ascii 128)) (tree-count uint) (trim-type (string-ascii 64)) (hazard-level uint))
  (begin
    (asserts! (> tree-count u0) (err u1004))
    (let ((op-id (var-get next-operation-id)))
      (map-set trimming-operations
        { operation-id: op-id }
        {
          location: location,
          tree-count: tree-count,
          trimming-type: trim-type,
          hazard-level: hazard-level
        }
      )
      (var-set next-operation-id (+ op-id u1))
      (var-set total-trees-trimmed (+ (var-get total-trees-trimmed) tree-count))
      (if (> hazard-level u50) (var-set total-hazards-mitigated (+ (var-get total-hazards-mitigated) u1)) u0)
      (ok op-id)
    )
  )
)

(define-public (log-growth-monitoring (location (string-ascii 128)) (height-cm uint) (spread-cm uint) (health-score uint))
  (begin
    (asserts! (and (>= health-score u0) (<= health-score u100)) (err u1005))
    (let ((record-id (var-get next-record-id)))
      (map-set growth-monitoring-records
        { record-id: record-id }
        {
          location: location,
          tree-height-cm: height-cm,
          branch-spread-cm: spread-cm,
          health-score: health-score
        }
      )
      (var-set next-record-id (+ record-id u1))
      (ok record-id)
    )
  )
)

(define-public (record-outage-prevention (line-section (string-ascii 64)) (veg-removed uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (let ((activity-id (var-get next-activity-id)))
      (map-set outage-prevention-activities
        { activity-id: activity-id }
        {
          line-section: line-section,
          vegetation-removed: veg-removed,
          completion-date: u0
        }
      )
      (var-set next-activity-id (+ activity-id u1))
      (ok activity-id)
    )
  )
)

(define-public (verify-environmental-compliance (cert-type (string-ascii 64)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (let ((compliance-id (var-get next-compliance-id)))
      (map-set environmental-compliance-records
        { compliance-id: compliance-id }
        {
          certification-type: cert-type,
          compliance-status: true,
          verified-date: u0
        }
      )
      (var-set next-compliance-id (+ compliance-id u1))
      (ok compliance-id)
    )
  )
)

(define-read-only (get-trimming-operation (operation-id uint))
  (map-get? trimming-operations { operation-id: operation-id })
)

(define-read-only (get-growth-record (record-id uint))
  (map-get? growth-monitoring-records { record-id: record-id })
)

(define-read-only (get-outage-prevention-activity (activity-id uint))
  (map-get? outage-prevention-activities { activity-id: activity-id })
)

(define-read-only (get-compliance-record (compliance-id uint))
  (map-get? environmental-compliance-records { compliance-id: compliance-id })
)

(define-read-only (get-maintenance-metrics)
  {
    total-operations: (var-get next-operation-id),
    total-monitoring-records: (var-get next-record-id),
    total-prevention-activities: (var-get next-activity-id),
    total-compliance-records: (var-get next-compliance-id),
    total-trees-trimmed: (var-get total-trees-trimmed),
    total-hazards-mitigated: (var-get total-hazards-mitigated)
  }
)

