;; Sustainability Reporting Services Platform
;; Smart contract for ESG disclosure with data collection, metric calculation, and stakeholder communication

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-data (err u104))

;; Data Variables
(define-data-var next-organization-id uint u1)
(define-data-var next-report-id uint u1)
(define-data-var next-metric-id uint u1)
(define-data-var next-stakeholder-id uint u1)

;; Data Maps
(define-map organizations
  { organization-id: uint }
  {
    principal: principal,
    organization-name: (string-ascii 100),
    industry-sector: (string-ascii 50),
    reporting-framework: (string-ascii 50),
    reporting-consultant: principal,
    active: bool,
    registration-date: uint
  }
)

(define-map sustainability-reports
  { report-id: uint }
  {
    organization-id: uint,
    reporting-period: (string-ascii 20),
    report-type: (string-ascii 50),
    report-status: (string-ascii 20),
    created-date: uint,
    published-date: uint,
    report-hash: (string-ascii 64),
    verification-status: bool
  }
)

(define-map esg-metrics
  { metric-id: uint }
  {
    organization-id: uint,
    metric-category: (string-ascii 30),
    metric-name: (string-ascii 100),
    metric-value: uint,
    unit-of-measure: (string-ascii 20),
    reporting-period: (string-ascii 20),
    data-source: (string-ascii 100),
    verified: bool
  }
)

(define-map data-collection-points
  { organization-id: uint, collection-date: uint }
  {
    energy-consumption: uint,
    water-usage: uint,
    waste-generated: uint,
    carbon-emissions: uint,
    renewable-energy-percentage: uint,
    employee-count: uint,
    safety-incidents: uint,
    diversity-metrics: uint
  }
)

(define-map stakeholder-communications
  { stakeholder-id: uint }
  {
    organization-id: uint,
    stakeholder-type: (string-ascii 30),
    communication-date: uint,
    communication-method: (string-ascii 30),
    content-hash: (string-ascii 64),
    response-received: bool,
    stakeholder-principal: principal
  }
)

(define-map calculated-kpis
  { organization-id: uint, calculation-date: uint }
  {
    carbon-intensity: uint,
    energy-efficiency: uint,
    water-efficiency: uint,
    waste-diversion-rate: uint,
    employee-turnover: uint,
    sustainability-score: uint,
    compliance-rating: uint
  }
)

;; Public Functions

;; Register a new organization for sustainability reporting
(define-public (register-organization (org-principal principal) (organization-name (string-ascii 100)) (industry-sector (string-ascii 50)) (reporting-framework (string-ascii 50)) (reporting-consultant principal))
  (let ((organization-id (var-get next-organization-id)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none (map-get? organizations { organization-id: organization-id })) err-already-exists)
    (map-set organizations
      { organization-id: organization-id }
      {
        principal: org-principal,
        organization-name: organization-name,
        industry-sector: industry-sector,
        reporting-framework: reporting-framework,
        reporting-consultant: reporting-consultant,
        active: true,
        registration-date: stacks-block-height
      }
    )
    (var-set next-organization-id (+ organization-id u1))
    (ok organization-id)
  )
)

;; Create a new sustainability report
(define-public (create-sustainability-report (organization-id uint) (reporting-period (string-ascii 20)) (report-type (string-ascii 50)) (report-hash (string-ascii 64)))
  (let (
    (report-id (var-get next-report-id))
    (org-data (unwrap! (map-get? organizations { organization-id: organization-id }) err-not-found))
  )
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get principal org-data)) (is-eq tx-sender (get reporting-consultant org-data))) err-unauthorized)
    (map-set sustainability-reports
      { report-id: report-id }
      {
        organization-id: organization-id,
        reporting-period: reporting-period,
        report-type: report-type,
        report-status: "draft",
        created-date: stacks-block-height,
        published-date: u0,
        report-hash: report-hash,
        verification-status: false
      }
    )
    (var-set next-report-id (+ report-id u1))
    (ok report-id)
  )
)

;; Add ESG metric data
(define-public (add-esg-metric (organization-id uint) (metric-category (string-ascii 30)) (metric-name (string-ascii 100)) (metric-value uint) (unit-of-measure (string-ascii 20)) (reporting-period (string-ascii 20)) (data-source (string-ascii 100)))
  (let (
    (metric-id (var-get next-metric-id))
    (org-data (unwrap! (map-get? organizations { organization-id: organization-id }) err-not-found))
  )
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get principal org-data)) (is-eq tx-sender (get reporting-consultant org-data))) err-unauthorized)
    (map-set esg-metrics
      { metric-id: metric-id }
      {
        organization-id: organization-id,
        metric-category: metric-category,
        metric-name: metric-name,
        metric-value: metric-value,
        unit-of-measure: unit-of-measure,
        reporting-period: reporting-period,
        data-source: data-source,
        verified: false
      }
    )
    (var-set next-metric-id (+ metric-id u1))
    (ok metric-id)
  )
)

;; Record data collection snapshot
(define-public (record-data-collection (organization-id uint) (energy-consumption uint) (water-usage uint) (waste-generated uint) (carbon-emissions uint) (renewable-energy-percentage uint) (employee-count uint) (safety-incidents uint) (diversity-metrics uint))
  (let (
    (org-data (unwrap! (map-get? organizations { organization-id: organization-id }) err-not-found))
  )
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get principal org-data)) (is-eq tx-sender (get reporting-consultant org-data))) err-unauthorized)
    (map-set data-collection-points
      { organization-id: organization-id, collection-date: stacks-block-height }
      {
        energy-consumption: energy-consumption,
        water-usage: water-usage,
        waste-generated: waste-generated,
        carbon-emissions: carbon-emissions,
        renewable-energy-percentage: renewable-energy-percentage,
        employee-count: employee-count,
        safety-incidents: safety-incidents,
        diversity-metrics: diversity-metrics
      }
    )
    (ok true)
  )
)

