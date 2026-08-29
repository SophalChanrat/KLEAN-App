# KLEAN App — Engineering Audit

**Scope:** Full Flutter client at `lib/` (126 Dart files, 15,027 LOC), plus build, Git and Firebase configuration.
**Method:** Direct inspection of source, `flutter analyze`, `dart format --set-exit-if-changed`, `flutter pub outdated`, `git ls-files` / `git log`.
**Commit audited:** `b472934` ("final code") plus the uncommitted working tree (see **M-19** — a third of the source is not committed).
**Date:** 2026-08-26

**Coverage.** Read end-to-end: `main.dart`, `router/router.dart`, `router/app_router.dart`, `services/auth.dart`, `services/chatbot.dart`, `services/recommendation.dart`, `data/repository/restuarant_repository.dart`, `data/repository/auth_repository.dart`, `ui/screens/profile/viewmodels/profile_viewmodel.dart`, `ui/screens/favourite/viewmodel/favourite_viewmodel.dart`, `ui/screens/login_signup/viewmodels/login_viewmodel.dart`, `ui/screens/chatbot/chatbot_screen.dart`, `ui/screens/home/home_screen.dart`, `ui/screens/splashScreen/splash_screen.dart`, `ui/theme/theme.dart`, `ui/widgets/actions/button.dart`, `ui/widgets/display/nav_bar.dart`, `models/restaurant.dart`, `firebase_options.dart`, `firestore.rules`, `storage.rules`, `firebase.json`, both `build.gradle.kts`, `pubspec.yaml`, `analysis_options.yaml`, `.gitignore`.
Surveyed by targeted grep plus full analyzer/formatter output rather than read in full: the remaining screen widgets and the ViewModels for restaurant details, review, add-review, explore search, restaurant list, and the special-offers screen. Findings drawn from those files cite the specific lines inspected; no claim here rests on a file I did not open at the cited location.

Every finding below cites a `file:line`, or explicitly states a *verified absence* (a thing I read the whole file to confirm is missing). Nothing here is inferred from convention.

---

## Executive Summary

| Dimension | Score | One-line justification |
|---|---|---|
| **Overall quality** | **5 / 10** | Sound MVVM skeleton and real design-token discipline, undermined by silent error handling and a data layer that guesses at its own schema. |
| **Production readiness** | **2 / 10** | Release builds are signed with the debug key; both app IDs are still `com.example.*`; no crash reporting, no flavours, no release logging. |
| **Maintainability** | **5 / 10** | Consistent folder shape, but 58% of files fail `dart format`, 57 silent `catch (_)` sites, and ~142 `??` operators in the data layer encoding an undecided schema. |
| **Architecture** | **6 / 10** | MVVM is genuinely applied (15 ViewModels, DI via optional constructor args). Weakened by a service/repository duplication in auth, one VM→widget import, and no route guards. |
| **Performance** | **4 / 10** | Home screen issues 3 full-collection Firestore scans plus an N+1 fan-out on every mount, and tab switches re-run all of it. |
| **Security** | **5 / 10** | Firestore/Storage rules are well-built and deny-by-default. Client side is let down by debug release signing and an unverified `userId` sent in the chat body. |
| **Testing** | **0 / 10** | The only test file, `test/widget_test.dart`, is 100% commented out. Zero executable tests. |
| **Standardisation** | **4 / 10** | Tokens are adopted but not enforced; formatting, naming and state patterns diverge file to file. |

**The single highest-value finding:** review aggregate ratings silently never update for ordinary users — the write is denied by your own Firestore rules and the failure is swallowed by an empty `catch`. See **C-1**.

**What is genuinely good** (and should not be refactored away):
- `lib/ui/screens/profile/viewmodels/profile_viewmodel.dart` and `lib/ui/screens/login_signup/viewmodels/login_viewmodel.dart` are correct, testable MVVM: constructor DI with optional overrides, explicit `isLoading` / `errorMessage`, error→message mapping. **These are your house style. Standardise on them.**
- `firestore.rules` and `storage.rules` are ownership-scoped with an explicit deny-all terminator (`firestore.rules:88-90`). Better than most projects at this stage.
- Design tokens are really used: 194 `KleanColors.*`, 116 `KleanTextStyles.*`, 247 `KleanSpacings.*` references. That is discipline, not accident.
- `lib/ui/screens/splashScreen/splash_screen.dart:47-51` correctly reads `authStateChanges().first` instead of `currentUser` to avoid the cold-start race. The reasoning is documented in the comment. That is senior-level work.

---

## Critical Issues

Fix before the next release.

### C-1 — Review ratings are silently never updated

| | |
|---|---|
| **Severity** | Critical — **bug**, not a smell |
| **Location** | `lib/data/repository/restuarant_repository.dart:476-484` and `:626-634`, against `firestore.rules:13` and `firestore.rules:37` |
| **Effort** | S (2–4h with a Cloud Function; 30min for the client half) |

**Problem.** After writing a review, the repository recomputes the average and writes it back to the restaurant document:

```dart
// restuarant_repository.dart:476
await restaurantRef.set({
  'avgRating': newAvg,
  'reviewCount': ratings.length,
  'updated_at': now,
}, SetOptions(merge: true));
} catch (_) {
  // Ignore aggregate update failures to avoid blocking review posting.
}
```

Your rules say only the owner may write that document:

```
// firestore.rules:13
allow write: if request.auth != null && request.auth.uid == resource.data.uid;
```

A reviewer is by definition not the restaurant owner. **The write is always denied**, and `catch (_)` at line 482 discards the `permission-denied` exception without a log. The same shape repeats in `addMenuReview` for `food_rating` (`:626` vs `firestore.rules:37`).

**This does not depend on what `uid` actually holds.** I did not read a live Firestore document, so take every possible reading of that field — the verdict is identical in all three:

| If `restaurants/{id}.uid` is… | Comparison at `firestore.rules:13` | Result |
|---|---|---|
| the owner's auth UID | reviewer's `request.auth.uid` ≠ owner's UID | **denied** |
| the document ID | reviewer's `request.auth.uid` ≠ doc ID | **denied** |
| absent | rule expression errors on a missing field | **denied** |

There is no schema under which a non-owner's aggregate write succeeds. (The field's ambiguity is itself a separate finding — see H-1.)

**Why it matters.** Displayed ratings are permanently stale for every user who is not a restaurant owner. Nothing surfaces — not to the user, not to a log, not to you. `FavouriteViewModel._refreshRestaurantStats` (`favourite_viewmodel.dart:361-365`) has already been written to work around this by recomputing averages client-side on every load, which is why the bug has stayed hidden and why favourites are slow (see H-3).

**Recommended fix.** Aggregates are server state; compute them server-side.

```javascript
// functions/index.js — Firestore trigger
exports.onReviewWrite = onDocumentWritten(
  'restaurants/{rid}/reviews/{reviewId}',
  async (event) => {
    const snap = await db.collection(`restaurants/${event.params.rid}/reviews`).get();
    const ratings = snap.docs.map(d => d.get('rating')).filter(Number.isFinite);
    if (!ratings.length) return;
    await db.doc(`restaurants/${event.params.rid}`).set({
      avgRating: +(ratings.reduce((a, b) => a + b, 0) / ratings.length).toFixed(2),
      reviewCount: ratings.length,
    }, { merge: true });
  });
```

Then delete both client-side aggregate blocks and the client-side recompute in `_refreshRestaurantStats`. If a Function is not immediately possible, at minimum **stop swallowing the error**: `on FirebaseException catch (e) { AppLog.w('aggregate update denied', e); }`.

---

### C-2 — Release builds are signed with the debug key

| | |
|---|---|
| **Severity** | Critical — **blocks shipping** |
| **Location** | `android/app/build.gradle.kts:50-53` |
| **Effort** | S (1h) |

```kotlin
release {
    // TODO: Add your own signing config for the release build.
    signingConfig = signingConfigs.getByName("debug")
}
```

**Why it matters.** A debug-signed APK cannot be uploaded to Play. Worse, the debug keystore is shared and machine-local — if any build ever reached users, no later build could update it. There is also no `isMinifyEnabled` / `isShrinkResources` (verified absent from the whole `buildTypes` block), so release APKs ship unshrunk with full symbol names.

**Recommended fix.** Create an upload keystore, reference it from `key.properties` (gitignored), and add `isMinifyEnabled = true` with a `proguard-rules.pro`. Store the base64 keystore and passwords in CI secrets, never in the repo.

---

### C-3 — Both application identifiers are still `com.example.*`

| | |
|---|---|
| **Severity** | Critical — **blocks shipping** |
| **Location** | `android/app/build.gradle.kts:23,38`; `ios/Runner.xcodeproj/project.pbxproj:371,550`; `lib/firebase_options.dart:54,63` |
| **Effort** | M (2–4h — touches Firebase app registration and OAuth client config) |

`applicationId = "com.example.klean_app"`, `PRODUCT_BUNDLE_IDENTIFIER = com.example.kleanApp`. Apple rejects `com.example.*`; Google Play refuses it on new listings.

**Why it matters.** This is not a rename you can do the week of launch. The bundle ID is baked into the Firebase Android/iOS app registrations, the Google Sign-In OAuth client, the Facebook app config, and the Maps API key restriction. Changing it late means re-issuing all of them.

**Recommended fix.** Pick the real identifier now (e.g. `kh.com.klean.app`), re-register the Firebase apps, regenerate `google-services.json` and `firebase_options.dart` via `flutterfire configure`, and update the OAuth/Facebook/Maps console entries. Do it before you have users, not after.

---

### C-4 — Unguarded `state.extra` casts crash on any non-in-app entry

| | |
|---|---|
| **Severity** | Critical — **crash path** |
| **Location** | `lib/router/router.dart:189` and `:200` |
| **Effort** | S (30min) |

```dart
// router.dart:189 — restaurantMap
final extra = state.extra as Map<String, dynamic>;   // no `?`

// router.dart:200 — emailVerification
final email = state.extra as String;                 // no `?`
```

Every other route in the file uses the null-safe form (`state.extra as Map<String, dynamic>?`) with defaults. These two do not.

**Why it matters.** `state.extra` is `null` for any navigation that did not originate from an in-app `push`/`go` carrying that payload: a deep link, a cold start restored to that route, a hot restart, or a browser refresh on web. The cast throws `TypeError` inside the route builder, which is not catchable by the app and produces a red screen. `/email-verification` is on the *sign-up* path — the most fragile moment in the funnel.

**Recommended fix.** Match the rest of the file and validate:

```dart
GoRoute(
  path: AppRouter.emailVerification,
  builder: (context, state) {
    final email = state.extra as String?;
    if (email == null || email.isEmpty) {
      return const Login();          // or redirect to AppRouter.login
    }
    return EmailVerificationScreen(email: email);
  },
),
```

---

### C-5 — No route guards: every authenticated screen is reachable signed-out

| | |
|---|---|
| **Severity** | Critical |
| **Location** | `lib/router/router.dart` — **verified absence** of `redirect:`, `refreshListenable:` and `errorBuilder:` anywhere in the 212-line file |
| **Effort** | M (4–6h) |

**Problem.** Auth is enforced only by `SplashScreen` choosing an initial destination (`splash_screen.dart:52-86`). Once past it, nothing re-checks. `/profile`, `/favourite`, `/add-review`, `/chatbot` are all reachable without a session, and there is no `errorBuilder`, so an unknown path renders go_router's default error page rather than yours.

**Why it matters.** Three concrete failures:
1. **Deep links bypass auth entirely** — `klean://profile` opens the profile screen for a signed-out user, which then renders the `'Guest'` fallback from `profile_viewmodel.dart:82` instead of sending them to log in.
2. **Sign-out does not evict the user.** `ProfileViewModel.logout()` (`profile_viewmodel.dart:196`) clears the Firebase session but nothing navigates; the user sits on a stale authenticated screen until they tap something.
3. **Token expiry / revocation is never noticed** mid-session.

**Recommended fix.** One central `redirect` driven by `authStateChanges`:

```dart
// router.dart
class _AuthNotifier extends ChangeNotifier {
  late final StreamSubscription<User?> _sub;
  _AuthNotifier() {
    _sub = FirebaseAuth.instance.authStateChanges().listen((_) => notifyListeners());
  }
  @override void dispose() { _sub.cancel(); super.dispose(); }
}

const _publicRoutes = {
  AppRouter.start, AppRouter.onboarding, AppRouter.login,
  AppRouter.signup, AppRouter.emailVerification,
};

final GoRouter router = GoRouter(
  initialLocation: AppRouter.start,
  refreshListenable: _AuthNotifier(),
  redirect: (context, state) {
    final user = FirebaseAuth.instance.currentUser;
    final isPublic = _publicRoutes.contains(state.matchedLocation);
    if (user == null && !isPublic) return AppRouter.login;
    if (user != null && !user.emailVerified && state.matchedLocation != AppRouter.emailVerification) {
      return AppRouter.emailVerification;
    }
    if (user != null && isPublic && state.matchedLocation != AppRouter.start) {
      return AppRouter.home;
    }
    return null;
  },
  errorBuilder: (context, state) => NotFoundScreen(location: state.uri.toString()),
  routes: [ /* … */ ],
);
```

