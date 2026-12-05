# PHASE 11.5 — FLUTTER RUNTIME PERMISSION FIX

## 1. Fixes Implemented
- **`mental_health_flutter/lib/core/services/zego_call_service.dart`**:
  - Added `CallPermissionState` (`granted`, `denied`, `permanentlyDenied`, `restricted`) and single-flight `ZegoCallService.checkAndRequestCallPermissions(isVideo: ...)` to prevent duplicate permission requests.
  - Added `ZegoPermissionCallGate` widget (`initState` requests once, caches `ZegoCallService.buildCallWidget` so rebuilds never re-initialize the call, clears on `dispose()`).
  - Blocks call widget creation whenever permission is not `granted`; displays `"Retry Permission Check"` for `denied` and `"Open App Settings"` (`openAppSettings()`) for `permanentlyDenied` / `restricted`.
- **`mental_health_flutter/lib/features/session/presentation/pages/active_consultation_screen.dart`**:
  - Wired `ZegoPermissionCallGate` into `_buildVoiceBody` (`isVideo: false`) and `_buildVideoBody` (`isVideo: true`).

## 2. Verification
- `test/phase11_5_zego_permissions_test.dart`: Verified granted (1x request, 1x build), denied (blocked + retry), and permanentlyDenied/restricted (blocked + `Open App Settings`) via mocked permission callbacks.
- Physical Android/iOS OS permission dialog & live Zego SDK call: **NOT EXECUTED** (no physical device attached).
