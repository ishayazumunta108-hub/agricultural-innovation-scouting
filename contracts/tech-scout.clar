(define-data-var admin principal tx-sender)
(define-data-var total-scouts uint u0)

(define-map emerging-technologies
  { tech-id: uint }
  {
    name: (string-ascii 150),
    category: (string-ascii 100),
    description: (string-ascii 300),
    identified-date: uint,
    maturity-level: uint,
    applicability-score: uint
  })

(define-map startup-evaluations
  { startup-id: uint }
  {
    company-name: (string-ascii 150),
    technology-area: (string-ascii 100),
    founding-year: uint,
    team-strength: uint,
    market-potential: uint,
    evaluation-status: (string-ascii 50)
  })

(define-map pilot-programs
  { pilot-id: uint }
  {
    startup-id: uint,
    technology-id: uint,
    pilot-location: (string-ascii 100),
    start-date: uint,
    duration-weeks: uint,
    expected-outcomes: (string-ascii 250),
    status: (string-ascii 50)
  })

(define-map investment-tracker
  { investment-id: uint }
  {
    startup-id: uint,
    investment-amount: uint,
    investment-round: (string-ascii 50),
    investor-type: (string-ascii 100),
    investment-date: uint,
    expected-roi: uint
  })

(define-data-var next-tech-id uint u0)
(define-data-var next-startup-id uint u0)
(define-data-var next-pilot-id uint u0)
(define-data-var next-investment-id uint u0)

(define-public (identify-emerging-tech (name (string-ascii 150)) (category (string-ascii 100)) (desc (string-ascii 300)) (maturity uint) (applicability uint))
  (let ((tech-id (var-get next-tech-id)))
    (begin
      (asserts! (is-eq tx-sender (var-get admin)) (err u101))
      (asserts! (<= maturity u10) (err u102))
      (asserts! (<= applicability u100) (err u103))
      (map-set emerging-technologies
        { tech-id: tech-id }
        {
          name: name,
          category: category,
          description: desc,
          identified-date: u0,
          maturity-level: maturity,
          applicability-score: applicability
        })
      (var-set next-tech-id (+ tech-id u1))
      (ok tech-id))))

(define-public (evaluate-startup (startup-id uint) (company (string-ascii 150)) (tech-area (string-ascii 100)) (year uint) (team-score uint) (market-score uint))
  (let ((eval-startup-id (var-get next-startup-id)))
    (begin
      (asserts! (is-eq tx-sender (var-get admin)) (err u101))
      (asserts! (<= team-score u100) (err u104))
      (asserts! (<= market-score u100) (err u104))
      (map-set startup-evaluations
        { startup-id: eval-startup-id }
        {
          company-name: company,
          technology-area: tech-area,
          founding-year: year,
          team-strength: team-score,
          market-potential: market-score,
          evaluation-status: "EVALUATED"
        })
      (var-set next-startup-id (+ eval-startup-id u1))
      (ok eval-startup-id))))

(define-public (coordinate-pilot (startup-id uint) (technology-id uint) (location (string-ascii 100)) (weeks uint) (outcomes (string-ascii 250)))
  (let ((pilot-id (var-get next-pilot-id)))
    (begin
      (asserts! (is-some (map-get? startup-evaluations { startup-id: startup-id })) (err u105))
      (asserts! (is-some (map-get? emerging-technologies { tech-id: technology-id })) (err u106))
      (asserts! (> weeks u0) (err u107))
      (map-set pilot-programs
        { pilot-id: pilot-id }
        {
          startup-id: startup-id,
          technology-id: technology-id,
          pilot-location: location,
          start-date: u0,
          duration-weeks: weeks,
          expected-outcomes: outcomes,
          status: "PLANNED"
        })
      (var-set next-pilot-id (+ pilot-id u1))
      (ok pilot-id))))

(define-public (record-investment (startup-id uint) (amount uint) (round (string-ascii 50)) (investor-type (string-ascii 100)) (expected-roi uint))
  (let ((investment-id (var-get next-investment-id)))
    (begin
      (asserts! (is-some (map-get? startup-evaluations { startup-id: startup-id })) (err u105))
      (asserts! (> amount u0) (err u108))
      (asserts! (<= expected-roi u200) (err u109))
      (map-set investment-tracker
        { investment-id: investment-id }
        {
          startup-id: startup-id,
          investment-amount: amount,
          investment-round: round,
          investor-type: investor-type,
          investment-date: u0,
          expected-roi: expected-roi
        })
      (var-set next-investment-id (+ investment-id u1))
      (ok investment-id))))

(define-public (update-pilot-status (pilot-id uint) (new-status (string-ascii 50)))
  (begin
    (asserts! (is-eq tx-sender (var-get admin)) (err u101))
    (match (map-get? pilot-programs { pilot-id: pilot-id })
      pilot (begin
        (map-set pilot-programs
          { pilot-id: pilot-id }
          (merge pilot { status: new-status }))
        (ok true))
      (err u110))))

(define-read-only (get-technology (tech-id uint))
  (map-get? emerging-technologies { tech-id: tech-id }))

(define-read-only (get-startup-evaluation (startup-id uint))
  (map-get? startup-evaluations { startup-id: startup-id }))

(define-read-only (get-pilot-program (pilot-id uint))
  (map-get? pilot-programs { pilot-id: pilot-id }))

(define-read-only (get-investment (investment-id uint))
  (map-get? investment-tracker { investment-id: investment-id }))

