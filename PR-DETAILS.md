## Overview

This PR introduces two smart contracts that bring transparency and accountability to code review culture by tracking review quality metrics on the Stacks blockchain.

## What's Changed

### New Smart Contracts

#### 1. `nitpick-to-actual-issue-ratio.clar` (253 lines)
Analyzes the balance between superficial style comments and substantive technical feedback.

**Core Features:**
- Records review comments with categorization (nitpick vs. substantial issue)
- Calculates reviewer reputation scores based on feedback quality
- Tracks PR-level quality metrics
- Maintains global statistics across all reviews
- Provides ratio calculations and quality assessments

**Key Functions:**
- `submit-comment`: Record a review comment with classification
- `get-reviewer-stats`: Retrieve reviewer's performance metrics
- `get-pr-metrics`: Get quality scores for specific PRs
- `calculate-nitpick-ratio`: Compute reviewer's nitpick percentage
- `get-reviewer-reputation`: Check reviewer's reputation score

#### 2. `lgtm-rubber-stamp-guilt-coefficient.clar` (334 lines)
Measures review thoroughness by tracking time, depth, and engagement before approval.

**Core Features:**
- Records review sessions with time spent, scroll depth, and files examined
- Calculates guilt coefficients for superficial approvals
- Tracks reviewer credibility over time
- Maintains PR-level review quality metrics
- Identifies rubber-stamp vs. thorough reviews

**Key Functions:**
- `record-review`: Log a review session with engagement metrics
- `approve-pr`: Mark a PR as approved after review
- `get-reviewer-credibility`: Retrieve reviewer's credibility score
- `get-pr-quality`: Get quality metrics for a specific PR
- `is-credible-reviewer`: Check if reviewer meets credibility threshold

## Technical Details

### Contract Architecture

Both contracts follow clean Clarity patterns:
- Error handling with specific error codes
- Data validation on all inputs
- Efficient data structures using maps
- Private helper functions for calculations
- Read-only functions for queries

### Data Structures

**Nitpick Contract:**
- `comments`: Individual comment records
- `reviewer-stats`: Per-reviewer aggregated metrics
- `pr-metrics`: Per-PR quality scores
- `pr-reviewers`: Reviewer-PR relationship tracking

**Guilt Coefficient Contract:**
- `review-sessions`: Individual review session records
- `reviewer-credibility`: Long-term reviewer credibility scores
- `pr-review-quality`: Aggregated PR quality metrics
- `pr-reviewer-sessions`: Session tracking per reviewer-PR pair

### Scoring Algorithms

**Reputation Score (Nitpick Contract):**
- Weighted calculation favoring substantial issues over nitpicks
- Issue weight: 5x, Nitpick weight: 1x
- Scale: 0-100, where higher is better

**Guilt Coefficient (Guilt Contract):**
- Time factor: Penalizes reviews under 60 seconds
- Scroll factor: Penalizes reviews with <50% scroll depth
- Files factor: Penalizes reviews examining <3 files
- Scale: 0-100, where lower is better

## Quality Assurance

- ✅ Syntax validation passed with `clarinet check`
- ✅ Both contracts compile without errors
- ✅ 12 warnings (expected for user input validation)
- ✅ Clean code structure with proper documentation
- ✅ Comprehensive error handling

## Use Cases

### Team Analytics
Track and improve code review culture with objective metrics.

### Performance Reviews
Data-driven insights into reviewer contributions and quality.

### Process Improvement
Identify patterns of superficial vs. thorough reviews.

### Gamification
Encourage quality reviews through transparent reputation scoring.

### Trust Networks
Build reviewer credibility scores for open-source communities.

## Breaking Changes

None - this is the initial implementation.

## Migration Guide

Not applicable for initial release.

## Testing Recommendations

When testing these contracts:

1. Test nitpick vs. substantial issue classification
2. Verify reputation score calculations
3. Test guilt coefficient with various time/depth combinations
4. Validate credibility score updates
5. Ensure proper error handling for edge cases
6. Test concurrent reviews from multiple reviewers

## Future Enhancements

Potential improvements for future iterations:
- Integration with GitHub API for automated data collection
- Advanced analytics and trend visualization
- Team-level aggregate metrics
- Reviewer badges and achievements
- Cross-contract interactions for holistic quality scores

## Notes

- All metrics are stored on-chain for transparency
- No cross-contract calls or trait usage (as per requirements)
- Contracts are independent and can be deployed separately
- Data is immutable once recorded (by design)

## Checklist

- [x] Contracts syntactically valid
- [x] Error handling implemented
- [x] Documentation comments added
- [x] No cross-contract dependencies
- [x] Clean Clarity syntax throughout
- [x] Both contracts exceed 150 lines
- [x] `clarinet check` passes

## Related Issues

This implementation addresses the need for objective, transparent metrics in code review culture.
