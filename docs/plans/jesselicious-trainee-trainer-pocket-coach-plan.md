# Jesselicious Trainee, Trainer, Sync, and Pocket Coach Plan

**Status:** Iteration 4; proposed architecture plan; not authorized for implementation
**Prepared:** 2026-12-08
**Replaces for planning purposes:** `docs/plans/archive/system_specification_v19_0_gymmane_fork_trainee_app_zero_retention_trainer_ecosystem.md`
**Inputs considered:** the v19 ecosystem specification, `docs/server-architecture.md`, `docs/plans/feature-implementation-roadmap.md`, the existing Jesselicious Flutter app and Dart self-host server, Royal Fitness, GymCoach, Endurance Coach, Personal Trainer Skill, Strength Training Coach, AI Gym Coach, Gym AI Trainer, and AI Fitness Planner.

## 1. Purpose

Define a Jesselicious-native trainer ecosystem without weakening its local-first, inclusive, privacy-preserving core.

This plan:

- Treats Jesselicious as the target product in every section.
- Keeps all existing local functionality usable without an account or network.
- Adds optional same-account sync before trainer sharing.
- Defines a real trainer-trainee relationship with scoped consent and revocation.
- Defines Pocket Trainer as a modular coaching system, not a single generic chatbot.
- Reuses implemented Jesselicious routines, nutrition, recovery, logs, mood, period, readiness, debrief, evidence, and draft-approval foundations.
- Corrects and narrows claims in the v19 source that are over-specific, unverified, infeasible, or too early.
- Does not implement any feature, schema, server, or cryptographic protocol.

## 2. Product principles

1. **Offline-first remains the default.** Every core Jesselicious workflow must continue without an account, trainer, AI provider, or cloud endpoint.
2. **Network use is opt-in per purpose.** Same-account backup, trainer sharing, external AI, marketplace discovery, and telemetry are independent decisions.
3. **The trainee owns the relationship and data.** Julia can receive only the data Diana explicitly grants for a named purpose and duration.
4. **No silent plan mutation.** Human-trainer and Pocket Trainer changes enter an inbox as validated drafts. Diana reviews, edits, accepts, or dismisses them.
5. **Server authority is limited to coordination.** The server authenticates, authorizes, relays, versions, and audits access. Jesselicious remains authoritative for local editing.
6. **Zero permanent trainer copy where feasible.** A live trainer session should request and display a time-limited view, not create an unrestricted trainer-owned copy. This is a product policy, not an absolute defense against screenshots or manual copying.
7. **One coaching profile, multiple coach packs.** Goals, constraints, schedule, equipment, evidence rules, and consent are shared. Strength, endurance, nutrition, return-to-training, and biomarker packs consume the relevant subsets.
8. **Recommendations remain coaching, not diagnosis.** Biomarker, supplement, injury, and health-adjacent features require explicit expert validation and non-diagnostic boundaries.
9. **Gender/body art are descriptive only.** Coaching and calculations branch on measurements, objectives, history, constraints, and declared preferences, not gender or body-art selection.
10. **Evidence is inspectable.** Advice distinguishes recorded facts, derived facts, assumptions, inference, trainer judgment, and cited evidence.
11. **Capabilities are additive.** A user may be a trainee, trainer, both, or neither without a rigid account-type fork.
12. **A server deployment must fail safely.** If it is unavailable, the mobile app continues locally and shows a truthful sync state.
13. **Diana has one coaching authority at a time.** She chooses Pocket Trainer or an accepted real trainer. Switching authority pauses or ends the previous source for plan changes.
14. **Spain/Catalonia is the first launch market.** Its verified legal/product policy pack is a release constraint, not optional research. Later regions receive versioned policy packs.
15. **Account sync precedes trainer relationships.** A relationship prototype must prove zero access, then scoped access, then complete removal of access.

## 3. Critical evaluation of the v19 source

The v19 document contributes useful direction but is not accepted as an implementation truth.

### 3.1 Retain

- Granular, default-off sharing by data category.
- Explicit confirmation at the point a sensitive category starts leaving the device.
- Purpose, recipient, fields, duration, and revocation shown before consent.
- Separate controls for trainer sharing and external AI.
- A trainee-owned inbox for proposed plan adjustments.
- Data minimization, versioned consent, and immediate revocation.
- Ephemeral trainer sessions and minimized coaching patches.
- Clear distinction between platform, trainer, and AI-provider responsibilities.
- Incident logging, rate limiting, replay protection, migration planning, and test matrices.
- Source-level validation before a generated plan or patch can be applied.
- Trainer verification as a distinct trust layer, with evidence and expiry.

### 3.2 Retain but redesign

| V19 idea | Jesselicious redesign |
|---|---|
| Per-category E2EE bucket model | Keep category-scoped encryption, but begin with a simpler field-scoped snapshot contract. Add per-bucket key hierarchies only when trainer sharing requires them. |
| Zero-retention trainer app | State a no-server-copy/no-durable-trainer-app-copy policy. Do not claim prevention of screenshots, camera capture, exports by other software, or human memory. |
| Pseudonymous relationship handshake | Keep relationship-scoped aliases and public-key exchange as an option, but do not hide required billing/account identity from the server without a threat model that justifies it. |
| Fourteen-day reminder reset | Use periodic consent review, but avoid implying that elapsed time re-authorizes consent. A reminder expiry is not a legal or security token. |
| PostgreSQL relay | The Jesselicious cloud target remains PHP/MariaDB unless a documented hosting spike demonstrates that it cannot meet isolation, jobs, and query requirements. |
| Separate trainer app/backend agents | Use one governed protocol and product model, with separate trainee, trainer-console, and server workstreams. Do not create three independently evolving schemas. |
| JWT-only auth | Use server-managed sessions plus short-lived access credentials; select the transport token mechanism during the security design phase. |
| Seven fixed data buckets | Use versioned data domains, allowing narrower fields and coach-pack-specific views. |
| SQLite DDL | Jesselicious currently stores local state through `SharedPreferences`/JSON. Do not force a full SQLite migration before the first sync slice. |

### 3.3 Reject or defer

- Copying detailed Spain/Catalonia law directly into code without review. The Spain/Catalonia baseline is mandatory for the first launch, but exact age, consent, trainer-credential, retention, commercial, and breach duties require qualified review for the actual operator and business model.
- Hard-coding trainer age, consent age, retention, invoice, credential, and breach periods as universal law.
- “GymMane fork untouched” architecture. Jesselicious is its own evolved app with existing state mixins and UI.
- Client-side JWT generation, client-held shared encryption secrets, or public browser encryption secrets.
- Requiring a public marketplace, payment flow, or blog during the closed pilot. Public commercial trainer collaboration later requires verification and the commercial surfaces that give the trainer product its value.
- Raw biometric/biomarker interpretation as a launch dependency.
- Medical diagnosis, treatment, disease-management, or therapist-like claims.
- A separate AI provider call for every coaching feature. Deterministic local logic comes first.
- Provider-specific Gemini-only storage on a user record.
- Claiming RAM-only handling as an enforceable privacy control on arbitrary trainer devices.
- Public-sharing defaults, automatic health-data sync, or model access to all local history.
- A required user-operated self-host deployment. The existing Dart server remains a development/reference harness until Jesselicious.com is production-ready.

