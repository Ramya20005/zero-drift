# AegisPulse — முழுமையான பயன்பாட்டு வழிகாட்டி மற்றும் செயல்பாட்டு விளக்கம் (தமிழ்)

**செயலி பெயர் (App Name):** AegisPulse (*Zero-Drift Continuous Identity Shield*)  
**Package ID:** `com.aegispulse.zeroauth`

---

## 1. மாதிரி தரவுகள் (Sample Test Data — முதல் முறை & Viva டெமோவிற்கு)

| விவரம் (Field) | மாதிரி மதிப்பு (Sample Data) | பயன்பாடு (Purpose) |
| :--- | :--- | :--- |
| **Master PIN** | `1234` | உரிமையாளர் முழு Unlock + Fingerprint/Face மீட்பு + Drift Adaptation |
| **Emergency Secret Code** | `9999` | அவசர கால Sandbox மட்டும் திறக்கும்; Banking, Notes, Vault மறைக்கப்படும் |
| **Trusted Person Secret Key** | `5555` | நண்பர்/குடும்பத்தினர் பயன்படுத்தும்போது AI Lock ஆகாது & Learning முடக்கப்படும் |
| **Blood Group** | `O+` | அவசர மருத்துவ அடையாள அட்டையில் (Medical ID) காண்பிக்கப்படும் |
| **Allergies / Notes** | `None reported` | அவசர மருத்துவ அட்டையில் காண்பிக்கப்படும் |
| **ICE Contact Name** | `Primary ICE Contact` | அவசர காலத் தொடர்பு நபர் பெயர் |
| **ICE Contact Phone** | `+91 98765 43210` | Quick SOS Alert டெமோ எண் |
| **தவறான PIN சோதனை** | `0000` (3 முறை) | 30 வினாடி Cooldown பாதுகாப்பு சோதனை |
| **Calibration Typing மாதிரி** | `AegisPulse protects my device continuously without cloud tracking.` | 45+ எழுத்துக்கள் கொண்ட மாதிரி வாக்கியம் |
| **Wallet UPI மாதிரி** | UPI ID: `merchant@upi`, Amount: `500` | பணப் பரிமாற்றம் மற்றும் Auto-Masking சோதனை |
| **Private Note மாதிரி** | Title: `Bank Locker Code`, Body: `Locker #42 at SBI Main Branch, backup key in safe.` | Keystroke Dynamics நேரடி சோதனை |
| **Vault Secret மாதிரி** | Label: `Hardware Wallet PIN`, Value: `739104` | `>= 75%` Trust Gate சோதனை |

---

## 2. AegisPulse எப்படி வேலை செய்கிறது? (Working Mechanism)

போன் PIN அல்லது Fingerprint மூலம் Unlock செய்யப்பட்ட **பிறகு**, வேறொருவர் போனைப் பறித்தாலோ (Post-Unlock Snatch Threat) அல்லது அனுமதியின்றிப் பயன்படுத்தினாலோ, அதை நொடிகளில் கண்டுபிடித்துத் தடுக்கும் செயலியே **AegisPulse**.

1. **தனியுரிமைப் பாதுகாப்பான Telemetry சேகரிப்பு (ஒவ்வொரு 3 வினாடியும்):**
   - நீங்கள் type செய்யும் எழுத்துக்கள், பாஸ்வேர்டுகள் அல்லது திரைத் தகவல்களை **ஒருபோதும் சேமிக்காது**.
   - **12 எண் அளவீடுகளை (Numerical Metrics) மட்டுமே** சேகரிக்கிறது:
     - **Keystroke Dynamics (6):** Key அழுத்தும் நேரம் (Dwell), இரு Key-களுக்கு இடையிலான இடைவெளி (Flight), வேகம் (WPM), Backspace விகிதம்.
     - **Touch & Gesture Dynamics (6):** Tap நேரம், விரல் அழுத்தம்/பரப்பளவு, Swipe வேகம், முடுக்கம், கோண மாறுபாடு, Scroll இடைவெளி.
   - பிற செயலிகளைக் (WhatsApp, GPay) கண்காணிக்கும்போது `AegisAccessibilityService` (`canRetrieveWindowContent="false"`) பாஸ்வேர்டு புலங்களை முழுமையாகத் தவிர்க்கிறது.
2. **ஆஃப்லைன் Edge AI கணிப்பு (`AegisTfliteEngine`):**
   - TensorFlow Lite மாடல் + Mahalanobis/Cosine கணிப்பு + EMA (Exponential Moving Average) மூலம் `0% - 100%` **Trust Score** கணக்கிடப்படுகிறது (100% ஆஃப்லைன் — Internet தேவையில்லை).