This also lets you delete the ad-hoc `pushReplacement(AppRouter.home)` calls scattered through `login.dart:64,91,113`.

---

### C-6 — Zero executable tests

| | |
|---|---|
| **Severity** | Critical |
| **Location** | `test/widget_test.dart:1-30` — every line commented out. **Verified absence** of `integration_test/`. |
| **Effort** | L (ongoing) |

**Why it matters.** The 15 ViewModels are already written to be testable — each accepts its collaborators as optional constructor arguments (`login_viewmodel.dart:7`, `profile_viewmodel.dart:21-33`, `favourite_viewmodel.dart:27`). That design investment is currently earning nothing. Every regression in this audit — the aggregate write in C-1, the `uid` conflation in H-1, the ignored parameters in H-2 — would have been caught by one unit test each.

**Recommended fix.** See **§9 Testing Strategy** below. Start with ViewModels: no widgets, no Firebase, pure Dart.

---

## High Priority Issues

### H-1 — `Restaurant.uid` means two different things depending on the call path

| | |
|---|---|
| **Severity** | High — **architectural + correctness** |
| **Location** | `lib/models/restaurant.dart:4`, `:78-93`; `lib/data/repository/restuarant_repository.dart:23,31,41` |
| **Effort** | M (1–2 days including a data migration) |

The field is declared as `final String? uid; // Firestore owner uid / doc reference` — the comment itself admits the ambiguity. `fromMap` resolves it through an **11-key fallback chain**:

```dart
// restaurant.dart:78-93
uid: _asString(map['id'] ?? map['_id'] ?? map['doc_id'] ?? map['docId'] ??
      map['document_id'] ?? map['documentId'] ?? map['restaurant_id'] ??
      map['restaurantId'] ?? map['restaurant_uid'] ?? map['restaurantUid'] ??
      map['uid'])
    ?? _asString(map['ownerId']) ?? _asString(map['owner_id']),
```

**Why it matters.** The repository injects `'uid': doc.id` on read (`restuarant_repository.dart:23`), so through that path `uid` is the **document ID**. But the raw stored field `uid` is the **owner's auth UID** — that is what `firestore.rules:13` compares against `request.auth.uid`. Any code path that constructs a `Restaurant` without the injection (e.g. `favourite_viewmodel.dart:104` builds one from cached favourite data) gets a different meaning for the same field. This is precisely the kind of ambiguity that produced C-1.

`toMap()` (`restaurant.dart:134+`) does not even emit `uid` — it writes `restaurant_id` / `owner_id`. **`fromMap` and `toMap` are not round-trippable.**

**Recommended fix.** Split the concept and stop guessing:

```dart
class Restaurant {
  final String id;        // Firestore document ID — always injected by the repository
  final String? ownerUid; // auth UID of the owner — matches firestore.rules
  // …
  factory Restaurant.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Restaurant(
      id: doc.id,
      ownerUid: data['uid'] as String?,
      // … one key per field, no `??` chains
    );
  }
}
```

Pick one canonical key per field, write a one-off migration script to normalise existing documents, then delete the fallback chains. There are **142 `??` operators** across `lib/models/` and `lib/data/` — the large majority of them schema-key fallbacks, **36 in `restaurant.dart` alone**, 27 in the repository, 20 in `user_preference.dart`. They encode a schema nobody has decided on.

---

### H-2 — `RecommendationService.getRecommendations` ignores every parameter it accepts

| | |
|---|---|
| **Severity** | High |
| **Location** | `lib/services/recommendation.dart:63-75` |
| **Effort** | S (1h to make honest; M to actually wire the backend) |

```dart
Future<List<Map<String, dynamic>>> getRecommendations({
  required String userId,
  double? latitude, double? longitude, int limit = 10,
  double? minRating, String? cuisine, String? ambience, String? priceTier,
}) async {
  // Force local matching to bypass backend endpoint issues
  return _getLocalRecommendations(userId, latitude, longitude, limit);
}
```

`minRating`, `cuisine`, `ambience` and `priceTier` are **silently discarded**. The `_recommendationsEndpoint` getter that would have used them is dead — `flutter analyze` confirms it: `warning • The declaration '_recommendationsEndpoint' isn't referenced • lib/services/recommendation.dart:39:21`.

**Why it matters.** A caller passing `cuisine: 'Khmer'` gets unfiltered results with no error and no warning. Any future engineer reading the signature will believe filtering works. The AI recommendation engine described in `docs/AI_ENGINE_ARCHITECTURE.md` is effectively switched off in the client.

**Recommended fix.** Either restore the HTTP path with the local scorer as a genuine fallback, or **narrow the signature to what is actually honoured** and delete the rest. A lying API signature is worse than a missing feature.

Related, same file: `_getLocalRecommendations:431` adds `(DateTime.now().millisecond % 100) / 1000.0` as a tie-breaker. Within a single synchronous loop the millisecond rarely changes, so this usually adds the *same constant to every restaurant* — it does not shuffle anything, and it makes the function non-deterministic and therefore untestable. Use a seeded `Random` or drop it.

---

### H-3 — Home screen: 3 full-collection scans plus an N+1 fan-out on every mount

| | |
|---|---|
| **Severity** | High — **performance + cost** |
| **Location** | `lib/ui/screens/home/home_screen.dart:103-108` and the four section ViewModels it mounts |
| **Effort** | M (1–2 days) |

`HomeScreen.build` mounts four sections, each with its own `ChangeNotifierProvider` whose ViewModel fires network work from its **constructor**:

| Section | ViewModel | Firestore work on mount |
|---|---|---|
| `SpecialOffersSection` (`:103`) | `special_offer/…/special_offers_viewmodel.dart:11` → `getLatestPromotions()` | reads **all** restaurants, then **one subcollection query per restaurant** (`restuarant_repository.dart:250-275`), then `.take(3)` |
| `CategoryRow` (`:105`) | `category_row_viewmodel.dart:20` | none — hardcoded list (see M-1) |
| `RecommendationSection` (`:107`) | `recommendation_section_viewmodel.dart` → `_getLocalRecommendations` | reads **all** restaurants (`recommendation.dart:380`) |
| `RestaurantSection` (`:108`) | `restaurant_section_viewmodel.dart:34` → `getNearbyRestaurants` | HTTP; on any failure falls back to reading **all** restaurants (`recommendation.dart:453`) |

**Why it matters.** Cold start costs `3 × N` document reads plus `N` subcollection queries, where `N` is the total restaurant count. At 500 restaurants that is ~2,000 reads *per home screen mount*. And because bottom-tab navigation uses `context.go` (`home_screen.dart:135`), which **replaces the stack rather than preserving it**, every return to the Home tab destroys and rebuilds all four sections and re-runs everything. Firestore bills per document read; this scales linearly with your catalogue and with user engagement simultaneously.

The `getLatestPromotions` → `.take(3)` path is the worst offender: it fetches every promotion in the system to display three cards.

**Recommended fix**, in order of payoff:
1. **Fix the promotions query.** Use a `collectionGroup('promotions').orderBy('updated_at', desc).limit(3)` with a composite index instead of the per-restaurant loop.
2. **Adopt `StatefulShellRoute.indexedStack`** so tab switches preserve state instead of remounting (this also fixes the lost scroll position, and see H-4).
3. **Share one restaurant fetch.** All three scans want the same collection. Hoist a single `RestaurantCatalogService` with a short-lived in-memory cache, injected once, and let the sections read from it.
4. **Paginate.** `getRestaurants()` (`restuarant_repository.dart:20`) has no `limit` — add `.limit(n)` and cursor pagination.

---

### H-4 — Bottom navigation destroys the stack and is duplicated five times

| | |
|---|---|
| **Severity** | High — **UX + duplication** |
| **Location** | `home_screen.dart:126-136`, `explore_screen.dart`, `chatbot_screen.dart:180-190`, `favourite_screen.dart`, `profile_screen.dart` — the identical 5-item `NavBarItem` list appears in all five |
| **Effort** | M (1 day) |

Every tab screen repeats the same literal and calls `context.go(AppRouter.routeForBottomTab(index))`.

**Why it matters.**
- `context.go` **replaces the entire stack**. Scroll position, in-flight loads, entered search text and chat history are all lost on every tab switch. The chat transcript in `chatbot_screen.dart:23` (`final List<ChatMessage> _messages = []`) lives only in `State` and is never persisted — switching tabs and back **erases the conversation**. (`firestore.rules:6-8` already defines `/chats/{uid}/messages` for exactly this; **verified absence**: `'chats'` appears zero times in `lib/`.)
- Adding a sixth tab means editing five files.
- Back-button behaviour is undefined across tabs.

**Recommended fix.** `StatefulShellRoute.indexedStack` gives each tab its own `Navigator` and preserves state for free, and the nav bar is declared once in the shell:

```dart
StatefulShellRoute.indexedStack(
  builder: (context, state, shell) => KleanShell(shell: shell), // nav bar lives here, once
  branches: [
    StatefulShellBranch(routes: [GoRoute(path: AppRouter.home, builder: …)]),
    StatefulShellBranch(routes: [GoRoute(path: AppRouter.explore, builder: …)]),
    // … chat, favourite, profile
  ],
),
```

---

### H-5 — 57 silent `catch (_)` sites make the app undebuggable in production

| | |
|---|---|
| **Severity** | High |
| **Location** | 57 occurrences across `lib/`. Worst clusters: `restuarant_repository.dart` (10 — `:187,195,272,315,329,342,355,368,482,522`), `recommendation.dart:104,132,199`, `favourite_viewmodel.dart:173,209,243,278,318,366` |
| **Effort** | M (1 day) |

**Why it matters.** This is the mechanism behind C-1 and it is systemic. `getReviewsByRestaurant` (`restuarant_repository.dart:297-386`) contains **six** nested empty catches; if reviews fail to load for any reason — a rules change, a missing index, an offline device — it returns `const []` and the UI renders "no reviews". A genuinely empty restaurant and a broken permission model are indistinguishable to the user *and to you*. There is no crash reporter (see H-8), so these failures leave no trace anywhere.

**Recommended fix.** Three rules, applied consistently:
1. **Never catch without recording.** Route through one logger; in release it forwards to Crashlytics.
2. **Catch the narrowest type you mean.** `on FirebaseException catch (e)`, not `catch (_)`.
3. **Distinguish "empty" from "failed" in the return type.** Repositories should surface failure, and ViewModels already have `errorMessage` fields to hold it.

```dart
// Before — restuarant_repository.dart:315
} catch (_) {
  // Fallback to unordered read below.
}

// After
} on FirebaseException catch (e, s) {
  AppLog.w('reviews ordered read failed for $docId, falling back', e, s);
}
```

Genuinely-ignorable cases (e.g. `favourite_viewmodel.dart:383`, cancelling a subscription during teardown) are fine — but they should be the rare, commented exception, not the default.

---

### H-6 — `_upsertUserProfile` corrupts `createdAt` and deletes `phone` on every sign-in

| | |
|---|---|
| **Severity** | High — **data bug** |
| **Location** | `lib/services/auth.dart:117-136`; same `phone` bug at `profile_viewmodel.dart:216` |
| **Effort** | S (30min) |

```dart
final payload = <String, dynamic>{
  'uid': user.uid,
  'email': user.email,
  'createdAt': FieldValue.serverTimestamp(),   // ← on EVERY sign-in
  'providerIds': user.providerData.map((e) => e.providerId).toList(),
  'phone': FieldValue.delete(),                // ← unconditionally
};
await _firestore.collection('users').doc(user.uid).set(payload, SetOptions(merge: true));
```

This runs on email sign-in (`:168`), sign-up (`:186`), Google (`:234`), Facebook (`:261`), and both link flows (`:309`, `:352`).

**Why it matters.**
1. **`createdAt` is overwritten with "now" on every single login.** `SetOptions(merge: true)` merges *fields*, but a field that is present in the payload is replaced. Account age is unrecoverable — you cannot compute retention, cohort analysis, or "member since". This data is already lost for every existing user and keeps being lost daily.
2. **`'phone': FieldValue.delete()` fires unconditionally**, so a legacy `phone` field is destroyed on every sign-in regardless of whether a migration to `phone_num` succeeded.

**Recommended fix.**

