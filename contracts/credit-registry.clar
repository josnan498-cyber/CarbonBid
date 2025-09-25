;; CarbonBid Credit Registry Contract
;; Comprehensive carbon credit management and verification system

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-UNAUTHORIZED (err u102))
(define-constant ERR-INVALID-CREDIT (err u103))
(define-constant ERR-CREDIT-RETIRED (err u104))
(define-constant ERR-INSUFFICIENT-CREDITS (err u105))
(define-constant ERR-INVALID-VERIFIER (err u106))
(define-constant ERR-ALREADY-VERIFIED (err u107))
(define-constant ERR-VERIFICATION-FAILED (err u108))
(define-constant ERR-INVALID-PROJECT (err u109))
(define-constant ERR-PROJECT-SUSPENDED (err u110))
(define-constant ERR-INVALID-TRANSFER (err u111))

;; Credit status constants
(define-constant STATUS-PENDING u1)       ;; Awaiting verification
(define-constant STATUS-VERIFIED u2)      ;; Verified and tradeable
(define-constant STATUS-RETIRED u3)       ;; Permanently retired
(define-constant STATUS-SUSPENDED u4)     ;; Temporarily suspended
(define-constant STATUS-CANCELLED u5)     ;; Cancelled/invalid

;; Project types
(define-constant PROJECT-FORESTRY u1)     ;; Forest conservation
(define-constant PROJECT-RENEWABLE u2)    ;; Renewable energy
(define-constant PROJECT-EFFICIENCY u3)   ;; Energy efficiency
(define-constant PROJECT-METHANE u4)      ;; Methane capture
(define-constant PROJECT-DIRECT u5)       ;; Direct air capture

;; Verification standards
(define-constant STANDARD-VCS u1)         ;; Verified Carbon Standard
(define-constant STANDARD-CDM u2)         ;; Clean Development Mechanism
(define-constant STANDARD-GOLD u3)        ;; Gold Standard
(define-constant STANDARD-CAR u4)         ;; Climate Action Reserve
(define-constant STANDARD-VERRA u5)       ;; Verra Registry

;; Configuration constants
(define-constant MAX-CREDITS-PER-BATCH u100000)  ;; Maximum credits per batch
(define-constant MIN-PROJECT-DURATION u2190)     ;; ~15 years minimum
(define-constant VERIFICATION-VALIDITY u8760)    ;; 5 years validity
(define-constant RETIREMENT-FEE-RATE u50)        ;; 0.5% retirement fee

;; Data Variables
(define-data-var next-credit-id uint u1)
(define-data-var next-project-id uint u1)
(define-data-var total-credits-issued uint u0)
(define-data-var total-credits-retired uint u0)
(define-data-var total-projects-registered uint u0)
(define-data-var total-co2-offset uint u0) ;; in tonnes
(define-data-var registry-fees-collected uint u0)

;; Data Maps

;; Carbon credit registry with comprehensive metadata
(define-map carbon-credits
  uint
  {
    project-id: uint,
    owner: principal,
    original-issuer: principal,
    credit-amount: uint,
    co2-tonnes: uint,
    vintage-year: uint,
    issuance-date: uint,
    verification-standard: uint,
    verification-date: uint,
    verifier: principal,
    serial-number: (string-ascii 50),
    status: uint,
    retirement-date: (optional uint),
    retired-by: (optional principal),
    retirement-reason: (optional (string-ascii 200)),
    transfer-count: uint,
    metadata-uri: (string-ascii 200)
  }
)

;; Project registry with detailed information
(define-map carbon-projects
  uint
  {
    developer: principal,
    project-name: (string-ascii 100),
    project-type: uint,
    location: (string-ascii 100),
    country-code: (string-ascii 3),
    methodology: (string-ascii 50),
    start-date: uint,
    end-date: uint,
    total-credits-issued: uint,
    total-credits-retired: uint,
    estimated-annual-reduction: uint,
    project-status: uint,
    verification-standard: uint,
    last-verification: uint,
    certification-documents: (string-ascii 300),
    monitoring-report-uri: (string-ascii 200)
  }
)

;; Verifier registry and credentials
(define-map verifiers
  principal
  {
    organization-name: (string-ascii 100),
    accreditation-number: (string-ascii 50),
    standards-certified: (list 10 uint),
    verification-count: uint,
    active-since: uint,
    is-active: bool,
    reputation-score: uint,
    contact-info: (string-ascii 200)
  }
)

