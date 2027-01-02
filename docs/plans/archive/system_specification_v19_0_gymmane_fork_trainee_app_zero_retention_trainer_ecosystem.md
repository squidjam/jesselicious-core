# META-INSTRUCTION FOR ITERATIVE EXTENSION (READ BEFORE PROCESSING)
You are receiving an evolving architectural and product specification for a two-sided fitness ecosystem (a local-first Trainee App forked from GymMane + a paid subscription Trainer App/Backend).

**Your Mandate on Every Pass:**
1. **Preserve All Prior Decisions:** Never delete, water down, or override any established constraint, UX flow, legal boundary, or privacy rule below unless explicitly instructed by the project owner.
2. **Extend Depth Incrementally:** On each iteration, expand the specification into deeper, concrete, implementation-ready engineering artifacts (e.g., exact state machines, cryptographic key-derivation & envelope schemas, database/API contracts, threat-model mitigations, UI component specs, and edge-case test matrices).
3. **Maintain Agent Separation:** Keep responsibilities clearly partitioned across **[Trainee App Agent]**, **[Trainer App Agent]**, and **[Backend & Cryptography Agent]** so each agent knows its exact boundaries, interfaces, and prohibited behaviors.
4. **Mark Iteration State:** At the top of your output, increment `ITERATION_VERSION` and append a concise `CHANGELOG` summarizing what concrete technical depth was added in that pass.
5. **Single Codeblock Output:** Wrap the entire updated specification in a single outer fenced code block (` ````markdown ... ```` `) so the project owner can copy-paste it directly into agent prompts without formatting fragmentation.

---

# SYSTEM SPECIFICATION & AGENT GUIDING PROMPT (`ITERATION_VERSION: v19.0`)

## CHANGELOG
* **v1.0:** Initial product vision, Catalonia sports-profession separation (Ley 3/2008, ROPEC/COPLEFC), basic GDPR Art. 9 / LOPDGDD age-14 consent, per-category double opt-in with 14-day dismissal auto-restore, per-bucket E2EE design, and BYOK AI rules.
* **v2.0:** Expanded full Spanish & regional privacy stack (AEPD vs. APDCAT jurisdiction split, LOPDGDD Art. 11 layered notices, Art. 32 data blocking, Art. 34 DPO triggers, GDPR Art. 35 DPIA, 72-hour breach reporting & internal breach log, LSSI-CE *Aviso Legal*, and EU MDR wellness-vs-medical boundary). Added concrete TypeScript schemas for consent/encryption envelopes and state machines for the 14-day consent lifecycle and trainer revocation.
* **v3.0:** Added concrete cryptographic key lifecycle & offline revocation protocol, REST/WebSocket zero-retention API contracts, Trainer Onboarding & Verification state machine (Catalonia ROPEC/COPLEFC + liability insurance), LOPDGDD Art. 32 blocked-record persistence schema, and an automated security/privacy test matrix across all three agents.
* **v4.0:** Added production-ready SQLite (Trainee) & PostgreSQL (Backend) DDL schemas with automatic TTL expiry and LOPDGDD Art. 32 isolation, a trilingual (EN/ES/CA) LOPDGDD Art. 11 Layer-1 consent & LSSI-CE *Aviso Legal* copy deck, an end-to-end encrypted Trainer-to-Trainee Coaching Adjustment Protocol (preventing trainer-side telemetry retention), and structured GDPR Art. 35 DPIA + Art. 33 Breach Register schemas.
* **v5.0:** Added reference TypeScript implementations for `HKDF-SHA256` per-bucket key derivation, `X25519` ephemeral session wrapping, and the tamper-resistant 14-day monotonic+UTC consent evaluator; specified the pseudonymous Trainee–Trainer QR/invite-code pairing handshake with Catalonia ROPEC/COPLEFC badge verification; and defined the modular GymMane fork integration boundaries and adapter hooks.
* **v6.0:** Added concrete Trainer App volatile-memory vault & OS screen-security reference implementations (`FLAG_SECURE` / iOS screenshot blur + `AppState` zero-fill wipe), expanded the complete trilingual (EN/ES/CA) Layer-1 consent copy deck across all 7 data buckets plus the LSSI-CE Art. 10 *Aviso Legal* template, and defined automated CI/CD static-analysis/AST compliance gates across all three repositories.
* **v7.0:** Added shared runtime validation schemas (`Zod`) for all 7 trainee buckets and `CoachingAdjustmentPatch`, defined the Trainer Subscription Lifecycle & LOPDGDD Art. 32 invoice-blocking state machine (`[Backend Agent]`), and specified the BYOK AI prompt-builder, category redaction filter, and token-budget guard (`[Trainee App Agent]`).
* **v8.0:** Added schema-validated sample JSON payloads for all 7 data buckets, established the AEPD 72-hour breach triage & notification runbook (`[Backend & Cryptography Agent]`), and defined the atomic Trainee–Trainer Unlink & Full Cryptographic Wipe sequence across all three agents.
* **v9.0:** Added the Trainer App view state machine & zero-retention UI/composer rules (`[Trainer App Agent]`), defined backend rate-limiting, replay-protection, and PII-free operational audit logging (`[Backend & Cryptography Agent]`), and specified end-to-end integration test harness contracts for `SEC-01` through `SEC-12`.
* **v10.0:** Added the Trainer Onboarding & Catalonia Credential Verification Workflow (`[Trainer App Agent]` + `[Backend Agent]`), defined the Trainee App BYOK AI Provider Adapter & Prompt Preview Contract (`[Trainee App Agent]`), and established the Production Deployment, TTL Sweep & Dual-Control Legal-Audit Key Runbook (`[Backend & Cryptography Agent]`).
* **v11.0:** Added the complete REST & WebSocket API contract (`HTTP` status codes, auth headers, and WebSocket event types across all endpoints), defined the Trainee App Step-1 & Step-2 Consent UI Component Contract & accessibility requirements (`[Trainee App Agent]`), and added the Pre-Launch Compliance Readiness Checklist for Spain / Catalonia / EU.
* **v12.0:** Added typed WebSocket event envelopes & disconnect/reconnection wipe rules (`[Trainer App Agent]` + `[Backend Agent]`), defined Trainee offline outbox queueing & conflict resolution without re-transmitting revoked buckets (`[Trainee App Agent]`), and added the Trainer Subscription Billing & LSSI-CE Arts. 27–28 Electronic Contracting & Art. 32 Invoice Blocking specification (`[Backend Agent]` + `[Trainer App Agent]`).
* **v13.0:** Added `WorkoutReadAdapter.ts` & `PatchApplyAdapter.ts` reference contracts (`[Trainee App Agent]`), defined idempotent subscription webhook transitions & grace-period grant revocation (`[Backend & Cryptography Agent]`), and added local SQLite DDL for the 5 self-tracking buckets plus Master Seed rotation & full local wipe (`[Trainee App Agent]`).
* **v14.0:** Added GDPR Arts. 15–20 Data Subject Rights automation, portability bundles & LOPDGDD Art. 32 erasure/blocking handling (`[Backend & Cryptography Agent]` + `[Trainee App Agent]`), defined Trainer App Coaching Patch composer & template-diff validation rules (`[Trainer App Agent]`), and added a cross-agent Threat Model & Abuse-Case Matrix (`SEC-13` through `SEC-16` E2E test extensions).
* **v15.0:** Added a cross-agent Schema Migration, Key-Version Bump & Rollback Runbook (`[Trainee App Agent]` + `[Trainer App Agent]` + `[Backend & Cryptography Agent]`), defined BYOK AI Token-Budget Guard & Malformed-Response Handling (`[Trainee App Agent]`), and added Multi-Trainee Roster Switching & Cross-Trainee Isolation Rules (`[Trainer App Agent]`).
* **v16.0:** Added Hardware-Backed Master Seed Provider Contract & Error States (`[Trainee App Agent]`), defined Layer-2 Privacy Policy Structure, Retention Matrix & AEPD / DPO Escalation Rules, and added Backend Observability Alert Thresholds & Quarterly Breach Drill Checklist (`[Backend & Cryptography Agent]`).
* **v17.0:** Added end-to-end AEAD envelope encrypt/decrypt reference code (`[Trainee App Agent]` + `[Trainer App Agent]`), defined Local Portability Export & Erasure State Machine (`[Trainee App Agent]`), and added Catalonia Ley 3/2008 Credential Renewal & Grace-Period Warning Flow (`[Trainer App Agent]` + `[Backend & Cryptography Agent]`).
* **v18.0:** Added JWT Authentication, Claims, Refresh & `401` vs. `403` Rules (`[Backend & Cryptography Agent]` + `[Trainee App Agent]` + `[Trainer App Agent]`), defined Trainee Coaching Patch Inbox, ACK & Diff Review Flow (`[Trainee App Agent]`), and added Deterministic CI Test Fixtures & Isolated Relay Harness (`[Backend & Cryptography Agent]` + `[Trainee App Agent]` + `[Trainer App Agent]`).
* **v19.0:** Added Deployment & Secret-Management Manifests (`[Backend & Cryptography Agent]`) and Release-Candidate Device Verification & QA Sign-Off Pack (`[Trainee App Agent]` + `[Trainer App Agent]` + `[Backend & Cryptography Agent]`), completing the specification baseline.

---

## 1. Product Vision & Business Model
* **Trainee App (Free Forever):**
  * Open-source fork of **GymMane** preserving its core appeal: local-first storage, zero bloat, offline reliability, and user ownership.
  * Adds features upstream (`initx`) declines to build, plus **strictly opt-in BYOK (Bring Your Own Key) AI features** (trainees supply their own LLM API key; no forced cloud AI or centralized prompt harvesting).
  * Optional future/module capability: hiring and linking with a trainer inside the app to share selected metrics and receive insights, programming adjustments, and advice.
* **Trainer App & Backend (Paid Subscription):**
  * Backend-first companion app for trainers to monitor opted-in trainees' goals, performance, bio data, and self-tracking (mood, menstrual cycle/period, habits, nutrition) and deliver adjustments/advice.
  * Monetized solely via trainer subscriptions; the trainee experience remains 100% free.
* **Upstream Open-Source Compliance:**
  * Maintain full license compliance with the upstream GymMane repository (copyright notices, license preservation, and any copyleft/distribution obligations) across forked and extended modules.

---

## 2. Regulatory & Jurisdiction Baseline (Spain / Catalonia Focus)

### 2.1 Sports Profession Regulation (Catalonia Ley 3/2008)
* **Platform Operator vs. Regulated Coach Separation:**
  * The app developer/platform is a software and marketplace provider—not a practicing personal trainer—and therefore does not require sports-profession registration.
  * Trainers operating in Spain—specifically **Catalonia under Ley 3/2008** (*ejercicio de las profesiones del deporte*)—must meet statutory qualification and registration requirements (**ROPEC** or **COPLEFC** collegiate/associate status) and hold **civil liability insurance (*Seguro de Responsabilidad Civil*)** when not working solely as an employee.
  * **[Trainer App Agent] & [Backend Agent Requirement]:** Collect and display trainer qualification status, registration identifiers (e.g., ROPEC/COPLEFC where applicable), and liability insurance attestation, paired with clear disclaimers separating software tools from regulated coaching services.

