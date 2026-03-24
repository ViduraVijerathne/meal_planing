# FitViora Development Work Log

This file records the features that have been implemented in the project so far, with enough detail to understand what is already working and what is still pending against the proposal.

## 1. App Foundation

### Flutter app bootstrapping
- The app starts from [`lib/main.dart`](/Volumes/drive2/projects/meal_planing/lib/main.dart).
- Firebase is initialized with [`lib/firebase_options.dart`](/Volumes/drive2/projects/meal_planing/lib/firebase_options.dart).
- `DevicePreview` support is kept in place for future UI debugging.
- The app theme uses the shared color palette from [`lib/app_colors.dart`](/Volumes/drive2/projects/meal_planing/lib/app_colors.dart).

### Shared app wrapper
- [`lib/app_wrapper.dart`](/Volumes/drive2/projects/meal_planing/lib/app_wrapper.dart) listens to `FirebaseAuth.instance.authStateChanges()`.
- If a user is logged in, the app opens the dashboard.
- If no user is logged in, the app opens the onboarding flow.
- This means auth state changes now control the main app entry point cleanly without manually rebuilding the whole app widget tree.

## 2. Onboarding

### Intro screens
- [`lib/onboarding_screen.dart`](/Volumes/drive2/projects/meal_planing/lib/onboarding_screen.dart) contains a 3-page onboarding flow.
- Implemented features:
  - branded FitViora header
  - `Skip` action
  - page indicators
  - `Next` and `Get Started` CTA states
  - reusable page data structure
- This screen currently acts as the first experience for logged-out users.

## 3. Authentication

### Sign in
- [`lib/signin_screen.dart`](/Volumes/drive2/projects/meal_planing/lib/signin_screen.dart) supports:
  - email + password sign in using Firebase Authentication
  - form validation
  - forgot password via `sendPasswordResetEmail`
  - friendly Firebase auth error mapping
  - loading state during network actions
  - redirect back into the auth-aware app wrapper after successful login

### Sign up
- [`lib/signup_screen.dart`](/Volumes/drive2/projects/meal_planing/lib/signup_screen.dart) implements a multi-step onboarding/registration form.
- The signup flow collects:
  - full name
  - date of birth
  - gender
  - height
  - weight
  - activity level
  - diet preference
  - health goal
  - health conditions
  - allergies
  - email
  - password
- The form validates step-by-step before advancing.
- On final submit:
  - a Firebase Auth account is created
  - display name is updated
  - the user profile is stored in Firestore
  - the app returns to the auth-aware wrapper

## 4. User Profile Data Model

### Health metrics helper
- [`lib/health_metrics.dart`](/Volumes/drive2/projects/meal_planing/lib/health_metrics.dart) was added to centralize baseline health calculations.
- Implemented calculations:
  - BMI
  - BMI category
  - BMR
  - activity multiplier
  - recommended daily calories
  - age calculation from DOB
  - profile date formatting helpers
- This gives the rest of the app one place to reuse nutrition-related baseline logic.

### Firestore profile model
- [`lib/user_profile.dart`](/Volumes/drive2/projects/meal_planing/lib/user_profile.dart) models a stored user profile.
- Stored fields currently include:
  - identity and demographic data
  - diet preference
  - goal
  - flagged health conditions
  - allergies
  - BMI
  - BMR
  - daily calorie target
  - BMI category
  - initial weight baseline
  - initial BMI baseline
  - initial BMI category baseline
  - timestamps

### Profile service
- [`lib/user_profile_service.dart`](/Volumes/drive2/projects/meal_planing/lib/user_profile_service.dart) handles:
  - saving profile data to Firestore
  - watching the current user profile as a stream
  - fetching the current user profile as a one-time read

## 5. Dashboard and Navigation

### Main dashboard
- [`lib/dashboard_screen.dart`](/Volumes/drive2/projects/meal_planing/lib/dashboard_screen.dart) provides bottom navigation for:
  - Home
  - Meals
  - Progress
  - Reports
  - Profile
- Home can trigger cross-tab navigation into Meals and Progress.

## 6. Home Screen