```dart
final payload = <String, dynamic>{
  'uid': user.uid,
  'email': user.email,
  'providerIds': user.providerData.map((e) => e.providerId).toList(),
  'lastSignInAt': FieldValue.serverTimestamp(),
};
if (normalizedUsername?.isNotEmpty ?? false) payload['username'] = normalizedUsername;
if (normalizedPhone?.isNotEmpty ?? false)   payload['phone_num'] = normalizedPhone;

final ref = _firestore.collection('users').doc(user.uid);
await _firestore.runTransaction((tx) async {
  final snap = await tx.get(ref);
  if (!snap.exists) payload['createdAt'] = FieldValue.serverTimestamp(); // set once, ever
  tx.set(ref, payload, SetOptions(merge: true));
});
```

Run the `phone` → `phone_num` migration once as a backfill script, then delete the `FieldValue.delete()` line from both sites.

---

### H-7 — HTTP calls have no timeout, no retry, and no auth header

| | |
|---|---|
| **Severity** | High |
| **Location** | `lib/services/recommendation.dart:96` and `:124` — **verified absence** of `.timeout(...)` on both |
| **Effort** | M (1 day for a shared client) |

```dart
final response = await http.get(uri);   // recommendation.dart:96 — no timeout
```

Compare `chatbot.dart:145`, which *does* set `.timeout(const Duration(seconds: 30))`. Two HTTP call sites, two different standards.

**Why it matters.** Bare `package:http` has **no default timeout**. On a flaky mobile network the request can hang until the OS tears down the socket — minutes. `RestaurantSectionViewModel._init` awaits this before setting `_isLoading = false`, so the Home restaurant section spins indefinitely. Additionally the recommendation endpoints send **no `Authorization` header** at all, while `chatbot.dart:87-111` correctly attaches the Firebase ID token — so either the recommendation endpoints are unauthenticated, or they are broken, and the `catch (_)` at `:104` hides which.

**Recommended fix.** One `ApiClient` used by both services — this is the missing piece of your data layer:

```dart
class ApiClient {
  ApiClient({http.Client? inner, FirebaseAuth? auth})
      : _inner = inner ?? http.Client(),
        _auth = auth ?? FirebaseAuth.instance;

  static const _timeout = Duration(seconds: 20);

  Future<Map<String, dynamic>> getJson(Uri uri) => _send(() async =>
      _inner.get(uri, headers: await _headers()).timeout(_timeout));

  Future<Map<String, String>> _headers() async {
    final h = {'Accept': 'application/json'};
    final token = await _auth.currentUser?.getIdToken();
    if (token != null) h['Authorization'] = 'Bearer $token';
    return h;
  }

  Future<Map<String, dynamic>> _send(Future<http.Response> Function() run) async {
    try {
      final res = await run();
      if (res.statusCode >= 200 && res.statusCode < 300) {
        return json.decode(res.body) as Map<String, dynamic>;
      }
      throw ApiException.fromStatus(res.statusCode, res.body);
    } on TimeoutException {
      throw const ApiException.timeout();
    } on SocketException {
      throw const ApiException.offline();
    }
  }
}
```

Note that `cloud_functions: ^6.0.6` is a declared dependency but **`FirebaseFunctions` appears zero times in `lib/`** — both services hand-roll HTTP against `…cloudfunctions.net/api`. The SDK would give you token attachment and typed errors for free. Either adopt it or drop the dependency (see M-6).

---

### H-8 — No crash reporting, analytics, or release logging

| | |
|---|---|
| **Severity** | High — **production readiness** |
| **Location** | `lib/main.dart:11-41` — **verified absence** of `FlutterError.onError`, `PlatformDispatcher.instance.onError`, `runZonedGuarded`, Crashlytics, and Analytics. `pubspec.yaml` declares neither `firebase_crashlytics` nor `firebase_analytics`. |
| **Effort** | S (half a day) |

**Why it matters.** Combined with H-5's 57 silent catches, **you currently have no way to learn that anything is wrong in production.** C-1 has presumably been broken since reviews shipped and nothing reported it. Every diagnosis in this audit came from reading source, because there is no telemetry to read instead.

**Recommended fix.**

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  runApp(const KleanApp());
}
```

Also extract the `MultiProvider`/`MaterialApp.router` tree out of `main()` into a `KleanApp` widget — right now the entire widget tree is a non-`const` expression inside `runApp` (`main.dart:28-40`), which makes it impossible to `pumpWidget` in a test.

---

## Medium Priority Issues

### M-1 — `CategoryRowViewModel` is async/loading/error theatre around a hardcoded list

**Severity** Medium | **Location** `lib/ui/screens/home/widgets/category/viewmodels/category_row_viewmodel.dart:5-51` | **Effort** S

`fetchCategories()` is `async`, sets `_isLoading = true`, wraps in `try/catch`, sets `_errorMessage` — around a synchronous `.map()` over a `static const List<String>`. **The `catch` block is unreachable** and the loading flash is gratuitous. Meanwhile `RestaurantRepository.getCategories()` (`restuarant_repository.dart:50-72`), which derives categories from live data and carries a comment explaining exactly why that matters, has **zero callers**.

**Why it matters.** A hardcoded category list drifts from the data. Tapping "Vegetarian" navigates to a `RestaurantListScreen` filtered on a cuisine that may match nothing, giving a dead-end empty screen.

**Fix.** Either call the repository method (and delete the const list), or delete `getCategories()` and make the ViewModel honestly synchronous. Do not keep both.

---

### M-2 — Dead code: four repository methods, one endpoint getter, one widget, one field

**Severity** Medium | **Effort** S (1h)

Confirmed zero callers:

| Symbol | Location | Size |
|---|---|---|
| `getCategories()` | `restuarant_repository.dart:50` | 23 lines |
| `streamRestaurants()` | `restuarant_repository.dart:35` | 10 lines |
| `streamMenuByRestaurant()` | `restuarant_repository.dart:214` | 12 lines |
| `streamReviewsByRestaurant()` | `restuarant_repository.dart:389` | 15 lines |
| `_asInt()` | `restuarant_repository.dart:637` | analyzer-confirmed unused |
| `_recommendationsEndpoint` | `recommendation.dart:39` | analyzer-confirmed unused |
| `_ActionButton` | `chat_input_area.dart:111` | analyzer-confirmed unused |
| `_handleLogout` | `top_bar.dart:11` | analyzer-confirmed unused |
| `_isConnected` | `chatbot_screen.dart:25` | written at `:61`, never read |
| unused import | `restaurant_details_screen.dart:11` | |

**Why it matters.** The three `stream*` methods are the interesting case: someone built real-time infrastructure and nothing uses it. Every screen uses one-shot `.get()`, so **the app never reflects live changes** — a new review does not appear until you leave and re-enter. That is a product decision hiding as dead code. Decide: adopt the streams, or delete them.

---

### M-3 — Duplicate `SpecialOffersViewModel` class name, and one ViewModel imports a widget

**Severity** Medium | **Location** `lib/ui/screens/home/widgets/special_offer/viewmodels/special_offers_viewmodel.dart:6` and `lib/ui/screens/special_offers/viewmodels/special_offers_viewmodel.dart:45` | **Effort** S

Two unrelated `ChangeNotifier` classes share the name `SpecialOffersViewModel`. Any file needing both requires an import prefix, and `Provider.of<SpecialOffersViewModel>` resolves to whichever was imported — a silent-wrong-value hazard.

Separately, `home/widgets/special_offer/viewmodels/special_offers_viewmodel.dart:4` imports `special_offer_card.dart` — **a ViewModel importing a widget**, inverting the dependency direction. It does so to build `SpecialOfferItem` objects carrying `Color` gradients (`:42-58`), which puts presentation decisions in the state layer.

**Fix.** Rename to `HomeSpecialOffersViewModel` / `SpecialOffersScreenViewModel`. Move `SpecialOfferItem` to `lib/models/` as pure data (indices or semantic names, not `Color`), and let the widget map index→gradient.

---

### M-4 — `FavouriteViewModel.loadFavourites` is an N+1 inside an N+1

**Severity** Medium–High | **Location** `lib/ui/screens/favourite/viewmodel/favourite_viewmodel.dart:99` and `:349-377` | **Effort** M

For each favourite document: one `getRestaurantById` (`:99`). Then `_refreshRestaurantStats` loops the results and calls `getReviewsByRestaurant` per restaurant (`:361`) — which itself performs **up to three ID-resolution queries plus two subcollection reads** (`restuarant_repository.dart:334-382`).

**Why it matters.** 20 favourites ≈ **20 + 20×5 = 120 Firestore operations** on every visit to the Favourites tab, all sequential, all blocking the spinner. This client-side rating recomputation exists only because C-1 leaves the server aggregate stale — fix C-1 and this whole method becomes deletable.

**Fix.** After C-1, read `avgRating` straight off the restaurant document. If per-favourite hydration is still needed, batch it: `whereIn` supports 30 IDs per query, so 20 favourites become **one** query.

---

### M-5 — `use_build_context_synchronously`: 4 unguarded `BuildContext` uses after `await`

**Severity** Medium | **Location** `lib/ui/screens/explore/explore_screen.dart:41,46,54,60` | **Effort** S (15min)

```dart
Future<void> _openResult(SearchResultItem result) async {
  await _viewModel.recordRecentFromResult(result);   // async gap
  // …
  ScaffoldMessenger.of(context).showSnackBar(…);      // :41 — no `mounted` check
```

`login.dart` gets this right (`:59-61`, `:87-89`, `:110-112` all check `mounted`). `explore_screen.dart` does not. Add `if (!mounted) return;` after each `await`. Consider promoting this lint to `error` severity (see §11).

---

### M-6 — Dependency issues

**Severity** Medium | **Effort** S

- **`cloud_functions: ^6.0.6` is unused.** `FirebaseFunctions` appears **zero times** in `lib/`. Either adopt it in place of the hand-rolled HTTP in `chatbot.dart`/`recommendation.dart` (recommended — see H-7) or remove it. It pulls native code into both platform builds for nothing.
- **`http` and `cloud_functions` overlap.** Two ways to reach the same Cloud Functions backend. Pick one.
- **Dependency freshness is good.** `flutter pub outdated` shows **nothing upgradable within current constraints** — only major bumps are available (`go_router` 17→18, `flutter_facebook_auth` 7.1→7.2). No urgent debt here. Do not churn versions without reason.
- `flutter: 3.35.7` is pinned exactly in `pubspec.yaml:23`. Good for reproducibility — make sure CI pins the same.

---

### M-7 — UI/UX state coverage is uneven

**Severity** Medium | **Effort** M

Measured across `lib/ui/`:

| State | Coverage | Evidence |
|---|---|---|
| Loading | 13 files use `CircularProgressIndicator` | reasonable |
| Image error | 14 `errorBuilder` across 11 `Image.network` sites | **good** |
| Image loading | **0 `loadingBuilder`** | images pop in; no placeholder, layout shift |
| Empty state | 1 explicit empty-state string | lists render blank when empty |
| Pull to refresh | **1 `RefreshIndicator`** in the entire app | user cannot retry a failed load without leaving the screen |
| Skeletons | 0 | |

**Why it matters.** The empty-state gap compounds H-5: when `getReviewsByRestaurant` silently returns `[]` after a permission failure, the user sees a blank area with no message and no retry.

**Fix.** One `AsyncStateView<T>` wrapper used by every data-backed section:

```dart
class AsyncStateView<T> extends StatelessWidget {
  final bool isLoading;
  final String? error;
  final List<T> data;
  final Widget Function(List<T>) builder;
  final VoidCallback onRetry;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    if (isLoading) return const KleanLoader();
    if (error != null) return KleanErrorView(message: error!, onRetry: onRetry);
    if (data.isEmpty) return KleanEmptyView(message: emptyMessage);
    return builder(data);
  }
}
```

Every ViewModel already exposes `isLoading` and `errorMessage`, so this drops in with no state-layer changes.

---

### M-8 — `.env` ships inside the app bundle

**Severity** Medium — **framing matters** | **Location** `pubspec.yaml:79` lists `.env` under `flutter: assets:` | **Effort** S

`.env` is correctly gitignored (`.gitignore:49`) and is **not** tracked — verified via `git ls-files`. But listing it as a Flutter asset means it is **packaged into the APK/IPA and trivially extractable** with `unzip`.

**Why it matters.** Not because the current contents are catastrophic — they are not (see below) — but because the pattern creates a false sense of safety. The next person to add a genuine secret (a server API key, a webhook signing secret) will reasonably assume `.env` protects it. It does not. **No client app can hold a secret.**

**Correct framing for what is in there today:**
- `FIREBASE_ANDROID_API_KEY` — a **public client identifier**, not a secret. It is already in the committed `android/app/google-services.json`, which is normal and correct. Firebase security comes from `firestore.rules`, not from key secrecy. **Do not rotate it and do not treat this as a leak.**
- `GOOGLE_MAPS_API_KEY` — also necessarily client-side. The real control is **restricting it in Cloud Console** to your Android package name + SHA-1 and iOS bundle ID, and capping quota. Verify that restriction exists; that is the actual mitigation, not hiding the key.
- `GOOGLE_SERVER_CLIENT_ID` — a public OAuth client ID.

**Fix.** Keep `.env` for *configuration* (endpoints, feature flags, environment selection). Move anything genuinely secret behind a Cloud Function. Prefer `--dart-define-from-file` over an asset-bundled file so values are compiled in rather than shipped as a readable file. Enable **Firebase App Check** to stop the API key being usable from outside your app.

---

### M-9 — `firebase_options.dart` crashes at startup on iOS/macOS/web

**Severity** Medium | **Location** `lib/firebase_options.dart:31,40,49,58,68` | **Effort** S

```dart
apiKey: dotenv.env['FIREBASE_IOS_API_KEY']!,   // null-check on a Map lookup
```

Those keys are commented out in `.env`. The `!` throws before `runApp`, giving a blank screen with no message on any non-Android platform.

**Fix.** Fail loudly and legibly:

```dart
String _requireEnv(String key) {
  final v = dotenv.env[key];
  if (v == null || v.isEmpty) {
    throw StateError('Missing required env key "$key". Copy .env.example to .env and fill it in.');
  }
  return v;
}
```

Also add a **`.env.example`** with all keys and empty values, committed to the repo — **verified absent**. New contributors currently cannot build without asking someone for the file.

---

### M-10 — `User` domain model carries a `password` field through the UI layer

**Severity** Medium | **Location** `lib/models/user.dart`, used at `profile_viewmodel.dart:42,115,172,237` | **Effort** S

```dart
_user = User(name: resolvedName, email: resolvedEmail, password: '', …);
```

Every construction passes `password: ''`. The field exists solely to satisfy a `required` parameter.

**Why it matters.** A password field on a model held in a `ChangeNotifier` is a field that can be logged, serialised, or included in a crash report. It never should be. Firebase Auth never returns a password, so the field can only ever be empty or wrong.

**Fix.** Delete `password` from `User`. Sign-up already takes it as a plain method argument (`auth.dart:171`) — that is the correct place for it.

---

### M-11 — Error-driven control flow via string matching

**Severity** Medium | **Location** `login.dart:71` matching against `login_viewmodel.dart:41-43` | **Effort** S

`Auth.signInWithEmailAndPassword` throws a typed `FirebaseAuthException(code: 'email-not-verified')` (`auth.dart:162-165`). `LoginViewModel._mapError` converts it to the string `'Please verify your email first.'` (`:42`). `_LoginViewState._handleLogin` then does:

```dart
if (vm.errorMessage != null && vm.errorMessage!.contains('verify your email')) {
  context.pushReplacement(AppRouter.emailVerification, …);
}
```

**Why it matters.** Navigation now depends on the exact wording of a user-facing string. Rephrasing the copy — or localising it, per M-13 — silently breaks the sign-up funnel, with no compiler error and no test to catch it.

**Fix.** Return a typed result from the ViewModel:

```dart
sealed class LoginResult {
  const LoginResult();
}
class LoginSuccess       extends LoginResult { const LoginSuccess(); }
class LoginNeedsVerify   extends LoginResult { final String email; const LoginNeedsVerify(this.email); }
class LoginFailure       extends LoginResult { final String message; const LoginFailure(this.message); }
```

The screen switches on the type; the message is only ever displayed, never parsed.

---

### M-12 — 74 of 127 files fail `dart format`

**Severity** Medium | **Effort** S (5 minutes + one CI gate)

`dart format --output=none --set-exit-if-changed lib test` reports **74 changed files (58%)**. Verified real, not a formatter-version artifact — `lib/ui/theme/theme.dart:8,12,15` carry trailing whitespace and `:22,24,26` have double spaces after `=`. `lib/ui/widgets/display/nav_bar.dart` is **indented with tabs** while the rest of the codebase uses spaces; `category_row.dart:13-15` too.

**Why it matters.** Formatting noise dominates diffs and makes code review harder than it needs to be. This is the cheapest fix in the entire audit.

**Fix.** Run `dart format lib test` once, commit it alone with the message `chore: apply dart format` so it never pollutes a feature diff, then gate it in CI.

---

### M-13 — No localisation, despite a Cambodian market

**Severity** Medium | **Location** **verified absence** — `AppLocalizations`, `S.of(context)` and `localizationsDelegates` appear **zero times** in `lib/` | **Effort** L

All user-facing copy is inline (`Text('Restaurants')` in `router.dart:124`, `'Guest'` in `profile_viewmodel.dart:82`, the entire error-message table in `login_viewmodel.dart:26-46`, `profile_viewmodel.dart:360-377`).

**Why it matters.** For a Phnom Penh restaurant app, Khmer support is a product requirement, not a nicety. Retrofitting it later means touching every widget file. Note that `intl: ^0.20.2` is **already a dependency** — the tooling is there, unused.

**Fix.** Adopt `flutter_localizations` + ARB files now while there are ~27 inline strings, not later when there are 500. Doing this also forces M-11 to be fixed first (you cannot match on a localised string).

---

### M-14 — No dark mode

**Severity** Medium | **Location** `lib/main.dart:35` sets only `theme:`; **verified absence** of `darkTheme` and `ThemeMode` anywhere in `lib/` | **Effort** M

`KleanColors` (`theme.dart:4-14`) hardcodes light values, and 89 raw `Colors.*` references in `lib/ui/` bypass the token system entirely.

**Why it matters.** On a device set to dark mode the app renders light — increasingly read as unpolished. The raw references are the real blocker: dark mode is only achievable once colour access is centralised.

**Fix.** Move `KleanColors` into a `ThemeExtension`, replace raw `Colors.*` with `Theme.of(context).extension<KleanColors>()!`, then add `darkTheme`. Sequence it after M-15.

---

### M-15 — Design tokens are adopted but not enforced

**Severity** Medium | **Effort** M

> **Correction (Phase 3).** This finding and M-14 originally said "282 raw
> `Colors.*`". That count was produced by a `grep -o 'Colors\.'` that also
> matched the tail of every `KleanColors.` reference. The real figure is **89**,
> across 37 files; 194 + 89 ≈ 283 is where the original number came from.

Adoption is genuinely good — 194 / 116 / 247 references to `KleanColors` / `KleanTextStyles` / `KleanSpacings`. But alongside them: **89 raw `Colors.*`** and **22 hardcoded `Color(0x…)` literals** in `lib/ui/` outside `theme.dart`, including `Color(0xFFFFC107)` — which *is* `KleanColors.primary` (`theme.dart:5`), written out longhand. The orange gradient palette in `special_offers_viewmodel.dart:42-58` defines nine one-off colours that exist nowhere else.

Also, tokens themselves are inconsistent: `KleanColors.primary` is `static const`, every other colour is plain `static` (`theme.dart:5` vs `:7-13`), so only `primary` is usable in a `const` constructor.

**Fix.** Make every token `static const`. Add the semantic colours that are currently inlined (`success`, `warning`, `danger`, `surfaceMuted`, the promo gradient set). Then enable lints to prevent regression (§11).

---

### M-16 — Design system has no disabled/loading button state

**Severity** Medium | **Location** `lib/ui/widgets/actions/button.dart:8` — `final VoidCallback onPressed;` is **non-nullable and required** | **Effort** S

`AppButton` cannot be disabled. Every screen with an async action needs one, so each invents its own guard: `LoginViewModel.loginWithEmail` re-entrancy-checks at `:49`, `_handleLogin` checks `vm.isLoading` at `:46`.

**Fix.**

```dart
class AppButton extends StatelessWidget {
  final VoidCallback? onPressed;   // null ⇒ disabled, the Flutter convention
  final bool isLoading;
  // …
  // when isLoading: swap the child for a sized CircularProgressIndicator
  // and pass onPressed: null
}
```

This removes the re-entrancy guards from three ViewModels and makes "button disabled while request in flight" a property of the design system rather than of each caller.

---

### M-17 — Zero accessibility affordances

**Severity** Medium | **Location** **verified absence** — `Semantics`, `semanticLabel` and `excludeSemantics` appear **zero times** in `lib/` | **Effort** M

11 `Image.network` call sites, none with a `semanticLabel`. Icon-only buttons throughout. The nav bar does supply `tooltip: item.label` (`nav_bar.dart:53`), which screen readers do pick up — that is the one thing done right.

Also check tap-target sizes: `button.dart:70` sets `tapTargetSize: MaterialTapTargetSize.shrinkWrap` with `minimumSize: Size.zero`, which can produce targets below the 48×48dp minimum.

**Fix.** `semanticLabel` on every meaningful image, `Semantics(button: true, label: …)` on custom tappables, and verify contrast — `KleanColors.primary` (`#FFC107`) on white is **~1.6:1**, well below the WCAG AA 4.5:1 threshold for text. That amber is fine as a surface but not as a text colour on white.