## 4. Current Jesselicious baseline

The replacement plan builds on current code rather than redesigning it.

### 4.1 Trainee application

`FitState` composes domain mixins covering:

- Profile and settings
- Routines, schedules, workout sessions, and progression
- Exercise catalog and custom media
- Statistics, goals, and records
- Nutrition, meal plans, recipes, batches, water, and supplements
- Measurements, progress photos, notes, and moments
- Mood and period tracking
- Recovery, sleep/energy context, steps, and Health Connect data
- Reports, imports, exports, backups, and reminders

The state is persisted through `Store` as versionable JSON. Current platform behavior includes:

- Local `SharedPreferences` storage by default.
- A self-host-style web transport in `ServerLink`, retained as a current development/reference integration point.
- Whole-state revisions and conflict detection for the current browser/server mode.
- A sync package with list/map merge behavior and ZIP/phone transfer.
- No current trainer relationship, trainer authorization, account capability, or scoped sharing model.

### 4.2 Existing development/reference server

The Dart server provides:

- Optional per-person spaces.
- Password/session login.
- `GET`/`PUT` state endpoints.
- Revision conflict detection.
- Media storage.
- Phone ZIP scan/export.
- Local history.
- Web app hosting.

This remains a useful local development/reference baseline. It is not the production Jesselicious.com architecture and is not suitable for:

- Multi-tenant external accounts.
- Trainer-to-trainee authorization.
- Granular field sharing.
- Server-side patch inboxes.
- Immutable audit events.
- Subscription/marketplace flows.
- Encrypted domain synchronization.
- Reliable multi-device entity-level conflict resolution.

### 4.3 Completed roadmap foundations

The ecosystem must reuse rather than duplicate:

- Grounded home insight.
- Validated routine draft.
- Weekly coaching debrief.
- Training/rest-day nutrition.
- Mood and period logging.
- Curated evidence work.
- Planned backup/import preflight.
- Planned readiness/return-to-training guidance.
- Scanner and local nutrition foundations.

## 5. Target experience

### 5.1 Diana: trainee

Diana installs Jesselicious and can use the complete app without registering. She may:

- Track training, nutrition, recovery, mood, period, and goals locally.
- Use deterministic debriefs and plan drafts.
- Connect a Pocket Trainer without cloud sync.
- Enable optional same-account sync.
- Invite or be invited by Julia.
- Preview Julia's public identity and verification state.
- Approve separate sharing scopes.
- Choose a time window and purpose.
- Revoke one scope or the complete relationship.
- Choose either Pocket Trainer or Julia as the authoritative source for proposed plan changes. Switching authority pauses or ends the previous source.
- Review, edit, accept, or reject every plan patch.
- Export or delete local and server data.
- Continue using Jesselicious after ending the relationship.

### 5.2 Julia: trainer

Julia can:

- Create a trainer profile and submit verification evidence.
- Invite a trainee or accept an invitation.
- See a relationship roster only after authorization.
- Request specific data domains.
- Receive a minimized, time-limited view.
- Use an approved AI drafting aid while remaining responsible for the result. Every resulting proposal must show `AI-assisted; reviewed by Julia`.
- Draft a coaching update or plan patch.
- Send only the approved patch and its rationale.
- See whether the trainee accepted, edited, or dismissed it.
- Revoke, pause, or transfer no data outside the app.

Julia cannot:

- Enumerate or read trainees not linked to her.
- Widen a relationship's scope.
- Read a denied domain.
- Edit Diana's historical logs.
- Force a plan mutation.
- Upload or export raw trainee data by default.
- Call AI on shared data without an approved provider, relationship policy, exact scope, and Diana's disclosure/consent where required.
- Present AI-assisted output as unreviewed human work.

### 5.3 Pocket Trainer

Pocket Trainer is a local coaching orchestration layer inside Jesselicious. It can:

- Summarize known facts from Jesselicious state.
- Apply deterministic coach-pack rules.
- Build a structured context preview.
- Generate a draft through an optional local or external provider.
- Attach evidence and assumptions.
- Validate output against Jesselicious contracts.
- Present a proposal in the same inbox used for Julia's proposals.

Pocket Trainer and a real trainer are mutually exclusive coaching authorities. Local statistics, calculators, evidence links, and read-only explanations remain available in either mode; proposal generation for overlapping domains does not.

It is not:

- A medical practitioner.
- A replacement for a trainer's human judgment.
- An always-on upload system.
- A hidden provider-specific conversation history.
- A direct writer to the training model.

## 6. Capability model

Use capabilities, not a single `role` enum.

```text
Account
  |- capability: use_trainee_app
  |- capability: create_trainer_profile
  |- capability: operate_trainer_console
  |- capability: subscribe_marketplace (optional)
  `- capability: administer_platform (restricted)

TrainerTraineeRelationship
  |- relationship state
  |- invited_by
  |- verified trainer snapshot
  |- scopes
  |- consent versions
  |- retention/sharing policy
  |- paused/revoked timestamps
  `- audit references
```

Reasons:

- Julia may also track her own training as a trainee.
- A trainee should not lose capabilities when becoming a trainer.
- Marketplace and relationship capabilities are independent.
- Server checks should grant specific actions, not trust a display label.

## 7. Operating modes

### 7.1 Mode 0: Local-only

- Default mode.
- All data remains on the device.
- Pocket Trainer deterministic mode and user-reviewed BYOK provider calls may work.
- No account is required.

### 7.2 Development/reference backend harness

- Retain the current Dart server through Jesselicious.com production readiness.
- Use it to test phones, simulate backend behavior, verify protocols and migrations, and preserve an offline integration target.
- Keep whole-state web mirror, local history, ZIP, and media transport where useful for tests.
- Do not market it as the normal Jesselicious cloud or self-host product.
- Do not use its whole-state protocol as the trainer-security model.
- A future non-commercial community backend edition remains a deferred option. It would exclude public marketplace/commercial trainer capabilities unless separately designed and reviewed.

The harness is retained through the first production-ready Jesselicious.com release so the team can simulate account and trainer protocols without phones or a public deployment.