### Personalized greeting
- [`lib/home_page.dart`](/Volumes/drive2/projects/meal_planing/lib/home_page.dart) reads the current user profile from Firestore.
- The home screen greets the user by first name instead of static placeholder data.
- A loading-state bug was fixed so the screen no longer stays stuck if no auth user is available.

### Existing visual modules already present in the project
### Live dashboard upgrade
- [`lib/home_page.dart`](/Volumes/drive2/projects/meal_planing/lib/home_page.dart) is now connected to live user, meal log, and weight history data.
- Implemented home dashboard behavior:
  - daily calorie target card now uses real consumed vs target calories
  - meal distribution card now shows actual breakfast/lunch/dinner completion
  - nutrient progress card now reflects live protein, carbs, and fat intake
  - health status message now adapts from recent BMI direction
  - notification bell now reflects real reminders instead of a placeholder counter
  - reminders currently cover:
    - incomplete meal selections for today
    - nutrition gaps found in report data
    - weekly weight update reminders
  - reminder tap opens a bottom sheet with actionable messages
- Seasonal foods and quick actions remain available as before, but the surrounding dashboard is now data-driven.

## 7. Profile Screen

### Real profile binding
- [`lib/profile_screen.dart`](/Volumes/drive2/projects/meal_planing/lib/profile_screen.dart) was rewritten to use live Firebase/Firestore data instead of fixed placeholders.
- Implemented profile sections:
  - personal information
  - health information
  - diet and conditions
  - reminder schedule preview
  - account actions

### Health summary in profile
- The profile header now shows:
  - full name
  - email
  - current BMI
  - BMI category badge
- The health section also displays:
  - height
  - weight
  - BMR
  - daily calorie target
  - activity level
  - goal

### Account actions
- Profile now supports:
  - password reset email
  - sign out
- If a signed-in user exists but the Firestore profile document is missing, the screen shows a recovery state rather than crashing.

## 8. Meal Recommendation and Logging Foundation

### Meal logging data model
- [`lib/meal_log.dart`](/Volumes/drive2/projects/meal_planing/lib/meal_log.dart) was added to represent a selected meal log.
- Stored data includes:
  - meal type
  - meal title
  - calories
  - protein
  - carbs
  - fat
  - portion size
  - tags
  - date key
  - seasonal flag
  - selection timestamp

### Meal log service
- [`lib/meal_log_service.dart`](/Volumes/drive2/projects/meal_planing/lib/meal_log_service.dart) was added for Firestore operations.
- Current behavior:
  - stores meal logs under `users/{uid}/meal_logs`
  - uses deterministic document IDs per `date + meal type`
  - streams today's saved meal logs for the authenticated user
- This gives us the first real backend-backed meal tracking flow in the project.

### Meals tab rewrite
- [`lib/meals_page.dart`](/Volumes/drive2/projects/meal_planing/lib/meals_page.dart) was upgraded from a static recommendation mockup into a rule-based meal selection screen.
- Implemented features:
  - breakfast/lunch/dinner tabs
  - profile-aware filtering using user diet preference
  - health-condition filtering for diabetes and hypertension flags
  - seasonal prioritization based on current month
  - per-meal calorie distribution using:
    - breakfast 30%
    - lunch 40%
    - dinner 30%
  - portion scaling to fit the user's calculated daily calorie plan
  - "Today's Meal Plan" summary card
  - selected meal indicators per tab
  - Firestore-backed meal selection for the current day
  - success/error snackbars for saving

### What this means functionally
- A signed-in user can now:
  - open the Meals tab
  - see meal recommendations filtered by their stored preference and conditions
  - select a breakfast/lunch/dinner option
  - persist that selection in Firestore for today
  - reopen the tab and still see the selected meal state
- This is the first working slice of the corrective engine described in the proposal.

## 9. Progress and Reports

### Progress tracking foundation
- [`lib/weight_log.dart`](/Volumes/drive2/projects/meal_planing/lib/weight_log.dart) was added to model weekly weight history.
- [`lib/progress_service.dart`](/Volumes/drive2/projects/meal_planing/lib/progress_service.dart) was added to:
  - save weight updates under Firestore
  - recalculate BMI from the stored height
  - update the current profile weight and BMI metrics
  - switch eligible users to a maintenance goal

