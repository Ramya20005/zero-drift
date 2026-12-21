# AegisPulse — Complete Step-by-Step User Guide & Working Manual (English)

**App Name:** AegisPulse (*Zero-Drift Continuous Identity Shield*)  
**Package ID:** `com.aegispulse.zeroauth`

---

## 1. Sample Test Data (Use This for First Setup & Viva Demo)

| Field | Sample Value | Purpose |
| :--- | :--- | :--- |
| **Master PIN** | `1234` | Owner full unlock + biometric fallback + drift adaptation |
| **Emergency Secret Code** | `9999` | Unlocks Emergency Sandbox only; hides Banking, Notes & Vault |
| **Trusted Person Secret Key** | `5555` | Grants Guest Access without lockouts & freezes AI learning |
| **Blood Group** | `O+` | Shown on Emergency Medical ID card |
| **Allergies / Notes** | `None reported` | Shown on Emergency Medical ID card |
| **ICE Contact Name** | `Primary ICE Contact` | Shown on Emergency Sandbox |
| **ICE Contact Phone** | `+91 98765 43210` | Emergency SOS simulation target |
| **Wrong PIN Test** | `0000` (3 times) | Triggers 30-second cooldown timer |
| **Calibration Typing Sample** | `AegisPulse protects my device continuously without cloud tracking.` | 65 chars (satisfies 45+ char requirement) |
| **Wallet UPI Sample** | UPI ID: `merchant@upi`, Amount: `500` | Tests live transfer & auto-masking |
| **Private Note Sample** | Title: `Bank Locker Code`, Body: `Locker #42 at SBI Main Branch, backup key in safe.` | Exercises live Keystroke Dynamics |
| **Vault Secret Sample** | Label: `Hardware Wallet PIN`, Value: `739104` | Tests `>= 75%` Trust Gate |

---

## 2. How AegisPulse Works (Architecture & Lifecycle)

AegisPulse prevents the **Post-Unlock Snatch Threat** (someone grabbing your phone *after* it is already unlocked).

1. **Privacy-Strict Telemetry Capture (Every 3 Seconds):**
   - Captures **only 12 numerical timing features** (never raw characters, passwords, or screenshots):
     - **Keystroke Dynamics (6):** Mean dwell time, dwell std, mean flight time, flight std, WPM cadence, backspace ratio.
     - **Touch & Gesture Dynamics (6):** Tap duration, touch pressure/contact area, swipe velocity, swipe acceleration, swipe angle variance, scroll interval.
   - Across third-party apps (`WhatsApp`, `GPay`, etc.), `AegisAccessibilityService` runs with `canRetrieveWindowContent="false"` and ignores all `isPassword` fields.
2. **On-Device Edge AI Inference (`AegisTfliteEngine`):**
   - Runs a TensorFlow Lite classifier blended with Mahalanobis + Cosine distance against your encrypted behavioral centroid, smoothed via Exponential Moving Average (EMA).
3. **Zero-Drift State Machine (`SessionGuard`):**
   - **Trust >= 70% (`OWNER_ACTIVE`):** Seamless access + Controlled Continual Learning (`alpha = 0.05`) absorbs natural rhythm changes.
   - **Trust 45%–69% (`DRIFT_WARNING`):** 2-window Drift Buffer prevents false lockouts when you are tired or walking.
   - **Trust < 45% (`STEP_UP_LOCKED`):** Immediately blurs the workspace and draws `SystemOverlayLockManager` over guarded third-party apps.
   - **Wrong PIN Policy:** 3 failed attempts trigger a 30-second retry cooldown.
   - **Owner Recovery:** Unlocking via Master PIN (`1234`) or Fingerprint restores access and performs Post-Verification Drift Adaptation (`alpha = 0.15`).

---

## 3. Step-by-Step Navigation & Usage Guide

### Phase A: First-Time Setup (`AegisPulse Enrollment`)
1. Open **AegisPulse**. You will land on **Step 1 of 4 — Master Identity & Biometrics**.
   - Enter **Master PIN**: `1234` and **Confirm Master PIN**: `1234`.
   - Keep **Enable Device Fingerprint / Face Unlock** ON.
   - Tap **Continue**.
2. **Step 2 of 4 — Emergency Sandbox Mode**:
   - Enter **Emergency Secret Code**: `9999`.
   - Enter **Blood Group**: `O+`, **Allergies**: `None reported`, **Emergency Contact Name**: `Primary ICE Contact`, **Phone**: `+91 98765 43210`.
   - Tap **Continue**.
3. **Step 3 of 4 — Trusted Person Delegation**:
   - Enter **Trusted Person Secret Key**: `5555`.
   - Select **Default Guest Session Timeout**: `30 min` (or `15 min` / `1 hour` / `Manual Lock`).
   - Tap **Continue**.