### 7.3 Mode 2: Optional same-account sync

- Diana creates an account on `jesselicious.com` or connects another of her devices.
- Local Jesselicious remains usable offline.
- The core app remains free forever; a protected free cloud quota covers ordinary use.
- Pilot storage tiers are:
  - Free: 100 MB
  - Plus simulation: 200 MB at a displayed test price of EUR 1/month
  - Ultra simulation: 400 MB at a displayed test price of EUR 2/month
- No real pilot payment is collected. No payment processor, card form, billing identity, bank data, or payment webhook is integrated.
- A trainer entitlement may simulate paid capacity, but it still grants no trainee-data access.
- Selected records sync to the centralized Jesselicious.com service.
- Device identity, encryption state, revision, quota, and deletion state are explicit.
- Conflict resolution is visible and testable.
- Storage entitlement never grants trainer access. Relationships and domains remain independent controls.

### 7.4 Mode 3: Trainer relationship

- Builds on authenticated accounts.
- Starts with no shared data.
- Trainee grants domains and optional field reductions.
- Trainer sees a reduced relationship snapshot, never the trainee's raw local store.
- Coaching proposals return through an inbox.

### 7.5 Mode 4: Marketplace discovery

- Open after the closed pilot.
- Launch verified public profiles, blogs, availability, hiring, and relationship invitations together.
- A public blog may be read or followed without creating a relationship or sharing trainee data.
- Only verified public trainer profile data is searchable.
- Hiring/payment does not imply data access.
- A relationship invitation still requires explicit acceptance and per-domain sharing consent.

## 8. Relationship lifecycle

```text
DISCOVERED -> INVITED -> ACCEPTED -> SCOPED -> ACTIVE
                  |          |          |       |
                  v          v          v       +-> PAUSED
              EXPIRED    DECLINED   CONSENT_PENDING
                                                       |
                                                       v
                                                   REVOKED/ENDED
```

Rules:

- Invite tokens expire and are single-use.
- Acceptance alone does not share data.
- Each sharing scope has a separate lifecycle: `off`, `pending`, `active`, `expired`, `revoked`.
- Pausing stops new snapshots and access.
- Revocation cancels queued work before any further transfer.
- Ending a relationship deletes operational access grants and returns the app to local-only behavior.
- Re-linking creates a new relationship version; prior grants are never revived automatically.
- Trainer status loss, verification expiry, account suspension, or subscription lapse revokes trainer-console access but does not delete Diana's local data.
- A closed pilot may use trainers whose credentials are not yet verified only when it is invite-only, visibly labeled as a test, non-public, non-transactional, identity-collected, and immediately revocable. It must not market those trainers as verified or certified.
- Approved founding trainers may receive permanent free trainer entitlements without changing verification or trainee-consent rules.
- Public commercial relationships require completed verification before they can accept trainees or expose marketplace availability.

Pilot access simulation:

1. A simulated trainer account starts with no relationship and must receive denial for all trainee projections.
2. Diana creates a relationship but grants no domains; Julia still receives no trainee data.
3. Diana grants one explicit domain; only that projection becomes visible.
4. Diana ends the relationship; queued relay items are purged, sessions are invalidated, and subsequent reads return denial.
5. A simulated stale device or token cannot restore the prior grant.

## 9. Data domains and sharing policy

Domains replace v19's fixed seven-bucket assumption.

| Domain | Default | Example fields | Sensitivity |
|---|---:|---|---|
| Goals and schedule | Off | objective, target date, weekly target, planned routine IDs | Personal |
| Workout performance | Off | exercise, sets, reps, load, RPE/RIR, timestamps | Personal |
| Progress and readiness | Off | records, deload state, readiness, sleep/energy summaries | Sensitive |
| Body measurements | Off | weight, body measurements, progress photos | Sensitive |
| Nutrition | Off | targets and aggregates; optional meal entries | Sensitive |
| Mood | Off | scores and notes, separately controlled | Highly sensitive |
| Period/cycle | Off | cycle entries and symptoms | Highly sensitive |
| Biomarkers | Off | source, date, units, selected values, user notes | Highly sensitive |
| Supplements/medication context | Off | declared products and schedule; medication separately confirmed | Highly sensitive |
| Journal/free text | Off | notes and media | Highly sensitive |
| Coaching proposals | Relationship-only | patch, rationale, evidence, status | Operational |
| Account and billing | Service-specific | identity, receipts, subscription state | Restricted |

Initial relationship profile:

- Display name or relationship alias.
- Body variant/body-art selection when Diana chooses to share it.
- Gender field when Diana chooses to share it; it remains descriptive and must not drive calculations.
- Age.
- Height.
- Weight.
- Current coaching goal and target date.
- Weekly schedule and session availability.
- Available equipment and selected training places.
- User-confirmed injuries, pain history, activity limitations, and medical training constraints relevant to programming.

These are trainee-reported constraints, not diagnoses. The initial profile remains insufficient for individualized clinical care and does not authorize medical-record, diagnosis, medication, or treatment access. Training experience, recent training history, nutrition, recovery, mood, period, biomarker, medication, and supplement data remain separate scope requests.

Aggregate-first examples:

- A trainer may receive weekly protein average without meal-by-meal records.
- A trainer may receive readiness categories without mood/period notes.
- A trainer may receive planned and completed dose without private journal entries.
- A coach pack may receive exercise IDs and summary statistics without photos.

Each domain consent stores:

- Relationship ID
- Exact field set or aggregate
- Purpose
- Direction
- Start and expiry
- Notice version
- User confirmation timestamp
- Revocation version
- Optional provider recipient

## 10. Consent model

There is one layered consent system across local, cloud, trainer, and AI features.

### 10.1 First use

1. Explain why the capability is useful.
2. Explain what leaves the device.
3. Show recipient, fields, purpose, duration, and retention policy.
4. Explain why not enabling it is safe.
5. Require explicit confirmation.
6. Provide immediate access to revoke.

### 10.2 Sharing scope editor

The trainee sees:

- `Julia - trainer relationship`
- `Same-account cloud sync`
- `External Pocket Trainer provider`
- `On-device Pocket Trainer`

Each recipient has its own scopes and notices. Enabling one never enables another.

### 10.3 Sensitive scope confirmation

Mood, period, body measurements, biomarker, medication, journal, and raw media require a second confirmation. The UI must state:

- Exact fields.
- Whether raw values or aggregates are sent.
- Who receives them.
- Whether a provider processes them.
- What remains on device.
- How to revoke and what revocation can/cannot erase from another party.

### 10.4 Periodic review

- Prompt a privacy review on a configurable schedule and whenever the recipient, purpose, fields, provider, or retention policy changes.
- Do not represent a reminder dismissal as renewed consent.
- Consent changes invalidate pending outbound items for the affected domain.
- A client clock rollback must not extend an access grant; the server relationship grant also carries an authoritative expiry.

