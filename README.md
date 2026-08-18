# Anitrack

My Flutter app for planning which anime to watch. (Continuing to Refine Features)

---

## How to Run

This project uses Firebase. The configuration files are hidden for security reasons.

1. Create a new project in Firebase Console.
2. Run flutterfire configure in the terminal to generate your own lib/firebase_options.dart and google-services.json.
3. Enable Authentication (Email/Password) and Firestore Database.

---

## ANITRACK ENHANCEMENT ROADMAP

### Phase 1: UI/UX Safety & Polish (Refining Current Screens)

- Step 1: Create a custom SnackBar widget (Success/Error/Info). ✅
- Step 2: Create a Logout Confirmation Dialog (to prevent accidental taps). ✅
- Step 3: Add a "Saved" indicator to `season_screen` (change the "+" icon to "✓" if the item is already in the Watchlist to prevent spamming). ✅
- Step 4: Add a Shimmer Loading effect (replacing the spinning loading icon). ✅

### Phase 2: The Deep Dive (Exploring New Features)

- Step 5: Create `AnimeDetailScreen` (Synopsis, Studio, Genres, etc.).
- Step 6: [ANIMATION] Add Hero Animation when transitioning from a Card to the Detail Screen, and Tween Animation for the Profile Progress Bar.
- Step 7: Add anime relations (Prequel, Sequel, Side Story) to the detail screen.

### Phase 3: Smart System (Intelligent Systems & Optimization)

- Step 8: Sorting features (Sort A-Z, Highest Score) for `season_screen` and `watchlist_screen`.
- Step 9: Local Caching (temporarily store API data to avoid hitting Jikan API limits when navigating between screens).

### Phase 4: Scaling Up (Large-Scale Expansion)

- Step 10: Pagination feature (Pages 1, 2, 3...) for the current season.
- Step 11: Multi-Season Navigation (View anime from past or upcoming seasons).