;; Credit ownership tracking
(define-map credit-balances
  { owner: principal, project-id: uint }
  {
    total-credits: uint,
    available-credits: uint,
    locked-credits: uint,
    retired-credits: uint
  }
)

;; Transfer history for audit trail
(define-map transfer-history
  { credit-id: uint, transfer-id: uint }
  {
    from: principal,
    to: principal,
    amount: uint,
    transfer-date: uint,
    transfer-price: (optional uint),
    transfer-reason: (optional (string-ascii 100))
  }
)

;; Retirement records for compliance
(define-map retirement-records
  uint
  {
    credit-id: uint,
    retired-by: principal,
    retirement-amount: uint,
    retirement-date: uint,
    compliance-period: (optional uint),
    beneficiary: (optional principal),
    retirement-certificate: (string-ascii 200),
    offset-claim: (string-ascii 300)
  }
)

;; Project monitoring data
(define-map project-monitoring
  { project-id: uint, monitoring-period: uint }
  {
    reporting-date: uint,
    actual-reduction: uint,
    verified-reduction: uint,
    monitoring-report: (string-ascii 200),
    verification-status: uint,
    deviation-percentage: uint
  }
)

;; Read-only functions

;; Get credit details
(define-read-only (get-credit (credit-id uint))
  (map-get? carbon-credits credit-id)
)

;; Get project details
(define-read-only (get-project (project-id uint))
  (map-get? carbon-projects project-id)
)

;; Get verifier information
(define-read-only (get-verifier (verifier principal))
  (map-get? verifiers verifier)
)

;; Get credit balance for owner and project
(define-read-only (get-credit-balance (owner principal) (project-id uint))
  (map-get? credit-balances { owner: owner, project-id: project-id })
)

;; Get total credits owned by principal across all projects
(define-read-only (get-total-credits-owned (owner principal))
  ;; This would need to iterate through all projects - simplified for demo
  (ok u0)
)

;; Check if credit is tradeable
(define-read-only (is-credit-tradeable (credit-id uint))
  (match (map-get? carbon-credits credit-id)
    credit
    (and
      (is-eq (get status credit) STATUS-VERIFIED)
      (> (get credit-amount credit) u0)
    )
    false
  )
)

;; Get registry statistics
(define-read-only (get-registry-stats)
  {
    total-credits-issued: (var-get total-credits-issued),
    total-credits-retired: (var-get total-credits-retired),
    total-projects: (var-get total-projects-registered),
    total-co2-offset: (var-get total-co2-offset),
    active-credits: (- (var-get total-credits-issued) (var-get total-credits-retired)),
    fees-collected: (var-get registry-fees-collected)
  }
)

;; Calculate retirement fee
(define-read-only (calculate-retirement-fee (credit-amount uint))
  (/ (* credit-amount RETIREMENT-FEE-RATE) u10000)
)

;; Validate project type
(define-read-only (is-valid-project-type (project-type uint))
  (and
    (>= project-type PROJECT-FORESTRY)
    (<= project-type PROJECT-DIRECT)
  )
)

;; Public functions

;; Register new carbon project
(define-public (register-project
  (project-name (string-ascii 100))
  (project-type uint)
  (location (string-ascii 100))
  (country-code (string-ascii 3))
  (methodology (string-ascii 50))
  (duration uint)
  (estimated-annual-reduction uint)
  (verification-standard uint)
  (certification-documents (string-ascii 300))
)
  (let
    (
      (project-id (var-get next-project-id))
      (developer tx-sender)
      (current-block stacks-block-height)
    )
    (if (and
      (is-valid-project-type project-type)
      (>= duration MIN-PROJECT-DURATION)
      (> estimated-annual-reduction u0)
      (>= verification-standard u1)
      (<= verification-standard u5)
    )
      (begin
        ;; Create project record
        (map-set carbon-projects project-id
          {
            developer: developer,
            project-name: project-name,
            project-type: project-type,
            location: location,
            country-code: country-code,
            methodology: methodology,
            start-date: current-block,
            end-date: (+ current-block duration),
            total-credits-issued: u0,
            total-credits-retired: u0,
            estimated-annual-reduction: estimated-annual-reduction,
            project-status: STATUS-PENDING,
            verification-standard: verification-standard,
            last-verification: u0,
            certification-documents: certification-documents,
            monitoring-report-uri: ""
          }
        )
        
        ;; Update counters
        (var-set next-project-id (+ project-id u1))
        (var-set total-projects-registered (+ (var-get total-projects-registered) u1))
        
        (ok project-id)
      )
      ERR-INVALID-PROJECT
    )
  )
)