## 11. Data flow

### 11.1 Local action

```text
Jesselicious domain state
  -> validate local model
  -> persist locally
  -> update UI
  -> append sync intent only if capability/consent is active
```

### 11.2 Same-account sync

```text
local device
  -> encrypted transport
  -> account sync service
  -> versioned entity/event store
  -> acknowledged cursor/tombstone
  -> other own device
```

### 11.3 Trainer view

```text
trainee local state
  -> domain projection/read adapter
  -> consent and relationship policy
  -> minimized snapshot
  -> relationship service/relay
  -> authorized trainer console
```

The trainer console receives a projection, not the serialized `FitState`.

### 11.4 Coaching proposal

```text
trainer or Pocket Trainer
  -> structured proposal
  -> schema/policy/evidence validation
  -> encrypted proposal inbox
  -> Diana reviews diff
  -> optional edit
  -> explicit apply
  -> local migration/persistence
  -> acceptance receipt
```

### 11.5 Revocation

```text
Diana revokes domain or relationship
  -> local consent version increments
  -> queued items deleted
  -> server grants cancelled
  -> snapshots/relay items deleted or expired
  -> trainer session invalidated
  -> denial receipt retained without sensitive payload
```

## 12. Proposed client architecture

Keep Jesselicious state models as the source of behavior. Add adapters instead of importing server concerns into every domain mixin.

```text
lib/
  state/
    existing domain mixins
    account_state.dart
    relationship_state.dart
    sharing_state.dart
    pocket_trainer_state.dart
    proposal_inbox_state.dart
  services/
    sync/
      local_outbox.dart
      account_sync_client.dart
      conflict_resolver.dart
    sharing/
      projection_adapter.dart
      consent_policy.dart
      relationship_client.dart
    coaching/
      coach_context_builder.dart
      coach_pack_registry.dart
      proposal_validator.dart
      evidence_service.dart
    security/
      secure_credentials.dart
      consent_receipts.dart
      key_provider.dart
  models/
    account.dart
    relationship.dart
    sharing_grant.dart
    coach_goal.dart
    coach_pack.dart
    coaching_proposal.dart
```

Rules:

- Existing workout/nutrition/mood mixins must not call network services directly.
- Domain state remains usable when all ecosystem services are absent.
- Sync/sharing modules depend outward on read-only projections.
- Proposal application uses a small patch contract and never trusts arbitrary JSON.
- Tests can instantiate local Jesselicious state without a cloud backend.

## 13. Sync architecture

### 13.1 Why the current whole-state merge is insufficient

The current self-host mode sends a state document and detects revision conflicts. Its merge package is adequate for simple fallback synchronization but not for a multi-device/relationship platform because:

- A client can resend a stale whole state.
- Field-level origins and deletions are not explicit.
- Different app versions can interpret unknown fields differently.
- Trainer sharing would expose unrelated data if raw state were reused.
- Conflict outcomes are hard to explain to users.
- Media and sensitive records need separate retention and consent policies.

### 13.2 Required sync entities

Each synced entity carries:

- Stable entity ID.
- Account or relationship owner.
- Schema version.
- Local mutation sequence.
- Server version after acknowledgement.
- Updated timestamp.
- Device ID.
- Operation type: upsert/tombstone.
- Domain.
- Integrity/hash metadata if needed.

Initial first-class entity groups:

- Profile and goals.
- Exercises and routines.
- Weekly plan.
- Logged sessions and set entries.
- Body measurements.
- Nutrition targets and entries.
- Mood and period entries, only when separately enabled.
- Notes and media references.
- Pocket Trainer proposals and decision receipts.

### 13.3 Conflict policy

| Conflict | Policy |
|---|---|
| Immutable logged session with different content | Keep both versions or require explicit resolution; never silently overwrite |
| Same entity edit on two devices | Latest explicit user edit wins, with conflict copy retained for review |
| Delete versus edit | Treat delete as tombstone; surface if stale device attempts resurrection |
| Routine/plan from trainer and local edit | Keep proposal as a separate version and require Diana to choose |
| Media reference changed | Address by content hash, not filename only |
| Consent revoked while item is queued | Delete queued item and do not retry |
| Unknown schema version | Preserve opaque encrypted/raw payload and stop apply until app upgrade |

### 13.4 Migration strategy

1. Keep the current local JSON and self-host whole-state protocol working.
2. Add a local change journal adapter around existing mutations.
3. Prototype same-account sync for one narrow domain, such as routines or training goals.
4. Add reversible mapping between old state and entity sync.
5. Include data-downgrade protections and version negotiation.
6. Extend domains only after conflict, restore, and deletion tests pass.
7. Do not make trainer sharing wait on full migration if it can use bounded snapshots, but do not reuse raw state blobs.

## 14. Security and encryption

### 14.1 Baseline controls

- TLS for every external connection.
- Secure credential storage in Android Keystore/iOS Keychain.
- Passwords never stored client-side in profile data.
- Server-side rate limits, replay defense, and idempotency keys.
- Server-side ownership and relationship checks on every request.
- Rotation and revocation of sessions/devices.
- No secrets in logs or crash reports.
- Audit events without sensitive record payloads.
- Backup/export deletion and retention semantics.

### 14.2 Encryption decisions

Two options must be evaluated with actual hosting and recovery requirements:

1. **Server-encrypted same-account sync**
   - Simpler recovery and web use.
   - Server is inside the trust boundary.
   - Suitable only with strong access controls and explicit policy.

2. **Client-side encrypted trainer relay**
   - Relationship key material remains on participating devices.
   - Server holds ciphertext and metadata.
   - Better for minimized trainer sharing.
   - More complex web, recovery, and support.

Recommendation:

- Same-account cloud sync uses encrypted transport and Jesselicious-managed encrypted storage. This supports account recovery, device replacement, quotas, and practical support.
- Trainer-shared sensitive domains use relationship-scoped client encryption and short-lived snapshots.
- The centralized service may technically be inside the trust boundary for ordinary account backup. It is not a permitted recipient for denied domains, and trainer, analytics, advertising, and marketplace systems cannot read backup plaintext.
- Pocket Trainer local/on-device mode never needs relationship relay encryption.
- Pocket Trainer external calls are direct to the configured provider unless an explicit proxy product is separately approved.
- Public profiles/blogs are intentionally outside the encrypted trainee-data boundary.

### 14.3 Key lifecycle

When relationship encryption is implemented:

