(define-constant contract-admin tx-sender)
(define-constant err-unauthorized (err u1))
(define-constant err-site-not-found (err u2))
(define-constant err-invalid-phase (err u3))

(define-map sites
  { site-id: uint }
  {
    property-address: (string-utf8 256),
    contamination-level: uint,
    phase-status: (string-ascii 20),
    remediation-cost: uint,
    liability-assessment: uint
  }
)

(define-map remediation-plans
  { plan-id: uint }
  {
    site-id: uint,
    phase-one-complete: bool,
    contamination-identified: bool,
    remediation-status: (string-ascii 30),
    created-date: uint
  }
)

(define-data-var next-site-id uint u1)
(define-data-var next-plan-id uint u1)

(define-public (register-site (address (string-utf8 256)))
  (let ((site-id (var-get next-site-id)))
    (begin
      (map-set sites
        { site-id: site-id }
        {
          property-address: address,
          contamination-level: u0,
          phase-status: "pending",
          remediation-cost: u0,
          liability-assessment: u0
        }
      )
      (var-set next-site-id (+ site-id u1))
      (ok site-id)
    )
  )
)

(define-public (create-remediation-plan (site-id uint))
  (match (map-get? sites { site-id: site-id })
    site
    (let ((plan-id (var-get next-plan-id)))
      (begin
        (map-set remediation-plans
          { plan-id: plan-id }
          {
            site-id: site-id,
            phase-one-complete: false,
            contamination-identified: false,
            remediation-status: "planning",
            created-date: burn-block-height
          }
        )
        (var-set next-plan-id (+ plan-id u1))
        (ok plan-id)
      )
    )
    err-site-not-found
  )
)

(define-public (complete-phase-study (plan-id uint) (contaminated bool))
  (if (is-eq tx-sender contract-admin)
    (match (map-get? remediation-plans { plan-id: plan-id })
      plan
      (begin
        (map-set remediation-plans
          { plan-id: plan-id }
          (merge plan { phase-one-complete: true, contamination-identified: contaminated })
        )
        (ok true)
      )
      err-invalid-phase
    )
    err-unauthorized
  )
)

(define-public (update-remediation-status (site-id uint) (cost uint) (liability uint))
  (if (is-eq tx-sender contract-admin)
    (match (map-get? sites { site-id: site-id })
      site
      (begin
        (map-set sites
          { site-id: site-id }
          (merge site { remediation-cost: cost, liability-assessment: liability, phase-status: "active" })
        )
        (ok true)
      )
      err-site-not-found
    )
    err-unauthorized
  )
)

(define-read-only (get-site (site-id uint))
  (map-get? sites { site-id: site-id })
)

(define-read-only (get-remediation-plan (plan-id uint))
  (map-get? remediation-plans { plan-id: plan-id })
)


;; title: remediation-planning
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