### 2.2 Supervisory Authorities: AEPD vs. Regional Authorities (APDCAT)
* **Competent Authority Split:**
  * **AEPD (*Agencia Española de Protección de Datos*):** Primary supervisory authority for private-sector apps, commercial platforms, self-employed (*autónomo*) trainers, and cross-border EU processing involving Spain.
  * **APDCAT (*Autoritat Catalana de Protecció de Dades*) / Regional DPAs (Basque Country, Andalusia):** Regional authorities govern **public-sector bodies** (e.g., municipal sports centers, public universities) within their territories. If the platform ever integrates B2G/public municipal gym accounts in Catalonia, APDCAT rules apply to those public controllers; for private consumer/trainer usage, **AEPD** is the lead regulator.

### 2.3 GDPR & Spanish LOPDGDD (Organic Law 3/2018) Operational Requirements
* **Special Category Data (GDPR Art. 9 / LOPDGDD Art. 9):**
  * Menstrual cycle/period logs, biometric/bio telemetry, and injury/health notes constitute sensitive health/biometric data. Require **explicit, granular, purpose-specific consent** before any network sync or trainer exposure.
  * Note: AEPD strictly treats biometric and health-adjacent inference data as high-risk special category data requiring rigorous necessity and DPIA evaluation.
* **Digital Consent Age Gate (LOPDGDD Art. 7):**
  * Spain sets digital consent at **age 14** (under 14 requires verifiable parental/guardian consent). Enforce age verification at account/sharing activation (recommended platform floor: **14+** for self-tracking sync, **16+ or 18+** for commercial trainer hiring).
* **Mandatory Layered Privacy Notice (LOPDGDD Art. 11):**
  * Implement Spain's two-layer information standard at every consent touchpoint:
    * **Layer 1 (In-App Toggle Dialog):** Concise summary naming the Data Controller, exact purpose (sharing category X with linked trainer Y), legal basis (explicit consent), recipient scope (zero-retention view-only trainer), and direct tap-to-revoke right.
    * **Layer 2 (Full Privacy Policy Link):** Complete GDPR Arts. 13/14 disclosures, retention periods, controller/processor roles, and right to lodge a complaint with the **AEPD**.
* **Controller vs. Processor Role Clarity (GDPR Arts. 26 & 28):**
  * Establish explicit Data Processing Agreements (DPAs) in trainer onboarding: the platform acts as controller for platform account/subscription operations and processor/intermediary for encrypted relay, while independent trainers act as independent controllers (or joint controllers where defined) for coaching decisions—bound by strict contractual anti-retention clauses.
* **Data Subject Rights & Data Blocking (*Bloqueo de Datos* — LOPDGDD Art. 32):**
  * Support automated **Access, Rectification, Erasure, Portability, Restriction, and Objection** requests (1-month response SLA).
  * Under **LOPDGDD Art. 32**, when a user deletes an account or revokes data that cannot yet be purged due to tax/billing/legal-claim limitation periods (e.g., trainer subscription invoices), the backend must place retained metadata into a cryptographically/logically **blocked state**—inaccessible for operational use and reserved solely for judicial/regulatory inspection.
* **DPIA & DPO Governance (GDPR Arts. 35, 37 / LOPDGDD Art. 34):**
  * **Pre-Launch DPIA:** Complete and document a **Data Protection Impact Assessment (DPIA)** before launching trainer sharing because the system processes special-category health/period data at scale.
  * **DPO Assessment:** Monitor LOPDGDD Art. 34 triggers (mandatory DPO if scaling into systematic user profiling or formal healthcare-center operations; notify AEPD within 10 days if triggered).
* **Incident Response & Breach Logging (GDPR Arts. 33–34):**
  * Maintain a **mandatory internal security incident register** for *all* incidents regardless of severity.
  * Notify the **AEPD within 72 hours** (`sede.aepd.gob.es`) for any breach posing risk to user rights, and notify affected users without undue delay if high risk exists. Retain compliance/audit evidence for at least **18–36 months** to cover AEPD preliminary investigation windows.
* **Adjacent Spanish Digital & Wellness Boundaries:**
  * **LSSI-CE (Law 34/2002 Arts. 10, 21, 22.2, 27–28):** Include a permanently accessible *Aviso Legal* (developer/company full name, NIF/CIF, postal address, contact email, and registry details if applicable) in both apps. Enforce prior opt-in for any promotional emails (Art. 21), equal-prominence Accept/Reject controls for any non-essential telemetry/cookies (Art. 22.2), and electronic contract pre-contractual terms + order confirmation for trainer subscriptions (Arts. 27–28).
  * **Wellness vs. Medical Device Boundary (EU MDR / AEMPS):** Frame all AI outputs and trainer dashboards strictly around **fitness, performance, and general lifestyle tracking**—never medical diagnosis, clinical monitoring, or disease treatment—to stay outside regulated medical device software rules.

---

## 3. Granular Consent, Double Opt-In, UI Component, Patch Inbox & Offline Outbox Spec (`[Trainee App Agent]`)
All sharing and cloud/AI features are **OFF by default**. Local-only mode must function with zero network calls.

1. **Separated Category Toggles (No "All-or-Nothing" Sync):**
   * `goals_and_programming`
   * `workout_performance` (sets, reps, loads, volume)
   * `bio_data` (weight, measurements, wearables/HRV)
   * `mood_tracking`
   * `period_cycle_tracking`
   * `habits_tracking`
   * `nutrition_tracking`
   * If a toggle is `OFF`, records in that bucket **never leave the trainee's local SQLite database**.
2. **Double Opt-In + LOPDGDD Art. 11 Layered Notice Flow:**
   * **Step 1 (Module Activation):** Explicit opt-in to enable "Trainer Sharing" (includes age >= 14 confirmation).
   * **Step 2 (Per-Toggle Confirmation Modal):** Triggered whenever any individual toggle transitions `OFF -> ON`.
     * Displays **Layer 1 privacy summary** + link to **Layer 2 full policy**.
     * Explicitly lists:
       1. *Exact fields shared.*
       2. *Coaching benefit.*
       3. *Why the user may prefer NOT to share it* (sensitivity of cycle/mood/bio telemetry).
3. **14-Day Dismissal Rule & Auto-Restore State Machine:**
   * Checkbox: *"Keep my current sharing choices without reminding me for the next 14 days."*
   * **Hard 14-Day Expiration:** Persist `dismissed_at` (monotonic + UTC timestamp check) locally. Once `now - dismissed_at >= 14 days`, reset `dismissal_active = false` and re-display the periodic privacy check-in banner/prompt on the next sharing session.
   * **Immediate Invalidation on Any Toggle Mutation:** Any change (`ON -> OFF` or `OFF -> ON`) to **any** toggle in the category list immediately sets `dismissed_at = null` and `dismissal_active = false`, forcing fresh explicit acknowledgment.
   * **Offline Clock-Tamper Guard:** Record both `dismissedAtUtc` and device monotonic uptime (`dismissedMonotonicMs`). If system wall clock moves backward or monotonic elapsed time exceeds 14 days (`1,209,600,000 ms`), invalidate dismissal immediately.
4. **Consent UI Component Contract & Accessibility:**
   * **Step-1 Modal (`TrainerModuleActivationModal`):** Props `{ isOpen: boolean; ageConfirmed14Plus: boolean; onConfirmAgeAndEnable: () => void; onCancel: () => void }`; primary and secondary buttons must have equal visual weight and keyboard/screen-reader focus order.
   * **Step-2 Modal (`BucketDoubleOptInModal`):** Props `{ bucketId: DataBucketId; locale: 'en' | 'es' | 'ca'; layer1Summary: string; fieldsShared: string[]; coachingBenefit: string; whyPreferNotToShare: string; onOpenLayer2Policy: () => void; onConfirmShare: (dismiss14Days: boolean) => void; onCancel: () => void }`; default state of `dismiss14Days` is `false` (never pre-checked).
   * **14-Day Check-In Banner (`PrivacyCheckInBanner`):** Shown when `evaluate14DayDismissal(...).isDismissalValid === false` while `moduleEnabled === true`; provides one-tap **Review Sharing Toggles** or **Keep Current Choices (14 Days)**.
5. **Offline Outbox Queueing & Conflict Resolution:**
   * **Outbound Envelope Queue (`sync_outbox`):** When offline, newly encrypted bucket envelopes queue locally with `{ bucketId, keyVersion, messageId, payloadCiphertext }`.
   * **Revocation Precedence Rule:** Whenever a bucket flips `ON -> OFF` (or trainer unlinks), immediately purge all queued `sync_outbox` entries for that `bucketId` (or all buckets on unlink) and enqueue a high-priority `REVOKE_BUCKET` action first upon reconnect—**never** flushing stale pre-revocation envelopes.
   * **Incoming Coaching Patch Application & ACK Flow:** `CoachingAdjustmentPatch` payloads are fetched/ACKed only when `module_enabled = 1` and `linked_trainer_id` matches; Trainee App decrypts with the relationship private key, validates via `CoachingAdjustmentPatchSchema`, surfaces a review card (**Apply to Template** or **Dismiss**) without silently mutating existing templates, calls `PatchApplyAdapter.applyPatch(...)` upon approval, and sends `ACK` so the backend deletes the transient relay blob.

---

## 4. Zero-Retention Trainer Architecture & Cryptography (`[Backend & Cryptography Agent]` + `[Trainer App Agent]`)

### 4.1 Per-Bucket Client-Side Encryption & Key Lifecycle
1. **Key Hierarchy (`[Trainee App Agent]`):**
   * **Master Seed (`M_trainee`):** 256-bit random secret stored exclusively in OS hardware-backed keystore (Android Keystore / iOS Keychain).
   * **Hardware Seed Provider Contract (`[Trainee App Agent]`):** Expose an internal `HardwareSeedProvider` (`getOrCreateMasterSeed32Bytes(): Promise<Uint8Array>`, `rotateMasterSeed32Bytes(): Promise<Uint8Array>`, `wipeMasterSeed(): Promise<void>`) restricted strictly to `/extensions/trainer-sync` key derivation; raw seed buffers must be zeroed (`seed.fill(0)`) immediately after `deriveBucketDek` completes and never passed into React/UI state or logs. If keystore retrieval fails due to hardware/biometric lock error, surface a non-fatal "Keystore Unavailable" banner and halt sync rather than falling back to unencrypted/plaintext storage.
   * **Bucket Data Encryption Keys (`DEK_<bucket_id>_v<N>`):** Derived independently per bucket (`HKDF-SHA256(M_trainee, info="bucket:" + bucketId + ":v" + N)`).
   * **Payload Encryption:** AEAD (`XChaCha20-Poly1305` or `AES-256-GCM`), random nonce per upload, AAD = `UTF8(traineeId + "|" + bucketId + "|" + keyVersion)`.
