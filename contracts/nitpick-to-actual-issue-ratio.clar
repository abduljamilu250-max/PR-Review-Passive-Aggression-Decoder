;; title: nitpick-to-actual-issue-ratio
;; version: 1.0.0
;; summary: Tracks and analyzes the ratio of nitpick comments to substantial issues in PR reviews
;; description: This contract compares bikeshedding about semicolons vs catching actual logic bugs
;;              It maintains metrics for reviewers and pull requests to promote quality feedback

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-COMMENT-NOT-FOUND (err u101))
(define-constant ERR-INVALID-INPUT (err u102))
(define-constant ERR-PR-NOT-FOUND (err u103))
(define-constant ERR-ALREADY-EXISTS (err u104))
(define-constant ERR-ZERO-DIVISION (err u105))

;; Contract constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant MAX-COMMENT-LENGTH u500)
(define-constant MIN-REVIEW-SCORE u0)
(define-constant MAX-REVIEW-SCORE u100)
(define-constant NITPICK-WEIGHT u1)
(define-constant ISSUE-WEIGHT u5)

;; Data variables
(define-data-var total-comments uint u0)
(define-data-var total-prs uint u0)
(define-data-var total-nitpicks uint u0)
(define-data-var total-issues uint u0)

;; Data structures
(define-map comments
  { comment-id: uint }
  {
    pr-id: (string-ascii 100),
    reviewer: principal,
    content: (string-ascii 500),
    is-nitpick: bool,
    timestamp: uint,
    severity: uint
  }
)

(define-map reviewer-stats
  { reviewer: principal }
  {
    total-comments: uint,
    nitpick-count: uint,
    issue-count: uint,
    reputation-score: uint,
    last-review-time: uint
  }
)

(define-map pr-metrics
  { pr-id: (string-ascii 100) }
  {
    total-comments: uint,
    nitpick-count: uint,
    issue-count: uint,
    reviewer-count: uint,
    quality-score: uint
  }
)

(define-map pr-reviewers
  { pr-id: (string-ascii 100), reviewer: principal }
  { has-reviewed: bool }
)

;; Private functions

(define-private (calculate-reputation (nitpicks uint) (issues uint))
  (let
    (
      (total-points (+ (* nitpicks NITPICK-WEIGHT) (* issues ISSUE-WEIGHT)))
      (issue-percentage (if (> total-points u0)
        (/ (* issues u100) (+ nitpicks issues))
        u50
      ))
    )
    (if (<= issue-percentage u100)
      issue-percentage
      MAX-REVIEW-SCORE
    )
  )
)

(define-private (calculate-pr-quality (nitpicks uint) (issues uint))
  (let
    (
      (total (+ nitpicks issues))
      (issue-ratio (if (> total u0)
        (/ (* issues u100) total)
        u0
      ))
    )
    issue-ratio
  )
)

(define-private (update-global-stats (is-nitpick bool))
  (begin
    (var-set total-comments (+ (var-get total-comments) u1))
    (if is-nitpick
      (var-set total-nitpicks (+ (var-get total-nitpicks) u1))
      (var-set total-issues (+ (var-get total-issues) u1))
    )
    true
  )
)

;; Public functions