;; Register verifier
(define-public (register-verifier
  (verifier principal)
  (organization-name (string-ascii 100))
  (accreditation-number (string-ascii 50))
  (standards-certified (list 10 uint))
  (contact-info (string-ascii 200))
)
  (if (is-eq tx-sender CONTRACT-OWNER)
    (begin
      (map-set verifiers verifier
        {
          organization-name: organization-name,
          accreditation-number: accreditation-number,
          standards-certified: standards-certified,
          verification-count: u0,
          active-since: stacks-block-height,
          is-active: true,
          reputation-score: u1000, ;; Starting score
          contact-info: contact-info
        }
      )
      (ok true)
    )
    ERR-OWNER-ONLY
  )
)

;; Issue carbon credits
(define-public (issue-credits
  (project-id uint)
  (credit-amount uint)
  (co2-tonnes uint)
  (vintage-year uint)
  (serial-number (string-ascii 50))
  (metadata-uri (string-ascii 200))
)
  (match (map-get? carbon-projects project-id)
    project
    (if (and
      (is-eq tx-sender (get developer project))
      (is-eq (get project-status project) STATUS-VERIFIED)
      (<= credit-amount MAX-CREDITS-PER-BATCH)
      (> credit-amount u0)
      (> co2-tonnes u0)
    )
      (let
        (
          (credit-id (var-get next-credit-id))
          (current-block stacks-block-height)
        )
        ;; Create credit record
        (map-set carbon-credits credit-id
          {
            project-id: project-id,
            owner: tx-sender,
            original-issuer: tx-sender,
            credit-amount: credit-amount,
            co2-tonnes: co2-tonnes,
            vintage-year: vintage-year,
            issuance-date: current-block,
            verification-standard: (get verification-standard project),
            verification-date: u0,
            verifier: tx-sender, ;; Temporary, will be updated on verification
            serial-number: serial-number,
            status: STATUS-PENDING,
            retirement-date: none,
            retired-by: none,
            retirement-reason: none,
            transfer-count: u0,
            metadata-uri: metadata-uri
          }
        )
        
        ;; Update owner balance
        (let
          (
            (balance-key { owner: tx-sender, project-id: project-id })
            (current-balance (default-to
              { total-credits: u0, available-credits: u0, locked-credits: u0, retired-credits: u0 }
              (map-get? credit-balances balance-key)
            ))
          )
          (map-set credit-balances balance-key
            (merge current-balance
              {
                total-credits: (+ (get total-credits current-balance) credit-amount),
                available-credits: (+ (get available-credits current-balance) credit-amount)
              }
            )
          )
        )
        
        ;; Update project statistics
        (map-set carbon-projects project-id
          (merge project
            {
              total-credits-issued: (+ (get total-credits-issued project) credit-amount)
            }
          )
        )
        
        ;; Update global counters
        (var-set next-credit-id (+ credit-id u1))
        (var-set total-credits-issued (+ (var-get total-credits-issued) credit-amount))
        
        (ok credit-id)
      )
      ERR-INVALID-CREDIT
    )
    ERR-NOT-FOUND
  )
)

;; Verify credits (verifier only)
(define-public (verify-credits (credit-id uint) (verification-notes (string-ascii 300)))
  (match (map-get? verifiers tx-sender)
    verifier
    (if (get is-active verifier)
      (match (map-get? carbon-credits credit-id)
        credit
        (if (is-eq (get status credit) STATUS-PENDING)
          (begin
            ;; Update credit status
            (map-set carbon-credits credit-id
              (merge credit
                {
                  status: STATUS-VERIFIED,
                  verification-date: stacks-block-height,
                  verifier: tx-sender
                }
              )
            )
            
            ;; Update verifier stats
            (map-set verifiers tx-sender
              (merge verifier
                {
                  verification-count: (+ (get verification-count verifier) u1)
                }
              )
            )
            
            (ok true)
          )
          ERR-ALREADY-VERIFIED
        )
        ERR-NOT-FOUND
      )
      ERR-INVALID-VERIFIER
    )
    ERR-INVALID-VERIFIER
  )
)

