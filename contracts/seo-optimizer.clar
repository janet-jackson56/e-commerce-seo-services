;; E-commerce SEO Services Contract
;; Optimization platform with keyword research, content strategy, and ranking tracking

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-score (err u102))

(define-map keyword-research
  { keyword-id: uint }
  {
    keyword: (string-ascii 128),
    client-site: (string-ascii 256),
    search-volume: uint,
    difficulty: uint,
    added-by: principal,
    added-at: uint
  }
)

(define-map ranking-history
  { tracking-id: uint }
  {
    keyword-id: uint,
    position: uint,
    page-url: (string-ascii 256),
    recorded-at: uint
  }
)

(define-map technical-audits
  { audit-id: uint }
  {
    client-site: (string-ascii 256),
    auditor: principal,
    seo-score: uint,
    issues-found: uint,
    issues-resolved: uint,
    audit-date: uint
  }
)

(define-data-var keyword-nonce uint u0)
(define-data-var tracking-nonce uint u0)
(define-data-var audit-nonce uint u0)

(define-read-only (get-keyword (keyword-id uint))
  (ok (map-get? keyword-research { keyword-id: keyword-id }))
)

(define-read-only (get-ranking (tracking-id uint))
  (ok (map-get? ranking-history { tracking-id: tracking-id }))
)

(define-read-only (get-audit (audit-id uint))
  (ok (map-get? technical-audits { audit-id: audit-id }))
)

(define-public (add-keyword
  (keyword (string-ascii 128))
  (client-site (string-ascii 256))
  (search-volume uint)
  (difficulty uint))
  (let
    (
      (keyword-id (+ (var-get keyword-nonce) u1))
    )
    (asserts! (<= difficulty u100) err-invalid-score)
    (map-set keyword-research
      { keyword-id: keyword-id }
      {
        keyword: keyword,
        client-site: client-site,
        search-volume: search-volume,
        difficulty: difficulty,
        added-by: tx-sender,
        added-at: burn-block-height
      }
    )
    (var-set keyword-nonce keyword-id)
    (ok keyword-id)
  )
)

(define-public (track-ranking
  (keyword-id uint)
  (position uint)
  (page-url (string-ascii 256)))
  (let
    (
      (tracking-id (+ (var-get tracking-nonce) u1))
    )
    (asserts! (is-some (map-get? keyword-research { keyword-id: keyword-id })) err-not-found)
    (map-set ranking-history
      { tracking-id: tracking-id }
      {
        keyword-id: keyword-id,
        position: position,
        page-url: page-url,
        recorded-at: burn-block-height
      }
    )
    (var-set tracking-nonce tracking-id)
    (ok tracking-id)
  )
)

(define-public (conduct-audit
  (client-site (string-ascii 256))
  (seo-score uint)
  (issues-found uint)
  (issues-resolved uint))
  (let
    (
      (audit-id (+ (var-get audit-nonce) u1))
    )
    (asserts! (<= seo-score u100) err-invalid-score)
    (map-set technical-audits
      { audit-id: audit-id }
      {
        client-site: client-site,
        auditor: tx-sender,
        seo-score: seo-score,
        issues-found: issues-found,
        issues-resolved: issues-resolved,
        audit-date: burn-block-height
      }
    )
    (var-set audit-nonce audit-id)
    (ok audit-id)
  )
)