4. **Step 4 of 4 — Behavioral Rhythm Calibration**:
   - Select **`Viva Fast Demo (2 Min)`** (or `Standard` / `Passive 24h Learning`).
   - Type `AegisPulse protects my device continuously without cloud tracking.` in the typing box (45+ chars).
   - Tap all 6 chips (**Target 1** through **Target 6**).
   - Swipe left/right 4 times inside the swipe box (**Swipe Left / Right Here**).
   - Once progress hits **100%**, tap **Activate AegisPulse Shield**.

---

### Phase B: Navigating the 4 Main Tabs & Live AI HUD

At the top of every screen:
- **Live AI HUD Bar** (`Trust XX% | OWNER_ACTIVE`): Tap this bar to expand **Keystroke %**, **Touch/Swipe %**, **Latency (ms)**, and **Engine (`TFLite` / `ZeroDrift`)**.
- **Top-Right Lock Icon (`Lock Session`)**: Manually locks the app immediately to test PIN/Emergency/Trusted modes.

#### Tab 1: `Shield` (Command Center & Permissions)
- **Navigation:** Bottom Bar -> **`Shield`**
- View your circular **Trust Score Gauge** and **Continual Learning** status.
- Toggle **OS Background App Guard** ON to guard third-party apps (`WhatsApp`, `GPay`, etc.).
- Under **Play Store Permission Health**, tap **Enable** next to each permission and accept the **Prominent Disclosure** popup:
  1. `Usage Access (App Monitor)`
  2. `Display Over Other Apps`
  3. `Accessibility Service (Timing Only)`
  4. `Battery Optimization Exemption`
- Tap **Re-check Permissions** to verify `4/5` or `5/5 Granted`.

#### Tab 2: `App Guard` (Protect Real Android Apps)
- **Navigation:** Bottom Bar -> **`App Guard`**
- Use the search bar (`Search installed apps...`) or category chips (`All`, `Finance/UPI`, `Social`, `Media`, `Work`, `Emergency`).
- Toggle the right-side **Switch** ON for apps you want locked on intruder detection (e.g., `Google Pay`, `PhonePe`, `WhatsApp`).
- Tap **`+ Allow in Emergency Mode`** on safe apps (e.g., `Phone Dialer`, `Google Maps`) so they turn into **`★ Emergency Whitelisted`**.

#### Tab 3: `Workspace` (Protected Host Container — 4 Sub-Tabs)
- **Navigation:** Bottom Bar -> **`Workspace`**
  1. **`Wallet / UPI`:** Shows balance `₹ 148920.50`. Enter `merchant@upi` and `500`, then tap **Authorize UPI Transfer**. *(If Trust drops below 70%, balance turns into `₹ ••,•••.•• (Auto-Masked)` and transfers freeze.)*
  2. **`Private Notes`:** Enter title `Bank Locker Code` and body `Locker #42 at SBI Main Branch...`, tap **Save to SQLCipher**. Typing updates your live Keystroke Match %.
  3. **`Confidential Feed`:** Scroll through the 5 confidential security reports to exercise Touch & Swipe Gesture Dynamics.
  4. **`Secret Vault`:** Accessible **only** when `Trust >= 75%` in `OWNER_ACTIVE` mode. Add `Hardware Wallet PIN` / `739104` and tap **Store Secret**.

#### Tab 4: `Viva Lab` (Testing, Attack Simulation & Metrics)
- **Navigation:** Bottom Bar -> **`Viva Lab`**
- Inspect the live **FAR vs FRR Threshold Curve** and **EER** metric.
- **Test Intruder Snatch Attack:** Tap **`Inject Erratic Tapper (Snatch & Run)`** (or `Fast Typist Attacker` / `Heavy Swiper Attacker`). Within seconds Trust drops `< 45%` and the blurred **Step-Up Identity Shield** locks the screen.
- **Test Fatigue Drift:** Tap **`Simulate Fatigue Drift Step (1/8)`** repeatedly to watch the Drift Buffer (`45%–69%`) adapt safely without false lockouts.
- Scroll down to inspect the **12-D Behavioral Centroid** values and **Encrypted Security Audit Log**.

---

### Phase C: Testing All 3 Unlock Modes on the Lock Screen

Tap the top-right **Lock Icon** (or inject an attack in `Viva Lab`):
1. **Wrong PIN Cooldown Test:** Enter `0000` and tap **Verify & Unlock** 3 times -> triggers **`Retry Cooldown Active: 30s remaining`**.
2. **Owner Unlock:** Wait for cooldown, enter `1234` (or tap **Unlock with Fingerprint / Face**) -> restores `OWNER_ACTIVE` and adapts drift.
3. **Emergency Mode:** Lock again -> enter `9999` -> opens **Emergency Sandbox** (shows Medical ID `O+`, **Trigger Quick SOS Alert**, and **Whitelisted Emergency Apps**; Banking, Notes & Vault are completely hidden). Tap **Exit & Verify** at top-right when done.
4. **Trusted Person Mode:** Lock again -> choose Guest Duration `30 min` -> enter `5555` -> top purple banner **`Trusted Guest Mode • Continual Learning Frozen`** appears so a friend can use the phone without triggering lockouts or corrupting your AI profile. Tap **End & Lock** on the banner when they return the phone.