### Progress tab rewrite
- [`lib/progress_page.dart`](/Volumes/drive2/projects/meal_planing/lib/progress_page.dart) is now connected to live Firebase data instead of static placeholders.
- Implemented features:
  - current BMI card based on live profile metrics
  - weekly weight update form with Firestore persistence
  - starting vs current comparison cards
  - BMI trend visualization from saved history
  - adaptive progress message:
    - improving
    - stable
    - declining
  - 2-consecutive-normal-update check
  - maintenance-plan CTA shown only when eligible
  - maintenance goal update flow
  - summary stats for weight change and BMI change

### Functional behavior now working
- A signed-in user can now:
  - update current weight from the Progress tab
  - have the latest weight stored in Firestore
  - automatically update current BMI and BMI category
  - see a history-driven trend view
  - receive rule-based progress feedback
  - unlock the maintenance-plan option after 2 consecutive normal BMI updates if they started outside the normal range

### What is not yet implemented there
- Full forced meal-plan archiving/versioning when goal changes
- More advanced trend/rule evaluation using cloud functions

### Reports page status
- [`lib/reports_page.dart`](/Volumes/drive2/projects/meal_planing/lib/reports_page.dart) is now connected to live meal log data.
- Implemented features:
  - today's calorie total against the profile target
  - macro breakdown using actual selected meal logs
  - nutrient gap analysis for calories, protein, carbs, and fats
  - suggested corrective foods based on gaps and diet preference
  - weekly average adherence summary from the recent 7-day meal log window
  - adaptive daily insight message based on current intake quality
- This is the first real reporting layer powered by Firestore meal logs.

## 10. Reminder Scheduling

### Notification infrastructure
- [`lib/notification_service.dart`](/Volumes/drive2/projects/meal_planing/lib/notification_service.dart) was added to:
  - initialize local notifications
  - request Android/iOS/macOS notification permissions
  - resolve the local device timezone
  - schedule recurring breakfast, lunch, dinner, and weekly check-in reminders
  - cancel and resync managed reminders
- [`lib/notification_sync_gate.dart`](/Volumes/drive2/projects/meal_planing/lib/notification_sync_gate.dart) syncs reminder schedules when an authenticated user profile is available.
- [`lib/main.dart`](/Volumes/drive2/projects/meal_planing/lib/main.dart) now initializes the notification service at startup.
- [`lib/app_wrapper.dart`](/Volumes/drive2/projects/meal_planing/lib/app_wrapper.dart) now wraps logged-in users with the reminder sync layer.

### Current reminder behavior
- Reminder schedules are currently stored on the user profile.
- Default values added for new users:
  - breakfast: `08:00`
  - lunch: `13:00`
  - dinner: `20:00`
  - weekly check-in: `SUN 19:00`
- [`lib/profile_screen.dart`](/Volumes/drive2/projects/meal_planing/lib/profile_screen.dart) now previews the active reminder schedule.
- [`android/app/src/main/AndroidManifest.xml`](/Volumes/drive2/projects/meal_planing/android/app/src/main/AndroidManifest.xml) now includes notification-related permissions.

## 11. Testing and Quality

