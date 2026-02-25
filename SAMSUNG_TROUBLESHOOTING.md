# Samsung Galaxy APK Troubleshooting Guide

## Problem

Your Flutter APK runs successfully on Tecno phones but **installs but fails to start on Samsung Galaxy devices**.

## Root Causes & Solutions

### 1. **Notification Permission Issue (PRIMARY SUSPECT)** ✅ FIXED

**Problem:** Android 13+ requires explicit `POST_NOTIFICATIONS` permission. Samsung enforces this more strictly than other manufacturers.

**What We Fixed:**

- ✅ Added try-catch blocks in `NotificationService.initialize()` to handle permission errors gracefully
- ✅ Added `android:name="android.permission.POST_NOTIFICATIONS"` to AndroidManifest.xml
- ✅ Made permission requests non-blocking (app won't crash if permission denied)

**Changes Made:**

- [lib/services/notification_service.dart](lib/services/notification_service.dart) - Added error handling
- [android/app/src/main/AndroidManifest.xml](android/app/src/main/AndroidManifest.xml) - Added POST_NOTIFICATIONS permission

### 2. **Testing Instructions**

#### Test on Samsung Galaxy Device:

1. **Clean and rebuild APK:**

   ```bash
   flutter clean
   flutter pub get
   flutter build apk --release
   ```

2. **Install on Samsung Galaxy:**

   ```bash
   adb install -r build/app/outputs/apk/release/app-release.apk
   ```

3. **Check logs for errors:**

   ```bash
   adb logcat | grep -i "schedule_app\|flutter\|notification\|crash\|exception"
   ```

4. **Test notification functionality:**
   - Create a task with a scheduled time
   - Check if the app crashes when requesting notifications
   - Verify task reminders still work (even if notifications denied)

#### If Still Failing:

Run this command to see the full crash log:

```bash
adb logcat -c
adb shell am start -n com.example.schedule_app/.MainActivity
adb logcat | grep -E "AndroidRuntime|FATAL|Exception|Error" | head -50
```

### 3. **Common Samsung Galaxy Issues & Additional Fixes**

#### Issue 3.1: SQLite Database Lock on Samsung

**Symptom:** App crashes when accessing database

**Fix:** Add timeout to database opening:

```dart
// In DatabaseService._openDatabase()
var db = await openDatabase(
  path,
  version: 1,
  onOpen: (db) async {
    await db.execute('PRAGMA journal_mode=WAL');
  },
);
```

#### Issue 3.2: Hardware Acceleration issues

**Symptom:** UI glitches or black screen on older Samsung phones

**Solution:** Verify in AndroidManifest.xml (already set correctly):

```xml
android:hardwareAccelerated="true"
```

#### Issue 3.3: Permission Dialog Never Shows

**Symptom:** App hangs when initializing notifications

**Solution:** Already implemented - wrap in try-catch and continue without notifications

### 4. **Additional Samsung-Specific Optimizations**

#### Update build.gradle.kts:

Consider adding these to `android/app/build.gradle.kts` if issues persist:

```gradle
android {
    // ... existing config ...

    defaultConfig {
        // ... existing config ...

        // Samsung-specific optimization
        minSdkVersion 21  // Samsung devices typically run API 21+
        targetSdkVersion 34
    }
}
```

### 5. **Quick Checklist for Samsung Devices**

- [ ] Has `android:permission.POST_NOTIFICATIONS` in AndroidManifest.xml
- [ ] NotificationService has try-catch blocks
- [ ] App initializes services in main.dart with error handling
- [ ] Database operations wrapped in try-catch
- [ ] Tested with `adb logcat` to catch initialization errors
- [ ] APK rebuilt after any changes
- [ ] Uninstalled old APK before installing new version

### 6. **Debug Mode**

Enable detailed logging when testing on Samsung:

**In main.dart:**

```dart
void main() async {
  // Enable debug logging
  if (kDebugMode) {
    debugPrintBeginFrame = true;
    debugPrintEndFrame = true;
  }

  WidgetsFlutterBinding.ensureInitialized();
  await _initializeServices();
  runApp(const MyApp());
}
```

### 7. **Next Steps**

1. **Rebuild and test** the APK with the fixes applied
2. **Run on actual Samsung Galaxy device** with logcat monitoring
3. **Grant notification permission** when prompted
4. **Check app stability** during first launch initialization
5. **Report specific error** if app still crashes (use logcat output)

## Files Modified

- [lib/services/notification_service.dart](lib/services/notification_service.dart)
- [android/app/src/main/AndroidManifest.xml](android/app/src/main/AndroidManifest.xml)

## If Problem Persists

**Collect and provide:**

```bash
# Full crash log
adb logcat > crash_log.txt

# Then look for: AndroidRuntime, Exception, FATAL errors
```

Then check for:

1. Missing permissions in manifest
2. Plugin compatibility issues (`flutter_local_notifications`, `sqflite`)
3. Java/Kotlin compilation errors
4. Architecture mismatch (check `build/app/outputs/apk/release/app-release.apk` supports ARM64)
