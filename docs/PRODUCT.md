# Product

<!-- impeccable:product-schema 1 -->

## Platform

android

## Stack

One Flutter/Dart application for both farmers and extension workers, with shared authentication and role-based interfaces. Android is the initial delivery and testing target. NestJS provides six proposed independently deployable backend components, supported by PostgreSQL. Crop assessment comes from an existing image model or service behind a replaceable adapter; no model is trained in this project.

The course implementation uses two repositories: mobile and backend. A separate web portal and iOS delivery are outside the current release scope; the larger ADIP platform may add them later. The architecture change from the submitted proposal must be recorded and approved through the applicable SCM process.

## Users

- **Farmers (primary, mobile app).** Smallholder farmers with a sick or damaged crop. They are often outdoors, on a phone, and want to know what is wrong and what to do next. They sign in with a seeded phone number and password.
- **Extension workers (expert interface in the same mobile app).** Agricultural extension workers assigned to one or more woredas. Their job is to review cases referred from their own woreda and reply with advice the farmer can act on.

## Product Purpose

FarmWise lets a farmer report a crop problem with a photo and a description of the symptoms, get early feedback from an AI model, and get a reply from a local extension worker when the AI is unsure, fails, or the farmer asks for a human. Success means each saved case has a visible status and next step, preliminary AI feedback when available, and a visible expert reply when a worker responds. The application must not promise an expert response time or a diagnosis it cannot guarantee.

## Positioning

Preliminary feedback from AI when available, backed by a human expert from the farmer's own woreda when it matters, with the loop closed by an in-app notification when a worker replies. The farmer can see whether a case is awaiting assessment, referred, or answered, and what to do next.

## Operating Context

1. The farmer signs in and submits a crop photo and symptoms.
2. The case is saved before it is sent for AI assessment.
3. The AI gives preliminary feedback, or the case is referred to a worker when the result is unclear, unsupported, uncertain or failed, or when the farmer requests review.
4. A worker in the farmer's woreda reviews the case in the expert interface and saves a reply.
5. A `WorkerReplied` event creates an in-app notification for the correct farmer; repeated delivery must not create duplicates.
6. The farmer opens the notification and sees the linked case and reply.

Workers also filter their authorized cases by date and status, see pending and answered counts and average reply time, and export matching cases to Excel. The exported rows must match the filtered list.

FarmWise is the user-facing crop health product within ADIP, the Group 2 project for Software Component Design and Software Configuration Management, with the final release due 18 December 2026. ADIP remains the project and configuration-item identity; FarmWise is the product brand.

## Capabilities and Constraints

- **Components:** authentication, crop reporting, AI assessment, expert review, in-app notification, report management.
- **Access rules:** farmers see only their own cases and notifications; workers see only cases within their assigned woreda(s), as authorized by the backend. Client routing is not an authorization boundary.
- **Out of scope:** payments, marketplace, outbreak telemetry, multilingual crop guidance, weather, lessons, offline sync, SMS and email notifications, OTP sign-in. (OS push for expert replies was brought into scope by CR-004, and a server-side SMS fallback for replies by CR-005.)
- **Accounts and data:** accounts are seeded (phone and password). Use synthetic accounts and synthetic, public/licensed or properly anonymised data. No self-registration.
- **Language:** English at first release; Amharic follows later, so every screen must leave room for it.
- **Devices:** Android-first, with a proposed minimum API 24 subject to SDK and dependency verification. Test small phones (~360 dp), typical phones and wider layouts (~600 dp); iOS is not a required or verified release target.
- **Network:** online operation only. Show recoverable connection and upload errors, preserve safe retry semantics, and do not imply offline synchronisation.
- **Undecided:** exact server status enums, supported device/SDK versions, network performance targets and AI provider. See the mobile README and `docs/contracts/mobile-contracts.md` for proposed integration defaults.

## Brand Commitments

- Name: **FarmWise**. Line: "Every crop gets an answer."
- Logo: the sprouting seed mark. The gradient round icon is used only for the app icon, splash and sign-in; everywhere else uses the flat mark.
- Voice: plain, warm, honest and short. Say what happens next, never blame the farmer, and admit uncertainty ("We're not sure. We've asked an expert.").
- The FarmWise Brand Guidelines deck (2026) is the brand reference for logo use, colour and type. `DESIGN.md` adapts those conventions to the current Flutter application; differences from the deck require design-owner review.

## Evidence on Hand

- FarmWise Brand Guidelines deck and the FarmWise design canvas (logo, colour, type and spacing boards).
- One stock farmer photo from Unsplash showing rice farming in East Asia. It is a placeholder to replace with Ethiopian farmers and crops.
- No real user data, testimonials, accuracy figures or field results exist. Do not invent AI accuracy, case counts or reply times in any copy.

## Product Principles

1. **No case without a next step.** Every state tells the farmer what happens next. Give timing only when verified; show pending states without inventing deadlines.
2. **Honest about uncertainty.** AI feedback is labelled as preliminary; uncertain, unsupported or failed assessments are referred to a person instead of guessing. A farmer can also request review of a clear preliminary result.
3. **Local expertise first.** Replies come from workers in the farmer's own woreda.
4. **Private by default.** A case is visible only to its farmer and authorized workers from the relevant woreda; notifications are private to their recipient.
5. **Fast for busy people.** Farmers in a field and workers with a queue should reach the important action in one or two taps where practical; this is a usability goal, not a measured result.

## Accessibility & Inclusion

- English first, Amharic later: no text baked into images, and layouts must survive longer Amharic strings.
- Text follows the phone's font-size setting.
- Plain words over technical or scientific terms in all farmer-facing copy.

- Use at least 48 dp touch targets, meaningful semantic labels, visible focus, readable contrast and layouts that work at 200% text scaling. Do not communicate status by colour alone.
- Prepare Flutter ARB strings for future localization; English is the only required UI language in this release. Use the Gregorian calendar and agreed local-day boundaries for date filters.

## Requirements and Configuration Control

This product record defines product intent and scope, not a complete SRS or an approved backend interface. Detailed functional and non-functional requirements, acceptance criteria and traceability belong in the project requirements records, with mobile-specific references under `docs/requirements/` as those records are prepared. See `README.md`, `DESIGN.md`, `docs/design/design-conventions.md` and `docs/contracts/mobile-contracts.md` for implementation guidance. Exact API payloads, status values, test evidence and performance limits must be agreed or verified separately.

Revision status: proposed Flutter-only frontend revision, dated 2026-12-09; pending team/CCB review as applicable. It does not establish a baseline or certify implementation.
