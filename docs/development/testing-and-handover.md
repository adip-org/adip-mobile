# Testing and handover

## 1. Test layers and commands

From the Flutter directory containing `pubspec.yaml`:

```bash
flutter pub get
dart format lib test
flutter analyze
flutter test
# Once integration_test exists and a device is available:
flutter test integration_test -d DEVICE_ID --dart-define-from-file=config/dev.json
```

Replace DEVICE_ID with a real device identifier. Include integration_test in formatting if it exists. Configure dev.json from the example in root README with actual test service URLs; use the same defines for run and test. Record SDK, device, network, mobile SHA, compatible backend SHA and mock/real mode. Unit tests verify model parsing, validation, provider state and failure mapping. Widget tests verify visible states and actions using fake providers. Integration tests exercise the actual backend with disposable seeded accounts; backend tests verify server-side authorization and event deduplication. Mock UI tests cannot substitute for real integration evidence.

## 2. Feature acceptance matrix (from reduced requirements)

| Test | Owner | Mobile evidence and real integration gate |
|---|---|---|
| TC-01 | Habib | Valid/invalid login, both role redirects, expiry/logout, denied route; actual server permission checks |
| TC-02 | Henok | Camera/gallery preview, invalid photo, successful case save/upload; actual persistence before AI |
| TC-03 | Daniel | Preliminary AI label separate from expert reply; actual provider sample result verified |
| TC-04 | Henok + Daniel | Uncertain/unsupported/failed assessment displays retained referred case |
| TC-05 | Henok + Eyobed | Manual referral; repeated action does not create duplicate active referral |
| TC-06 | Eyobed | Assigned queue, details, reply action; correct case updated |
| TC-07 | Dureti | Refresh, mark read, same-case navigation; real reply and replay deduplication verified |
| TC-08 | All | Farmer B denied farmer A case/inbox; expert B denied woreda A review/export |
| TC-09 | Robel + Eyobed | Identical date/status list and export filters, metrics consistent, open XLSX on device |
| TC-10 | Daniel + Henok | Actual client connects to Compose backend from clean environment |
| TC-11 | All | Unit/widget/contract/integration results and CI logs; real test scope documented |
| TC-12 | SCM team | Trace changes, approved CR fixes, synchronized baselines and releases; no fabricated evidence |

## 3. Fixture and evidence standards

Use synthetic phone identities, public/licensed sample crop images or generated fixtures; record provenance and expected outcome. Never use private farmer photos, tokens, passwords, raw request bodies, real phone numbers or signing data in logs/screenshots. Label mock fixtures and screenshots. Verify actual provider results with Daniel before claiming a diagnosis. Include loading, empty, network failure, expired session and cross-account isolation. Check a small device, text scaling, permission denial/cancel, background/resume and photo cache cleanup. Test Excel opening/sharing with a synthetic report. See root README for signing, Android permissions, privacy and release checks.

## 4. Handover per PR

Provide Trello task ID and actual CI IDs; feature branch and PR link; summary of completed and remaining items; affected routes/shared interfaces; contract revision and compatible backend SHA; commands and actual results (or not run with reason); mock and real evidence clearly separated; screenshots; known limitations. Request independent review. Follow CONTRIBUTING.md commit rules and PR template. Record approved changes with CR ID where applicable. Do not mark a mock-only feature fully complete. After merge, send CI path/version/status updates to Daniel and Dureti for configuration accounting. Eyobed coordinates integration and final evidence.

## 5. Whole-app demo sequence

1. Sign in as farmer A; submit clear sample and show preliminary output from real provider.
2. Submit unclear sample or use a verified provider failure scenario; show retained case and referral.
3. Switch to expert A; review, reply and verify the case status.
4. Switch to farmer A; refresh inbox, open the correct case and show expert reply separately.
5. Verify farmer B and expert B cannot retrieve A's data through APIs.
6. Switch to expert A; apply date/status filters and open matching XLSX export.
7. Record actual build, tests, code contributions, CI runs and release evidence. Coordinate BL1/BL2/BL3 with backend; never move existing tags.