2. **Ephemeral Session Key Wrapping (`[Trainee App Agent]` -> `[Backend]` -> `[Trainer App Agent]`):**
   * Trainer App generates an **ephemeral X25519 session keypair** `(sk_session, pk_session)` in volatile RAM when opening a client session (TTL = 15 minutes; never persisted to disk).
   * Trainee App wraps `DEK_<bucket_id>_v<N>` using `X25519(sk_trainee_ephemeral, pk_session)` + `HKDF-SHA256` -> `AES-256-GCM` key-wrap, producing `EphemeralTrainerKeyGrant`.
   * **Offline Trainee Handling:** If the trainee's device is offline when a trainer opens a view, the trainee may optionally pre-issue short-lived time-windowed grants (max 24h rolling window) *only* for active toggles; turning a toggle `OFF` locally immediately queues a high-priority revocation call and wipes local sync state.
3. **Instant Cryptographic Revocation Sequence:**
   * Triggered by: trainee flipping bucket `ON -> OFF`, unlinking trainer, or account deletion.
   * **Step 1:** `[Trainee App]` immediately ceases outbound sync for `bucketId`, increments `keyVersion = N + 1`, and derives `DEK_<bucket_id>_v<N+1>`.
   * **Step 2:** `[Trainee App]` calls `POST /v1/trainee/consent/revoke` with `{ bucketId, revokedUpToKeyVersion: N }`.
   * **Step 3:** `[Backend]` atomically deletes all `EphemeralTrainerKeyGrant` rows and `EncryptedBucketEnvelope` blobs for `(traineeId, bucketId, keyVersion <= N)` in a single DB transaction.
   * **Step 4:** `[Backend]` pushes `{ type: "REVOKE_BUCKET", traineeId, bucketId, revokedVersion: N }` over active WebSocket/SSE connections to `[Trainer App]`.
   * **Step 5:** `[Trainer App]` immediately zeroes the in-memory `DEK` and decrypted view state for `(traineeId, bucketId)` and renders a locked state.

### 4.2 Zero-Retention Coaching Adjustment Reply Protocol & Composer Rules (`[Trainer App Agent]`)
Trainers send programming adjustments and advice **without** copying or storing the trainee's underlying telemetry:
1. **Reference-Only Patch Format:** Trainer coaching replies (`CoachingAdjustmentPatch`) reference **only opaque workout template/goal IDs** (e.g., `templateId`, `exerciseSlotId`, target sets/reps/RPE adjustments, and free-text coaching advice)—never echoing raw period, mood, or bio telemetry values.
2. **Trainee-Encrypted Delivery:** `[Trainer App]` encrypts the `CoachingAdjustmentPatch` to the trainee's long-term public key (`pk_trainee`) and submits `POST /v1/trainer/adjustments/send`.
3. **Ephemeral Relay & Auto-Purge:** `[Backend]` stores the encrypted patch blob with a strict `7-day` TTL and deletes it immediately upon `ACK` receipt from `[Trainee App]`. `[Trainer App]` wipes the outbound draft from RAM upon successful `201 Created` response.
4. **Coaching Patch Composer & Template-Diff Rules (`[Trainer App Agent]`):**
   * The composer renders only opaque `templateId` / `exerciseSlotId` selectors and delta fields (`setsDelta`, `repsTarget`, `rpeTarget`, `coachingNote`); raw telemetry values from `EphemeralTrainerSessionVault` cannot be pasted or auto-injected into `coachingNote`.
   * Draft patch state is kept in volatile component memory only and zeroed on send (`201 Created`), trainee switch, `BUCKET_REVOKED_LOCKED` on the relevant bucket, or `ACCESS_TERMINATED`.