- Device keys are non-extractable where supported.
- Relationship keys are unique per trainer-trainee pair.
- Key version increments on relationship reauthorization or compromise.
- A revoked key version is never accepted.
- Proposal and snapshot envelopes include domain, relationship ID, schema version, expiry, and nonce.
- Key recovery must be documented. “No recovery” is acceptable only if users understand the data-loss consequence.
- Account recovery should use verified sign-in recovery plus downloadable one-time recovery codes, similar to Meta/Instagram backup codes. Generate 8-10 random codes, show/download them once, store only hashes server-side, accept each only once, and invalidate prior codes when regenerated.
- The UI calls them Recovery Codes rather than recovery keys. They restore account access and enroll a new device; they do not decrypt a permanently retained trainer master key.
- A successful recovery requires device re-enrollment and revokes the lost device's sessions. It must not automatically restore a stale trainer grant.
- Relationship/session encryption keys are replaceable operational material: lost-device recovery revokes old device grants and establishes a new relationship key version.
- Do not adopt “no passphrase, no data” as the default. It is appropriate only as an optional advanced mode for users who accept permanent loss, not for the free Jesselicious.com account experience.

Trust split:

- **Ordinary account backup:** service-managed encryption and server recovery.
- **Trainer-shared sensitive data:** relationship-scoped encryption.
- **Trainer proposals:** encrypted relationship records with short retention.
- **Public profile/blog data:** public by design and not mixed with private account storage.

Do not make hardware-backed storage, X25519, HKDF, or AEAD a success criterion until a platform compatibility spike proves support on the target Android/iOS/web devices.

## 15. Server architecture

### 15.1 Recommended evolution

Keep the existing Dart server only as a development/reference harness. Implement Jesselicious.com as the production service behind a stable versioned API using the hosting constraints in `docs/server-architecture.md`.

Preferred initial stack:

- PHP/Laravel API or a deliberately small PHP service.
- MariaDB/MySQL.
- Object storage or controlled local media storage for encrypted/sensitive objects.
- Queue/worker support if available.
- HTTPS only.
- Short polling or server notifications first; WebSockets only when needed.

The trainer dashboard uses this initial PHP/MariaDB stack because it matches the existing Jesselicious.com hosting. A later move to Azure, AWS, or Google Cloud depends on trainer revenue and demonstrated availability, performance, or security needs rather than being a launch prerequisite.

Before backend implementation, create a read-only PHP compatibility probe that reports the capabilities and restrictions of Jesselicious.com's actual environment, including:

- PHP version and required extensions.
- MariaDB/MySQL/SQLite versions and available features.
- Transaction, JSON, full-text, generated-column, and encryption support.
- Maximum request/upload sizes and execution/memory limits.
- Persistent process, WebSocket/SSE, cron, queue, and background-worker support.
- TLS, external outbound HTTPS, email, and DNS capabilities.
- Writable storage, object-store alternatives, backup tooling, and retention.
- Relevant security modules and session/token storage support.

The probe must not expose secrets or user data. Its structured report becomes the authoritative constraint input for the PHP service plan and deployment choice.

Before committing to shared hosting, run a spike proving:

- Background jobs/cron reliability.
- Transactional schema migrations.
- Object/media lifecycle.
- Rate limiting.
- Secret management.
- Secure session/token rotation.
- WebSocket/SSE need, if any.
- Backup and restoration.
- Audit and deletion tooling.

The service must separate:

- Account-backup encryption and key custody.
- Relationship relay encryption and authorization.
- Public trainer profiles/blogs.
- Billing/subscription state.
- AI-provider processing, when used.

Marketplace identity or payment state must never prove that a trainer has data access.

If shared hosting cannot satisfy the security or operational requirements, the plan changes to a managed container or VPS; PHP/MariaDB remains replaceable behind the API contract.

### 15.2 Core conceptual tables

Exact DDL belongs to the selected migration, but the service needs these aggregates:

- `accounts`
- `account_capabilities`
- `devices`
- `auth_sessions`
- `trainer_profiles`
- `trainer_verifications`
- `trainer_relationships`
- `relationship_invites`
- `sharing_grants`
- `consent_receipt_metadata`
- `sync_entities` or domain-specific entity tables
- `sync_tombstones`
- `snapshot_relay_items`
- `coaching_proposals`
- `coaching_decisions`
- `provider_connections` with secret references, not raw provider keys where possible
- `audit_events`
- `deletion_requests`
- `blocked_compliance_records` only if legally required
- `billing_accounts` and invoices, later

Security columns should include:

- Account/owner ID.
- Relationship/tenant boundary.
- Schema version.
- Created/updated version.
- Expiry.
- Revoked version or deleted timestamp.
- Integrity/hash metadata.
- Minimal non-sensitive audit subject.

### 15.3 API families

The exact routes are provisional, but the contract should be grouped as:

- Authentication and device management.
- Account sync cursor/upload/download.
- Trainer profile and verification.
- Invite and relationship lifecycle.
- Consent scope and revocation.
- Trainer projection/session.
- Coaching proposal and decision.
- Account deletion and export.
- Public trainer discovery, later.

Every trainer endpoint must enforce:

1. Authenticated trainer capability.
2. Active relationship.
3. Trainer verification policy.
4. Required scope.
5. Scope and relationship expiry.
6. Rate/replay/idempotency policy.

HTTP status alone is not authorization. The server response must not reveal whether another relationship or trainee exists.

## 16. Trainer verification

Trainer verification is product trust metadata, not proof of coaching competence.

Possible fields:

- Public display name and pronouns.
- Professional title and disciplines.
- Credentials and issuing body.
- Credential/registration identifier.
- Expiry date.
- Jurisdiction served.
- Insurance declaration/expiry if relevant.
- Identity verification status.
- Biography, languages, modalities, and specialties.
- Independent-contractor/platform disclaimer.
- Certificate upload containing readable issuer, holder, qualification, and issue/expiry information.
- Issuing-body certification or registration identifier.
- Public verification URL where the issuing body, registry, or provider exposes that credential.
- Human-review evidence: reviewer, review date, result, notes, and next review/expiry date.

A publicly visible verification link must be opened or confirmed by a human before the trainer is marked `VERIFIED` in production. A submitted URL or uploaded certificate alone is evidence pending review, not verification. Trainees receive a link to the authoritative registry/provider page whenever one exists.

Production must not launch with automatic badge issuance based only on a form value, filename, URL text, or client-side check. Manual review is a required release gate for the first Spain/Catalonia launch.

States:

```text
DRAFT -> SUBMITTED -> NEEDS_INFO -> REVIEWED -> ACTIVE
             |                         |
             v                         +-> EXPIRED
          REJECTED                         |
                                         +-> SUSPENDED
```

