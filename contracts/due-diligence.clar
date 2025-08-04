;; Due Diligence Tracking Contract
;; Verifies company compliance with due diligence requirements

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-COMPANY-NOT-FOUND (err u201))
(define-constant ERR-INVALID-SCORE (err u202))
(define-constant ERR-COMPANY-ALREADY-EXISTS (err u203))
(define-constant ERR-AUDIT-NOT-FOUND (err u204))

;; Compliance levels
(define-constant COMPLIANCE-EXCELLENT u5)
(define-constant COMPLIANCE-GOOD u4)
(define-constant COMPLIANCE-SATISFACTORY u3)
(define-constant COMPLIANCE-NEEDS-IMPROVEMENT u2)
(define-constant COMPLIANCE-NON-COMPLIANT u1)

;; Data structures
(define-map companies
  { company-id: (string-ascii 50) }
  {
    name: (string-ascii 100),
    registration-number: (string-ascii 50),
    country: (string-ascii 50),
    contact-email: (string-ascii 100),
    owner: principal,
    compliance-score: uint,
    last-audit-date: uint,
    certification-status: bool,
    created-at: uint
  }
)

(define-map due-diligence-audits
  { audit-id: (string-ascii 50) }
  {
    company-id: (string-ascii 50),
    auditor: principal,
    audit-date: uint,
    compliance-score: uint,
    findings: (string-ascii 500),
    recommendations: (string-ascii 500),
    remediation-required: bool,
    remediation-deadline: uint,
    status: (string-ascii 20),
    created-at: uint
  }
)

(define-map remediation-actions
  { action-id: (string-ascii 50) }
  {
    audit-id: (string-ascii 50),
    company-id: (string-ascii 50),
    action-description: (string-ascii 300),
    deadline: uint,
    completed: bool,
    completion-date: uint,
    evidence: (string-ascii 200),
    verified-by: (optional principal),
    created-at: uint
  }
)

(define-map authorized-auditors principal bool)

;; Authorization functions
(define-public (add-auditor (auditor principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set authorized-auditors auditor true))
  )
)

(define-public (remove-auditor (auditor principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-delete authorized-auditors auditor))
  )
)

;; Company registration functions
(define-public (register-company
  (company-id (string-ascii 50))
  (name (string-ascii 100))
  (registration-number (string-ascii 50))
  (country (string-ascii 50))
  (contact-email (string-ascii 100)))
  (begin
    (asserts! (is-none (map-get? companies { company-id: company-id })) ERR-COMPANY-ALREADY-EXISTS)
    (ok (map-set companies
      { company-id: company-id }
      {
        name: name,
        registration-number: registration-number,
        country: country,
        contact-email: contact-email,
        owner: tx-sender,
        compliance-score: u0,
        last-audit-date: u0,
        certification-status: false,
        created-at: block-height
      }
    ))
  )
)

;; Audit functions
(define-public (conduct-audit
  (audit-id (string-ascii 50))
  (company-id (string-ascii 50))
  (compliance-score uint)
  (findings (string-ascii 500))
  (recommendations (string-ascii 500))
  (remediation-required bool)
  (remediation-deadline uint))
  (let ((company-data (unwrap! (map-get? companies { company-id: company-id }) ERR-COMPANY-NOT-FOUND)))
    (asserts! (default-to false (map-get? authorized-auditors tx-sender)) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= compliance-score u1) (<= compliance-score u5)) ERR-INVALID-SCORE)
    (map-set due-diligence-audits
      { audit-id: audit-id }
      {
        company-id: company-id,
        auditor: tx-sender,
        audit-date: block-height,
        compliance-score: compliance-score,
        findings: findings,
        recommendations: recommendations,
        remediation-required: remediation-required,
        remediation-deadline: remediation-deadline,
        status: "completed",
        created-at: block-height
      }
    )
    (ok (map-set companies
      { company-id: company-id }
      (merge company-data {
        compliance-score: compliance-score,
        last-audit-date: block-height,
        certification-status: (>= compliance-score u3)
      })
    ))
  )
)

;; Remediation functions
(define-public (create-remediation-action
  (action-id (string-ascii 50))
  (audit-id (string-ascii 50))
  (company-id (string-ascii 50))
  (action-description (string-ascii 300))
  (deadline uint))
  (let ((company-data (unwrap! (map-get? companies { company-id: company-id }) ERR-COMPANY-NOT-FOUND)))
    (asserts! (is-eq (get owner company-data) tx-sender) ERR-NOT-AUTHORIZED)
    (ok (map-set remediation-actions
      { action-id: action-id }
      {
        audit-id: audit-id,
        company-id: company-id,
        action-description: action-description,
        deadline: deadline,
        completed: false,
        completion-date: u0,
        evidence: "",
        verified-by: none,
        created-at: block-height
      }
    ))
  )
)

(define-public (complete-remediation-action
  (action-id (string-ascii 50))
  (evidence (string-ascii 200)))
  (let ((action-data (unwrap! (map-get? remediation-actions { action-id: action-id }) ERR-AUDIT-NOT-FOUND))
        (company-data (unwrap! (map-get? companies { company-id: (get company-id action-data) }) ERR-COMPANY-NOT-FOUND)))
    (asserts! (is-eq (get owner company-data) tx-sender) ERR-NOT-AUTHORIZED)
    (ok (map-set remediation-actions
      { action-id: action-id }
      (merge action-data {
        completed: true,
        completion-date: block-height,
        evidence: evidence
      })
    ))
  )
)

(define-public (verify-remediation-action (action-id (string-ascii 50)))
  (let ((action-data (unwrap! (map-get? remediation-actions { action-id: action-id }) ERR-AUDIT-NOT-FOUND)))
    (asserts! (default-to false (map-get? authorized-auditors tx-sender)) ERR-NOT-AUTHORIZED)
    (ok (map-set remediation-actions
      { action-id: action-id }
      (merge action-data { verified-by: (some tx-sender) })
    ))
  )
)

;; Read-only functions
(define-read-only (get-company (company-id (string-ascii 50)))
  (map-get? companies { company-id: company-id })
)

(define-read-only (get-audit (audit-id (string-ascii 50)))
  (map-get? due-diligence-audits { audit-id: audit-id })
)

(define-read-only (get-remediation-action (action-id (string-ascii 50)))
  (map-get? remediation-actions { action-id: action-id })
)

(define-read-only (is-company-compliant (company-id (string-ascii 50)))
  (match (map-get? companies { company-id: company-id })
    company-data (>= (get compliance-score company-data) u3)
    false
  )
)

(define-read-only (get-compliance-level-name (score uint))
  (if (is-eq score COMPLIANCE-EXCELLENT)
    "Excellent"
    (if (is-eq score COMPLIANCE-GOOD)
      "Good"
      (if (is-eq score COMPLIANCE-SATISFACTORY)
        "Satisfactory"
        (if (is-eq score COMPLIANCE-NEEDS-IMPROVEMENT)
          "Needs Improvement"
          "Non-Compliant"
        )
      )
    )
  )
)
