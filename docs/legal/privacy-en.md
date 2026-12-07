# CoFit Privacy Policy

Effective date: 2026-12-07

> This is an English translation of the [Chinese original](privacy.md). If the two differ, the Chinese version prevails.

CoFit ("the app") is developed and operated by PasserBo, an individual developer. This policy explains what information the app collects, how it is used, and how you can control it. By using the app you agree to this policy.

## 1. Information we collect

### 1.1 Information you provide

| Information | Purpose | Where it is stored |
|---|---|---|
| Sign-in identity (Apple ID / Google account / email and password) | Create and identify your account | Firebase Authentication |
| Nickname | Show you to other members in a room | Cloud Firestore `users/{uid}` |
| Rooms you create (name, description, visibility) and room memberships | Shared rooms | Cloud Firestore `rooms`, `users/{uid}/memberships` |
| Exercise cards and decks you create | Your own workout content | Cloud Firestore `users/{uid}/cards`, `users/{uid}/decks` |
| Workout records (exercise name, duration, start / finish time, room) | Workout history and stats | Cloud Firestore `users/{uid}/sessions` |
| Reports (the reported room or member, and the reason) | Handling content that breaks the rules | Cloud Firestore `reports` (readable by the developer only) |
| Block list (the account identifiers you blocked, when, and in which room) | Hide those people from you and stop notifications between you; lets the developer spot accounts blocked by many people | Cloud Firestore `users/{uid}/blocks` (readable only by you and the developer; the blocked person cannot read it) |
| Notification settings (whether to be notified when a friend starts a workout, muted rooms) | Decide whether to send you notifications | Cloud Firestore `users/{uid}/settings` |

### 1.2 Information generated automatically

- **Live presence**: when you are in a room, your user ID, nickname and current workout status are broadcast to members of the same room through the Ably realtime service. This exists only while you are online, is cleared when you go offline, and is not stored.
- **Local cache**: a snapshot of a workout in progress is kept on your device so the timer can recover if the app quits unexpectedly; it is deleted when the workout finishes.
- **Push notifications**: after you allow notifications, the app stores this device's push token, its app language (so notifications are sent in your language), and the difference between its local time and UTC (so that you are not notified during your local night) in Cloud Firestore `users/{uid}/devices`. When you start a card, the app leaves a "workout started" record (room and start time); the server uses it to notify friends in the same room and then deletes it immediately. The notification content (room name, your nickname) is delivered to their devices through Firebase Cloud Messaging and the Apple Push Notification service. You can turn this off in "Me → Notifications" or in iOS Settings; after you sign out, this device no longer receives notifications.
- **Usage statistics**: the app uses Google Analytics for Firebase to understand how features are used (for example whether notifications were turned on, whether a push was opened, how many cards were started and finished) in order to improve the product. Statistics **do not include** your account ID, nickname, email or workout content, are not linked to your account, do not collect advertising identifiers, and are not used for advertising or cross-app tracking. Firebase generates a random app instance ID for each installation.
- **Crash reports**: when the app crashes or hits an error, it uses Firebase Crashlytics to collect a crash report: the program stack trace and app state at the time of the error, device model, OS version, app version, and the usage-statistics events from just before the error (the same events described above). Crash reports are used only to find and fix problems. They **do not include** your account ID, nickname, email or workout content, are not linked to your account, and are not used for advertising or cross-app tracking.
- **Technical data**: Firebase and Ably process technical information such as your device's network address while providing their services; see their privacy policies.

The app **does not collect** precise location, contacts, photos, health data (HealthKit) or advertising identifiers, and does not include any advertising SDK.

## 2. How we use information

We use the information above only to:

1. Provide sign-in and live sync inside rooms;
2. Show your workout history and stats;
3. Notify you when a friend in the same room starts a workout (you can turn this off);
4. Understand feature usage to improve the product (not linked to your account);
5. Handle reports and keep the community safe;
6. Troubleshoot problems and keep the service secure.

We do not sell your information or use it for advertising.

## 3. Who can see your information

- **Members of the same room** can see your nickname, online status and current exercise.
- **Anyone with a room's invite link** can see the room name and description.
- **Any signed-in user** can technically read the nickname in `users/{uid}` (so it can be shown in rooms), but not your email, workout records, decks or cards.
- The room owner can remove members from the room; once removed, your presence in that room is cleared.

## 4. Third-party services

The app relies on the following services, each of which handles data under its own privacy policy:

- Google Firebase (Authentication, Cloud Firestore, Remote Config, Cloud Functions, Cloud Messaging, Google Analytics for Firebase, Crashlytics): https://firebase.google.com/support/privacy
- Apple Push Notification service (APNs): https://www.apple.com/legal/privacy/
- Ably Realtime: https://ably.com/privacy
- Sign in with Apple: https://www.apple.com/legal/privacy/
- Google Sign-In (if enabled): https://policies.google.com/privacy

## 5. Retention and deletion

- The data above is kept for as long as your account exists.
- You can **permanently delete** your account at any time in "Me → Delete account". The app first erases all your data in Firestore (profile, room memberships, decks, cards, workout records and memos, push devices and notification settings, block list), disbands the rooms you created, and then deletes your sign-in account. For accounts that signed in with Apple, the Apple authorization is revoked as well.
- Deletion cannot be undone. Reports are cleared by the developer periodically after they have been handled.
- If someone blocked you, their block list keeps your account identifier (no nickname or other information); after you delete your account, that identifier no longer refers to any account.

## 6. Children

The app is not intended for children under 13. If you find that a child has provided personal information without a guardian's consent, please contact us to have it deleted.

## 7. Security

Data is transmitted with TLS encryption; access to Firestore is restricted by security rules so that each user can only write their own data. Please keep your sign-in credentials safe.

## 8. Changes to this policy

If this policy changes materially, we will announce it in the app or on this page and update the effective date.

## 9. Contact

For any privacy question or deletion request, please open an issue on GitHub: https://github.com/PasserBo/co-fit/issues