Regional details from the v19 source remain configurable policy, not global assumptions. Spain/Catalonia requirements are non-optional launch inputs; qualified legal/human review must confirm the applicable credential, registration, insurance, age/consent, privacy, retention, and commercial rules before production.

## 17. Coaching proposals

All human and Pocket Trainer changes use one proposal envelope.

Conceptual payload:

```json
{
  "schema_version": 1,
  "proposal_id": "uuid",
  "relationship_id": "uuid-or-null",
  "author_kind": "human_trainer|pocket_trainer|trainee",
  "coach_pack": "strength",
  "target": {
    "domain": "routine",
    "entity_id": "routine-id",
    "base_revision": 42
  },
  "summary": "Reduce Friday lower-body volume this week.",
  "rationale": [
    {
      "kind": "recorded_fact",
      "text": "Three comparable squat sessions show..."
    },
    {
      "kind": "assumption",
      "text": "Diana can train the same number of days."
    }
  ],
  "evidence": [
    {
      "source_id": "reviewed-source-id",
      "confidence": "moderate",
      "limitations": "..."
    }
  ],
  "operations": [],
  "expires_at": "ISO-8601",
  "requires_review": true
}
```

Validation rules:

- Only allow known operation types.
- Target an owned/current entity revision.
- Reject historical-log edits.
- Bound operation count and magnitude.
- Reject unknown exercises, routines, equipment constraints, or units.
- Preserve the proposal even if one optional evidence source is unavailable.
- Record the trainer/Pocket Trainer authorship separately.
- Applying is atomic and produces an acceptance receipt.
- Revision mismatch requires a new diff, never blind rebase.

## 18. Pocket Trainer architecture

### 18.1 Shared athlete goal profile

The coach profile aggregates existing Jesselicious measurements without replacing domain state.

```text
CoachingObjective
  discipline
  outcome
  deadline
  priority
  current baseline
  schedule availability
  equipment/places
  experience
  declared constraints
  success measures
  review cadence
  selected coach pack
```

Jesselicious already stores relevant facts in multiple places. A coaching profile should reference and summarize them rather than become another duplicate profile.

Suggested objective examples:

- Increase a specific strength goal.
- Build general strength/hypertrophy.
- Prepare for an endurance event.
- Maintain during a high-fatigue period.
- Return after a layoff.
- Improve nutrition adherence around training/rest days.
- Review biomarker trends under an expert-defined protocol.

### 18.2 Coach packs

Each pack declares:

- Required context.
- Optional context.
- Prohibited context.
- Deterministic rules.
- Evidence catalog.
- Output schema.
- Safety/referral rules.
- Provider suitability.
- Validation tests.
- Human-review requirements.

Initial packs:

| Pack | Evidence foundation | Status |
|---|---|---|
| General training | Existing Jesselicious debrief/readiness/progression | Core |
| Strength/hypertrophy | Strength Training Coach, Gym AI Trainer, Personal Trainer Skill | Planned |
| Endurance | Endurance Coach | Planned, requires sport-specific goals and zones |
| Nutrition and meal prep | AI Fitness Planner patterns plus Jesselicious nutrition | Planned extension |
| Return to training | Jesselicious readiness plus GymCoach patterns | Planned deterministic slice |
| Form awareness | GymGenie local-detector pattern | Research |
| Biomarker review | AI Gym Coach references | Expert-validation gated |
| Supplement review | AI Gym Coach + curated evidence | Expert-validation gated |

### 18.3 Pack routing

The selected coaching objective determines the primary pack. A request can load supporting packs, but no pack sees unrelated data by default.

Example:

- Diana chooses `Strength` as primary objective.
- Nutrition pack may receive aggregate calories/protein only if selected.
- Biomarker pack is not loaded unless she opens that workflow and confirms the scope.
- Julia's packet contains only domains granted for the relationship.

### 18.4 Provider model

Supported execution modes:

1. Deterministic local rules only.
2. Direct device-to-provider with a trainee-owned key.
3. OS-managed on-device AI API when the device exposes one.
4. Trainer-authorized, labeled AI-assisted drafting.

Gemini is the initial simplicity-first pilot provider for Pocket Trainer and approved Julia-assisted drafting. The app must still show the exact provider, selected fields, retention/configuration statement, and Send confirmation for every external call. “Free” provider pricing is not treated as permanent; quota, rate limits, account terms, or future model changes cannot silently change Jesselicious behavior.

Direct GGUF downloads and a local llama.cpp-style runtime are not ordinary user features. They may exist only as a developer/test capability on named trusted devices, with model-license, battery, storage, performance, and support evaluation.

Provider adapters must expose:

- Endpoint/provider name.
- Data domains selected.
- Redactions.
- Estimated size/tokens.
- Retention statement supplied by configuration.
- Preview.
- Cancel/timeout behavior.
- Structured response parser.
- No fallback that silently changes provider or uploads fields.

## 19. Biomarker and supplement workflow

Because the project owner will validate this domain, it remains in scope under a formal expert-validation gate.

### 19.1 Inputs

- User-selected marker or supplement.
- Date, units, reference range, and source.
- User-provided health/training/medication context.
- Recent training where relevant.
- Existing nutrition and supplement schedule.
- Source document if the user uploads one.

### 19.2 Required distinctions

- `observed`: exact user-provided data.
- `calculated`: deterministic conversion.
- `context`: user-supplied relevant circumstances.
- `evidence`: reviewed source-backed general guidance.
- `inference`: hypothesis requiring professional interpretation.
- `referral`: stop and seek qualified help.

### 19.3 Mandatory boundaries

- No diagnosis.
- No treatment prescription.
- No medication change.
- No supplement dose change without explicit safe-evidence review and human approval.
- No “normal/abnormal” claim without units, reference source, and context.
- Do not infer clinical meaning from a fitness score, wearable estimate, or isolated value.
- Show why exercise, hydration, supplement use, collection timing, or lab variability may matter when evidence supports that.
- Medication interactions and contraindications require a curated reviewed data source.
- Escalate red flags and missing information rather than filling gaps.

### 19.4 Validation gate

Before release:

1. Define the exact supported marker/supplement list.
2. Review every rule and citation.
3. Add synthetic fixtures, including unsafe and ambiguous cases.
4. Document references and expiry/review dates.
5. Record expert approver and review version.
6. Test localization for non-diagnostic wording.
7. Require separate consent for uploads and external processing.

## 20. Evidence model

Every evidence-backed claim references:

- Stable internal source ID.
- Title, author/organization, year/date.
- Evidence tier/confidence.
- Claim scope.
- Publication/reference link.
- License/access restrictions.
- Last reviewed date.
- Reviewer/approval status.
- Known limitations.
- Source fingerprint or revision if locally stored.

Runtime advice separates:

- Jesselicious recorded fact.
- Deterministic calculation.
- Coach-pack rule.
- Curated evidence.
- Provider-generated inference.
- Human trainer judgment.

If a source expires or changes:

- Do not silently regenerate a past decision as if it remained verified.
- Mark the source as needing review.
- Keep the historical proposal and its original evidence receipt.

## 21. UI states

### 21.1 Trainee surfaces

- Local-only status in Settings.
- Optional account/device link.
- Active trainers list.
- Relationship detail and public trainer verification.
- Scope editor with sensitive domains.
- “What Julia can currently see” preview.
- Data/request history.
- Coaching inbox.
- Proposal diff and evidence panel.
- Pocket Trainer selection.
- Pocket Trainer context preview.
- Export, revoke, pause, and delete controls.

### 21.2 Trainer console

- Authenticated roster.
- Relationship state and allowed scopes.
- Snapshot freshness and expiry.
- Clear “not shared” placeholders.
- Trainee goal and plan summary.
- Performance/progress review views.
- Proposal composer with source evidence and assumptions.
- `AI-assisted; reviewed by Julia` label when she uses an approved drafting provider.
- Proposal delivery/decision state.
- No raw global account search.

### 21.3 Trust copy

The product must avoid:

- “Secure” without defined controls.
- “Zero retention” if trainer devices or users can capture data.
- “Medical AI.”
- “Private” while an external provider is selected without a preview.
- “Julia approved this” when she did not review the AI-assisted draft.

## 22. Privacy and legal governance

The v19 document contains useful Spain/Catalonia/EU checklists, but it is not legal analysis for this plan. Spain/Catalonia is nevertheless the mandatory first-launch jurisdiction. Its counsel-verified controls, notices, credential requirements, retention rules, and commercial terms become release gates. Later markets use separately versioned policy packs with internationalized values rather than bypassing the regional model.

Before launch:

- Name the actual controller/processor roles for Jesselicious.com, development/reference backend operators, trainers, and AI providers.
- Map jurisdictions and actual user locations.
- Decide which trainer credentials can be verified and displayed.
- Produce a data inventory and retention matrix.
- Complete a DPIA where required by the actual processing.
- Establish age-policy and parental-consent requirements with counsel.
- Publish layered notices in supported languages.
- Define trainer and user contract terms.
- Establish breach, access, correction, portability, deletion, and account-closure processes.
- Validate marketplace, payment, VAT, and commercial terms.
- Reassess whether any biomarker or health output could cross into regulated medical-device or clinical-practice scope.

Only counsel-reviewed requirements become release gates. A copied statutory citation is not itself verified legal advice, but the Spain/Catalonia policy pack is non-optional for the first release.

## 23. Threat model

Minimum abuse cases:

1. Trainer guesses another relationship ID.
2. Expired trainer access remains valid.
3. Revoked scope remains in an offline queue.
4. A malicious proposal overwrites historical logs.
5. A stale device resurrects deleted data.
6. An unknown schema field is interpreted dangerously.
7. A provider call includes a denied domain.
8. Free-text notes leak sensitive identifiers unexpectedly.
9. A trainer screenshot is shared externally.
10. A compromise of the server exposes cloud-sync records.
11. A stolen device reconnects after revocation.
12. A malformed backup or proposal causes partial mutation.
13. A trainer account is suspended during an active session.
14. A billing or marketplace event is trusted as trainer authorization.
15. A Pocket Trainer output fabricates a citation or source.
16. A biomarker claim is presented as diagnosis.
17. A relationship invite is forwarded after use or expiry.
18. A trainer stores a download outside the app.
19. Cross-device sync violates an active domain denial.
20. Client clock manipulation attempts to extend consent or session validity.

The risk response must distinguish:

- Controls the system can enforce.
- Controls requiring trainer/user conduct.
- Controls that are impossible on an untrusted participant device.
- Residual risk requiring copy, UX, and contractual treatment.

## 24. Verification strategy

### 24.1 Local and unit tests

- Domain models and migrations.
- Consent version changes.
- Projection excludes denied fields.
- Proposal validation and patch apply.
- Unknown schema rejection/preservation.
- Revocation purge.
- Queue ordering and replay.
- Offline account conflict behavior.
- Evidence citation and fingerprint checks.
- Coach-pack routing and prohibited-field enforcement.

### 24.2 Server integration tests

- Tenant isolation.
- Trainer capability checks.
- Relationship and scope enforcement.
- Invite expiry/reuse.
- Snapshot expiry.
- Proposal revision mismatch.
- Idempotency and replay.
- Session/device revocation.
- Delete and restore.
- Billing state does not authorize data access.

### 24.3 Device tests

- Android and iOS secure credential behavior.
- Offline/online transitions.
- App background and trainer-session expiry.
- Device theft and sign-out behavior.
- Backup restore with relationship state disabled.
- Large state/media upload limits.
- Wear/local app continuity.
- Localization and accessibility for consent and proposal diff.

### 24.4 Security tests

- All sharing off: no ecosystem network requests.
- Enabling one scope sends no other scope.
- Revoking removes queued items.
- Trainer cannot request denied domains.
- Human trainer and Pocket Trainer proposals cannot write directly.
- Provider preview exactly matches dispatched context.
- Invalid/expired evidence prevents an unsupported claim from being marked verified.
- Snapshot and proposal expiry are server-authoritative.

## 25. Delivery sequence

### Phase 0: Governance and contracts

- Approve this architecture plan.
- Decide the initial product boundary for jesselicious.com.
- Confirm hosting capability.
- Select data controller/processor model with counsel.
- Freeze API and data-domain terminology.
- Define the unified coaching objective model.
- Adopt the Spain/Catalonia legal/product policy pack as a launch gate and commission qualified review.
- Define the free Jesselicious.com storage quota, optional paid capacity, and trainer/founding-trainer entitlements without tying storage entitlement to data access.

Exit: architecture decision records for hosting, sync trust model, and relationship visibility.

### Phase 1: Local foundations

Prerequisite roadmap work:

- Safe backup/import preflight.
- Readiness and return-to-training.
- Evidence/provenance foundation.
- Unified coaching objective draft UI.
- Proposal inbox model, human or Pocket Trainer, still local-only.
- Coach-pack registry and validator.

Exit: no cloud required; all proposals are drafts.

### Phase 2: Optional same-account sync spike

- Account/device experiment.
- Test against Jesselicious.com first; the Dart harness simulates server capabilities locally when useful.
- One narrow domain.
- Local journal/outbox.
- Entity revision and tombstone.
- Explicit conflict UX.
- Delete/export tests.
- Apply the 100 MB/200 MB/400 MB simulated quota boundaries with no payment integration.

