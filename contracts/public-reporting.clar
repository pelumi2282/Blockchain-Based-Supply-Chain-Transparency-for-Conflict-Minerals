;; Public Reporting Contract
;; Provides consumer-facing information about mineral origins

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u500))
(define-constant ERR-PRODUCT-NOT-FOUND (err u501))
(define-constant ERR-REPORT-NOT-FOUND (err u502))
(define-constant ERR-PRODUCT-ALREADY-EXISTS (err u503))
(define-constant ERR-INVALID-RATING (err u504))

;; Transparency levels
(define-constant TRANSPARENCY-FULL u5)
(define-constant TRANSPARENCY-HIGH u4)
(define-constant TRANSPARENCY-MEDIUM u3)
(define-constant TRANSPARENCY-LOW u2)
(define-constant TRANSPARENCY-MINIMAL u1)

;; Data structures
(define-map products
  { product-id: (string-ascii 50) }
  {
    name: (string-ascii 100),
    manufacturer: (string-ascii 100),
    category: (string-ascii 50),
    model-number: (string-ascii 50),
    mineral-content: (list 10 { mineral-type: uint, percentage: uint }),
    batch-ids: (list 20 (string-ascii 50)),
    transparency-score: uint,
    conflict-free-certified: bool,
    certification-date: uint,
    created-at: uint
  }
)

(define-map transparency-reports
  { report-id: (string-ascii 50) }
  {
    product-id: (string-ascii 50),
    reporting-period: (string-ascii 20),
    mines-sourced: (list 50 (string-ascii 50)),
    smelters-used: (list 20 (string-ascii 50)),
    countries-of-origin: (list 10 (string-ascii 50)),
    conflict-zones-avoided: bool,
    due-diligence-completed: bool,
    third-party-audited: bool,
    consumer-accessible: bool,
    report-date: uint,
    created-at: uint
  }
)

(define-map consumer-queries
  { query-id: (string-ascii 50) }
  {
    product-id: (string-ascii 50),
    consumer: principal,
    query-date: uint,
    information-requested: (string-ascii 200),
    response-provided: bool,
    response-date: uint,
    satisfaction-rating: uint,
    created-at: uint
  }
)

(define-map authorized-reporters principal bool)

;; Authorization functions
(define-public (add-reporter (reporter principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set authorized-reporters reporter true))
  )
)

(define-public (remove-reporter (reporter principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-delete authorized-reporters reporter))
  )
)

;; Product registration functions
(define-public (register-product
  (product-id (string-ascii 50))
  (name (string-ascii 100))
  (manufacturer (string-ascii 100))
  (category (string-ascii 50))
  (model-number (string-ascii 50))
  (mineral-content (list 10 { mineral-type: uint, percentage: uint }))
  (batch-ids (list 20 (string-ascii 50))))
  (begin
    (asserts! (default-to false (map-get? authorized-reporters tx-sender)) ERR-NOT-AUTHORIZED)
    (asserts! (is-none (map-get? products { product-id: product-id })) ERR-PRODUCT-ALREADY-EXISTS)
    (ok (map-set products
      { product-id: product-id }
      {
        name: name,
        manufacturer: manufacturer,
        category: category,
        model-number: model-number,
        mineral-content: mineral-content,
        batch-ids: batch-ids,
        transparency-score: u0,
        conflict-free-certified: false,
        certification-date: u0,
        created-at: block-height
      }
    ))
  )
)

;; Transparency reporting functions
(define-public (create-transparency-report
  (report-id (string-ascii 50))
  (product-id (string-ascii 50))
  (reporting-period (string-ascii 20))
  (mines-sourced (list 50 (string-ascii 50)))
  (smelters-used (list 20 (string-ascii 50)))
  (countries-of-origin (list 10 (string-ascii 50)))
  (conflict-zones-avoided bool)
  (due-diligence-completed bool)
  (third-party-audited bool))
  (let ((product-data (unwrap! (map-get? products { product-id: product-id }) ERR-PRODUCT-NOT-FOUND)))
    (asserts! (default-to false (map-get? authorized-reporters tx-sender)) ERR-NOT-AUTHORIZED)
    (map-set transparency-reports
      { report-id: report-id }
      {
        product-id: product-id,
        reporting-period: reporting-period,
        mines-sourced: mines-sourced,
        smelters-used: smelters-used,
        countries-of-origin: countries-of-origin,
        conflict-zones-avoided: conflict-zones-avoided,
        due-diligence-completed: due-diligence-completed,
        third-party-audited: third-party-audited,
        consumer-accessible: true,
        report-date: block-height,
        created-at: block-height
      }
    )
    (let ((transparency-score (calculate-transparency-score
            conflict-zones-avoided
            due-diligence-completed
            third-party-audited)))
      (ok (map-set products
        { product-id: product-id }
        (merge product-data {
          transparency-score: transparency-score,
          conflict-free-certified: (and conflict-zones-avoided due-diligence-completed),
          certification-date: block-height
        })
      ))
    )
  )
)