### M-18 — `UserPreferencesIntroScreen` bypasses the architecture entirely

**Severity** Medium–High — **the only true layering violation** | **Location** `lib/ui/screens/user_preferences/user_preferences_intro_screen.dart:22,39,77` | **Effort** M

This 324-line screen is the one place where a widget talks to the backend directly. All of the following live inside the `State` class:

```dart
// :22 — service constructed in the widget layer
final RecommendationService _recommendationService = RecommendationService();

// :39 and :77 — direct Firebase access from a screen
final user = FirebaseAuth.instance.currentUser;
```

plus six pieces of form state (`_selectedCuisines`, `_selectedAmbience`, `_selectedFeatures`, `_budgetTier`, `_maxDistance`, `_isSaving`, `_isLoadingExisting`), the load path (`:38-74`), validation (`:89-96`), and the save path (`:76+`).

**Why it matters.** Every other data-backed screen in the app routes through a ViewModel — this one does not, so none of it is testable without pumping a widget and standing up Firebase. It is also the screen that writes user preferences, which is the input to the entire recommendation feature (`recommendation.dart:379`); a silent failure here degrades recommendations for that user permanently. And `:65` swallows the load error with a bare `catch (_)`, so a user whose existing preferences fail to load sees an empty form and silently overwrites their real selections on save.

**Recommended fix.** Extract `UserPreferencesViewModel` following the `ProfileViewModel` shape — constructor DI, `isLoading` / `isSaving` / `errorMessage`, and a `Future<bool> save()` returning a result. The screen keeps only the selection widgets. This is the same refactor `ChatbotScreen` needs (see Code Quality Assessment), so do them together and they share a template.

### M-19 — A third of the audited code is not committed, including the best of it

**Severity** Medium–High — **engineering process** | **Location** working tree at `b472934` | **Effort** S (a day, mostly review)

`git status` at the time of this audit:

- **22 modified files not committed**, including `lib/main.dart`, `lib/router/router.dart`, `lib/router/app_router.dart`, `lib/services/auth.dart`, `lib/services/chatbot.dart`, `pubspec.yaml`, `android/build.gradle.kts`, and both iOS/macOS xcconfigs.
- **Untracked directories:** `lib/constants/`, `lib/ui/screens/splashScreen/`, `assets/SplashScreen/`, `ios/Podfile`, `macos/Podfile`.

**Why it matters.** Three distinct problems, in ascending severity:

1. **The audit's best example of good engineering is not under version control.** `splash_screen.dart:47-51` — the cold-start auth race handled correctly, with the reasoning documented — lives in untracked `lib/ui/screens/splashScreen/`. So does `AppAssets` (`lib/constants/app_assets.dart`), which that file imports. A fresh `git clone` **does not build**: `router.dart:24` imports `../ui/screens/splashScreen/splash_screen.dart`, which is not in the repository.
2. **iOS and macOS builds are not reproducible.** `ios/Podfile` and `macos/Podfile` are untracked, so CocoaPods dependency resolution differs per machine.
3. **Every refactor in this roadmap rebases onto an unknown base.** Phase 1 cannot start safely while 22 files hold uncommitted changes of unreviewed provenance.

This is the same class of problem as the missing `functions/` directory (see Production Readiness): **the deployed system is larger than the versioned system.**

**Recommended fix.** Before any work in Phase 1: review the 22 modified files, commit them in coherent Conventional-Commit units (they are clearly several unrelated changes), and `git add` the untracked source and Podfiles. If any of it is dead experiment, discard it explicitly — but decide, do not leave it. Then add a CI job that builds from a clean clone, which makes this failure mode impossible to reintroduce.

---

## Low Priority / Nice-to-Have

