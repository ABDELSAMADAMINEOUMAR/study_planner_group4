# study_planner

## Group 4 Members

| Registration Number |
|---|
| 27047/2024 |
| 25740/2024 |
| 25605/2024 |
| 26034/2024 |
| 26857/2024 |

## Project Phases

| Phase | Title | Status | Description |
|---|---|---|---|
| 1 | Static Screen | Done | The main screen with an AppBar, a heading, and three fixed goal cards. |
| 2 | Working List | Done | Goals are stored in a list. The user can mark a goal as done, delete a goal, and add a sample goal. Uses `StatefulWidget` and `setState`. |
| 3 | Statistics and Cards | Done | A summary row shows total hours, completed goals, and remaining goals, using `fold()` and `where()`. A reusable `StatCard` widget is used three times. |
| 4 | Second Screen | Done | A second screen lets the user add a goal with a subject and hours. Input is validated, and the new goal is returned with `Navigator.pop`. |
| 5 | Database | Done | Goals are saved in a local SQLite database with `sqflite`, so they stay after the app restarts. |

## Screenshots

### Phase 1: Static Screen
![Phase 1 static screen](screenshots/phase1_static_screen.png)

### Phase 2: Before toggle
![Phase 2 before toggle](screenshots/phase2_before_toggle.png)

### Phase 2: After toggle
![Phase 2 after toggle](screenshots/phase2_after_toggle.png)

### Phase 3: Statistics and Cards
![Phase 3 statistics](screenshots/phase3_statistics.jpg)

### Phase 4: Add Goal screen
![Phase 4 add goal](screenshots/phase4_add_goal.jpg)

### Phase 4: Validation errors
![Phase 4 validation](screenshots/phase4_validation.png)

### Phase 5: Before restart
![Phase 5 before restart](screenshots/phase5_before_restart.png)

### Phase 5: After restart
![Phase 5 after restart](screenshots/phase5_after_restart.png)