### UI responsiveness and overflow fixes
- The major user-facing screens were updated to behave better on smaller phones and narrower widths.
- Updated responsive behavior:
  - [`lib/onboarding_screen.dart`](/Volumes/drive2/projects/meal_planing/lib/onboarding_screen.dart)
    - short-height screens now use scroll-safe onboarding page content
    - icon, title, body text, CTA spacing, and button height scale down on compact devices
  - [`lib/home_page.dart`](/Volumes/drive2/projects/meal_planing/lib/home_page.dart)
    - greeting header text scales down on narrow widths
    - calorie target card now wraps large metric rows instead of overflowing
    - meal progress and nutrient rows stack safely on smaller widths
    - quick actions switch from a 2-column layout to a vertical layout on compact screens
  - [`lib/meals_page.dart`](/Volumes/drive2/projects/meal_planing/lib/meals_page.dart)
    - meal type tabs stack vertically on very narrow widths
    - today plan rows no longer force calorie text into a single-line overflow
    - recommendation cards now adapt nutrient tiles and adjusted-portion rows for small screens
    - meal header typography scales down on compact devices
  - [`lib/progress_page.dart`](/Volumes/drive2/projects/meal_planing/lib/progress_page.dart)
    - header and BMI hero card typography now scale responsively
    - starting/current comparison cards stack vertically on narrow widths
    - summary stat cards stack vertically on narrow widths
    - update dialogs/forms switch button layout from horizontal to vertical when needed
    - BMI trend rows adapt for compact widths
  - [`lib/reports_page.dart`](/Volumes/drive2/projects/meal_planing/lib/reports_page.dart)
    - report header and calorie hero card now scale and wrap safely
    - macro rows, suggestion tiles, summary pills, and insight cards now adapt for compact widths
  - [`lib/profile_screen.dart`](/Volumes/drive2/projects/meal_planing/lib/profile_screen.dart)
    - profile hero card text scales down and current BMI summary stacks when width is limited
- Result:
  - fewer `RenderFlex overflowed` risks on smaller Android devices
  - better readability for long labels, dates, and metric text
  - more resilient layouts without changing the core visual design

### Widget test
- [`test/widget_test.dart`](/Volumes/drive2/projects/meal_planing/test/widget_test.dart) validates the onboarding page flow.
- The test was adjusted so it no longer depends on Firebase initialization.

### Code quality checks
- `flutter analyze` currently passes.
- `flutter test` currently passes.

## 12. Firestore Data Currently Expected

### `users` collection
- One document per authenticated user.
- Fields currently saved:
  - `fullName`
  - `email`
  - `dob`
  - `gender`
  - `height`
  - `weight`
  - `activityLevel`
  - `dietPreference`
  - `goal`
  - `hasDiabetes`
  - `hasHypertension`
  - `allergies`
  - `bmi`
  - `bmr`
  - `dailyCalories`
  - `bmiCategory`
  - `initialWeightKg`
  - `initialBmi`
  - `initialBmiCategory`
  - `remindersEnabled`
  - `breakfastReminderTime`
  - `lunchReminderTime`
  - `dinnerReminderTime`
  - `weeklyReminderDay`
  - `weeklyReminderTime`
  - `createdAt`
  - `updatedAt`

### `users/{uid}/meal_logs` subcollection
- One document per meal type per day.
- Document ID format:
  - `yyyy-mm-dd_breakfast`
  - `yyyy-mm-dd_lunch`
  - `yyyy-mm-dd_dinner`
- Fields currently saved:
  - `mealType`
  - `mealTitle`
  - `calories`
  - `proteinGrams`
  - `carbsGrams`
  - `fatGrams`
  - `portionSize`
  - `tags`
  - `dateKey`
  - `seasonalPick`
  - `selectedAt`

### `users/{uid}/weight_logs` subcollection
- One document per date-based check-in.
- Document ID format:
  - `yyyy-mm-dd`
- Fields currently saved:
  - `weightKg`
  - `bmi`
  - `bmiCategory`
  - `loggedDate`
  - `createdAt`

## 13. Remaining Work Against the Proposal

The following major areas are still pending:
- real nutrient-gap analysis across daily meal selections
- Cloud Functions logic for rule evaluation
- Edamam / Spoonacular / OpenAI integration
- more complete Sri Lankan recipe dataset and food-rule engine
- micronutrient-level analysis beyond calories/macros
- deeper historical report visualization
- editable reminder settings UI instead of default-only values
- remote push delivery via Firebase Cloud Messaging
- proposal-specific motivational notification categories

## 14. Recommended Next Implementation Step

The most valuable next step is:
- add editable reminder settings UI and Firebase Cloud Messaging hooks

That will unlock:
- user-defined reminder times
- remote push campaigns and motivational notifications
- finer reminder control from inside the app
- stronger engagement outside the current local-device schedule
