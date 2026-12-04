# 🚭 Dal Sayar — Smoking Reduction & Habit Tracking Assistant

**Dal Sayar** is a cross-platform mobile application built with **Flutter** designed to help users gradually reduce and quit smoking through real-time tracking, behavioral trigger analysis, detailed statistics, and financial savings goals.

📥 **[Download Latest APK (v1.0.0)](https://github.com/ramazanyucel/dal-sayar/releases)**

---

## ✨ Key Features

### ⏱️ Real-Time Counter & Smart Progress Ring
* **Live Smoke-Free Timer:** Tracks the exact duration (hours, minutes, seconds) since the last cigarette.
* **Dynamic Progress Ring:** Visually shifts color from green to red as daily intake approaches the user's baseline daily average.
* **One-Tap Logging & Undo:** Instant logging via the `+1 Cigarette` button with an undo option for accidental entries, plus optional trigger tagging at the time of logging.
* **Dark & Light Mode:** Built-in theme switcher for comfortable day and night usage.

### 🧠 Behavioral Trigger Analysis (`Nedenler`)
* **Trigger Categorization:** Identifies key smoking triggers such as *Coffee/Tea*, *After Meals*, *Social Environment*, *Stress/Tension*, *Boredom*, and *Commuting/Traffic*.
* **Automated Ranking:** Dynamically sorts triggers by frequency and percentage share so users can pinpoint their strongest habits.
* **Custom Triggers:** Users can create, track, and delete personalized triggers.

### 📅 Interactive Calendar & History (`Takvim`)
* **Daily Intensity Overview:** Displays daily cigarette counts directly on a monthly calendar grid.
* **Retroactive Logging & Editing:** Allows users to add missed entries with timestamps and triggers for past dates or remove erroneous logs (while preventing future-dated entries).

### 📊 Analytics & Time-of-Day Distribution (`İstatistikler`)
* **7-Day Trend Chart:** Visualizes weekly consumption changes with a line graph and calculates the active-day daily average.
* **Time-of-Day Breakdown:** Categorizes smoking frequency across four time blocks (*Morning*, *Afternoon*, *Evening*, *Night*) and highlights the user's peak smoking window.
* **Cumulative Cost Tracking:** Displays total cigarettes logged and their cumulative financial cost.

### 💰 Savings & Goal Tracking (`Tasarruf`)
* **Dynamic Savings Calculation:** Automatically calculates daily and total money saved whenever consumption stays below the user's historical daily average, preserving past gains even when pack prices are updated.
* **Goal Milestones & Archive:** Lets users set financial targets (e.g., gifts, gadgets), estimates days remaining based on current savings velocity, and archives completed goals.

### ❓ Contextual Onboarding Guides
* Every core screen includes an interactive **"How to Use" (`Nasıl Kullanılır?`)** bottom sheet explaining metrics and features clearly.

---

## 📸 Screenshots

| Daily Counter | Trigger Analysis | Calendar View | Statistics | Savings & Goals |
| :---: | :---: | :---: | :---: | :---: |
| <img src="screenshots/counter.png" width="180"/> | <img src="screenshots/triggers.png" width="180"/> | <img src="screenshots/calendar.png" width="180"/> | <img src="screenshots/stats.png" width="180"/> | <img src="screenshots/savings.png" width="180"/> |

---

## 🛠️ Tech Stack & Architecture

* **Framework:** Flutter (Dart)
* **Local Persistence:** `shared_preferences` (Offline-first local data storage)
* **State & UI Architecture:** Modular separation across `models/`, `screens/`, `widgets/`, and `theme/` with custom Material components and responsive bottom sheets.

---

## 🚀 Getting Started

1. **Clone the repository:**
   ```bash
   git clone [https://github.com/ramazanyucel/dal-sayar.git](https://github.com/ramazanyucel/dal-sayar.git)
   cd dal-sayar
