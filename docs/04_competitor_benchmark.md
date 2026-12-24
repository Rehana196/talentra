# Competitive Data Coverage Benchmark

Comparison of **Talentra** against **Naukri**, **Monster (Foundit)**, and **LinkedIn** across candidate, employer, marketplace, and platform-governance domains.

| Domain / Data Element | Naukri | Monster (Foundit) | LinkedIn | Talentra | Advantage Assessment |
|---|---|---|---|---|---|
| Core candidate profile, education, experience, skills, languages | Full | Full | Full | Full | **Match** — normalized UTF-8 multilingual taxonomy |
| Resume versions & templates | Multiple resumes | Multiple resumes | Single/uploaded | Versioned + templates + parsed body FTS | **Exceeds** Naukri/Monster/LinkedIn on versioned structured templates |
| Self-assessments & course enrolments | Partial (Naukri Campus) | Partial | Strong (LinkedIn Learning + Badges) | Modelled (`assessment`, `candidate_assessment`, `course_enrolment`) | **Matches LinkedIn**, exceeds Naukri/Monster |
| Dedicated Gig Marketplace (separate worker profile, rates, single-direction bids, external fulfilment boundary, favourite/blacklist) | Absent | Absent | Partial (Services Marketplace, no fulfilment boundary) | **Full** (`gig_marketplace.*` + non-overlap GiST exclusion) | **Strongly Exceeds** all three |
| General & blue/grey collar staffing + campus/TPO + apprentice hiring | Partial | Partial | Weak | **Full** (8 first-class `job_category` types + `placement_officer` actor) | **Strongly Exceeds** all three |
| Freelance consultant marketplace & openness gating | Absent | Absent | Recruiter seats only | **Full** (`sourcing.*` + RLS/trigger gating) | **Strongly Exceeds** all three |
| Candidate-controlled blocking enforced at DB layer | Basic company block | Basic block | User block | **Full** (`admin_security.block_list` + PostgreSQL RLS) | **Exceeds** — DB-enforced invisibility |
| Enterprise Licensing, Seat Allocation & Concurrent Device Limits | Account-level only | Account-level only | Seat-based (opaque) | **Full** (`licensing.*` + `FOR UPDATE` session lock + audit) | **Exceeds** all three |
| Append-only Wallet Ledger, Credit Consumption & Download History | Opaque credits | Opaque credits | InMail credits | **Full** (double-entry-ready append-only ledger + idempotency + reversal refs) | **Strongly Exceeds** all three |
| Multilingual UI Keys & Content Language Tracking | English-centric | Mostly English | Strong multi-language | **Full** (`ui_label`/`ui_translation` + `language_id` + fallback) | **Matches LinkedIn**, exceeds Naukri/Monster |
| Tier 3: Salary Benchmarks, Company Ratings, Trending Jobs, Feature Flags | Strong (AmbitionBox) | Partial | Strong (Salary Insights) | Modelled (`tier3_optional.*`) | **Matches** leaders with source attribution |
| **Honest Gap**: Live social graph / rich professional feed & messaging threads | Weak | Weak | **Best-in-class** | Intentionally lightweight (`community_post`, `community_reaction`) | **Falls short of LinkedIn** (out of core hiring demand scope) |