;; Transfer credits between parties
(define-public (transfer-credits
  (credit-id uint)
  (to principal)
  (amount uint)
  (transfer-price (optional uint))
)
  (match (map-get? carbon-credits credit-id)
    credit
    (if (and
      (is-eq tx-sender (get owner credit))
      (is-credit-tradeable credit-id)
      (>= (get credit-amount credit) amount)
      (> amount u0)
    )
      (let
        (
          (project-id (get project-id credit))
          (from-balance-key { owner: tx-sender, project-id: project-id })
          (to-balance-key { owner: to, project-id: project-id })
          (transfer-id (+ (get transfer-count credit) u1))
        )
        ;; Update from balance
        (match (map-get? credit-balances from-balance-key)
          from-balance
          (if (>= (get available-credits from-balance) amount)
            (begin
              (map-set credit-balances from-balance-key
                (merge from-balance
                  {
                    total-credits: (- (get total-credits from-balance) amount),
                    available-credits: (- (get available-credits from-balance) amount)
                  }
                )
              )
              
              ;; Update to balance
              (let
                (
                  (to-balance (default-to
                    { total-credits: u0, available-credits: u0, locked-credits: u0, retired-credits: u0 }
                    (map-get? credit-balances to-balance-key)
                  ))
                )
                (map-set credit-balances to-balance-key
                  (merge to-balance
                    {
                      total-credits: (+ (get total-credits to-balance) amount),
                      available-credits: (+ (get available-credits to-balance) amount)
                    }
                  )
                )
              )
              
              ;; Update credit record
              (map-set carbon-credits credit-id
                (merge credit
                  {
                    owner: to,
                    transfer-count: transfer-id
                  }
                )
              )
              
              ;; Record transfer
              (map-set transfer-history { credit-id: credit-id, transfer-id: transfer-id }
                {
                  from: tx-sender,
                  to: to,
                  amount: amount,
                  transfer-date: stacks-block-height,
                  transfer-price: transfer-price,
                  transfer-reason: none
                }
              )
              
              (ok transfer-id)
            )
            ERR-INSUFFICIENT-CREDITS
          )
          ERR-INSUFFICIENT-CREDITS
        )
      )
      ERR-INVALID-TRANSFER
    )
    ERR-NOT-FOUND
  )
)

;; Retire credits for carbon offsetting
(define-public (retire-credits
  (credit-id uint)
  (amount uint)
  (beneficiary (optional principal))
  (retirement-reason (string-ascii 200))
)
  (match (map-get? carbon-credits credit-id)
    credit
    (if (and
      (is-eq tx-sender (get owner credit))
      (is-eq (get status credit) STATUS-VERIFIED)
      (>= (get credit-amount credit) amount)
      (> amount u0)
    )
      (let
        (
          (project-id (get project-id credit))
          (balance-key { owner: tx-sender, project-id: project-id })
          (retirement-fee (calculate-retirement-fee amount))
          (net-retirement-amount (- amount retirement-fee))
          (current-block stacks-block-height)
        )
        ;; Update owner balance
        (match (map-get? credit-balances balance-key)
          balance
          (if (>= (get available-credits balance) amount)
            (begin
              (map-set credit-balances balance-key
                (merge balance
                  {
                    available-credits: (- (get available-credits balance) amount),
                    retired-credits: (+ (get retired-credits balance) net-retirement-amount)
                  }
                )
              )
              
              ;; Update credit status
              (map-set carbon-credits credit-id
                (merge credit
                  {
                    status: STATUS-RETIRED,
                    retirement-date: (some current-block),
                    retired-by: (some tx-sender),
                    retirement-reason: (some retirement-reason),
                    credit-amount: (- (get credit-amount credit) amount)
                  }
                )
              )
              
              ;; Create retirement record
              (map-set retirement-records credit-id
                {
                  credit-id: credit-id,
                  retired-by: tx-sender,
                  retirement-amount: net-retirement-amount,
                  retirement-date: current-block,
                  compliance-period: none,
                  beneficiary: beneficiary,
                  retirement-certificate: "",
                  offset-claim: retirement-reason
                }
              )
              
              ;; Update global counters
              (var-set total-credits-retired (+ (var-get total-credits-retired) net-retirement-amount))
              (var-set total-co2-offset (+ (var-get total-co2-offset) (get co2-tonnes credit)))
              (var-set registry-fees-collected (+ (var-get registry-fees-collected) retirement-fee))
              
              (ok net-retirement-amount)
            )
            ERR-INSUFFICIENT-CREDITS
          )
          ERR-INSUFFICIENT-CREDITS
        )
      )
      ERR-INVALID-CREDIT
    )
    ERR-NOT-FOUND
  )
)

