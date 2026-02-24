;; title: lgtm-rubber-stamp-guilt-coefficient
;; version: 1.0.0
;; summary: Measures how thoroughly you reviewed before clicking approve
;; description: This contract tracks review thoroughness and calculates guilt coefficients
;;              for superficial approvals (you just scrolled, didn't you?)

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-REVIEW-NOT-FOUND (err u201))
(define-constant ERR-INVALID-INPUT (err u202))
(define-constant ERR-PR-NOT-FOUND (err u203))
(define-constant ERR-ALREADY-APPROVED (err u204))
(define-constant ERR-INSUFFICIENT-DATA (err u205))

;; Contract constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant MIN-REVIEW-TIME u60) ;; 60 seconds minimum
(define-constant MIN-SCROLL-DEPTH u50) ;; 50% minimum scroll
(define-constant MIN-FILES-VIEWED u3) ;; minimum 3 files
(define-constant MAX-GUILT-SCORE u100)
(define-constant EXCELLENT-THRESHOLD u20)
(define-constant GOOD-THRESHOLD u40)
(define-constant POOR-THRESHOLD u70)

;; Data variables
(define-data-var total-reviews uint u0)
(define-data-var total-approvals uint u0)
(define-data-var guilty-approvals uint u0)
(define-data-var thorough-reviews uint u0)

;; Data structures
(define-map review-sessions
  { session-id: uint }
  {
    pr-id: (string-ascii 100),
    reviewer: principal,
    time-spent: uint,
    scroll-depth: uint,
    files-examined: uint,
    comments-made: uint,
    approved: bool,
    guilt-score: uint,
    timestamp: uint
  }
)

(define-map reviewer-credibility
  { reviewer: principal }
  {
    total-reviews: uint,
    thorough-count: uint,
    rubber-stamp-count: uint,
    average-guilt: uint,
    credibility-score: uint,
    last-review: uint
  }
)

(define-map pr-review-quality
  { pr-id: (string-ascii 100) }
  {
    total-reviewers: uint,
    average-time-spent: uint,
    average-guilt: uint,
    approval-count: uint,
    quality-rating: uint
  }
)

(define-map pr-reviewer-sessions
  { pr-id: (string-ascii 100), reviewer: principal }
  { 
    session-count: uint,
    total-time: uint,
    has-approved: bool
  }
)

;; Private functions

(define-private (calculate-guilt-coefficient (time-spent uint) (scroll-depth uint) (files-examined uint))
  (let
    (
      (time-factor (if (< time-spent MIN-REVIEW-TIME)
        u40
        (if (< time-spent u180) u20 u0)
      ))
      (scroll-factor (if (< scroll-depth MIN-SCROLL-DEPTH)
        u35
        (if (< scroll-depth u80) u15 u0)
      ))
      (files-factor (if (< files-examined MIN-FILES-VIEWED)
        u25
        (if (< files-examined u5) u10 u0)
      ))
      (total-guilt (+ time-factor (+ scroll-factor files-factor)))
    )
    (if (<= total-guilt MAX-GUILT-SCORE)
      total-guilt
      MAX-GUILT-SCORE
    )
  )
)

(define-private (calculate-credibility (thorough uint) (rubber-stamps uint))
  (let
    (
      (total (+ thorough rubber-stamps))
      (thorough-percentage (if (> total u0)
        (/ (* thorough u100) total)
        u50
      ))
    )
    thorough-percentage
  )
)

(define-private (is-thorough-review (guilt-score uint))
  (<= guilt-score EXCELLENT-THRESHOLD)
)

(define-private (is-rubber-stamp (guilt-score uint))
  (>= guilt-score POOR-THRESHOLD)
)

(define-private (update-global-metrics (guilt-score uint) (approved bool))
  (begin
    (var-set total-reviews (+ (var-get total-reviews) u1))
    (if approved
      (begin
        (var-set total-approvals (+ (var-get total-approvals) u1))
        (if (is-rubber-stamp guilt-score)
          (var-set guilty-approvals (+ (var-get guilty-approvals) u1))
          true
        )
      )
      true
    )
    (if (is-thorough-review guilt-score)
      (var-set thorough-reviews (+ (var-get thorough-reviews) u1))
      true
    )
    true
  )
)

;; Public functions

