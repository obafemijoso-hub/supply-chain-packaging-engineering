
(define-data-var design-id-counter uint u0)
(define-data-var analysis-id-counter uint u0)

(define-map package-designs
  { design-id: uint }
  { product-name: (string-ascii 100), material: (string-ascii 50), volume: uint, weight-rating: uint }
)

(define-map structural-analyses
  { analysis-id: uint }
  { design-id: uint, stress-score: uint, durability-rating: uint, integrity-status: (string-ascii 20) }
)

(define-map material-selections
  { material-id: uint }
  { design-id: uint, material-type: (string-ascii 50), cost-per-unit: uint, sustainability-score: uint }
)

(define-map testing-records
  { test-id: uint }
  { design-id: uint, test-type: (string-ascii 50), result-status: (string-ascii 20), test-date: uint }
)

(define-map optimization-logs
  { log-id: uint }
  { design-id: uint, optimization-type: (string-ascii 50), improvement-percentage: uint, status: (string-ascii 20) }
)

(define-public (create-package-design (product-name (string-ascii 100)) (material (string-ascii 50)) (volume uint) (weight-rating uint))
  (let ((design-id (var-get design-id-counter)))
    (map-set package-designs { design-id: design-id }
      { product-name: product-name, material: material, volume: volume, weight-rating: weight-rating }
    )
    (var-set design-id-counter (+ design-id u1))
    (ok design-id)
  )
)

(define-public (perform-structural-analysis (design-id uint) (stress-score uint) (durability-rating uint))
  (if (and (<= stress-score u100) (<= durability-rating u100))
    (let ((analysis-id (var-get analysis-id-counter)))
      (map-set structural-analyses { analysis-id: analysis-id }
        { design-id: design-id, stress-score: stress-score, durability-rating: durability-rating, integrity-status: "pass" }
      )
      (var-set analysis-id-counter (+ analysis-id u1))
      (ok analysis-id)
    )
    (err u1)
  )
)

(define-public (select-material (design-id uint) (material-type (string-ascii 50)) (cost-per-unit uint) (sustainability-score uint))
  (if (<= sustainability-score u100)
    (let ((material-id (var-get analysis-id-counter)))
      (map-set material-selections { material-id: material-id }
        { design-id: design-id, material-type: material-type, cost-per-unit: cost-per-unit, sustainability-score: sustainability-score }
      )
      (var-set analysis-id-counter (+ material-id u1))
      (ok material-id)
    )
    (err u2)
  )
)

(define-public (coordinate-testing (design-id uint) (test-type (string-ascii 50)) (result-status (string-ascii 20)) (test-date uint))
  (let ((test-id (var-get analysis-id-counter)))
    (map-set testing-records { test-id: test-id }
      { design-id: design-id, test-type: test-type, result-status: result-status, test-date: test-date }
    )
    (if (is-eq result-status "passed")
      (match (map-get? structural-analyses { analysis-id: design-id })
        analysis
          (map-set structural-analyses { analysis-id: design-id }
            (merge analysis { integrity-status: "certified" })
          )
        true
      )
      true
    )
    (var-set analysis-id-counter (+ test-id u1))
    (ok test-id)
  )
)

(define-public (log-optimization (design-id uint) (optimization-type (string-ascii 50)) (improvement-percentage uint))
  (if (<= improvement-percentage u200)
    (let ((log-id (var-get analysis-id-counter)))
      (map-set optimization-logs { log-id: log-id }
        { design-id: design-id, optimization-type: optimization-type, improvement-percentage: improvement-percentage, status: "active" }
      )
      (var-set analysis-id-counter (+ log-id u1))
      (ok log-id)
    )
    (err u3)
  )
)

(define-read-only (get-package-design (design-id uint))
  (map-get? package-designs { design-id: design-id })
)

(define-read-only (get-structural-analysis (analysis-id uint))
  (map-get? structural-analyses { analysis-id: analysis-id })
)

(define-read-only (get-material-selection (material-id uint))
  (map-get? material-selections { material-id: material-id })
)

(define-read-only (get-testing-record (test-id uint))
  (map-get? testing-records { test-id: test-id })
)

(define-read-only (get-optimization-log (log-id uint))
  (map-get? optimization-logs { log-id: log-id })
)