| ID | Location | Issue | Fix | Effort |
|---|---|---|---|---|
| L-1 | `lib/data/repository/restuarant_repository.dart` | Filename misspelled — "restuarant" | Rename to `restaurant_repository.dart`; the typo is now in 15+ import statements | M — mechanical but touches 15+ imports |
| L-2 | `lib/ui/screens/splashScreen/` | camelCase directory; every other directory is snake_case | Rename to `splash_screen/` | S |
| L-3 | `lib/ui/screens/favourite/viewmodel/` | Singular `viewmodel/`; every other screen uses `viewmodels/` | Rename for consistency | S |
| L-4 | `lib/constants/app_constants.dart` | **0 bytes** — empty file | Populate or delete | XS |
| L-5 | 31× `unnecessary_underscores`, 16× deprecated `withOpacity` | analyzer output | `withOpacity(x)` → `withValues(alpha: x)`; mostly mechanical | S |
| L-6 | `lib/ui/screens/food/food_screen.dart:90` | `control_flow_in_finally` — `return` inside `finally` swallows in-flight exceptions | Move the `return` out of `finally` | XS |
| L-7 | `README.md` | Still the `flutter create` boilerplate ("A new Flutter project") | Document setup, `.env` keys, Firebase config, run/build commands | S |
| L-8 | `pubspec.yaml:2` | `description: "A new Flutter project."` | Write a real description | XS |
| L-9 | `restuarant_repository.dart:148,492,567` | Local functions named with a leading underscore (`_appendFromCollectionGroup`) — meaningless for locals | Drop the underscore | XS |
| L-10 | `chatbot.dart:138-139`, `recommendation.dart:287` | Emoji-prefixed `print` debugging (`🤖`, `📤`, `❌`) | Replace with a levelled logger — the chatbot ones are correctly `kDebugMode`-guarded; the four in `recommendation.dart` are **not** | S |
| L-11 | `lib/models/` | 11 of 13 models have `toMap()`; `user_profile.dart` and `category.dart` do not | Decide whether models are bidirectional and apply uniformly | S |
| L-12 | `splash_screen.dart:90` | `build` returns a bare `Image.asset` with no `Scaffold` | Wrap in `Scaffold` so the background is defined during the transition | XS |

---

## Architecture Assessment

**Verdict: the architecture is appropriate. Do not rewrite it. Finish it.**

The project is MVVM over a repository/service layer, with Provider for injection and go_router for navigation. For a restaurant discovery app backed by Firebase with a team of this size, that is the right choice — it is Flutter's own recommended architecture, the team clearly understands it (15 ViewModels, consistently shaped), and swapping to Riverpod/BLoC would cost weeks and buy nothing. **Any recommendation to change state-management library here would be fashion, not engineering.**

**What is genuinely right:**

- **Layering is mostly correct.** `lib/ui/` → ViewModel → repository/service → Firebase. Exactly **8 files under `lib/ui/` import `FirebaseFirestore`/`FirebaseAuth`**: six are ViewModels (where it belongs), one is `splash_screen.dart` (defensible — it reads `authStateChanges()` purely to decide routing), and one is a genuine violation, `user_preferences_intro_screen.dart` (see M-18). One leak out of 126 files is a good ratio; the rule just needs to be enforced rather than merely observed.
- **DI is consistent and testable.** Every ViewModel takes its collaborators as optional named constructor arguments defaulting to the real implementation (`favourite_viewmodel.dart:27-31`, `profile_viewmodel.dart:21-33`, `restaurant_section_viewmodel.dart:24-31`). This is the exact seam unit tests need. It is currently unused, but it is there and it is right.
- **Feature-first folders.** `screens/<feature>/{screen, viewmodels/, widgets/}` is easy to navigate and scales.

**What must change (in priority order):**

1. **Add route guards.** (C-5) Authentication is currently a property of one screen's `initState` rather than of the router. This is the single biggest architectural gap.
2. **Resolve the auth service/repository duplication.** `AuthRepository` (`auth_repository.dart`) is a 51-line pass-through wrapping `Auth` (`services/auth.dart`, 370 lines) — nine methods that do nothing but forward. Meanwhile **four ViewModels bypass it and use `Auth` directly** (`profile_viewmodel.dart:11`, `add_review_viewmodel.dart:5`, `chatbot_screen.dart:3`, `top_bar.dart:2`), and `ProfileViewModel` injects **both** (`:18-19`). There are two supported paths to the same functionality and no rule for choosing. **Pick one.** Recommended: keep `AuthRepository` as the only public surface, make `Auth` package-private to `lib/data/`, and update the four bypassers. That also gives you one place to mock in tests.
3. **Introduce the missing `ApiClient`.** (H-7) Both `chatbot.dart` and `recommendation.dart` reimplement endpoint resolution (`_normalizePath`/`_expandEnvTemplate` are **duplicated verbatim** in `chatbot.dart:40-50` and `recommendation.dart:20-31`), header building, and error handling — inconsistently. One client, one timeout policy, one error taxonomy.
4. **Decide the data schema.** (H-1) 142 `??` operators across models and repository — mostly schema-key fallbacks, 36 in `restaurant.dart` alone — are the architecture absorbing the cost of an undecided backend contract. Every one is a branch nobody tests. Normalise the Firestore documents once; delete the fallbacks.
5. **Fix the one inverted dependency.** (M-3) `special_offers_viewmodel.dart:4` importing a widget file.

**What is over-engineered:** `CategoryRowViewModel`'s async/error machinery around a const list (M-1); the six nested `catch` blocks in `getReviewsByRestaurant`; the three-tier preference storage fallback in `recommendation.dart:185-232` (embedded field → `user_preference` → legacy `user_preferences`). Each is a workaround for schema uncertainty. Fix the schema and these simplify away.

**What is under-engineered:** the HTTP layer (no shared client, no timeout on half the calls); error handling (57 silent catches); observability (nothing); testing (nothing).

---

## Code Quality Assessment

`flutter analyze` reports **68 issues** — no errors, 7 warnings, 61 infos:

```
31 × unnecessary_underscores
16 × deprecated_member_use  (withOpacity)
 4 × use_build_context_synchronously
 4 × unused_element
 4 × avoid_print
 3 × no_leading_underscores_for_local_identifiers
 3 × avoid_types_as_parameter_names
 1 × unused_import / unused_field / control_flow_in_finally
```

A clean analyzer run is achievable in about half a day. Most of the remainder is mechanical.

**Good — this is the standard to hold everything else to.** `LoginViewModel` (`login_viewmodel.dart`):

```dart
LoginViewModel({AuthRepository? authRepository})
    : _authRepository = authRepository ?? AuthRepository();   // testable seam

Future<bool> loginWithEmail(String email, String password) async {
  if (_isLoading) return false;              // explicit re-entrancy guard
  _setLoading(true); _setError(null);
  try {
    await _authRepository.loginWithEmail(email, password);
    return true;
  } catch (error) {
    _setError(_mapError(error));             // error → user message, in one place
    return false;
  } finally {
    _setLoading(false);                      // always released
  }
}
```

Explicit loading/error state, guaranteed cleanup, injectable dependency, returns a result rather than throwing at the UI. `ProfileViewModel.pickAvatar` (`:128-194`) is the same shape with typed `on FirebaseException` handling and a proper error-code→message table (`:360-377`).

**Bad — the same file family, opposite standard.** Two feature screens have **no ViewModel at all**: `ChatbotScreen` (212 lines) and `UserPreferencesIntroScreen` (324 lines — see M-18). In both, service instantiation, state, and error handling live directly in the `State` class:

```dart
// chatbot_screen.dart:20-27
final ChatbotService _chatbotService = ChatbotService();
final Auth _auth = Auth();
final List<ChatMessage> _messages = [];
bool _isLoading = false;
bool _isConnected = true;     // assigned at :61, never read — analyzer-confirmed
```

and the error path discards everything:

```dart
// chatbot_screen.dart:123-134
} catch (e) {                 // `e` is never used
  setState(() {
    _messages.add(ChatMessage(
      content: 'Sorry, I couldn\'t connect to the server. Please check your internet…',
      isUser: false));
```

A 500 from the backend, an expired token, and a genuine offline device all produce "check your internet connection". The user is told to fix something that is not broken, and you learn nothing.

**Refactor to match the house style:**

```dart
class ChatbotViewModel extends ChangeNotifier {
  ChatbotViewModel({ChatbotService? service, Auth? auth})
      : _service = service ?? ChatbotService(),
        _auth = auth ?? Auth();

  final List<ChatMessage> _messages = [];
  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> send(String text) async { /* map ApiException → message, like _mapError */ }
}
```

**Other concrete quality notes:**

- **Mutable internal collections are exposed directly.** `favourite_viewmodel.dart:38-39` returns `_favouriteRestaurants` and `_favouriteMenus` — the live internal lists. A widget can mutate view-model state without notification. Return `List.unmodifiable(...)`.
- **Stringly-typed models.** `_favouriteMenus` is `List<Map<String, dynamic>>` (`favourite_viewmodel.dart:17`), with keys spelled by hand at `:128-143`, `:285-302` and read by widgets. `RecommendationService` returns `List<Map<String, dynamic>>` throughout. A typo in a key is a runtime null, not a compile error. Introduce `FavouriteMenu` and `RecommendedRestaurant`.
- **Async work in constructors.** `FavouriteViewModel` (`:35`), `ProfileViewModel` (`:34`), `CategoryRowViewModel` (`:21`), `SpecialOffersViewModel` (`:11`), `RestaurantSectionViewModel` (`:31`) all launch I/O from the constructor. It works, but it means a test cannot construct the object without triggering network calls, and callers cannot control or await initialisation. Prefer an explicit `init()` invoked from `initState`.
- **A race in `loadFavourites`.** `favourite_viewmodel.dart:55` takes a `_loadRevision` guard and correctly bails at `:155` when stale — but the `finally` block at `:175-178` still sets `_isLoading = false` and notifies. A superseded stale load therefore clears the loading flag belonging to the newer in-flight one. Move the `finally` body inside the revision check.
- **`const` usage is good** — 587 occurrences. Not a problem area.

---

## Standardisation Rules

The proposed **KLEAN Engineering Standard**. Most of these codify what the better files already do; the point is to make it uniform and enforced.

### 1. Folder structure

```
lib/
├── main.dart                  # bootstrap only: init, error handlers, runApp(KleanApp())
├── app.dart                   # KleanApp widget: providers + MaterialApp.router
├── core/
│   ├── config/                # env access, endpoints, flavour
│   ├── errors/                # AppException hierarchy
│   ├── logging/               # AppLog facade → Crashlytics in release
│   └── network/               # ApiClient, interceptors
├── data/
│   ├── models/                # pure data + fromFirestore/toFirestore
│   ├── repositories/          # ONE public entry point per domain
│   └── sources/               # Firebase / HTTP specifics (package-private)
├── router/
├── ui/
│   ├── theme/                 # tokens as ThemeExtension
│   ├── widgets/               # shared design-system components
│   └── screens/<feature>/
│       ├── <feature>_screen.dart
│       ├── viewmodels/        # ALWAYS plural
│       └── widgets/
└── l10n/                      # ARB files
```

Move `lib/models/` → `lib/data/models/` and `lib/services/` → `lib/data/sources/`. Fix `splashScreen/` → `splash_screen/` and `favourite/viewmodel/` → `favourite/viewmodels/`.

### 2. Naming

| Kind | Rule | Example |
|---|---|---|
| File / directory | `snake_case.dart`, always | `restaurant_repository.dart` |
| Class | `PascalCase` | `RestaurantRepository` |
| Screen | `<Feature>Screen` | `ProfileScreen` (rename `Login` → `LoginScreen`, `Signup` → `SignupScreen`) |
| ViewModel | `<Feature>ViewModel`, **globally unique** | `HomeSpecialOffersViewModel` vs `SpecialOffersScreenViewModel` |
| Repository | `<Domain>Repository` — the only public data entry point | `RestaurantRepository` |
| Source | `<Domain><Backend>Source`, package-private | `RestaurantFirestoreSource` |
| Shared widget | `Klean` prefix | `KleanNavBar`, `KleanSearchBar` |
| Screen-local widget | no prefix, in that screen's `widgets/` | `ReviewTile` |
| Private member | leading `_`; **never on locals** | |
| Boolean | `is` / `has` / `should` | `isLoading`, `hasError` |

### 3. State management

- **Provider + ChangeNotifier.** Do not introduce a second solution.
- **One ViewModel per screen or per independently-loading section.** No exceptions — including chat (M-3 / Code Quality).
- **Every ViewModel exposes exactly:** `bool isLoading`, `String? errorMessage`, immutable data getters, and `Future<void>`/`Future<Result>` actions.
- **Never expose a mutable collection.** `List.unmodifiable(...)`.
- **No I/O in constructors.** Provide `Future<void> init()`; call it from `initState`.
- **Scope deliberately:** app-level in `main.dart` only for genuinely global state (`FavouriteViewModel` qualifies); everything else scoped to its screen via `ChangeNotifierProvider(create:)`.
- **`context.read` in callbacks, `context.watch`/`Consumer` in `build`.** Never `watch` inside a callback.
- **Always `dispose`** controllers and subscriptions. Currently 12 `dispose` overrides across 22 `StatefulWidget`s — audit the other 10.

### 4. API calls