(define-public (record-review (pr-id (string-ascii 100)) (time-spent uint) (scroll-depth uint) (files-examined uint))
  (let
    (
      (session-id (var-get total-reviews))
      (reviewer tx-sender)
      (guilt-score (calculate-guilt-coefficient time-spent scroll-depth files-examined))
      (current-time stacks-block-height)
      (existing-credibility (default-to
        { total-reviews: u0, thorough-count: u0, rubber-stamp-count: u0, average-guilt: u50, credibility-score: u50, last-review: u0 }
        (map-get? reviewer-credibility { reviewer: reviewer })
      ))
      (existing-pr-quality (default-to
        { total-reviewers: u0, average-time-spent: u0, average-guilt: u0, approval-count: u0, quality-rating: u0 }
        (map-get? pr-review-quality { pr-id: pr-id })
      ))
      (pr-session (default-to
        { session-count: u0, total-time: u0, has-approved: false }
        (map-get? pr-reviewer-sessions { pr-id: pr-id, reviewer: reviewer })
      ))
    )
    
    ;; Validate inputs
    (asserts! (and (> time-spent u0) (<= scroll-depth u100) (> files-examined u0)) ERR-INVALID-INPUT)
    
    ;; Store review session
    (map-set review-sessions
      { session-id: session-id }
      {
        pr-id: pr-id,
        reviewer: reviewer,
        time-spent: time-spent,
        scroll-depth: scroll-depth,
        files-examined: files-examined,
        comments-made: u0,
        approved: false,
        guilt-score: guilt-score,
        timestamp: current-time
      }
    )
    
    ;; Update reviewer credibility
    (let
      (
        (new-total-reviews (+ (get total-reviews existing-credibility) u1))
        (new-thorough (if (is-thorough-review guilt-score)
          (+ (get thorough-count existing-credibility) u1)
          (get thorough-count existing-credibility)
        ))
        (new-rubber-stamps (if (is-rubber-stamp guilt-score)
          (+ (get rubber-stamp-count existing-credibility) u1)
          (get rubber-stamp-count existing-credibility)
        ))
        (new-avg-guilt (/ (+ (* (get average-guilt existing-credibility) (get total-reviews existing-credibility)) guilt-score) new-total-reviews))
      )
      (map-set reviewer-credibility
        { reviewer: reviewer }
        {
          total-reviews: new-total-reviews,
          thorough-count: new-thorough,
          rubber-stamp-count: new-rubber-stamps,
          average-guilt: new-avg-guilt,
          credibility-score: (calculate-credibility new-thorough new-rubber-stamps),
          last-review: current-time
        }
      )
    )
    
    ;; Update PR review quality
    (let
      (
        (is-new-reviewer (is-eq (get session-count pr-session) u0))
        (new-reviewer-count (if is-new-reviewer
          (+ (get total-reviewers existing-pr-quality) u1)
          (get total-reviewers existing-pr-quality)
        ))
        (new-total-time (+ (get average-time-spent existing-pr-quality) time-spent))
        (new-avg-guilt (if (> new-reviewer-count u0)
          (/ (+ (* (get average-guilt existing-pr-quality) (get total-reviewers existing-pr-quality)) guilt-score) new-reviewer-count)
          guilt-score
        ))
      )
      (map-set pr-review-quality
        { pr-id: pr-id }
        {
          total-reviewers: new-reviewer-count,
          average-time-spent: (if (> new-reviewer-count u0) (/ new-total-time new-reviewer-count) time-spent),
          average-guilt: new-avg-guilt,
          approval-count: (get approval-count existing-pr-quality),
          quality-rating: (if (<= new-avg-guilt EXCELLENT-THRESHOLD) u5 (if (<= new-avg-guilt GOOD-THRESHOLD) u3 u1))
        }
      )
    )
    
    ;; Update PR reviewer sessions
    (map-set pr-reviewer-sessions
      { pr-id: pr-id, reviewer: reviewer }
      {
        session-count: (+ (get session-count pr-session) u1),
        total-time: (+ (get total-time pr-session) time-spent),
        has-approved: (get has-approved pr-session)
      }
    )
    
    ;; Update global metrics
    (update-global-metrics guilt-score false)
    (ok session-id)
  )
)

(define-public (approve-pr (session-id uint))
  (let
    (
      (session (unwrap! (map-get? review-sessions { session-id: session-id }) ERR-REVIEW-NOT-FOUND))
      (reviewer (get reviewer session))
      (pr-id (get pr-id session))
    )
    (asserts! (is-eq tx-sender reviewer) ERR-NOT-AUTHORIZED)
    (asserts! (not (get approved session)) ERR-ALREADY-APPROVED)
    
    ;; Update session to approved
    (map-set review-sessions
      { session-id: session-id }
      (merge session { approved: true })
    )
    
    ;; Update PR quality metrics
    (let
      (
        (pr-quality (unwrap! (map-get? pr-review-quality { pr-id: pr-id }) ERR-PR-NOT-FOUND))
      )
      (map-set pr-review-quality
        { pr-id: pr-id }
        (merge pr-quality { approval-count: (+ (get approval-count pr-quality) u1) })
      )
    )
    
    ;; Update global approval stats
    (update-global-metrics (get guilt-score session) true)
    (ok true)
  )
)

;; Read-only functions

(define-read-only (get-review-session (session-id uint))
  (ok (map-get? review-sessions { session-id: session-id }))
)

(define-read-only (get-reviewer-credibility (reviewer principal))
  (ok (map-get? reviewer-credibility { reviewer: reviewer }))
)

(define-read-only (get-pr-quality (pr-id (string-ascii 100)))
  (ok (map-get? pr-review-quality { pr-id: pr-id }))
)

(define-read-only (calculate-guilt-score (pr-id (string-ascii 100)) (reviewer principal))
  (let
    (
      (session-data (unwrap! (map-get? pr-reviewer-sessions { pr-id: pr-id, reviewer: reviewer }) ERR-INSUFFICIENT-DATA))
    )
    (ok (get total-time session-data))
  )
)

(define-read-only (get-global-metrics)
  (ok {
    total-reviews: (var-get total-reviews),
    total-approvals: (var-get total-approvals),
    guilty-approvals: (var-get guilty-approvals),
    thorough-reviews: (var-get thorough-reviews),
    rubber-stamp-rate: (if (> (var-get total-approvals) u0)
      (/ (* (var-get guilty-approvals) u100) (var-get total-approvals))
      u0
    )
  })
)

(define-read-only (is-credible-reviewer (reviewer principal))
  (let
    (
      (credibility (unwrap! (map-get? reviewer-credibility { reviewer: reviewer }) ERR-NOT-AUTHORIZED))
    )
    (ok (>= (get credibility-score credibility) u60))
  )
)