3. **Zero-Drift நிலைகள் (`SessionGuard`):**
   - **Trust >= 70% (`OWNER_ACTIVE`):** சாதாரண பயன்பாடு + **Controlled Continual Learning** (`alpha = 0.05`) மூலம் உங்கள் இயல்பான மாற்றங்களைக் கற்றுக்கொள்ளும்.
   - **Trust 45%–69% (`DRIFT_WARNING`):** நீங்கள் நடக்கும்போதோ சோர்வாக இருக்கும்போதோ தவறான எச்சரிக்கை (False Alarm) வராமல் தடுக்க 2-window **Drift Buffer** செயல்படும்.
   - **Trust < 45% (`STEP_UP_LOCKED`):** உடனடியாகத் திரை Blur செய்யப்பட்டு **Step-Up Identity Shield** (மற்றும் பிற செயலிகளின் மேல் `SystemOverlayLockManager`) பூட்டப்படும்.
   - **தவறான PIN:** 3 முறை தவறான PIN கொடுத்தால் **30 வினாடி Cooldown** வரும்.
   - **உரிமையாளர் மீட்பு:** Master PIN (`1234`) அல்லது Fingerprint மூலம் திறந்தால் உடனடியாகத் திறந்து `alpha = 0.15` உடன் Drift Adaptation செய்யப்படும்.

---

## 3. படிப்படியான பயன்பாடு & Navigation வழிகாட்டி

### பகுதி A: முதல் முறை அமைப்பு (`AegisPulse Enrollment`)
1. செயலியைத் திறந்தவுடன் **Step 1 of 4 — Master Identity & Biometrics** வரும்:
   - **Master PIN**: `1234`, **Confirm Master PIN**: `1234` என உள்ளிடவும்.
   - **Enable Device Fingerprint / Face Unlock** ON நிலையில் வைக்கவும்.
   - **Continue** அழுத்தவும்.
2. **Step 2 of 4 — Emergency Sandbox Mode**:
   - **Emergency Secret Code**: `9999` என உள்ளிடவும்.
   - **Blood Group**: `O+`, **Allergies**: `None reported`, **Emergency Contact Name**: `Primary ICE Contact`, **Phone**: `+91 98765 43210` என உள்ளிட்டு **Continue** அழுத்தவும்.
3. **Step 3 of 4 — Trusted Person Delegation**:
   - **Trusted Person Secret Key**: `5555` என உள்ளிட்டு, **Default Guest Session Timeout** (`30 min`) தேர்வு செய்து **Continue** அழுத்தவும்.
4. **Step 4 of 4 — Behavioral Rhythm Calibration**:
   - **`Viva Fast Demo (2 Min)`** என்பதைத் தேர்ந்தெடுக்கவும்.
   - Typing பெட்டியில் `AegisPulse protects my device continuously without cloud tracking.` என type செய்யவும்.
   - **Target 1** முதல் **Target 6** வரை உள்ள 6 பட்டன்களையும் Tap செய்யவும்.
   - கீழே உள்ள பெட்டியில் (**Swipe Left / Right Here**) 4 முறை இடது/வலது பக்கமாக Swipe செய்யவும்.
   - Progress **100%** ஆனதும் **Activate AegisPulse Shield** பட்டனை அழுத்தவும்.

---

### பகுதி B: 4 முக்கிய பிரிவுகள் & Live AI HUD Navigation

ஒவ்வொரு திரையின் மேலேயும்:
- **Live AI HUD பட்டை (`Trust XX% | OWNER_ACTIVE`):** இதைத் தொட்டால் **Keystroke %**, **Touch/Swipe %**, **Latency (ms)**, **Engine (`TFLite` / `ZeroDrift`)** ஆகியவை விரிவாகத் தெரியும்.
- **வலது மேல் பூட்டு ஐகான் (`Lock Session`):** எப்போது வேண்டுமானாலும் உடனடியாக Lock செய்து சோதனை செய்யலாம்.

#### Tab 1: `Shield` (பாதுகாப்பு மையம் & அனுமதிகள்)
- **Navigation:** Bottom Bar -> **`Shield`**
- வட்ட வடிவ **Trust Score Gauge** மற்றும் **Continual Learning** நிலையைப் பார்க்கலாம்.
- **OS Background App Guard** switch-ஐ ON செய்தால் போனில் உள்ள பிற செயலிகளையும் (WhatsApp, GPay) பின்னணியில் பாதுகாக்கும்.
- **Play Store Permission Health** பகுதியில் ஒவ்வொரு அனுமதிக்கும் **Enable** அழுத்தி Prominent Disclosure தகவலை ஏற்று அனுமதி வழங்கவும்:
  1. `Usage Access (App Monitor)`
  2. `Display Over Other Apps`
  3. `Accessibility Service (Timing Only)`
  4. `Battery Optimization Exemption`
- பின்னர் **Re-check Permissions** அழுத்தி சரிபார்க்கவும்.