- All network traffic goes through `core/network/ApiClient`. **No direct `http.get`/`post` in a service.**
- **Every** request has a timeout. Default 20s; state the exception explicitly when you deviate.
- Auth token attached centrally, never per-call.
- HTTP status → typed `ApiException`; never let a raw `http.Response` past the client.
- **Never send caller-supplied identity.** Delete `body['userId']` at `chatbot.dart:128`; the backend must read the uid from the verified bearer token. The code comment there already says so — act on it.

### 5. Models

- **One canonical key per field.** No `??` fallback chains. Migrate the data instead.
- `factory X.fromFirestore(DocumentSnapshot doc)` — takes the snapshot so `doc.id` is unambiguous.
- `Map<String, dynamic> toFirestore()` — must round-trip with `fromFirestore`.
- Immutable: all `final`, `const` constructor where possible.
- Domain identity: `id` (document ID) and `ownerUid` (auth UID) are **separate fields**. Never one field meaning both.
- No presentation types (`Color`, `IconData`, `TextStyle`) in models.
- No credentials in models (M-10).

### 6. Error handling

```dart
// Repository / service: catch narrowly, log, translate to a domain exception.
try {
  return await _source.fetch();
} on FirebaseException catch (e, s) {
  AppLog.e('restaurant fetch failed', e, s);
  throw DataException.fromFirebase(e);
}

// ViewModel: catch domain exception, set errorMessage, never rethrow to UI.
// Widget: render errorMessage. Never try/catch in a widget.
```

- **`catch (_)` with an empty body is banned.** If ignoring is genuinely correct, write `catch (e) { AppLog.d('ignored: $e'); }` with a comment explaining why.
- Never drive control flow off an error *message* — use a type or a code (M-11).

### 7. Navigation

- All paths as constants in `AppRouter`. Already done — keep it.
- **Typed parameters.** Prefer path/query parameters over `extra` so deep links work: `/restaurant-details/:id` (already correct at `router.dart:151`) is the model; `/food` and `/menu` passing 7-key `extra` maps are not.
- **Every `extra` cast is null-safe with a fallback.** No bare `as T` (C-4).
- Auth enforced by one central `redirect`, never per-screen (C-5).
- `errorBuilder` always present.
- Tabs via `StatefulShellRoute.indexedStack` (H-4).
- `go` for tab/root switches, `push` for drill-down, `pop` to return. Never `pushReplacement` for auth transitions — let `redirect` handle it.

### 8. UI components

- **Anything used in 2+ screens becomes a `Klean*` widget in `ui/widgets/`.**
- No hardcoded colours, text styles, or spacing — tokens only.
- Every data-backed section handles four states via `AsyncStateView`: loading, error+retry, empty, content (M-7).
- Every `Image.network` supplies both `errorBuilder` **and** `loadingBuilder`, plus `semanticLabel`.
- Every interactive element: ≥48×48dp target and a semantic label.
- Prefer `StatelessWidget`; use `StatefulWidget` only for controllers, animations, or lifecycle.

### 9. Theme / design system

- All tokens `static const`.
- Expose via `ThemeExtension`, access via `Theme.of(context)`.
- Define `theme` and `darkTheme`; honour `ThemeMode.system`.
- Semantic names, not literal ones: `KleanColors.danger`, not `KleanColors.red`.
- Text colours must meet WCAG AA 4.5:1. `#FFC107` on white is 1.7:1 — surface only, never text.

### 10. Logging

```dart
AppLog.d(...)  // debug — stripped in release
AppLog.i(...)  // notable lifecycle events
AppLog.w(...)  // recovered failure — forwarded to Crashlytics as non-fatal
AppLog.e(...)  // unrecovered — forwarded as fatal
```

`print` is banned outside `AppLog` (enforce via `avoid_print: error`). Never log tokens, passwords, or PII — `chatbot.dart:136-139` already gets this right and documents why.

### 11. Git workflow

Suitable for a small team; the current history shows why it is needed.

**Branching** — trunk-based with short-lived branches:
```
main                    # always releasable, protected
├── feat/<ticket>-<slug>
├── fix/<ticket>-<slug>
└── chore/<slug>
```

**Commits** — Conventional Commits. Compare current history:
```
✗ "final code"          ✗ "fix chatbot"  (×2, consecutive)
✗ "resolve conflict"    (×3)             ✗ "profile page done"

✓ feat(reviews): compute rating aggregates in a Cloud Function
✓ fix(router): guard extra casts on map and verification routes
✓ chore: apply dart format across lib/
```

`resolve conflict` appearing three times as its own commit, plus four `Merge branch 'main'` commits in the last 30, indicates people are pulling with merge on a shared branch. **Use `git pull --rebase`** (set `git config --global pull.rebase true`) to keep history linear.

**PR rules:** no direct pushes to `main`; ≥1 approval; CI green; squash-merge so each PR is one commit on `main`.

**`.gitignore` fixes:**
- Line 44 `*.lock` — **remove it.** `pubspec.lock` *should* be committed for an application (it is currently tracked, so the rule is inert but misleading, and it will bite whoever first tries to re-add it).
- Line 50 `./functions/service_key.json` — the `./` prefix does not work in gitignore. Change to `functions/service_key.json` or `**/service_key.json`.
- Add `key.properties`, `*.jks`, `*.keystore`, `.env.*` (with `!.env.example`).

Verified: no `.DS_Store` or `.idea/` files are tracked. One build artifact was (`android/build/reports/problems/problems-report.html`) -- `/build/` in `.gitignore` is root-anchored and never covered `android/build/`. Both are now ignored explicitly.

**But the converse problem is present:** source that *should* be tracked is not — see **M-19**.

### 12. Static analysis

Replace `analysis_options.yaml` (currently the untouched `flutter create` default) with:

```yaml
include: package:flutter_lints/flutter.yaml

analyzer:
  language:
    strict-casts: true
    strict-raw-types: true
  errors:
    invalid_annotation_target: ignore
    use_build_context_synchronously: error   # M-5 — currently 4 hits
    avoid_print: error                       # currently 4 hits
    unused_import: error
    unused_element: error
  exclude:
    - "**/*.g.dart"
    - "**/firebase_options.dart"

linter:
  rules:
    always_declare_return_types: true
    avoid_dynamic_calls: true
    prefer_const_constructors: true
    prefer_const_declarations: true
    prefer_final_locals: true
    require_trailing_commas: true
    unawaited_futures: true
    use_super_parameters: true
```

Fix the existing 68 issues first, then turn the gate on so the count can only go to zero.

### 13. Testing

See §9 below.

---

## Testing Strategy

Pragmatic for a codebase this size. **Target: 60% coverage of `lib/data/` and `lib/ui/**/viewmodels/`. Do not chase widget coverage.**

```yaml
dev_dependencies:
  mocktail: ^1.0.4          # no codegen, unlike mockito
  fake_cloud_firestore: ^3.1.0
  firebase_auth_mocks: ^0.14.1
  http: ^1.3.0              # includes MockClient
```

```
test/
├── data/
│   ├── models/            # fromFirestore/toFirestore round-trips
│   └── repositories/      # against fake_cloud_firestore
├── viewmodels/            # the highest-value tier
└── helpers/
integration_test/
└── critical_flows_test.dart
```

**Phase 1 — ViewModels (highest value, lowest cost).** They already accept injectable collaborators, so no production change is needed:

```dart
void main() {
  late MockAuthRepository repo;
  late LoginViewModel vm;

  setUp(() {
    repo = MockAuthRepository();
    vm = LoginViewModel(authRepository: repo);
  });

  test('maps invalid-credential to a friendly message', () async {
    when(() => repo.loginWithEmail(any(), any()))
        .thenThrow(FirebaseAuthException(code: 'invalid-credential'));

    final ok = await vm.loginWithEmail('a@b.com', 'wrong');

    expect(ok, isFalse);
    expect(vm.errorMessage, 'Invalid email or password.');
    expect(vm.isLoading, isFalse);            // finally released
  });

  test('rejects re-entrant calls while a login is in flight', () async {
    when(() => repo.loginWithEmail(any(), any()))
        .thenAnswer((_) => Future.delayed(const Duration(milliseconds: 50)));
    final first = vm.loginWithEmail('a@b.com', 'pw');
    expect(await vm.loginWithEmail('a@b.com', 'pw'), isFalse);  // guard at :49
    await first;
  });
}
```

**Phase 2 — Repositories against `fake_cloud_firestore`.** This tier is where C-1 lives. A test asserting `avgRating` updates after `addReview` would have failed on day one.

**Phase 3 — Model round-trips.** `expect(Restaurant.fromFirestore(doc).toFirestore(), equals(originalData))`. This is how you retire the schema-key `??` fallbacks safely: pin current behaviour with tests, normalise the data, delete a fallback, confirm green.

**Phase 4 — Widget tests, narrow scope.** Only for the shared design-system components (`AppButton` disabled state, `AsyncStateView` four states, `KleanNavBar` selection). Not for screens.

**Phase 5 — Integration, three flows only.** Sign-up → verify → home. Search → restaurant → menu. Add review → rating updates.

**CI gate:**
```yaml
- run: flutter analyze --fatal-infos
- run: dart format --output=none --set-exit-if-changed lib test
- run: flutter test --coverage
```

---

## Production Readiness Checklist

| Area | Status | Gap |
|---|---|---|
| Crash reporting | ❌ | No Crashlytics; no `FlutterError.onError`; no `PlatformDispatcher.onError` (H-8) |
| Analytics | ❌ | Not integrated |
| Release signing | ❌ | Debug key (C-2) |
| App identifier | ❌ | `com.example.*` on both platforms (C-3) |
| Code shrinking | ❌ | No `isMinifyEnabled` / ProGuard |
| Build flavours | ❌ | No dev/staging/prod separation; one Firebase project for everything |
| Versioning | ⚠️ | `1.0.0+1` never incremented; no release process |
| Environment config | ⚠️ | `.env` works but ships in-bundle (M-8) and has no `.env.example` (M-9) |
| Offline behaviour | ⚠️ | Firestore caches by default, but HTTP paths have no timeout (H-7) and errors are silent (H-5) |
| Backend in VCS | ❌ | `firebase.json:36` declares `"source": "functions"` — **that directory does not exist in this repo.** The Cloud Functions serving `/chat` and `/recommendations` are not version-controlled here |
| App Check | ❌ | Not enabled — API keys usable from outside the app |
| Firestore indexes | ⚠️ | No `firestore.indexes.json`; the `orderBy('rating')` queries rely on auto-indexes that may not survive schema changes |
| Security rules | ✅ | Well-structured, ownership-scoped, deny-by-default |
| Rules tests | ❌ | No `@firebase/rules-unit-testing` suite |

**The backend gap is the most alarming item on this list.** Two of your three data sources (chat, recommendations) run code that is not in this repository. If that code lives only on someone's laptop or only in deployed form, you cannot review it, roll it back, or reproduce a bug. Get `functions/` under version control before anything else on this table.

---

## Phase 1 Status — COMPLETE (branch `chore/phase-1-critical`)

| # | Item | Status | Commit |
|---|---|---|---|
| 0 | **M-19** Commit working tree; clean clone builds | ✅ Done | `3203460`…`b2f4e01` (7 commits) |
| 1 | `functions/` into version control | ➖ N/A | Backend confirmed to live in a **separate repo**. See item 2. |
| 2 | **C-1** Rating aggregates off the client | ⚠️ Client half done | `9c6ea9c` — **trigger not yet deployed** |
| 3 | **C-4** Null-safe `extra` casts | ✅ Done | `b7de703` |
| 4 | **C-2** Release signing + R8 | ✅ Done | `a307c48` — needs a keystore |
| 5 | **C-3** Real application IDs | ⏸ Deferred | Tracked below |
| 6 | **H-6** `createdAt` / `phone` | ✅ Done | `dc99b95` |
| 7 | **H-8** Crashlytics + `KleanApp` | ✅ Done | `2235266` — needs console enablement |
| 8 | **M-12** `dart format` | ✅ Done | isolated commit, 73 files |
| + | **C-6** first executable tests | ➕ Partial | `caa4f2a` — 5 tests, added because C-4 needed them |

**Verified:** `flutter analyze` 68 → 65 issues; `dart format --set-exit-if-changed` clean;
`flutter test` 5 passing (was 0); `flutter build apk --release` succeeds with R8 and
Crashlytics; a fresh `git clone` builds once `.env` is copied from `.env.example`.

**Testing note (C-6).** Phase 1 was not meant to add tests, but the C-4 fix put a
route-level `redirect` on the sign-up funnel whose correctness depends on go_router
populating `state.extra` during match evaluation — something no build or analyzer
check can confirm. `test/router/email_verification_redirect_test.dart` covers the
guard and pins that library contract. `test/widget_test.dart` was deleted: fully
commented out, referencing a `MyApp` that no longer exists, and with no `main()` it
failed the entire `flutter test` run as soon as a real test existed.

### Handoff — four things Phase 1 could not finish from inside the repo