;; Consumer query functions
(define-public (submit-consumer-query
  (query-id (string-ascii 50))
  (product-id (string-ascii 50))
  (information-requested (string-ascii 200)))
  (begin
    (asserts! (is-some (map-get? products { product-id: product-id })) ERR-PRODUCT-NOT-FOUND)
    (ok (map-set consumer-queries
      { query-id: query-id }
      {
        product-id: product-id,
        consumer: tx-sender,
        query-date: block-height,
        information-requested: information-requested,
        response-provided: false,
        response-date: u0,
        satisfaction-rating: u0,
        created-at: block-height
      }
    ))
  )
)

(define-public (respond-to-query (query-id (string-ascii 50)))
  (let ((query-data (unwrap! (map-get? consumer-queries { query-id: query-id }) ERR-REPORT-NOT-FOUND)))
    (asserts! (default-to false (map-get? authorized-reporters tx-sender)) ERR-NOT-AUTHORIZED)
    (ok (map-set consumer-queries
      { query-id: query-id }
      (merge query-data {
        response-provided: true,
        response-date: block-height
      })
    ))
  )
)

(define-public (rate-response
  (query-id (string-ascii 50))
  (rating uint))
  (let ((query-data (unwrap! (map-get? consumer-queries { query-id: query-id }) ERR-REPORT-NOT-FOUND)))
    (asserts! (is-eq (get consumer query-data) tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= rating u1) (<= rating u5)) ERR-INVALID-RATING)
    (ok (map-set consumer-queries
      { query-id: query-id }
      (merge query-data { satisfaction-rating: rating })
    ))
  )
)

;; Helper functions
(define-private (calculate-transparency-score
  (conflict-zones-avoided bool)
  (due-diligence-completed bool)
  (third-party-audited bool))
  (let ((base-score u1))
    (+ base-score
      (if conflict-zones-avoided u2 u0)
      (if due-diligence-completed u1 u0)
      (if third-party-audited u1 u0)
    )
  )
)

;; Read-only functions
(define-read-only (get-product (product-id (string-ascii 50)))
  (map-get? products { product-id: product-id })
)

(define-read-only (get-transparency-report (report-id (string-ascii 50)))
  (map-get? transparency-reports { report-id: report-id })
)

(define-read-only (get-consumer-query (query-id (string-ascii 50)))
  (map-get? consumer-queries { query-id: query-id })
)

(define-read-only (is-product-conflict-free (product-id (string-ascii 50)))
  (match (map-get? products { product-id: product-id })
    product-data (get conflict-free-certified product-data)
    false
  )
)

(define-read-only (get-product-transparency-score (product-id (string-ascii 50)))
  (match (map-get? products { product-id: product-id })
    product-data (get transparency-score product-data)
    u0
  )
)

(define-read-only (get-transparency-level-name (score uint))
  (if (is-eq score TRANSPARENCY-FULL)
    "Full Transparency"
    (if (is-eq score TRANSPARENCY-HIGH)
      "High Transparency"
      (if (is-eq score TRANSPARENCY-MEDIUM)
        "Medium Transparency"
        (if (is-eq score TRANSPARENCY-LOW)
          "Low Transparency"
          "Minimal Transparency"
        )
      )
    )
  )
)

(define-read-only (search-products-by-manufacturer (manufacturer (string-ascii 100)))
  ;; This would return a list of product IDs in a real implementation
  ;; For now, returns a placeholder response
  (list)
)

(define-read-only (get-mineral-origin-summary (product-id (string-ascii 50)))
  (match (map-get? products { product-id: product-id })
    product-data {
      conflict-free: (get conflict-free-certified product-data),
      transparency-score: (get transparency-score product-data),
      batch-count: (len (get batch-ids product-data)),
      certification-date: (get certification-date product-data)
    }
    {
      conflict-free: false,
      transparency-score: u0,
      batch-count: u0,
      certification-date: u0
    }
  )
)
