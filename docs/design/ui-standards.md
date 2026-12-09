# UI standards and navigation

One role-based Flutter app. Henok maintains shared visual components and routing; feature owners contribute their own screen designs. Use the shared Figma design if available; the tokens below are proposed defaults until the team approves the design. This document does not claim that Figma deliverables are complete.

## 1. Shared UI design

Material 3 with a single `ThemeData` and `ColorScheme`; suggested seed green `#237346`, light neutral surfaces, semantic error colors from the theme. Use theme text styles, not per-screen hardcoded font systems. Spacing scale: 4, 8, 12, 16, 24, 32 logical pixels; typical screen padding 16, card radius 12. Use shared buttons, labeled input fields, status chips, skeleton/loading, empty view and retry/error view. Never communicate status by color alone. Maintain readable contrast, 48 dp touch targets, semantic labels and 200% text scaling. Test ~360 dp and ~600 dp widths; scroll rather than clip. English/Gregorian for course scope; localizable strings, ISO UTC API timestamps with agreed Addis Ababa day boundaries. Do not add translation packages or languages independently.

## 2. Navigation contract

| Route | Role | Feature owner |
|---|---|---|
| /login | Unauthenticated | Habib |
| /farmer/home | farmer | Henok |
| /cases | farmer | Henok |
| /cases/new | farmer | Henok |
| /cases/:id | farmer | Henok; embeds Daniel's result widget |
| /notifications | farmer | Dureti |
| /expert/home | extension_worker | Eyobed; report summary integration |
| /expert/referrals | extension_worker | Eyobed |
| /expert/referrals/:id | extension_worker | Eyobed |
| /expert/reports | extension_worker | Robel + Eyobed |

Farmer navigation: Home, Cases, Inbox; primary New report action. Expert navigation: Home, Review, Reports. Logout accessible from either shell. Register static routes before ambiguous parameter routes or verify router matching. Resolve login/session before protected navigation; role from server `/me`, never a client role toggle. Unknown role goes to safe unsupported-session handling. Notification deep links require current farmer session; fetch authorized detail. Invalid/missing IDs show a safe not-found state. Preserve navigation coherence after refresh. Backend enforces all permissions.

## 3. Screen-state contract

Every data screen renders: initial/loading (progress, no previous user's private data); success; empty (clear next action); recoverable failure (safe message, retry); unauthorized/expired (shared session handling); submitting (disable duplicate actions, progress). Forms keep non-sensitive values while correcting errors; clear private drafts on logout/account change. Pending AI shows saved case plus pending state, never a fake result. Show preliminary AI output and expert reply as separate labeled sections. Expert request for clearer photo is an action/message, not an invented reopening flow.

## 4. Design handoff

For each screen, agree route, user role, data needed, widget states, validation, navigation target and fixture. Put Figma link/export and component library reference in `docs/design/` as the team creates them. If Figma is a formally selected SCD tool, supply wireframes, high-fidelity mockups, clickable prototype and shared component library as required. Do not claim these outputs before creation. Include screenshots in PR only from synthetic/mock or authorized test data; label the mode.