1. **Deploy the rating trigger.** `docs/patches/on-review-write.js` → apply in the
   backend repo, `firebase deploy --only functions:onReviewWrite,functions:onMenuReviewWrite`,
   then run `backfillAggregates()` once. **Until this is live, ratings stay stale** —
   the client no longer writes them and nothing else does.
   Then delete `FavouriteViewModel._refreshRestaurantStats` (marked `TODO(C-1)`),
   which also closes M-4.
2. **Create the upload keystore.** `keytool` invocation is in
   `android/key.properties.example`. Until `android/key.properties` exists, release
   builds still fall back to the debug key — now with a loud Gradle warning rather
   than silently. Back the keystore up: losing it means never updating the app on Play.
3. **Enable Crashlytics** in the Firebase console for the Android app, then force a
   test crash to confirm ingestion. The client code is wired; the project side is not.
4. **Run the phone backfill** once: `node scripts/migrate_phone_field.js --dry-run`,
   inspect, then without the flag.

### C-3 — deferred, still Critical

Both application IDs remain `com.example.*`
(`android/app/build.gradle.kts:23,38`; `ios/Runner.xcodeproj/project.pbxproj:371,550`).
Neither store accepts that prefix, so **this still blocks release**. Deferred
deliberately: the identifier is baked into the Firebase app registrations, the
Google Sign-In OAuth client, the Facebook app config and the Maps key restriction,
so the code change is the small half and the console work cannot be done piecemeal.
Do it before there are users, not after.

---

## Phase 2 Status — COMPLETE (branch `chore/phase-1-critical`)

| # | Item | Status | Notes |
|---|---|---|---|
| ✅ 9 | **C-5** Central redirect + refreshListenable + errorBuilder | ✅ Done | tri-state `AuthStatus`, pure `routeGuard`, 8 tests |
| ✅ 10 | **H-4** `StatefulShellRoute.indexedStack`, nav bar once | ✅ Done | tab state now survives switching |
| ✅ 11 | **H-7** Shared API client | ✅ Done | built on **Dio**, not `http` — see note |
| ✅ 12 | Collapse auth service/repository duplication | ✅ Done | `services/auth.dart` has exactly one importer |
| ✅ 13 | **H-5** Replace silent `catch (_)` | ✅ Done | 57 → **0** |
| ✅ 14 | **M-2** Dead code | ✅ Done | ~60 lines; streams deleted, not adopted |
| ✅ 15 | **M-3** Duplicate ViewModel name | ✅ Done | + `SpecialOfferItem` → `lib/models/` |
| ✅ 16 | **H-2** Make `getRecommendations` honest | ✅ Done | bypass left in place deliberately |
| ✅ 16b | **M-18** Extract the two missing ViewModels | ✅ Done | no screen touches Firebase but splash |
| — | **M-11** String-matched navigation | ✅ Done | fell out of C-5 |
| — | **L-9** Underscore-prefixed locals | ✅ Done | |

**Verified:** `flutter analyze` 66 → 56; `dart format` clean; `flutter test` 8 passing
(was 5); `flutter build apk --release` succeeds.

### Deviations from the plan, and why

- **H-7 is Dio, not `package:http`.** The roadmap assumed an `http`-based client.
  A `FirebaseAuthInterceptor` and a `dio` dependency arrived in the working tree
  before this phase started, so the client was built around them instead and
  `package:http` was removed. The interceptor's 401-refresh-and-retry is now
  app-wide rather than unused.
- **`signInWithEmailAndPassword` no longer signs unverified users out.** It had to
  change for C-5 to be coherent, and it fixes a standing bug: after that sign-out
  there was no `currentUser`, so `resendEmailVerification` and
  `refreshAndCheckEmailVerified` — the verification screen's only two actions —
  could not work when reached from login.
- **`_refreshRestaurantStats` is still present** (`TODO(C-1)`). The rating trigger
  is not deployed yet, so removing it would swap a correct rating for a stale one.

---

### New findings raised during Phase 2

#### M-20 — Unverified accounts hold valid ID tokens and can write reviews

**Severity** Medium–High | **Location** `firestore.rules:43,56` | **Effort** S

Now that unverified users stay signed in (see above), they hold a valid Firebase ID
token. `firestore.rules` gates review creation on `request.auth != null` alone, so an
unverified account can create reviews through the API even though `routeGuard` confines
the UI to the verification screen. **The UI is not the security boundary.**

```
// firestore.rules — add to each review `create`
allow create: if request.auth != null
  && request.auth.token.email_verified == true;
```

Deliberately not fixed in Phase 2: it is a rules change with its own deploy path, and
it should land together with the C-1 trigger.

#### M-21 — Two screens still construct repositories directly

**Severity** Low–Medium | **Location** `menu_list_screen.dart:29`, `food_screen.dart:40` | **Effort** S

`final RestaurantRepository _repository = RestaurantRepository();` inside `State`. Same
class as M-18 but outside that finding's scope, so left for a follow-up rather than
silently widening the phase.

---

## Phase 3 Status — COMPLETE IN REPO (branch `chore/phase-1-critical`)

Seven of nine items are done. **18 and 25 are finished as far as the
repository goes** — each has one step left that needs a person with
credentials this codebase does not contain: running the schema migration,
and enabling branch protection. Neither is code.

| # | Item | Status | Notes |
|---|---|---|---|
| ✅ 17 | Strict `analysis_options.yaml`; analyzer to zero | ✅ Done | 56 → **0** |
| 🟡 18 | **H-1** Canonical schema; split `uid` into `id`/`ownerUid` | 🟡 Partly | split done; migration written, not run |
| ✅ 19 | Typed models for favourites and recommendations | ✅ Done | `FavouriteMenu`, `NearbyRestaurant`, `Restaurant.fromRow` |
| ✅ 20 | **M-11** Typed `LoginResult` | ✅ Done in Phase 2 | fell out of C-5 |
| ✅ 21 | **M-10** Remove `password` from `User` | ✅ Done | |
| ✅ 22 | **M-15/M-16** Tokens; `AppButton` disabled/loading | ✅ Done | see deviation below |
| ✅ 23 | **M-7** `AsyncStateView` across data-backed sections | ✅ Done | 9 wrappers + 4 primitive sites, 13 files |
| ✅ 24 | Folder/file renames (L-1, L-2, L-3) | ✅ Done | + `assets/SplashScreen/` |
| 🟡 25 | Git workflow, `.gitignore`, branch protection | 🟡 Partly | protection needs repo admin |

**Verified:** `flutter analyze` **0 issues**; `dart format` clean; `flutter test`
**77 passing** (was 8, and 0 when the audit was written — C-6); `node --test
scripts/migrate_restaurant_schema.test.js` **10 passing**; `flutter build apk --release` succeeds; raw `Colors.*`
89 → **6**, all `Colors.transparent`; hardcoded colour literals outside
`theme.dart` 22 → **0**; hand-rolled loading/error/empty branches → **0**
outside `async_state_view.dart`; the renamed splash asset is confirmed in the
release APK; `Map<String, dynamic>` in `recommendation.dart` 19 → **10**, all
of them Firestore document types rather than domain data; `Restaurant.uid`
→ **0** references, replaced by `id` and `ownerUid` across 30 call sites.

### Deviations from the plan, and why

- **Item 22 does not move the tokens to a `ThemeExtension`.** The roadmap row
  conflates two findings. M-15's own fix is "make every token `static const`,
  add the semantic colours that are inlined, then enable lints"; the
  `ThemeExtension` move belongs to **M-14**, whose fix says in as many words
  *"Sequence it after M-15"*, and which Phase 6 #43 already depends on
  (`M-14 Dark mode (needs #22)`). Doing it now would also undo `35ef5d3`:
  `Theme.of(context).extension<…>()` is not a constant, so every one of the 29
  constructors that commit promoted to `const` would regress. Item 22 therefore
  centralises *which* colours exist; #43 changes *how they are read*.

- **`danger` is `0xFFD32F2F`, not Material's `0xFFF44336`.** Every site that
  needed it renders error text, and §9 requires 4.5:1 on white. Material red is
  3.7:1; this is 5.0:1.

- **`Colors.transparent` is allowlisted, not replaced.** Six sites. It encodes
  "no paint here", not a palette decision, and naming it would be worse.

- **Enforcement is a test, not a lint.** No lint bans `Colors.*`, and CI is
  item 38 in Phase 5, so `test/ui/theme/color_tokens_test.dart` is the earliest
  place the §9 rule can actually run.

The colour migration landed as two commits on purpose: `b87ea33` is 60 sites
where the token and the raw value are the same ARGB, and `80e7018` is the 31
where the rendered colour moves, each shift listed in the commit body. Nothing
in the suite covers those 15 files, so the second commit is verified by reading.


Item 23 notes, since M-7's table lists more than its fix does:

- **M-7's fix names only `AsyncStateView`, so that is what item 23 delivered.**
  The finding's table also flags `loadingBuilder` (0 sites) and pull-to-refresh
  (1 site). `loadingBuilder` is roadmap **item 30, Phase 4**, alongside
  `cached_network_image`; pull-to-refresh is in neither M-7's fix nor item 23,
  and the Retry button now covers "cannot retry without leaving the screen",
  which was the stated harm. Both rows are deliberately untouched.

- **The wrapper is generic over `List<T>`, as M-7 sketches, so `builder` only
  ever sees a non-empty list.** Three callers render a whole `Scaffold` per
  state (`restaurant_details`) or already own their empty state
  (`review_screen`, `food_screen`), so `KleanLoader` / `KleanErrorView` /
  `KleanEmptyView` are public and used directly there.

- **The two-line cap is opt-in via `compact`, not the default.** The home feed's
  sections are fixed 96px and 200px boxes, so their messages cap at two lines;
  everywhere else the view owns most of a screen and truncating would hide the
  only diagnostic the user gets. Two tests: an over-long message at 96px with
  `compact` (removing the cap fails it with "overflowed by 4.0 pixels"), and the
  full-size view asserting `maxLines` stays null.

- **Appearance changes, none of them covered by a test — verified by reading,
  as with `80e7018`:**
  - home sections, `menu_list` and `special_offers`: error text
    `textSecondary` → `danger`
  - home sections, `special_offers`, `food`: gained a Retry button where the
    error was previously a dead end
  - `restaurant_list`, `review`, `restaurant_details`: `ElevatedButton('Retry')`
    → a 40px `TextButton`
  - `review`'s empty state and `food`'s review error: left-aligned → centred

- **M-7 says this "drops in with no state-layer changes". Two were needed.**
  `RestaurantSectionViewModel._init` became public `load()` — it was the one
  section VM with no public refetch, and it does nothing but fetch. And
  `FavouriteViewModel` gained an `errorMessage`: it had none, so
  `favourite_screen` showed "You don't have any favourite menus yet!" both
  while loading and after a failure that `loadFavourites` caught and logged.
  That screen was the purest instance of the M-7/H-5 compound in the app.


Item 24 renamed four paths. **Findings written 2026-08-26 still cite the old
ones** — they are a dated record and were left alone rather than rewritten, so
map them when chasing a location:

| Written as | Now |
|---|---|
| `data/repository/restuarant_repository.dart` | `…/restaurant_repository.dart` |
| `ui/screens/splashScreen/` | `ui/screens/splash_screen/` |
| `ui/screens/favourite/viewmodel/` | `…/favourite/viewmodels/` |
| `assets/SplashScreen/` | `assets/splash_screen/` |

Still out of scope, and not covered by any numbered finding: §1 also wants
`lib/models/` → `lib/data/models/`, `lib/services/` → `lib/data/sources/`, and
`data/repository/` → `data/repositories/` (singular, the same inconsistency as
L-3). Those are structure moves across most of `lib/`, not renames, and the
first two collide with item 19's typed-model work — they want their own commit
after it. §2 also calls for `Login` → `LoginScreen` and `Signup` →
`SignupScreen` (`login.dart:13`, `signup.dart:10`); a class rename, not a path
one, so it sat outside item 24's row.

`flutter_native_splash` was checked and is unaffected: its config points at
`assets/logo/logo.png`, not the renamed folder, so a regenerate still works.
The `android:windowSplashScreen*` entries in `values-v31/styles.xml` are
platform attribute names, not paths.


Item 25 landed the parts that live in the repository. `.gitignore` was already
correct — Phase 1 did it in `23d592e` and `accbe24`, and every §11 bullet
checks out: no `*.lock`, `**/service_key.json` without the broken `./` prefix,
`key.properties` / `*.jks` / `*.keystore`, and `.env.*` with `!.env.example`.
`git ls-files -ci --exclude-standard` is empty.

What is new is enforcement: `.githooks/commit-msg` plus `tool/setup-git.sh`,
which also sets `pull.rebase true`. **Two things it deliberately does not do:**

