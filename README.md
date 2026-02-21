# ADHD Timer iOS

A focus timer app built with SwiftUI, designed specifically for people with ADHD. Combines structured timer sessions with task management, gamification, and ADHD-friendly design principles.

## Features

### Focus Timer
- **5 built-in presets**: Pomodoro (25/5), Short Sprint (10/2), Deep Focus (45/15), Quick Task (5/1), Flow State (60/15)
- **Custom timer**: Set any duration from 1-180 minutes
- **Animated progress ring** with gradient colors and glow effects
- **Auto break management**: Short breaks between sessions, long breaks after configurable cycles
- **Session counter**: Track which session you're on in the current cycle
- **Background timer support**: Timer continues when the app is backgrounded
- **Pulse animation** in the final countdown seconds

### Task Management
- **Create tasks** with title, notes, priority, and category
- **Break tasks into subtasks** — smaller steps are easier to start (ADHD tip built into the UI)
- **7 categories**: General, Work, Study, Health, Creative, Chores, Self Care
- **4 priority levels**: Low, Medium, High, Urgent
- **Filter and sort**: By status, category, priority, date, or alphabetically
- **Link tasks to timer sessions** to track focus time per task
- **Auto-complete** parent tasks when all subtasks are done

### Statistics & Gamification
- **20 achievements** across 4 tiers (Bronze, Silver, Gold, Platinum)
- **Streak tracking**: Current and longest streaks
- **Weekly bar chart**: Visualize focus time over the last 7 days
- **Mood tracking**: Log how sessions felt (On Fire, Good, Okay, Struggling, Rough)
- **Time range filtering**: Today, Week, Month, All Time
- **Key metrics**: Total sessions, focus time, average session length

### Themes
- **5 color themes**: Ocean, Sunset, Forest, Midnight, Minimal Light
- Each theme has custom timer ring gradients, backgrounds, and card colors

### ADHD-Specific Design
- **Gentle, encouraging notifications** — no harsh or guilt-inducing messages
- **Hyperfocus alerts** — configurable reminders to take breaks during long sessions
- **Task decomposition** — prompts to break big tasks into small steps
- **Mood check-ins** — quick post-session mood logging
- **Daily goal tracking** — visible progress bar on the timer screen
- **Visual stimulation** — animations, gradients, and haptic feedback
- **Onboarding flow** — welcoming introduction for new users

### Technical
- **SwiftUI** with MVVM architecture
- **UserDefaults** persistence (lightweight, no CoreData dependency)
- **Local notifications** for timer events and daily reminders
- **Haptic feedback** throughout the app (configurable)
- **System sounds** for timer events (configurable)

## Project Structure

```
ADHDTimer/
├── App/
│   └── ADHDTimerApp.swift          # App entry point
├── Models/
│   ├── Achievement.swift            # Achievement definitions & tiers
│   ├── FocusSession.swift           # Timer session model & mood tracking
│   ├── FocusTask.swift              # Task, subtask, priority, category models
│   └── TimerPreset.swift            # Timer preset configurations
├── ViewModels/
│   ├── TimerViewModel.swift         # Core timer logic & state management
│   ├── TaskViewModel.swift          # Task CRUD & filtering
│   └── StatsViewModel.swift         # Statistics & achievement tracking
├── Views/
│   ├── MainTabView.swift            # Tab navigation & custom tab bar
│   ├── Timer/
│   │   ├── TimerView.swift          # Main timer screen
│   │   └── PresetPickerView.swift   # Timer mode selector
│   ├── Tasks/
│   │   ├── TaskListView.swift       # Task list with filters
│   │   ├── TaskRowView.swift        # Individual task display
│   │   └── AddTaskView.swift        # New task form
│   ├── Stats/
│   │   ├── StatsView.swift          # Statistics dashboard
│   │   └── AchievementCardView.swift# Achievement display & unlock popup
│   ├── Settings/
│   │   └── SettingsView.swift       # App configuration
│   └── Components/
│       ├── ProgressRingView.swift   # Animated circular progress
│       └── OnboardingView.swift     # First-launch walkthrough
├── Services/
│   ├── PersistenceService.swift     # Data storage
│   ├── NotificationService.swift    # Local notifications
│   ├── HapticService.swift          # Haptic feedback
│   └── SoundService.swift           # Audio feedback
└── Theme/
    └── AppTheme.swift               # Theme system & color definitions
```

## Requirements

- iOS 17.0+
- Xcode 15.0+
- Swift 5.9+

## Getting Started

1. Clone the repository
2. Open in Xcode and create a new iOS App project
3. Add the `ADHDTimer/` source files to the project
4. Build and run on a simulator or device