### 4.3 Trainer App Anti-Retention Guardrails, Volatile Vault, View State Machine, WS Reconnect & Multi-Trainee Isolation (`[Trainer App Agent]` + `[Backend Agent]`)
* **Volatile RAM-Only Decryption:** Decrypted trainee data lives strictly in ephemeral in-memory state during active viewing. Zero writes to SQLite, IndexedDB, localStorage, HTTP disk caches (`Cache-Control: no-store, no-cache, must-revalidate, max-age=0`), or crash-reporting breadcrumbs.
* **Mandatory Memory Wipe Triggers:** Zero/clear decrypted state and `sk_session` immediately on: logout, app backgrounding/screen lock, 15-minute TTL expiration, `REVOKE_BUCKET` WebSocket event, switching active trainee views, or **any WebSocket disconnect during an active session**.
* **Export & Capture Prevention:** Disable CSV/PDF export, clipboard copy on sensitive health components, and enable OS screen-capture protection (`FLAG_SECURE` on Android / iOS screenshot detection & blur overlay), reinforced by contractual non-retention terms.
* **Trainer Client View State Machine:**
  * `IDLE_ROSTER` -> (select trainee) -> `LOADING_GRANT` -> (valid grants + envelopes decrypted in RAM) -> `ACTIVE_RAM_VIEW`.
  * `ACTIVE_RAM_VIEW` -> (15m TTL tick, `APP_BACKGROUNDED`, or `WS_DISCONNECTED`) -> `SESSION_EXPIRED_WIPE` (RAM zeroed; shows "Renew Session" prompt without caching prior values).
  * `ACTIVE_RAM_VIEW` -> (`REVOKE_BUCKET` event for `bucketId`) -> `BUCKET_REVOKED_LOCKED` (that specific bucket's RAM buffer is zeroed immediately and replaced by a "Sharing Disabled by Trainee" placeholder while other active buckets remain governed by their own TTLs).
  * `ACTIVE_RAM_VIEW` -> (`UNLINK_TRAINEE` or `403` subscription/verification block) -> `ACCESS_TERMINATED` (full vault wipe + navigation back to `IDLE_ROSTER`).
* **Typed WebSocket Event Envelopes & Reconnect Backoff:**
  * All `WS /v1/trainer/events` messages use `{ eventId: string; type: 'REVOKE_BUCKET' | 'UNLINK_TRAINEE' | 'SESSION_TTL_EXPIRED'; emittedAtUtc: string; traineeAliasId: string; bucketId?: DataBucketId; revokedUpToKeyVersion?: number }`.
  * If the WebSocket drops while in `ACTIVE_RAM_VIEW`, `[Trainer App]` immediately calls `vault.wipeAll('SESSION_TTL_EXPIRED')` and retries connection with jittered exponential backoff (`1s`, `2s`, `4s`, `8s`, capped at `30s`)—never assuming uninterrupted revocation delivery across a dropped socket.
* **Multi-Trainee Roster Switching & Cross-Trainee Isolation:**
  * The roster lists only `traineeAliasId` entries with active non-revoked links; when switching from `traineeA` to `traineeB`, `[Trainer App]` executes `vault.wipeAll('NEW_SESSION_OPEN')` and clears any unsent patch draft for `traineeA` before requesting `pk_session` for `traineeB` so no decrypted bytes or patch fields from `traineeA` can ever bleed into `traineeB`'s view.

```typescript
// [Trainer App Agent] Volatile-Memory Session Vault (Zero Disk Persistence)
export class EphemeralTrainerSessionVault {
  private sessionPrivateKey: CryptoKey | null = null;
  private activeTraineeId: string | null = null;
  private decryptedBuckets: Map<string, Uint8Array> = new Map();
  private ttlTimer: ReturnType<typeof setTimeout> | null = null;

  public async openSession(traineeId: string, ttlMs = 15 * 60 * 1000): Promise<Uint8Array> {
    this.wipeAll('NEW_SESSION_OPEN');
    const kp = await crypto.subtle.generateKey({ name: 'X25519' }, false, ['deriveBits']);
    this.sessionPrivateKey = kp.privateKey;
    this.activeTraineeId = traineeId;
    this.ttlTimer = setTimeout(() => this.wipeAll('SESSION_TTL_EXPIRED'), ttlMs);
    const pubRaw = await crypto.subtle.exportKey('raw', kp.publicKey);
    return new Uint8Array(pubRaw);
  }

  public storeDecryptedBucket(bucketId: string, utf8Bytes: Uint8Array): void {
    this.wipeBucket(bucketId);
    this.decryptedBuckets.set(bucketId, utf8Bytes);
  }

  public wipeBucket(bucketId: string): void {
    const existing = this.decryptedBuckets.get(bucketId);
    if (existing) {
      existing.fill(0); // Overwrite buffer in RAM before dereferencing
      this.decryptedBuckets.delete(bucketId);
    }
  }

  public wipeAll(reason: 'APP_BACKGROUNDED' | 'LOGOUT' | 'SESSION_TTL_EXPIRED' | 'NEW_SESSION_OPEN' | 'UNLINKED'): void {
    if (this.ttlTimer) {
      clearTimeout(this.ttlTimer);
      this.ttlTimer = null;
    }
    for (const bucketId of Array.from(this.decryptedBuckets.keys())) {
      this.wipeBucket(bucketId);
    }
    this.sessionPrivateKey = null;
    this.activeTraineeId = null;
  }
}
```

* **Native OS Screen-Protection Hooks (`[Trainer App Agent]`):**
  * **Android (`MainActivity.kt`):** Apply `window.setFlags(WindowManager.LayoutParams.FLAG_SECURE, WindowManager.LayoutParams.FLAG_SECURE)` globally across all authenticated trainer routes to block screenshots, screen recording, and recents-switcher thumbnails.
  * **iOS (`SceneDelegate.swift` / React Native `AppState`):** Attach an opaque blur overlay on `UIApplication.willResignActiveNotification` (preventing app-switcher snapshot caching) and subscribe to `UIApplication.userDidTakeScreenshotNotification` to immediately call `vault.wipeAll('APP_BACKGROUNDED')` and log a compliance warning event.

### 4.4 Atomic Trainee–Trainer Unlink & Full Cryptographic Wipe Sequence
When a trainee unlinks a trainer (or initiates account erasure):
1. **`[Trainee App]`:** Sets `linked_trainer_id = NULL`, `trainee_alias_id = NULL`, `module_enabled = 0`, and sets all 7 `bucket_consent_state.enabled = 0` with `key_version = key_version + 1` in a single local SQLite transaction; clears queued outbound sync envelopes for that relationship.
2. **`[Backend]`:** Executes `DELETE /v1/trainee/links/{trainerId}` inside a serializable DB transaction that removes the link record, deletes all `ephemeral_trainer_key_grants` for `(traineeId, trainerId)`, deletes all `encrypted_bucket_envelopes` for `traineeId` (if no other active link exists), purges undelivered `CoachingAdjustmentPatch` blobs for `(traineeId, trainerId)`, and emits `UNLINK_TRAINEE` over WebSocket.
3. **`[Trainer App]`:** Upon `UNLINK_TRAINEE` (or next poll), immediately calls `vault.wipeAll('UNLINKED')`, removes `traineeAliasId` from the active trainer roster in RAM, and disables any pending `CoachingAdjustmentPatch` composer for that trainee.

### 4.5 Backend Rate-Limiting, Replay Protection, Audit Logging & Observability (`[Backend & Cryptography Agent]`)
* **Replay Protection:** Every envelope upload and grant request must include a unique `message_id` / `nonce` and `timestamp` within a `±120s` clock window; reject duplicate nonces or stale timestamps (`HTTP 409 / 401`).
* **Rate Limiting:** Enforce per-actor token-bucket rate limits (e.g., 60 envelope writes/min per trainee, 30 `/sessions/open` calls/min per trainer, 10 invite creations/hour per trainer) with `HTTP 429 Too Many Requests`.
* **Privacy-Safe Operational Audit Logs:** Log only non-sensitive metadata (`timestamp`, `actor_role`, `action_type` such as `CONSENT_REVOKED`, `SESSION_OPENED`, `LINK_DELETED`, `SUBSCRIPTION_STATE_CHANGED`, and `http_status`). **Never log** plaintext health/workout values, raw nonces/keys, trainee emails/names, or request/response bodies containing client data.
* **Observability Alert Thresholds:** Alert on-call ops when: (1) HTTP `409` replay rejections spike above `25/min`, (2) HTTP `429` rate-limit hits exceed `50/min`, (3) the 5-minute TTL sweep job fails or falls behind by `> 10 minutes` on expired grants/envelopes/patches, or (4) billing webhook signature verification fails (`>= 3` failures in `5 minutes`).

### 4.6 Trainer Onboarding & Catalonia Credential Verification Workflow (`[Trainer App Agent]` + `[Backend Agent]`)
* **Onboarding Inputs:** Public display name, `autonomousCommunity` (default `'ES-CT'` for Catalonia), `qualificationType` (`CAFYD`, `TSAF`, `CERT_PROFESIONAL`, `EU_HOMOLOGATED`, `OTHER`), `registryType` (`ROPEC`, `COPLEFC`, `NONE_APPLICABLE`), `registryNumber`, `liabilityInsuranceDeclared` + `liabilityInsuranceExpiry`, and signed `dpaAcceptedAt`.
* **Verification State Transitions:**
  * `unverified` -> (submits compliance metadata + DPA) -> `pending_docs` -> (verified/approved or suspended upon insurance/registry expiry or policy breach) -> `verified_active` | `suspended`.
* **Expiry & Suspension Guard:** If `liabilityInsuranceExpiry` passes or a registry record is flagged invalid, `[Backend Agent]` transitions `verificationStatus` to `suspended`, blocks new `/v1/trainer/invites` and `/v1/trainer/sessions/open` calls (`HTTP 403`), and notifies the trainer to update credentials.
* **Credential Renewal & Grace-Period Warning Flow (`[Trainer App Agent]` + `[Backend & Cryptography Agent]`):**
  * At `30 days` and `7 days` prior to `liabilityInsuranceExpiry` (or registry renewal date), `[Backend Agent]` flags `renewal_warning_due = true` so `[Trainer App Agent]` displays a non-blocking renewal banner inside the trainer workspace; once the expiry timestamp passes without renewal confirmation, `verificationStatus` transitions to `suspended`, active grants are deleted, and `/sessions/open` returns `HTTP 403` until re-verified.

### 4.7 JWT Authentication, Claims, Refresh & `401` vs. `403` Contract (`[Backend & Cryptography Agent]` + `[Trainee App Agent]` + `[Trainer App Agent]`)
* **Bearer Token Claims:** Short-lived access tokens (`TTL = 15 minutes`) carry `sub` (pseudonymous/account ID), `role` (`'trainee'` | `'trainer'`), `scope` (`'trainee:sync'` | `'trainer:session'`), `jti` (unique token ID), `iat`, and `exp`; refresh tokens rotate on use with single-use revocation tracking (`HTTP 401` on invalid/expired/replayed tokens).
* **`401` vs. `403` Separation:** Return `HTTP 401` for missing, malformed, expired, or unauthenticated credentials; return `HTTP 403` for authenticated callers lacking policy eligibility (e.g., trainer with `subscription_active = false` or `verification_status != 'verified_active'`, or trainee without active link/consent).

### 4.8 Complete REST & WebSocket API Contract Matrix (`[Backend & Cryptography Agent]`)
All authenticated requests require `Authorization: Bearer <short_lived_jwt>`, `X-Request-Timestamp: <ISO-8601_UTC>`, and `X-Message-Nonce: <unique_uuid_or_nonce>`.

| Method & Path | Role | Purpose & Key Status Codes |
| :--- | :--- | :--- |
| `POST /v1/trainer/invites` | Trainer | Creates 24h single-use invite token (`201 Created`; `403` if unverified or inactive subscription). |
| `GET /v1/invites/{inviteToken}/preview` | Trainee | Returns trainer public card, `ES-CT` / `ROPEC` / `COPLEFC` / insurance declaration, and independent-coach disclaimer (`200 OK`; `404`/`410` if expired/used). |
| `POST /v1/trainee/links/confirm` | Trainee | Establishes pseudonymous `traineeAliasId` + `X25519` relationship pubkey exchange (`201 Created`; all toggles default `OFF`). |
| `DELETE /v1/trainee/links/{trainerId}` | Trainee | Atomically unlinks trainer, deletes grants/envelopes/patches, emits `UNLINK_TRAINEE` (`204 No Content`). |
| `PUT /v1/trainee/buckets/{bucketId}/envelope` | Trainee | Upserts AEAD ciphertext envelope for active `keyVersion` (`200 OK`; `409` on replay; `429` on rate limit). |
| `POST /v1/trainee/consent/revoke` | Trainee | Purges grants/envelopes for `bucketId` (or `'ALL'`) up to `revokedUpToKeyVersion`, emits `REVOKE_BUCKET` (`200 OK`). |
| `POST /v1/trainer/sessions/open` | Trainer | Opens 15m RAM session with `pk_session`, returns active `EphemeralTrainerKeyGrant[]` + `EncryptedBucketEnvelope[]` with `Cache-Control: no-store` (`200 OK`; `403` if ineligible). |
| `POST /v1/trainer/adjustments/send` | Trainer | Delivers trainee-encrypted `CoachingAdjustmentPatch` with 7-day auto-purge TTL (`201 Created`). |
| `WS /v1/trainer/events` | Trainer | Real-time push stream for `REVOKE_BUCKET`, `UNLINK_TRAINEE`, and `SESSION_TTL_EXPIRED`. |

---

## 5. Reference Cryptographic, Validation & State-Machine Modules

### 5.1 Dual Monotonic + UTC 14-Day Consent Evaluator (`[Trainee App Agent]`)
```typescript
const FOURTEEN_DAYS_MS = 14 * 24 * 60 * 60 * 1000; // 1,209,600,000 ms

export interface DismissalEvaluationInput {
  dismissedAtUtc: string | null;
  dismissedMonotonicMs: number | null;
  nowUtcMs: number;
  nowMonotonicMs: number;
}

export interface DismissalEvaluationResult {
  isDismissalValid: boolean;
  invalidationReason:
    | 'NONE'
    | 'NEVER_DISMISSED'
    | 'EXPIRED_14_DAYS'
    | 'CLOCK_ROLLBACK_DETECTED'
    | 'DEVICE_REBOOT_OR_MONOTONIC_RESET';
}

export function evaluate14DayDismissal(
  input: DismissalEvaluationInput
): DismissalEvaluationResult {
  if (!input.dismissedAtUtc || input.dismissedMonotonicMs === null) {
    return { isDismissalValid: false, invalidationReason: 'NEVER_DISMISSED' };
  }

  const dismissedUtcMs = Date.parse(input.dismissedAtUtc);
  if (Number.isNaN(dismissedUtcMs) || input.nowUtcMs < dismissedUtcMs) {
    return { isDismissalValid: false, invalidationReason: 'CLOCK_ROLLBACK_DETECTED' };
  }

  if (input.nowMonotonicMs < input.dismissedMonotonicMs) {
    return { isDismissalValid: false, invalidationReason: 'DEVICE_REBOOT_OR_MONOTONIC_RESET' };
  }

  const utcElapsed = input.nowUtcMs - dismissedUtcMs;
  const monotonicElapsed = input.nowMonotonicMs - input.dismissedMonotonicMs;

  if (utcElapsed >= FOURTEEN_DAYS_MS || monotonicElapsed >= FOURTEEN_DAYS_MS) {
    return { isDismissalValid: false, invalidationReason: 'EXPIRED_14_DAYS' };
  }

  return { isDismissalValid: true, invalidationReason: 'NONE' };
}
```

### 5.2 Per-Bucket HKDF Key Derivation, Ephemeral Session Wrapping & Envelope Encrypt/Decrypt (`[Trainee App Agent]` + `[Trainer App Agent]`)
```typescript
export async function deriveBucketDek(
  masterSeed32Bytes: Uint8Array,
  bucketId: string,
  keyVersion: number
): Promise<CryptoKey> {
  const baseKey = await crypto.subtle.importKey(
    'raw',
    masterSeed32Bytes,
    { name: 'HKDF' },
    false,
    ['deriveKey']
  );

  const info = new TextEncoder().encode(`gymmane-fork:bucket:${bucketId}:v${keyVersion}`);
  const salt = new TextEncoder().encode('es-cat-zero-retention-v1');

  return crypto.subtle.deriveKey(
    { name: 'HKDF', hash: 'SHA-256', salt, info },
    baseKey,
    { name: 'AES-GCM', length: 256 },
    true, // Extractable ONLY transiently for wrapping to an active trainer session pubkey
    ['encrypt', 'decrypt']
  );
}

export async function encryptBucketEnvelope(
  bucketDek: CryptoKey,
  plaintextUtf8: string,
  aadContext: string
): Promise<{ nonceBase64: string; ciphertextBase64: string }> {
  const nonce = crypto.getRandomValues(new Uint8Array(12));
  const encoded = new TextEncoder().encode(plaintextUtf8);
  const cipherBuffer = await crypto.subtle.encrypt(
    { name: 'AES-GCM', iv: nonce, additionalData: new TextEncoder().encode(aadContext) },
    bucketDek,
    encoded
  );
  return {
    nonceBase64: Buffer.from(nonce).toString('base64'),
    ciphertextBase64: Buffer.from(cipherBuffer).toString('base64'),
  };
}

export async function unwrapAndDecryptBucketForTrainer(params: {
  sessionPrivateKey: CryptoKey;
  ephemeralTraineePubKeyBase64: string;
  wrapNonceBase64: string;
  wrappedDekBase64: string;
  envelopeNonceBase64: string;
  ciphertextBase64: string;
  contextAad: string;
}): Promise<Uint8Array> {
  const traineeEphPub = await crypto.subtle.importKey(
    'raw',
    Buffer.from(params.ephemeralTraineePubKeyBase64, 'base64'),
    { name: 'X25519' },
    false,
    []
  );
  const sharedBits = await crypto.subtle.deriveBits(
    { name: 'X25519', public: traineeEphPub },
    params.sessionPrivateKey,
    256
  );
  const kekMaterial = await crypto.subtle.importKey('raw', sharedBits, { name: 'HKDF' }, false, ['deriveKey']);
  const kek = await crypto.subtle.deriveKey(
    {
      name: 'HKDF',
      hash: 'SHA-256',
      salt: new TextEncoder().encode('ephemeral-grant-wrap-v1'),
      info: new TextEncoder().encode(params.contextAad),
    },
    kekMaterial,
    { name: 'AES-GCM', length: 256 },
    false,
    ['unwrapKey']
  );

  const rawDek = await crypto.subtle.unwrapKey(
    'raw',
    Buffer.from(params.wrappedDekBase64, 'base64'),
    kek,
    {
      name: 'AES-GCM',
      iv: Buffer.from(params.wrapNonceBase64, 'base64'),
      additionalData: new TextEncoder().encode(params.contextAad),
    },
    { name: 'AES-GCM', length: 256 },
    false,
    ['decrypt']
  );

  const plainBuf = await crypto.subtle.decrypt(
    {
      name: 'AES-GCM',
      iv: Buffer.from(params.envelopeNonceBase64, 'base64'),
      additionalData: new TextEncoder().encode(params.contextAad),
    },
    rawDek,
    Buffer.from(params.ciphertextBase64, 'base64')
  );

  return new Uint8Array(plainBuf);
}

export async function wrapDekForTrainerSession(
  bucketDek: CryptoKey,
  trainerSessionPubKeyRaw: Uint8Array,
  contextAad: string
): Promise<{ wrappedDekBase64: string; ephemeralTraineePubKeyBase64: string; nonceBase64: string }> {
  const ephPair = await crypto.subtle.generateKey({ name: 'X25519' }, true, ['deriveBits']);
  const trainerPub = await crypto.subtle.importKey(
    'raw',
    trainerSessionPubKeyRaw,
    { name: 'X25519' },
    false,
    []
  );

  const sharedBits = await crypto.subtle.deriveBits(
    { name: 'X25519', public: trainerPub },
    ephPair.privateKey,
    256
  );
  const sharedKeyMaterial = await crypto.subtle.importKey('raw', sharedBits, { name: 'HKDF' }, false, ['deriveKey']);
  const kek = await crypto.subtle.deriveKey(
    {
      name: 'HKDF',
      hash: 'SHA-256',
      salt: new TextEncoder().encode('ephemeral-grant-wrap-v1'),
      info: new TextEncoder().encode(contextAad),
    },
    sharedKeyMaterial,
    { name: 'AES-GCM', length: 256 },
    false,
    ['wrapKey']
  );

  const nonce = crypto.getRandomValues(new Uint8Array(12));
  const wrapped = await crypto.subtle.wrapKey('raw', bucketDek, kek, {
    name: 'AES-GCM',
    iv: nonce,
    additionalData: new TextEncoder().encode(contextAad),
  });

  const ephPubRaw = new Uint8Array(await crypto.subtle.exportKey('raw', ephPair.publicKey));
  return {
    wrappedDekBase64: Buffer.from(wrapped).toString('base64'),
    ephemeralTraineePubKeyBase64: Buffer.from(ephPubRaw).toString('base64'),
    nonceBase64: Buffer.from(nonce).toString('base64'),
  };
}
```

### 5.3 Shared Runtime Payload Schemas (`Zod`) & Sample Payloads for All 7 Buckets
```typescript
import { z } from 'zod';

export const DataBucketIdSchema = z.enum([
  'goals_and_programming',
  'workout_performance',
  'bio_data',
  'mood_tracking',
  'period_cycle_tracking',
  'habits_tracking',
  'nutrition_tracking',
]);

// Reference-only coaching reply: NO raw period/mood/bio telemetry echoed
export const CoachingAdjustmentPatchSchema = z.object({
  patchId: z.string().uuid(),
  traineeAliasId: z.string().uuid(),
  trainerId: z.string().uuid(),
  targetTemplateId: z.string().min(1).max(128),
  adjustments: z.array(
    z.object({
      exerciseSlotId: z.string().min(1).max(128),
      setsDelta: z.number().int().min(-10).max(10).optional(),
      repsTarget: z.string().max(32).optional(),
      rpeTarget: z.number().min(1).max(10).optional(),
      coachingNote: z.string().max(1000).optional(),
    })
  ).max(50),
  createdAtUtc: z.string().datetime(),
});
```

```json
{
  "goals_and_programming": {
    "windowDays": 14,
    "primaryGoal": "strength_hypertrophy",
    "weeklyTargetSessions": 4,
    "activeTemplateIds": ["tpl_upper_lower_a"]
  },
  "workout_performance": {
    "windowDays": 14,
    "sessions": [
      {
        "sessionId": "sess_01",
        "dateUtc": "2026-12-03T18:00:00Z",
        "templateId": "tpl_upper_lower_a",
        "entries": [{ "exerciseSlotId": "slot_squat", "sets": 4, "reps": [5, 5, 5, 6], "loadKg": 110, "rpe": 8.0 }]
      }
    ]
  },
  "bio_data": {
    "windowDays": 14,
    "metrics": [{ "dateUtc": "2026-12-04T07:30:00Z", "weightKg": 64.2, "restingHrBpm": 56, "hrvMs": 72 }]
  },
  "mood_tracking": {
    "windowDays": 14,
    "checkIns": [{ "dateUtc": "2026-12-04T20:00:00Z", "moodScore1To5": 4, "stressScore1To5": 2, "fatigueScore1To5": 3 }]
  },
  "period_cycle_tracking": {
    "windowDays": 30,
    "cycles": [{ "cycleStartDate": "2026-11-18", "phaseTag": "luteal", "symptomSeverity0To3": 1 }]
  },
  "habits_tracking": {
    "windowDays": 14,
    "dailyCompletion": [{ "dateUtc": "2026-12-04", "waterLiters": 2.4, "steps": 9200, "sleepHours": 7.8 }]
  },
  "nutrition_tracking": {
    "windowDays": 14,
    "dailyTotals": [{ "dateUtc": "2026-12-04", "kcal": 2350, "proteinG": 145, "carbsG": 250, "fatG": 75 }]
  }
}
```

### 5.4 Trainer Subscription, LSSI-CE Arts. 27–28 Contracting, Webhooks & LOPDGDD Art. 32 State Machine (`[Backend & Cryptography Agent]` + `[Trainer App Agent]`)
* **States:** `trialing` -> `active` -> `past_due` (max 7-day grace window) -> `canceled` / `suspended`.
* **Idempotent Webhook & Grace-Period Enforcement:**
  * Deduplicate billing webhook events by `event_id` in a `processed_billing_events` table before mutating subscription state.
  * When `past_due` exceeds its 7-day grace window or transitions to `canceled` / `suspended`, atomically set `subscription_active = false`, delete all active `ephemeral_trainer_key_grants` for `trainerId`, and emit `SESSION_TTL_EXPIRED` on active trainer sockets.
* **LSSI-CE Arts. 27–28 Electronic Contracting (`[Trainer App Agent]`):** Before checkout/subscription activation, display a clear pre-contractual summary (service scope, billing cadence, VAT/IVA breakdown, renewal & cancellation rules, and link to *Aviso Legal* & DPA), and issue an immediate confirmation receipt upon activation.
* **Access Rule:** `POST /v1/trainer/sessions/open` and `POST /v1/trainer/invites` require `subscriptionStatus IN ('trialing', 'active')` AND `verificationStatus === 'verified_active'`.
* **Account Deletion & LOPDGDD Art. 32 Blocking:** When a trainer or user requests account erasure, operational records (profile, active grants, ciphertext blobs) are purged immediately; statutory billing/invoice records required under Spanish tax/commercial retention rules are moved to `compliance_blocked.blocked_records` with `legal_basis = 'TAX_INVOICING_LGT'` and `purge_after` set to the statutory end date.

---

## 6. Trainee–Trainer Linking & Pseudonymous Handshake Protocol
1. **Trainer Invite Token Generation (`[Trainer App]` -> `[Backend]`):**
   * Only trainers with `verification_status === 'verified_active'` AND `subscription_active === true` can call `POST /v1/trainer/invites`.
   * Backend issues a short-lived single-use invite token (`inv_<random_128bit>`, TTL = 24 hours) bound to `trainerId`.
2. **Pre-Link Credential & Regulatory Disclosure (`[Trainee App]`):**
   * Trainee scans QR or enters invite code -> `GET /v1/invites/{inviteToken}/preview`.
   * Trainee App renders a mandatory **Trainer Verification Card** before linking:
     * Trainer public display name & autonomous community (`ES-CT`).
     * Qualification badge (`CAFYD` / `TSAF` / `CERT_PROFESIONAL`), registry badge (`ROPEC #...` or `COPLEFC #...`), and **Civil Liability Insurance** active declaration (`Ley 3/2008` compliance).
     * Explicit disclaimer: *"Coaching services are provided independently by the verified trainer, not by the app developer."*
3. **Pseudonymous Cryptographic Pairing:**
   * Upon confirmation, Trainee App generates a **relationship-specific pseudonymous `traineeAliasId`** (UUIDv4, never exposing email, phone, or legal name unless the trainee explicitly shares a profile field) and exchanges long-term `X25519` identity public keys (`pk_trainee_rel` <-> `pk_trainer_rel`) via `POST /v1/trainee/links/confirm`.
   * **All category toggles remain `OFF` (`0`) after pairing** until the trainee individually completes Step-2 double opt-in for each desired bucket.

---

## 7. Upstream GymMane Fork Integration Architecture & Adapter Contracts (`[Trainee App Agent]`)
Preserve clean upstream mergeability with `initx/gymmane` by isolating all new capabilities behind strict module boundaries:

```text
/src
 ├── /core-gymmane/              <-- Upstream local-first workout engine (UNTOUCHED data models)
 │    ├── workouts/              <-- Sets, reps, exercises, local SQLite tables
 │    └── templates/             <-- Routine definitions
 ├── /extensions/                <-- Fork additions (all strictly opt-in; zero network when disabled)
 │    ├── /self-tracking/        <-- Local-only SQLite tables: mood, period_cycle, habits, nutrition, bio
 │    ├── /byok-ai/              <-- Direct device->LLM client, Keystore/Keychain wrapper, prompt inspector
 │    └── /trainer-sync/         <-- Privacy state machine, HKDF/X25519 crypto, E2EE relay client
 └── /adapters/
      ├── WorkoutReadAdapter.ts  <-- Read-only selector exposing workout_performance to sync/AI when opted in
      └── PatchApplyAdapter.ts   <-- Validates & applies CoachingAdjustmentPatch onto local workout templates
```

* **Zero-Network Invariant:** `/core-gymmane` and `/extensions/self-tracking` must have **zero** imports from `/extensions/trainer-sync` or `/extensions/byok-ai`. Data flows strictly outward via read-only adapters gated by `privacy_module_state` and `bucket_consent_state`.
* **Adapter Contracts (`WorkoutReadAdapter.ts` & `PatchApplyAdapter.ts`):**
  * `WorkoutReadAdapter.readWindowedPerformance(windowDays: number, context: 'TRAINER_SYNC' | 'BYOK_AI')`: returns `null` unless `context === 'TRAINER_SYNC'` has `module_enabled = 1` and `workout_performance.enabled = 1` (or `context === 'BYOK_AI'` has `workout_performance` in `byokAllowedBuckets`); never mutates upstream tables.
  * `PatchApplyAdapter.applyPatch(rawPatch: unknown)`: validates payload with `CoachingAdjustmentPatchSchema.safeParse(...)`, verifies active `linked_trainer_id` and `goals_and_programming` / `workout_performance` authorization, applies adjustments only to matching `templateId` + `exerciseSlotId` entries, and leaves unreferenced historical workout logs untouched.

---

## 8. Concrete Database DDL & Schemas

### 8.1 Trainee App Local SQLite Schema (`[Trainee App Agent]`)
```sql
CREATE TABLE IF NOT EXISTS privacy_module_state (
  id INTEGER PRIMARY KEY CHECK (id = 1),
  module_enabled INTEGER NOT NULL DEFAULT 0 CHECK (module_enabled IN (0, 1)),
  age_confirmed_14_plus INTEGER NOT NULL DEFAULT 0 CHECK (age_confirmed_14_plus IN (0, 1)),
  linked_trainer_id TEXT NULL,
  trainee_alias_id TEXT NULL,
  dismissed_at_utc TEXT NULL,
  dismissed_monotonic_ms INTEGER NULL,
  dismissal_ttl_days INTEGER NOT NULL DEFAULT 14,
  updated_at_utc TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS bucket_consent_state (
  bucket_id TEXT PRIMARY KEY CHECK (bucket_id IN (
    'goals_and_programming',
    'workout_performance',
    'bio_data',
    'mood_tracking',
    'period_cycle_tracking',
    'habits_tracking',
    'nutrition_tracking'
  )),
  enabled INTEGER NOT NULL DEFAULT 0 CHECK (enabled IN (0, 1)),
  double_opt_in_confirmed_at TEXT NULL,
  layer1_notice_version TEXT NOT NULL,
  key_version INTEGER NOT NULL DEFAULT 1
);

-- Self-tracking local-only tables (never imported by trainer-sync or byok-ai directly)
CREATE TABLE IF NOT EXISTS bio_metrics_log (
  id TEXT PRIMARY KEY,
  recorded_at_utc TEXT NOT NULL,
  weight_kg REAL NULL,
  resting_hr_bpm INTEGER NULL,
  hrv_ms REAL NULL,
  notes_redacted_flag INTEGER NOT NULL DEFAULT 1
);

CREATE TABLE IF NOT EXISTS mood_checkins_log (
  id TEXT PRIMARY KEY,
  recorded_at_utc TEXT NOT NULL,
  mood_score INTEGER NOT NULL CHECK (mood_score BETWEEN 1 AND 5),
  stress_score INTEGER NOT NULL CHECK (stress_score BETWEEN 1 AND 5),
  fatigue_score INTEGER NOT NULL CHECK (fatigue_score BETWEEN 1 AND 5)
);

CREATE TABLE IF NOT EXISTS period_cycle_log (
  id TEXT PRIMARY KEY,
  cycle_start_date TEXT NOT NULL,
  phase_tag TEXT NOT NULL,
  symptom_severity INTEGER NOT NULL CHECK (symptom_severity BETWEEN 0 AND 3)
);

CREATE TABLE IF NOT EXISTS habits_daily_log (
  date_utc TEXT PRIMARY KEY,
  water_liters REAL NOT NULL DEFAULT 0,
  steps INTEGER NOT NULL DEFAULT 0,
  sleep_hours REAL NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS nutrition_daily_log (
  date_utc TEXT PRIMARY KEY,
  kcal INTEGER NOT NULL DEFAULT 0,
  protein_g REAL NOT NULL DEFAULT 0,
  carbs_g REAL NOT NULL DEFAULT 0,
  fat_g REAL NOT NULL DEFAULT 0
);

-- Trigger: Any mutation to bucket_consent_state automatically invalidates the 14-day dismissal
CREATE TRIGGER IF NOT EXISTS trg_invalidate_dismissal_on_toggle
AFTER UPDATE OF enabled ON bucket_consent_state
WHEN OLD.enabled != NEW.enabled
BEGIN
  UPDATE privacy_module_state
  SET dismissed_at_utc = NULL,
      dismissed_monotonic_ms = NULL,
      updated_at_utc = strftime('%Y-%m-%dT%H:%M:%fZ', 'now')
  WHERE id = 1;
END;
```

* **Master Seed Rotation & Full Local Wipe (`[Trainee App Agent]`):** On user "Wipe All Local Privacy & Sync Data", delete all rows in `bio_metrics_log`, `mood_checkins_log`, `period_cycle_log`, `habits_daily_log`, `nutrition_daily_log`, and `sync_outbox`, reset `privacy_module_state` and `bucket_consent_state` to `0`, and overwrite/replace the 256-bit `M_trainee` secret in Android Keystore / iOS Keychain so prior `DEK` derivations are cryptographically unrecoverable.

### 8.2 Backend Relay & Compliance PostgreSQL Schema (`[Backend & Cryptography Agent]`)
```sql
CREATE TABLE encrypted_bucket_envelopes (
  trainee_id UUID NOT NULL,
  bucket_id TEXT NOT NULL,
  key_version INTEGER NOT NULL,
  nonce_base64 TEXT NOT NULL,
  ciphertext_base64 TEXT NOT NULL,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  expires_at TIMESTAMPTZ NOT NULL,
  PRIMARY KEY (trainee_id, bucket_id)
);

CREATE INDEX idx_envelopes_expires_at ON encrypted_bucket_envelopes (expires_at);

CREATE TABLE ephemeral_trainer_key_grants (
  grant_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  trainee_id UUID NOT NULL,
  trainer_id UUID NOT NULL,
  bucket_id TEXT NOT NULL,
  key_version INTEGER NOT NULL,
  wrapped_dek_base64 TEXT NOT NULL,
  ephemeral_session_pubkey_base64 TEXT NOT NULL,
  issued_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  expires_at TIMESTAMPTZ NOT NULL
);

CREATE INDEX idx_grants_lookup ON ephemeral_trainer_key_grants (trainer_id, trainee_id, expires_at);

-- LOPDGDD Art. 32 Isolated Blocked Records (Restricted DB role; zero operational read access)
CREATE SCHEMA IF NOT EXISTS compliance_blocked;

CREATE TABLE compliance_blocked.blocked_records (
  blocked_record_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  original_user_id_hash TEXT NOT NULL,
  legal_basis TEXT NOT NULL CHECK (legal_basis IN (
    'TAX_INVOICING_LGT',
    'LEGAL_DEFENSE_CIVIL_CODE',
    'AEPD_AUDIT_WINDOW'
  )),
  blocked_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  purge_after TIMESTAMPTZ NOT NULL,
  encrypted_legal_payload_base64 TEXT NOT NULL
);

REVOKE ALL ON SCHEMA compliance_blocked FROM app_runtime_role;
REVOKE ALL ON ALL TABLES IN SCHEMA compliance_blocked FROM app_runtime_role;
```

---

## 9. Complete Trilingual Layer-1 Privacy Deck, Layer-2 Structure & LSSI-CE Legal Template

### 9.1 Layer-1 Boilerplate Frame (Applied to Every Bucket Modal — LOPDGDD Art. 11)
* **EN:** *Controller: [Company/Developer Legal Name, NIF]. Legal basis: Explicit consent (GDPR Art. 6.1.a / Art. 9.2.a). Storage: Ephemeral RAM-only view for your linked trainer; zero permanent trainer storage; instant cryptographic revocation anytime. [Read Full Policy (Layer 2)]*
* **ES:** *Responsable: [Nombre/Razón Social, NIF]. Base jurídica: Consentimiento explícito (Art. 6.1.a / Art. 9.2.a RGPD). Conservación: Visualización efímera en memoria RAM para tu entrenador/a vinculado/a; cero almacenamiento permanente; revocación criptográfica instantánea. [Ver Política Completa (Capa 2)]*
* **CA:** *Responsable: [Nom/Raó Social, NIF]. Base jurídica: Consentiment explícit (Art. 6.1.a / Art. 9.2.a RGPD). Conservació: Visualització efímera en memòria RAM per al teu entrenador/a vinculat/da; zero emmagatzematge permanent; revocació criptogràfica instantània. [Veure Política Completa (Capa 2)]*

### 9.2 All 7 Data Buckets — Exact Trade-Off Disclosures ("Why You May Prefer NOT to Share")
1. **`goals_and_programming`**
   * **EN:** *Fields:* Training objectives, target split, scheduled routines. *Why NOT share:* Reveals your personal fitness priorities and weekly schedule structure to an external party.
   * **ES:** *Campos:* Objetivos de entrenamiento, división semanal y rutinas planificadas. *Por qué NO compartir:* Revela tus prioridades físicas personales y estructura horaria semanal a un tercero.
   * **CA:** *Camps:* Objectius d'entrenament, divisió setmanal i rutines planificades. *Per què NO compartir:* Revela les teves prioritats físiques personals i estructura horària setmanal a un tercer.
2. **`workout_performance`**
   * **EN:** *Fields:* Exercises, sets, reps, lifted weights, RPE, session timestamps. *Why NOT share:* Exposes detailed training volume, physical capacity, and exact workout times.
   * **ES:** *Campos:* Ejercicios, series, repeticiones, pesos, RPE y marcas horarias de sesión. *Por qué NO compartir:* Expone tu volumen de entrenamiento detallado, capacidad física y horarios exactos de actividad.
   * **CA:** *Camps:* Exercicis, sèries, repeticions, pesos, RPE i marques horàries de sessió. *Per què NO compartir:* Exposa el teu volum d'entrenament detallat, capacitat física i horaris exactes d'activitat.
3. **`bio_data` (Special Category / High Sensitivity)**
   * **EN:** *Fields:* Body weight, circumferences, resting HR, HRV, sleep/wearable metrics. *Why NOT share:* Biometric and physiological telemetry are sensitive health indicators that are not required if you only want basic routine feedback.
   * **ES:** *Campos:* Peso corporal, perímetros, FC en reposo, VFC (HRV) y métricas de sueño/wearables. *Por qué NO compartir:* La telemetría biométrica y fisiológica constituye información sensible de salud innecesaria si solo buscas ajustes básicos de rutina.
   * **CA:** *Camps:* Pes corporal, perímetres, FC en repòs, VFC (HRV) i mètriques de son/wearables. *Per què NO compartir:* La telemetria biomètrica i fisiològica constitueix informació sensible de salut innecessària si només busques ajustos bàsics de rutina.
4. **`mood_tracking` (Special Category / High Sensitivity)**
   * **EN:** *Fields:* Daily mood scores, perceived stress, subjective fatigue/energy tags. *Why NOT share:* Emotional and psychological state logs are deeply personal; sharing them reveals mental wellbeing fluctuations beyond physical training.
   * **ES:** *Campos:* Puntuaciones diarias de estado de ánimo, estrés percibido y etiquetas de fatiga/energía. *Por qué NO compartir:* Los registros emocionales y psicológicos son íntimos y revelan fluctuaciones de bienestar mental más allá del entrenamiento físico.
   * **CA:** *Camps:* Puntuacions diàries d'estat d'ànim, estrès percebut i etiquetes de fatiga/energia. *Per què NO compartir:* Els registres emocionals i psicològics són íntims i revelen fluctuacions de benestar mental més enllà de l'entrenament físic.
5. **`period_cycle_tracking` (Special Category / Maximum Sensitivity)**
   * **EN:** *Fields:* Cycle phase dates, menstruation logs, cycle-related symptom intensity. *Why NOT share:* Menstrual cycle data is special-category health data (GDPR Art. 9). Sharing intimate reproductive/biological patterns carries high privacy sensitivity and is strictly optional.
   * **ES:** *Campos:* Fechas de fase del ciclo, registros de menstruación e intensidad de síntomas asociados. *Por qué NO compartir:* Los datos del ciclo menstrual son datos de categoría especial de salud (Art. 9 RGPD). Compartir patrones biológicos íntimos conlleva alta sensibilidad y es totalmente opcional.
   * **CA:** *Camps:* Dates de fase del cicle, registres de menstruació i intensitat de símptomes associats. *Per què NO compartir:* Les dades del cicle menstrual són dades de categoria especial de salut (Art. 9 RGPD). Compartir patrons biològics íntims comporta alta sensibilitat i és totalment opcional.
6. **`habits_tracking`**
   * **EN:** *Fields:* Hydration, step goals, adherence checkboxes, custom daily lifestyle habits. *Why NOT share:* Exposes granular daily behavioral routines and personal discipline outside the gym.
   * **ES:** *Campos:* Hidratación, objetivos de pasos, cumplimiento de hábitos y rutinas diarias. *Por qué NO compartir:* Expone rutinas conductuales diarias detalladas y hábitos personales fuera del gimnasio.
   * **CA:** *Camps:* Hidratació, objectius de passos, compliment d'hàbits i rutines diàries. *Per què NO compartir:* Exposa rutines conductuals diàries detallades i hàbits personals fora del gimnàs.
7. **`nutrition_tracking`**
   * **EN:** *Fields:* Caloric intake, macronutrient splits, meal adherence notes. *Why NOT share:* Dietary logs can reveal sensitive eating behaviors or health/metabolic goals that you may prefer to manage privately or via local BYOK AI.
   * **ES:** *Campos:* Ingesta calórica, reparto de macronutrientes y notas de adherencia nutricional. *Por qué NO compartir:* Los registros dietéticos pueden revelar conductas alimentarias sensibles o metas metabólicas que quizá prefieras gestionar en privado o mediante tu propia IA (BYOK).
   * **CA:** *Camps:* Ingesta calòrica, repartiment de macronutrients i notes d'adherència nutricional. *Per què NO compartir:* Els registres dietètics poden revelar conductes alimentàries sensibles o metes metabòliques que potser prefereixes gestionar en privat o mitjançant la teva pròpia IA (BYOK).

### 9.3 14-Day Dismissal Checkbox Copy
* **EN:** *"Keep my current sharing choices without reminding me for the next 14 days (resets immediately if I change any toggle)."*
* **ES:** *"Mantener mis opciones actuales sin volver a recordármelo durante los próximos 14 días (se restablece al instante si cambio cualquier interruptor)."*
* **CA:** *"Mantén les meves opcions actuals sense tornar-m'ho a recordar durant els propers 14 dies (es restableix a l'instant si canvio qualsevol interruptor)."*

### 9.4 Layer-2 Privacy Policy Structure & Supervisory Escalation (`GDPR Arts. 13–14` / `LOPDGDD Art. 11 & Art. 34`)
Layer-2 in-app privacy documentation must provide structured sections covering:
1. **Identity & Contact Details:** Controller legal name, NIF/CIF, postal address, privacy contact email, and DPO designation/review status under LOPDGDD Art. 34 (plus 10-day AEPD notification rule if triggered).
2. **Purposes, Legal Bases & Special Category Safeguards:** Breakdown of local-only self-tracking, BYOK device-direct calls, and explicit consent (`GDPR Art. 6.1.a` / `Art. 9.2.a`) for trainer sharing.
3. **Recipients, Roles & Zero-Retention Lifetimes:** Ephemeral `15-minute` trainer session TTL, `7-day` max coaching-patch relay TTL, `24-hour` max offline grant window, and independent-trainer controller boundary (`GDPR Arts. 26 & 28`).
4. **Data Subject Rights & LOPDGDD Art. 32 Blocking:** Instructions for Access, Rectification, Erasure, Portability, Restriction, and Objection, and explanation of blocked billing records under LOPDGDD Art. 32.
5. **Supervisory Authority Complaint Right:** Direct reference to the **AEPD** (`sede.aepd.gob.es`) for private/commercial matters and **APDCAT** where public-sector bodies participate.

### 9.5 LSSI-CE Art. 10 Mandatory *Aviso Legal* Skeleton (Both Apps)
```text
AVISO LEGAL (Ley 34/2002, de 11 de julio, LSSI-CE)
- Titular / Prestador del Servicio: [Nombre Completo o Razón Social]
- NIF / CIF: [Número de Identificación Fiscal]
- Domicilio Social / Profesional: [Dirección Postal en España]
- Correo Electrónico de Contacto: [legal@dominio.es]
- Datos Registrales (si aplica): [Registro Mercantil de Barcelona, Tomo..., Folio..., Hoja...]
- Naturaleza del Servicio: Plataforma tecnológica de registro de entrenamiento y conexión opcional con profesionales del deporte independientes. La plataforma no presta servicios de entrenamiento personal ni asesoramiento médico/sanitario.
```

---

## 10. BYOK AI Architecture, Provider Adapter, Token Guard & Response Handling (`[Trainee App Agent]`)
* **Opt-In & Hardware-Backed Key Storage:** Store the trainee's LLM API key exclusively in OS secure storage (Android Keystore / iOS Keychain). Never transmit the key to your backend.
* **Direct Device-to-LLM Execution:** AI requests go directly from the trainee's device to the user's configured LLM provider endpoint—never proxied through your servers.
* **Explicit Per-Prompt Bucket Inclusion, Redaction Filter & Provider Adapter:**
  * Maintain an independent `byokAllowedBuckets: Set<DataBucketId>` (separate from trainer sharing toggles so a user can use BYOK AI locally without sharing with a trainer, or vice versa).
  * Strip free-text notes/journal fields by default unless explicitly toggled `includeFreeTextNotes = true`, enforce a strict token/character budget cap, and show an inspectable payload preview + explicit **Send to External LLM** confirmation before dispatch.
* **Token-Budget Guard & Malformed Response Handling:**
  * Estimate tokens deterministically prior to preview (`Math.ceil(utf8ByteLength / 4)`) and reject or truncate oldest non-essential entries when `estimatedTokens > maxTokensBudget`, surfacing `redactedFieldsCount` and truncation notice in `ByokPromptPreview`.
  * Wrap external LLM network calls with an explicit timeout (`<= 30s`) and defensive parser: treat non-2xx HTTP responses, timeouts, or malformed/empty bodies as non-fatal errors in UI state without logging prompt payloads or API keys to error trackers.

```typescript
export interface ByokPromptPreview {
  providerKind: 'OPENAI_COMPATIBLE' | 'ANTHROPIC' | 'LOCAL_OLLAMA';
  endpointUrl: string;
  selectedBuckets: DataBucketId[];
  redactedFieldsCount: number;
  estimatedTokens: number;
  redactedPayloadJson: string;
}

export interface ByokLlmProviderAdapter {
  buildPreview(params: {
    selectedBuckets: DataBucketId[];
    includeFreeTextNotes: boolean;
    maxTokensBudget: number;
  }): Promise<ByokPromptPreview>;

  dispatchConfirmedPrompt(preview: ByokPromptPreview): Promise<{ summaryText: string }>;
}
```

---

## 11. Governance Artifacts, DSR Automation, Ops Sweep, Release Runbook & Drills
1. **Pre-Launch DPIA Mandatory Sections (GDPR Art. 35 / AEPD Guidelines):**
   * Systematic description of processing flows (local SQLite -> client-side AEAD -> ephemeral relay -> RAM-only trainer display).
   * Necessity & proportionality evaluation (why 7 isolated toggles + zero-retention TTLs satisfy data minimization).
   * Risk matrix covering: unauthorized trainer screen capture, offline clock tampering on 14-day consent, stale key grant race conditions, and third-party BYOK LLM leakage.
2. **Internal Security Incident Register Schema (GDPR Art. 33.5):**
   * Fields required for *every* security incident (including non-notifiable near-misses): `incident_id`, `detected_at_utc`, `contained_at_utc`, `affected_buckets`, `estimated_users_impacted`, `encryption_intact_bool`, `aepd_72h_notification_required_bool`, `aepd_filing_reference`, `root_cause_and_remediation`.
3. **AEPD 72-Hour Breach Triage & Notification Runbook (`[Backend & Cryptography Agent]`):**
   * **T+0h to T+2h (Contain & Classify):** Revoke compromised session keys/tokens, isolate affected service nodes, log incident in the internal register, and assess whether client-side AEAD ciphertexts/keys were exposed (`encryption_intact_bool`).
   * **T+2h to T+24h (Risk vs. High-Risk Assessment):** Determine if the incident is *unlikely to result in risk* (no supervisory notification needed; document rationale in internal log), *likely to result in risk* (prepare AEPD notification), or *likely to result in high risk* to rights/freedoms (prepare both AEPD notification and direct user notice).
   * **By T+72h Max (`sede.aepd.gob.es`):** Submit initial/phased breach notification to the AEPD via the electronic sede if risk exists (using phased updates under GDPR Art. 33.4 if forensic details are still unfolding), and notify affected users without undue delay when high risk applies.
4. **TTL Sweep & Dual-Control Legal-Audit Key Runbook (`[Backend & Cryptography Agent]`):**
   * **Expired Envelope & Grant Sweep:** Run a scheduled sweep job (e.g., every 5 minutes) deleting `encrypted_bucket_envelopes` where `expires_at <= NOW()` and `ephemeral_trainer_key_grants` where `expires_at <= NOW()`, plus expired `CoachingAdjustmentPatch` blobs (`7-day` max TTL).
   * **LOPDGDD Art. 32 Blocked-Record Access:** `compliance_blocked.blocked_records` is encrypted with a dedicated legal-audit key held under dual-control / restricted security governance—never accessible to standard application runtime roles—and automatically purged once `purge_after <= NOW()`.
5. **GDPR Arts. 15–20 Data Subject Rights, Portability & Erasure Workflow (`[Trainee App Agent]` + `[Backend & Cryptography Agent]`):**
   * **Local Portability Export (`[Trainee App Agent]`):** Generates a structured JSON/CSV local export directly from local SQLite tables (workouts, templates, and opted-in self-tracking tables) on device without routing through backend servers.
   * **Local Erasure & Backend Account Purge (`[Trainee App Agent]` + `[Backend & Cryptography Agent]`):** Triggering account/sync erasure first executes the atomic unlink + `sync_outbox` purge + `HardwareSeedProvider.wipeMasterSeed()` locally, then invokes backend account deletion so active grants and ciphertext envelopes are purged immediately while statutory tax/billing records move to `compliance_blocked.blocked_records` under LOPDGDD Art. 32.
6. **Cross-Agent Schema Migration, Key-Version Bump & Rollback Runbook:**
   * **Forward Migration Order:** Deploy backward-compatible `[Backend & Cryptography Agent]` DDL/API changes first -> roll out `[Trainee App Agent]` & `[Trainer App Agent]` -> activate new schema/key version (`key_version = N + 1` whenever payload/key semantics change) while purging old keyVersion envelopes/grants (`<= N`).
   * **Safe Rollback:** Never downgrade a database schema in a way that orphans `compliance_blocked.blocked_records` or leaves stale `ephemeral_trainer_key_grants` active; on release rollback, revoke active grants and pause new envelope writes until compatibility is restored.
7. **Deployment, Secret-Management & Cron Manifest (`[Backend & Cryptography Agent]`):**
   * Enforce TLS 1.3 in transit (`HTTPS` + `WSS`) and inject JWT signing keys, billing webhook secrets, and the `compliance_blocked` legal-audit key from an external secret manager at startup—never hardcode keys in source or container env files.
   * Schedule the TTL & blocked-record purge worker on an independent background runner (`*/5 * * * *` for expired envelopes/grants/patches; daily job for `purge_after <= NOW()` on `compliance_blocked.blocked_records`) with structured non-PII health metrics.
8. **Quarterly Incident-Response Drill Checklist (`[Backend & Cryptography Agent]`):**
   * Simulate a key/session exposure or grant-leak scenario in staging without touching real user data.
   * Verify `encryption_intact_bool` evaluation, `GDPR Art. 33.5` incident register entry creation, `<= 72h` AEPD filing draft readiness (`sede.aepd.gob.es`), and grant revocation + TTL sweep execution; record drill lessons learned in the compliance archive.
9. **Release-Candidate Device QA & Pre-Launch Compliance Checklist (`[Trainee App Agent]` + `[Trainer App Agent]` + `[Backend & Cryptography Agent]`):**
   * [ ] **GymMane License Audit:** Upstream license & attribution notices preserved in repository and release artifacts.
   * [ ] **LOPDGDD Art. 7 Age Gate:** `age >= 14` verification active prior to sync/linking; commercial trainer linking policy aligned.
   * [ ] **LOPDGDD Art. 11 & Art. 9 Double Opt-In:** Step-1 module activation + Step-2 per-bucket confirmation with EN/ES/CA Layer-1 summary, "Why you may prefer NOT to share", and 14-day monotonic+UTC auto-restore trigger verified.
   * [ ] **Catalonia Ley 3/2008 Trainer Vetting:** `ROPEC` / `COPLEFC` / qualification + civil liability insurance fields and independent-coach disclaimer live on Trainer Verification Card.
   * [ ] **GDPR Art. 35 DPIA & Art. 33 Log:** DPIA signed off prior to production launch; internal breach log & AEPD 72h runbook active.
   * [ ] **LSSI-CE & EU MDR Copy Check:** *Aviso Legal* published in both apps; zero medical diagnosis or clinical treatment claims in BYOK AI or trainer UI.
   * [ ] **RC Real-Device Sign-Off (`SEC-01`–`SEC-16`):** Executed on physical Android (`FLAG_SECURE` + recents thumbnail check) and iOS (background blur + screenshot hook) release candidates with zero failed security checks prior to store submission.

---

## 12. Automated Security & Privacy Verification Matrix, Threat Model, Fixtures & E2E Harness

### 12.1 Runtime & Integration Security Tests (`SEC-01` through `SEC-16`)
| Test ID | Target Agent | Scenario | Expected Pass Criteria |
| :--- | :--- | :--- | :--- |
| `SEC-01` | `[Trainee App]` | All sharing toggles `OFF` (default state) | Zero outbound network requests to backend; 100% SQLite local-only operation. |
| `SEC-02` | `[Trainee App]` | Toggle `period_cycle_tracking` `OFF -> ON` | Step-2 modal blocks sync until Layer 1 notice is acknowledged and explicit confirm is tapped. |
| `SEC-03` | `[Trainee App]` | 14-day dismissal active, then user flips *any* toggle | SQLite trigger `trg_invalidate_dismissal_on_toggle` resets `dismissed_at_utc` and `dismissed_monotonic_ms` to `NULL`; prompt re-triggers immediately. |
| `SEC-04` | `[Trainee App]` | 14 days elapse (`>= 1,209,600,000 ms`) or wall-clock rolls backward | Dismissal expires automatically; periodic privacy check-in re-triggers. |
| `SEC-05` | `[Backend]` | `POST /v1/trainee/consent/revoke` called for `mood_tracking` | Grants and ciphertext rows for `mood_tracking` are deleted (`0` rows remaining); `REVOKE_BUCKET` emitted within `< 500 ms`. |
| `SEC-06` | `[Trainer App]` | Trainer views trainee metrics, then backgrounds app or receives `REVOKE_BUCKET` | Decrypted state objects and `sk_session` are zeroed in RAM; zero files/entries written to SQLite, SharedPreferences, Keychain, or HTTP cache. |
| `SEC-07` | `[Backend]` | Trainer with `subscription_active = false` or `verification_status != 'verified_active'` calls `/sessions/open` | HTTP `403 Forbidden`; no key grants or ciphertext blobs returned. |
| `SEC-08` | `[Backend]` | User requests full account deletion with active billing history | Operational profile & ciphertext purged; billing invoice metadata moved to `compliance_blocked.blocked_records` inaccessible to `app_runtime_role`. |
| `SEC-09` | `[Trainer App]` | Trainer sends `CoachingAdjustmentPatch` and receives `201 Created` | Outbound adjustment draft wiped from Trainer RAM; patch contains zero raw period/mood/bio values. |
| `SEC-10` | `[Trainee App]` | Trainee pairs with trainer via QR invite | Pairing completes with pseudonymous `traineeAliasId`; all 7 category toggles remain `0` (`OFF`) until individual Step-2 opt-in. |
| `SEC-11` | `[Trainee App]` | BYOK AI prompt built while `period_cycle_tracking` is excluded from `byokAllowedBuckets` | Prompt payload contains zero menstrual/period fields; user sees preview before direct LLM dispatch. |
| `SEC-12` | `[Trainee App]` + `[Backend]` + `[Trainer App]` | Trainee unlinks trainer (`DELETE /v1/trainee/links/{trainerId}`) | Local toggles/link cleared, grants/envelopes/pending patches deleted on backend, `UNLINK_TRAINEE` emitted, and Trainer RAM vault wiped. |
| `SEC-13` | `[Backend]` + `[Trainer App]` | WebSocket drops during `ACTIVE_RAM_VIEW` | Trainer immediately triggers `vault.wipeAll('SESSION_TTL_EXPIRED')` and reconnects with jittered backoff without retaining prior decrypted state. |
| `SEC-14` | `[Trainee App]` | Trainee toggles `bio_data` `ON -> OFF` while offline with pending `sync_outbox` envelopes | Outbox envelopes for `bio_data` are purged locally; `REVOKE_BUCKET` queues first and no stale pre-revocation envelope is sent on reconnect. |
| `SEC-15` | `[Backend]` + `[Trainer App]` | Billing webhook marks trainer subscription `canceled` | `subscription_active` flips `false`, grants for `trainerId` are deleted, and `/sessions/open` returns `HTTP 403`. |
| `SEC-16` | `[Trainee App]` | Trainee triggers full local privacy reset & Master Seed rotation | Self-tracking tables & outbox wiped, toggles reset to `0`, and new 256-bit `M_trainee` replaces old keystore seed. |

### 12.2 CI/CD Static-Analysis & AST Build Gates
* **`CI-GATE-01` (Trainee App Core Isolation):** ESLint `no-restricted-imports` fails build if `/src/core-gymmane/**` or `/src/extensions/self-tracking/**` imports `fetch`, `axios`, `WebSocket`, `/extensions/trainer-sync`, or `/extensions/byok-ai`.
* **`CI-GATE-02` (Trainer App Zero-Persistence Ban):** Dependency & import check fails build if Trainer App imports `expo-sqlite`, `react-native-mmkv`, `@react-native-async-storage/async-storage`, `hive`, `shared_preferences`, `Room`, or `CoreData` for any trainee-scoped module.
* **`CI-GATE-03` (Backend No-Cache Header Enforcement):** Integration middleware assertion fails build if any `/v1/trainer/*` endpoint responds without `Cache-Control: no-store, no-cache, must-revalidate, max-age=0`.

### 12.3 End-to-End Integration Test Harness & Deterministic Fixtures Spec
* **Test Suite Structure (`/tests/privacy-e2e/zero-retention.suite.ts`):**
  * Runs an isolated local relay test instance + simulated Trainee SQLite DB + simulated Trainer `EphemeralTrainerSessionVault` + WebSocket event listener.
  * **Deterministic Test Fixtures (`/tests/fixtures/privacy-fixtures.ts`):** Provides fixed synthetic test identities (`traineeAliasId`, `trainerId`, `ES-CT` ROPEC/COPLEFC credential fixture, sample envelopes for all 7 buckets, and mocked monotonic/UTC clock injectors) so `SEC-01` through `SEC-16` execute deterministically without external network or real personal data.
  * **Storage & Cache Assertion Helper (`assertZeroDiskPersistence(trainerVault, storageSpies)`):** Verifies after every session open, bucket view, revocation, and background wipe that `decryptedBuckets.size === 0`, `sessionPrivateKey === null`, and zero calls hit persistent storage or HTTP disk cache.
  * **Replay & Rate-Limit Assertion Helper:** Replays an identical signed envelope upload with the same `message_id` and verifies `HTTP 409`; floods `/sessions/open` past threshold and verifies `HTTP 429`.

---

## 13. Final Completeness Audit (`v19.0` — Complete)
The specification is **complete** and ready to use as the master implementation contract across **[Trainee App Agent]**, **[Trainer App Agent]**, and **[Backend & Cryptography Agent]**:
* No previously identified design, legal, cryptographic, UI/UX, operational, or testing gaps remain unresolved.
* Future edits should occur only when changing product requirements, adding custom feature modules, or logging real-world RC/production findings.