- **The hook binds only clones that ran the setup script.** Git does not read
  `.git/hooks` from the repository, so the hook is a fast local check and
  **item 38 (CI, Phase 5) is the actual lock.** The hook is POSIX `sh` so that
  workflow can run the same file.
- **Branch protection is documented, not applied.** It needs admin on
  `SophalChanrat/KLEAN-App`; `CONTRIBUTING.md` carries both the `gh api` call
  and the Settings path. Until someone runs it, "no direct pushes to `main`"
  and "≥1 approval" are conventions, not rules. Add the `build` status check
  only after item 38 exists, or `main` blocks on a check that never reports.

`CONTRIBUTING.md` is item 25's own deliverable and is not `README.md`, which is
still `flutter create` boilerplate — that is **L-7, item 46, Phase 6**.


Item 19 added `FavouriteMenu` and `NearbyRestaurant`, and moved the
recommendation-row normalisation to `Restaurant.fromRow`. **It is the first
Phase 3 item whose change is covered by tests rather than read** — 26 of them,
pure Dart, no Firebase. Four things worth knowing:

- **Three bugs surfaced, two fixed by construction, one locked.** `_getNearbyLocal`
  wrote its distance under `distance` while the consumer read `distanceKm`, so
  the local fallback's distance was silently discarded — `NearbyRestaurant` has
  one field. `getTopRatedRestaurants` had no caller and was deleted (M-2). And
  `Restaurant.fromMap` resolves the id with `??`, which only skips null, so a
  present-but-blank `id` shadows a real `restaurant_id` — **locked by a test,
  not fixed: H-1 / item 18 owns that chain.**

- **`Restaurant.fromRow` is much smaller than the code it replaces.** Both old
  normalisers re-implemented the eleven-key id chain `fromMap` already had. The
  only genuinely missing behaviour was unwrapping a nested `restaurant`, so
  that is all it does.

- **`FavouriteMenu.colorValue` is an `int`, not a `Color`** — it is what
  Firestore stores, and it keeps `dart:ui` out of `lib/models/`. Two behaviours
  were preserved on purpose: `key` keeps its name-based branch, because the two
  screens that favourite a dish supply `menuId` from different sources; and
  `price` still coalesces out of `discountedPrice`, because `menu_list_screen`
  never had a price to give.

- **`score` deliberately did not become a field.** It sorts inside
  `_getLocalRecommendations` and nothing outside reads it; exposing it would
  re-create the dead field `094abf0` removed.

`lib/models/` was renamed to `*_model.dart` in `cfbade5` before this item, at
the user's direction. Note that §1 asks for `lib/data/models/` with unsuffixed
names, so the structure move will rename these again.


Item 18 is **the only Phase 3 item that cannot be finished from inside the
repository**, and it is split accordingly.

**Done — the correctness half.** `Restaurant.uid` was documented as "Firestore
owner uid / doc reference" and was genuinely both: the repository injected
`'uid': doc.id` on read, destroying the stored owner UID that
`firestore.rules:13` compares against `request.auth.uid`, while all 30 call
sites used the field as a document ID. It is now `id` (non-null, the
document's own) and `ownerUid` (nullable, only ever set by the new
`Restaurant.fromFirestore`, the single Firestore read path). Per §5.

Three things fell out of that split:

- **`uid` is out of `idKeys`.** Nothing injects a document ID there any more,
  so the only `uid` in stored data is the owner's. Leaving it in the chain
  would make every `toMap`-then-`fromMap` set `id` to the owner's auth UID —
  H-1 rebuilt. Locked by a test.
- **The blank-id bug is fixed.** The chain was `??`, which only skips null, so
  a present-but-blank `id` shadowed a real `restaurant_id`. It is now a loop
  that skips blanks and trims. `15bdbe4` locked that bug with a test; this
  item owns it, so the test now asserts the fix.
- **`toMap()` was writing different keys than `fromMap` read** — `name` and
  `cuisineType` against `restaurantName` and `category`. That is the half of
  H-1 that made the pair non-round-trippable, and it survived because nothing
  in the app calls `toMap()` at all. Both now agree on one canonical set.

**Not done — the fallback deletion, and it is blocked on a person.**
`scripts/migrate_restaurant_schema.js` normalises documents onto that
canonical set, following `migrate_phone_field.js`: idempotent, `--dry-run`,
batched, never overwriting a value already set. **It has not been run** — that
needs admin credentials against `klean-ba62e`. The chains in
`restaurant_model.dart` stay until it has, marked `TODO(item 18)`.

A cloud review caught a destructive bug in it before it ran (`8012af5`): the
promotion guard checked the document's own data rather than what the pass had
already promoted, so the **last** alias won where `fromMap`'s `??` chain takes
the **first**. A document holding `{avg_rating: 4.5, rating: 3.0}` would have
had its displayed rating rewritten to 3.0, and the losing key is deleted, so
re-running could not recover it. The same applied to the displayed name and
cover image. The planning logic is now pure and covered by 10 Node tests —
`node --test scripts/migrate_restaurant_schema.test.js`, worth adding to item
38's CI.

Run `--dry-run` first and read the census it prints. Nobody involved in this
audit could see the live schema, so that output is the evidence for whether
the canonical choices are right. It now also lists every document where two keys for one
field disagree — the only case where the migration destroys data. And it
reports, without repairing, documents whose `uid` is missing or holds their
own document ID — the residue of the old
injection. `firestore.rules:13` gates writes on that field, so guessing an
owner would hand someone else's restaurant away.

**One consequence to watch.** `Restaurant.fromRow`, the HTTP path for
`ApiConfig.nearbyPath`, no longer accepts a bare `uid` as an id either. The
backend's contract is unverified; if it returns the document identifier there,
those rows get `id = ''` and the symptom is nearby cards that are not
tappable, with nothing in the logs. Recorded by a test rather than
accommodated — `uid` means owner, and `restaurant_uid` / `restaurantUid` are
still honoured. `_getNearbyLocal`, the fallback that runs when the endpoint
errors, goes through `fromFirestore` and is unaffected.

`ownerUid` is **recovered but unconsumed**: nothing outside the model reads it,
and `fromMap(toMap(x)).ownerUid` is null by design — only a snapshot can
populate it. That is deliberate until the census says what the field holds.

> **Correction.** H-1 says "142 `??` operators across `lib/models/` and
> `lib/data/` — the large majority of them schema-key fallbacks … 20 in
> `user_preference.dart`". The count conflates two kinds. Of the 149 there
> today, **84 are schema-key fallbacks** and 65 are value defaults (`?? ''`,
> `?? 0`). All 20 in `user_preference_model.dart` are value defaults — none is
> migration-gated. Only the 84 are item 18's business.

### New finding raised during Phase 3

#### M-22 — Two category→colour switches disagree with each other

**Severity** Low | **Location** `restaurant_list_screen.dart:44`, `menu_list_screen.dart:180` | **Effort** S

Both map a category string to a chip colour, and both now read from
`KleanCategoryColors`, but they are separate switches with different opinions:
`dessert` is `pink` in one and `pinkAccent` in the other, and `favourite_screen.dart`
plus `food_screen.dart` each carry a third copy of the fallback. Tokenising them
was in scope for item 22; unifying them is a behaviour change and was not.

---

## Refactoring Roadmap

Sequenced so each phase unblocks the next. Estimates assume one engineer.

### Phase 1 — Critical (Week 1)

| # | Task | Effort |
|---|---|---|
| 0 | **M-19** Commit or explicitly discard the 22 modified + 5 untracked source paths; verify a clean clone builds | S |
| 1 | Move `functions/` into version control | — |
| 2 | **C-1** Move rating aggregates to a Cloud Function; delete the client-side writes and the `_refreshRestaurantStats` recompute | S |
| 3 | **C-4** Null-safe `extra` casts at `router.dart:189,200` | S |
| 4 | **C-2** Real release signing config + `key.properties` + R8 | S |
| 5 | **C-3** Real application IDs; re-register Firebase apps, OAuth clients, Maps restriction | M |
| 6 | **H-6** Stop overwriting `createdAt`; remove unconditional `phone` delete; backfill script | S |
| 7 | **H-8** Crashlytics + global error handlers; extract `KleanApp` from `main()` | S |
| 8 | **M-12** `dart format lib test` as a single isolated commit | S |

### Phase 2 — Architecture (Weeks 2–3)

| # | Task | Effort |
|---|---|---|
| 9 | **C-5** Central `redirect` + `refreshListenable` + `errorBuilder` | M |
| 10 | **H-4** `StatefulShellRoute.indexedStack`; nav bar declared once | M |
| 11 | **H-7** `ApiClient` with timeout/auth/error mapping; migrate both services; remove duplicated `_normalizePath`/`_expandEnvTemplate` | M |
| 12 | Collapse the auth service/repository duplication; migrate the 4 direct `Auth` users | S |
| 13 | **H-5** Replace 57 `catch (_)` with typed catches + `AppLog` | M |
| 14 | **M-2** Delete dead code; decide streams-vs-`get()` | S |
| 15 | **M-3** Rename the duplicate ViewModel; move `SpecialOfferItem` out of the ViewModel | S |
| 16 | **H-2** Make `getRecommendations` honest; remove the fake randomiser | S |
| 16b | **M-18** Extract `UserPreferencesViewModel` and `ChatbotViewModel`; no screen touches Firebase directly | M |

### Phase 3 — Standardisation (Weeks 4–5)

| # | Task | Effort |
|---|---|---|
| 17 | Adopt the strict `analysis_options.yaml`; drive analyzer to zero | M |
| 18 | **H-1** Canonical Firestore schema + migration; delete the schema-key `??` fallbacks; split `uid` into `id`/`ownerUid` | L |
| 19 | Typed models for favourites and recommendations (retire `Map<String, dynamic>`) | M |
| 20 | **M-11** Typed `LoginResult`; remove string-matched navigation | S |
| 21 | **M-10** Remove `password` from `User` | S |
| 22 | **M-15/M-16** Tokens to `ThemeExtension`; replace 282 raw `Colors.*`; `AppButton` disabled/loading | M |
| 23 | **M-7** `AsyncStateView` across all data-backed sections | M |
| 24 | Folder/file renames (L-1, L-2, L-3) | S |
| 25 | Git workflow: branch protection, Conventional Commits, `pull.rebase`, `.gitignore` fixes | S |

### Phase 4 — Performance (Week 6)

| # | Task | Effort |
|---|---|---|
| 26 | **H-3** `collectionGroup` + `limit(3)` for promotions; kill the N+1 | M |
| 27 | **H-3** Shared `RestaurantCatalogService` with cache; one fetch instead of three scans | M |
| 28 | **M-4** Batch favourite hydration with `whereIn` | S |
| 29 | Pagination on `getRestaurants` / `searchRestaurantsByKeyword` | M |
| 30 | `cached_network_image` + `loadingBuilder`; persist chat history to `/chats/{uid}/messages` | S |
| 31 | Startup profiling: `flutter run --profile --trace-startup` | S |

### Phase 5 — Testing (Weeks 7–8)

| # | Task | Effort |
|---|---|---|
| 32 | Test harness + `mocktail` + fakes | S |
| 33 | ViewModel unit tests — target 80% of `viewmodels/` | L |
| 34 | Repository tests against `fake_cloud_firestore` (regression-locks C-1) | M |
| 35 | Model round-trip tests (enables safe fallback removal in #18) | M |
| 36 | Firestore rules tests with `@firebase/rules-unit-testing` | M |
| 37 | 3 integration flows | M |
| 38 | CI: analyze + format + test on every PR | S |

### Phase 6 — Production Hardening (Weeks 9–10)

| # | Task | Effort |
|---|---|---|
| 39 | Build flavours: dev / staging / prod + separate Firebase projects | L |
| 40 | Firebase Analytics + Performance Monitoring | M |
| 41 | Firebase App Check | M |
| 42 | **M-13** Localisation: English + Khmer | L |
| 43 | **M-14** Dark mode: move `KleanColors` to a `ThemeExtension`, then add `darkTheme` — #22 centralised *which* colours exist, not *how* they are read, and the move costs the `const` promotion from `35ef5d3` | L |
| 44 | **M-17** Accessibility pass: semantics, contrast, tap targets | M |
| 45 | `firestore.indexes.json` under version control | S |
| 46 | Release checklist + versioning policy + `README.md` (L-7) | S |

---

## Appendix — Verification Commands

```bash
flutter analyze --no-pub                                    # 68 issues
dart format --output=none --set-exit-if-changed lib test    # 74 of 127 files
flutter pub outdated --no-dev-dependencies                  # nothing upgradable in-constraint
grep -rn "catch (_)" lib --include="*.dart" | wc -l         # 57
grep -rn "cloud_functions\|FirebaseFunctions" lib | wc -l   # 0 — unused dependency
grep -rn "'chats'" lib --include="*.dart" | wc -l           # 0 — rules define it, app never writes
git ls-files | grep -iE "\.env|service_key|\.jks|keystore"  # no secrets tracked
```
