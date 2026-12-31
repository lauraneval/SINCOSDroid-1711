# Changelog

All notable changes to this project are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and the project uses [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.0.0] - 2026-12-31

First public release.

### Added

- **Public:** sign-in, internship application with document upload (CV,
  proposal and cover letter), and the "Tanya Kami" FAQ chatbot.
- **Intern portal:** dashboard; GPS-geofenced attendance with a watermarked
  selfie and correction requests; daily logbook with drafts and revisions; leave
  and permission requests; complaints with threaded replies; evaluation archive
  and certificate download; company information and announcements; PDF and
  Excel exports; read-only archive mode for alumni.
- **Field supervisor portal:** supervised students with attendance, logbook and
  evaluation history; validation of attendance and corrections; logbook review;
  leave approvals; complaint responses; weighted final evaluations with draft
  and publish states.
- **Admin portal:** statistics dashboard, application verification, monitoring
  of every activity, final evaluations, certificate issuance with a PDF preview,
  announcements and management of the chatbot FAQ.
- **Super admin:** management of accounts, field supervisors and interns.
- In-app notifications for every role, a persistent session ("remember me")
  and an automatic sign-out when the token expires.
- Integration with the SINCOS Laravel REST API secured by Sanctum.
- Unit tests for models and formatters, and an app start-up smoke test.
- CI workflow (format, analyze, test) and a tag-driven release workflow.

[Unreleased]: https://github.com/lauraneval/SINCOSDroid-1711/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/lauraneval/SINCOSDroid-1711/releases/tag/v1.0.0