Exit: service-managed same-account sync works within the agreed hybrid model; relationship encryption is evaluated separately.

### Phase 3: Relationship protocol

- Trainer profile and verification.
- Spain/Catalonia pilot label and unverified-pilot restrictions.
- Single-use invite.
- Relationship acceptance.
- Domain scope editor.
- Minimized snapshots.
- Revocation and expiry.
- No marketplace/payment.
- Automated no-access, scoped-access, relationship-end, stale-token, and stale-device denial scenarios.
- Certificate/registry submission and human-verification workflow simulation.

Exit: Julia has no data before authorization; receives only the granted projection after authorization; loses all access and cannot reconnect with stale credentials after Diana ends the relationship. She cannot edit Diana's records.

### Phase 4: Coaching proposals

- Trainer proposal composer.
- Schema validation.
- Diff review in trainee inbox.
- Edit/apply/dismiss.
- Receipt and evidence.
- Pocket Trainer-generated proposal path with identical review.

Exit: end-to-end proposal loop without automatic mutation.

### Phase 5: Pocket Trainer packs

- Strength/general.
- Endurance.
- Nutrition/meal prep.
- Return to training.
- External/local provider adapters.
- Expert-reviewed biomarker and supplement pack behind separate gates.

Exit: modular coach experiences use one objective/consent/evidence model.

### Phase 6: Marketplace and commercial features

- Public verified trainer profiles.
- Public blogs and trainee subscription/following.
- Open availability and hiring.
- Discovery and ratings policy.
- Hiring/subscription.
- Trainer billing.
- Contract and cancellation.
- Founding-trainer lifetime entitlements where approved.

Exit: profiles, blogs, availability, hiring, and invitation flows launch together after verification, privacy, billing, and support readiness.

## 26. Decisions required before implementation

Resolved decisions:

1. Account sync ships first; trainer relationships follow after no-access/grant/revoke security simulation.
2. The initial trainer dashboard uses the existing PHP/MariaDB-style Jesselicious.com hosting stack. A cloud-provider migration is later and cost/requirement driven.
3. Pilot tiers are Free 100 MB, simulated Plus 200 MB at EUR 1/month, and simulated Ultra 400 MB at EUR 2/month. No real payments or payment data are collected.
4. Production in Spain/Catalonia requires qualified legal review and human credential verification. The v19 legal/credential analysis becomes a non-optional investigation register, not assumed legal truth.
5. Trainers submit a readable certificate or public certification/registration identifier and verification URL. A human verifies the authoritative source before production `VERIFIED` status and the trainee receives the verification link.
6. The initial relationship profile includes name/alias, body variant/body-art selection, optional gender, age, height, weight, goal/target, schedule, equipment/places, and user-confirmed injury/medical training constraints.

Open decisions:

1. Which Spain/Catalonia credential, age, consent, retention, and commercial rules are confirmed by counsel for launch? This remains a later investigation day.
2. Which additional sensitive domains may be requested in the first relationship release? Real-user testing will determine the shortlist.
3. Which biomarker and supplement rules receive expert approval and on what review schedule? Real-user testing and expert review will determine the supported set.
4. What exact Jesselicious.com capabilities and restrictions does the PHP/SQLite/MariaDB compatibility probe report?

Resolved in iteration 4:

- Lost-device recovery uses verified account recovery plus one-time Recovery Codes shown once, hashed server-side, and invalidated after use or regeneration.
- Trainer relationship keys are rotated/re-established rather than recovered from a permanently retained user passphrase.
- Gemini is the first external Pocket Trainer / Julia-assistance provider candidate, with per-call payload preview and disclosure.
- A PHP environment-capability probe replaces assumptions about shared-hosting support.

## 27. Immediate next design tasks

1. Draft the unified coaching objective/profile model.
2. Draft the versioned sharing-domain matrix.
3. Draft the coaching proposal JSON schema using current Jesselicious routine IDs and state rules.
4. Spike same-account entity sync for one non-sensitive domain.
5. Draft the server authorization policy matrix.
6. Draft the trainer relationship state machine.
7. Draft the trainer console information architecture.
8. Draft Pocket Trainer strength and endurance pack boundaries.
9. Create a legal/privacy review questionnaire from the product-specific data flows.
10. Review whether existing `docs/server-architecture.md` should become a later implementation-level specification after these decisions.
11. Produce a Spain/Catalonia launch compliance register that separates counsel-verified requirements, engineering controls, open questions, and owner.
12. Build a human-review checklist for certificate/registry verification and credential expiry.

## 28. Acceptance criteria for the first real relationship slice

- Diana can use all core Jesselicious features without an account.
- Julia cannot see any trainee before a link is accepted.
- Acceptance does not grant data access by itself.
- Diana can grant workout-summary access and nothing else.
- Julia sees a minimized projection with freshness and consent expiry.
- Julia can create a proposal, but not mutate Diana's state.
- If Julia uses AI assistance, the proposal is labeled `AI-assisted; reviewed by Julia`.
- Diana sees the exact diff, rationale, assumptions, evidence, and author kind.
- Diana can edit/accept/dismiss.
- Acceptance applies atomically and produces a receipt.
- Revocation invalidates server access and queued snapshots.
- A server/network/provider failure never blocks local Jesselicious use.
- Tests prove cross-account and cross-domain isolation.

## 29. Final assessment

The v19 source correctly recognizes that the hard problem is trust, consent, revocation, and safe coaching—not a marketplace screen or an AI endpoint.

Its strongest ideas are:

- Granular sharing.
- Revocation-aware outbox behavior.
- Ephemeral trainer access.
- Proposal review rather than direct mutation.
- Provider transparency.
- Explicit test matrices.

Its replacement for Jesselicious must be narrower at first and stricter in evidence:

- Local app first.
- Spain/Catalonia launch policy first, localized and versioned for later markets.
- Jesselicious.com as the normal cloud target, with a protected free quota and optional paid/trainer-funded capacity.
- Service-managed encryption for ordinary account backup and relationship-scoped encryption for trainer-sensitive domains.
- One governed data/proposal model.
- Server authorization and state separation before cryptographic sophistication.
- Realistic no-copy guarantees.
- Jurisdiction-specific legal review with non-optional launch gates.
- One coaching authority at a time: Pocket Trainer or real trainer.
- Verified commercial trainers, with a narrowly controlled unverified pilot.
- Pocket Trainer packs grounded in Jesselicious goals and evidence.
- Deterministic, BYOK, and approved OS on-device AI; direct GGUF only as a developer experiment.
- Optional trainer ecosystem added after sync and proposal foundations are proven.

This plan supersedes the attached v19 document as the planning baseline for Jesselicious. The attached file remains as historical source material and should not be treated as an implementation contract.