(define-public (submit-comment (pr-id (string-ascii 100)) (content (string-ascii 500)) (is-nitpick bool))
  (let
    (
      (comment-id (var-get total-comments))
      (reviewer tx-sender)
      (current-time stacks-block-height)
      (severity (if is-nitpick u1 u3))
      (existing-stats (default-to 
        { total-comments: u0, nitpick-count: u0, issue-count: u0, reputation-score: u50, last-review-time: u0 }
        (map-get? reviewer-stats { reviewer: reviewer })
      ))
      (existing-pr (default-to
        { total-comments: u0, nitpick-count: u0, issue-count: u0, reviewer-count: u0, quality-score: u0 }
        (map-get? pr-metrics { pr-id: pr-id })
      ))
      (has-reviewed (default-to false (get has-reviewed (map-get? pr-reviewers { pr-id: pr-id, reviewer: reviewer }))))
    )
    ;; Store comment
    (map-set comments
      { comment-id: comment-id }
      {
        pr-id: pr-id,
        reviewer: reviewer,
        content: content,
        is-nitpick: is-nitpick,
        timestamp: current-time,
        severity: severity
      }
    )
    
    ;; Update reviewer stats
    (let
      (
        (new-nitpick-count (if is-nitpick (+ (get nitpick-count existing-stats) u1) (get nitpick-count existing-stats)))
        (new-issue-count (if is-nitpick (get issue-count existing-stats) (+ (get issue-count existing-stats) u1)))
      )
      (map-set reviewer-stats
        { reviewer: reviewer }
        {
          total-comments: (+ (get total-comments existing-stats) u1),
          nitpick-count: new-nitpick-count,
          issue-count: new-issue-count,
          reputation-score: (calculate-reputation new-nitpick-count new-issue-count),
          last-review-time: current-time
        }
      )
    )
    
    ;; Update PR metrics
    (let
      (
        (new-pr-nitpick (if is-nitpick (+ (get nitpick-count existing-pr) u1) (get nitpick-count existing-pr)))
        (new-pr-issue (if is-nitpick (get issue-count existing-pr) (+ (get issue-count existing-pr) u1)))
        (new-reviewer-count (if has-reviewed (get reviewer-count existing-pr) (+ (get reviewer-count existing-pr) u1)))
      )
      (map-set pr-metrics
        { pr-id: pr-id }
        {
          total-comments: (+ (get total-comments existing-pr) u1),
          nitpick-count: new-pr-nitpick,
          issue-count: new-pr-issue,
          reviewer-count: new-reviewer-count,
          quality-score: (calculate-pr-quality new-pr-nitpick new-pr-issue)
        }
      )
    )
    
    ;; Mark reviewer as having reviewed this PR
    (map-set pr-reviewers
      { pr-id: pr-id, reviewer: reviewer }
      { has-reviewed: true }
    )
    
    ;; Update global statistics
    (update-global-stats is-nitpick)
    (ok comment-id)
  )
)

(define-public (update-comment-severity (comment-id uint) (new-severity uint))
  (let
    (
      (comment (unwrap! (map-get? comments { comment-id: comment-id }) ERR-COMMENT-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (get reviewer comment)) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= new-severity u1) (<= new-severity u5)) ERR-INVALID-INPUT)
    (ok (map-set comments
      { comment-id: comment-id }
      (merge comment { severity: new-severity })
    ))
  )
)

;; Read-only functions

(define-read-only (get-comment (comment-id uint))
  (ok (map-get? comments { comment-id: comment-id }))
)

(define-read-only (get-reviewer-stats (reviewer principal))
  (ok (map-get? reviewer-stats { reviewer: reviewer }))
)

(define-read-only (get-pr-metrics (pr-id (string-ascii 100)))
  (ok (map-get? pr-metrics { pr-id: pr-id }))
)

(define-read-only (get-global-stats)
  (ok {
    total-comments: (var-get total-comments),
    total-prs: (var-get total-prs),
    total-nitpicks: (var-get total-nitpicks),
    total-issues: (var-get total-issues),
    global-ratio: (if (> (var-get total-comments) u0)
      (/ (* (var-get total-issues) u100) (var-get total-comments))
      u0
    )
  })
)

(define-read-only (calculate-nitpick-ratio (reviewer principal))
  (let
    (
      (stats (unwrap! (map-get? reviewer-stats { reviewer: reviewer }) ERR-NOT-AUTHORIZED))
      (total (+ (get nitpick-count stats) (get issue-count stats)))
    )
    (if (> total u0)
      (ok (/ (* (get nitpick-count stats) u100) total))
      ERR-ZERO-DIVISION
    )
  )
)

(define-read-only (get-reviewer-reputation (reviewer principal))
  (let
    (
      (stats (unwrap! (map-get? reviewer-stats { reviewer: reviewer }) ERR-NOT-AUTHORIZED))
    )
    (ok (get reputation-score stats))
  )
)