;; Calculate and store KPIs
(define-public (calculate-kpis (organization-id uint) (carbon-intensity uint) (energy-efficiency uint) (water-efficiency uint) (waste-diversion-rate uint) (employee-turnover uint) (sustainability-score uint) (compliance-rating uint))
  (let (
    (org-data (unwrap! (map-get? organizations { organization-id: organization-id }) err-not-found))
  )
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get reporting-consultant org-data))) err-unauthorized)
    (map-set calculated-kpis
      { organization-id: organization-id, calculation-date: stacks-block-height }
      {
        carbon-intensity: carbon-intensity,
        energy-efficiency: energy-efficiency,
        water-efficiency: water-efficiency,
        waste-diversion-rate: waste-diversion-rate,
        employee-turnover: employee-turnover,
        sustainability-score: sustainability-score,
        compliance-rating: compliance-rating
      }
    )
    (ok true)
  )
)

;; Record stakeholder communication
(define-public (record-stakeholder-communication (organization-id uint) (stakeholder-type (string-ascii 30)) (communication-method (string-ascii 30)) (content-hash (string-ascii 64)) (stakeholder-principal principal))
  (let (
    (stakeholder-id (var-get next-stakeholder-id))
    (org-data (unwrap! (map-get? organizations { organization-id: organization-id }) err-not-found))
  )
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get principal org-data)) (is-eq tx-sender (get reporting-consultant org-data))) err-unauthorized)
    (map-set stakeholder-communications
      { stakeholder-id: stakeholder-id }
      {
        organization-id: organization-id,
        stakeholder-type: stakeholder-type,
        communication-date: stacks-block-height,
        communication-method: communication-method,
        content-hash: content-hash,
        response-received: false,
        stakeholder-principal: stakeholder-principal
      }
    )
    (var-set next-stakeholder-id (+ stakeholder-id u1))
    (ok stakeholder-id)
  )
)

;; Verify metric data
(define-public (verify-metric (metric-id uint))
  (let (
    (metric-data (unwrap! (map-get? esg-metrics { metric-id: metric-id }) err-not-found))
    (org-data (unwrap! (map-get? organizations { organization-id: (get organization-id metric-data) }) err-not-found))
  )
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get reporting-consultant org-data))) err-unauthorized)
    (map-set esg-metrics
      { metric-id: metric-id }
      (merge metric-data { verified: true })
    )
    (ok true)
  )
)

;; Publish sustainability report
(define-public (publish-report (report-id uint))
  (let (
    (report-data (unwrap! (map-get? sustainability-reports { report-id: report-id }) err-not-found))
    (org-data (unwrap! (map-get? organizations { organization-id: (get organization-id report-data) }) err-not-found))
  )
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get principal org-data)) (is-eq tx-sender (get reporting-consultant org-data))) err-unauthorized)
    (map-set sustainability-reports
      { report-id: report-id }
      (merge report-data {
        report-status: "published",
        published-date: stacks-block-height,
        verification-status: true
      })
    )
    (ok true)
  )
)

;; Update stakeholder response status
(define-public (update-stakeholder-response (stakeholder-id uint) (response-received bool))
  (let (
    (comm-data (unwrap! (map-get? stakeholder-communications { stakeholder-id: stakeholder-id }) err-not-found))
  )
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get stakeholder-principal comm-data))) err-unauthorized)
    (map-set stakeholder-communications
      { stakeholder-id: stakeholder-id }
      (merge comm-data { response-received: response-received })
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get organization information
(define-read-only (get-organization (organization-id uint))
  (map-get? organizations { organization-id: organization-id })
)

;; Get sustainability report
(define-read-only (get-sustainability-report (report-id uint))
  (map-get? sustainability-reports { report-id: report-id })
)

;; Get ESG metric
(define-read-only (get-esg-metric (metric-id uint))
  (map-get? esg-metrics { metric-id: metric-id })
)

;; Get data collection point
(define-read-only (get-data-collection (organization-id uint) (collection-date uint))
  (map-get? data-collection-points { organization-id: organization-id, collection-date: collection-date })
)

;; Get calculated KPIs
(define-read-only (get-calculated-kpis (organization-id uint) (calculation-date uint))
  (map-get? calculated-kpis { organization-id: organization-id, calculation-date: calculation-date })
)

;; Get stakeholder communication
(define-read-only (get-stakeholder-communication (stakeholder-id uint))
  (map-get? stakeholder-communications { stakeholder-id: stakeholder-id })
)

;; Get next organization ID
(define-read-only (get-next-organization-id)
  (var-get next-organization-id)
)

;; Get next report ID
(define-read-only (get-next-report-id)
  (var-get next-report-id)
)

;; Get next metric ID
(define-read-only (get-next-metric-id)
  (var-get next-metric-id)
)

;; Get next stakeholder ID
(define-read-only (get-next-stakeholder-id)
  (var-get next-stakeholder-id)
)


;; title: sustainability-disclosure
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