#### Tab 2: `App Guard` (பிற Android செயலிகளைப் பூட்டுதல்)
- **Navigation:** Bottom Bar -> **`App Guard`**
- Search bar அல்லது Category (`All`, `Finance/UPI`, `Social`, `Media`, `Work`, `Emergency`) மூலம் செயலிகளைத் தேடலாம்.
- பாதுகாக்க வேண்டிய செயலிகளுக்கு (எ.கா: `Google Pay`, `PhonePe`, `WhatsApp`) வலதுபுற **Switch**-ஐ ON செய்யவும்.
- அவசர காலத்தில் மட்டும் திறக்க வேண்டிய செயலிகளுக்கு (`Phone Dialer`, `Google Maps`) **`+ Allow in Emergency Mode`** என்பதைத் தொட்டு **`★ Emergency Whitelisted`** ஆக்கவும்.

#### Tab 3: `Workspace` (பாதுகாக்கப்பட்ட 4 உட்பிரிவுகள்)
- **Navigation:** Bottom Bar -> **`Workspace`**
  1. **`Wallet / UPI`:** இருப்பு `₹ 148920.50` காட்டும். `merchant@upi` மற்றும் `500` உள்ளிட்டு **Authorize UPI Transfer** அழுத்தவும். *(Trust `< 70%` ஆகக் குறைந்தால் பணம் `₹ ••,•••.•• (Auto-Masked)` என மறைக்கப்பட்டு transfer நிறுத்தப்படும்.)*
  2. **`Private Notes`:** Title (`Bank Locker Code`) மற்றும் Content உள்ளிட்டு **Save to SQLCipher** அழுத்தவும். இங்கு type செய்யும்போது உங்கள் Keystroke Match % நேரடியாக மாறுவதைக் காணலாம்.
  3. **`Confidential Feed`:** 5 இரகசிய அறிக்கைகளை Scroll செய்து Touch & Swipe Dynamics சோதனை செய்யலாம்.
  4. **`Secret Vault`:** `OWNER_ACTIVE` நிலையில் **`Trust >= 75%`** இருந்தால் மட்டுமே திறக்கும். `Hardware Wallet PIN` / `739104` சேர்த்து **Store Secret** அழுத்தவும்.

#### Tab 4: `Viva Lab` (ஆய்வு & தாக்குதல் சோதனை ஆய்வகம்)
- **Navigation:** Bottom Bar -> **`Viva Lab`**
- **FAR vs FRR Threshold Curve** வரைபடம் மற்றும் **EER** மதிப்பைப் பார்க்கலாம்.
- **Snatch தாக்குதல் சோதனை:** **`Inject Erratic Tapper (Snatch & Run)`** (அல்லது `Fast Typist Attacker` / `Heavy Swiper Attacker`) பட்டனை அழுத்தினால் Trust `< 45%` ஆகக் குறைந்து உடனடியாக **Step-Up Identity Shield** திரையைப் பூட்டும்.
- **Fatigue Drift சோதனை:** **`Simulate Fatigue Drift Step (1/8)`** பட்டனைத் தொடர்ந்து அழுத்தினால் Drift Buffer (`45%–69%`) தவறான பூட்டுதல் இன்றி எவ்வாறு தகவமைக்கிறது என்பதைக் காணலாம்.
- கீழே **12-D Behavioral Centroid** மற்றும் **Encrypted Security Audit Log** விவரங்களைப் பார்க்கலாம்.

---

### பகுதி C: Lock திரையில் 3 சிறப்பு முறைகளைச் சோதித்தல்

மேல் வலது **Lock Icon** அழுத்தவும் (அல்லது `Viva Lab`-ல் Attack Inject செய்யவும்):
1. **தவறான PIN சோதனை:** `0000` என 3 முறை கொடுத்தால் **`Retry Cooldown Active: 30s remaining`** வரும்.
2. **Owner Unlock:** `1234` (அல்லது **Unlock with Fingerprint / Face**) கொடுத்தால் உடனடியாகத் திறந்து Drift Adaptation நடக்கும்.
3. **Emergency Mode:** Lock திரையில் `9999` கொடுத்தால் **Emergency Sandbox** திறக்கும் (Medical ID `O+`, **Trigger Quick SOS Alert**, மற்றும் **Whitelisted Emergency Apps** மட்டும் தெரியும்; Banking, Notes, Vault முழுமையாக மறையும்). வெளியேற வலது மேல் **Exit & Verify** அழுத்தவும்.
4. **Trusted Person Mode:** Lock திரையில் Guest Duration (`30 min`) தேர்ந்தெடுத்து `5555` கொடுத்தால், மேலே ஊதா நிறப் பட்டை (**`Trusted Guest Mode • Continual Learning Frozen`**) தோன்றும். நண்பர் பயன்படுத்தும்போது போன் Lock ஆகாது; உங்கள் AI Profile-உம் மாறாது. முடிந்ததும் பட்டையில் உள்ள **End & Lock** அழுத்தவும்.
