import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart' show appFlavor;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'app/app.dart';
import 'data/database.dart';
import 'data/providers.dart';
import 'data/settings_repository.dart';
import 'features/about/about_screen.dart';
import 'features/widgets/widget_bridge.dart';
import 'services/diagnostics/device_info.dart';
import 'services/diagnostics/error_capture.dart';
import 'services/diagnostics/error_log.dart';
import 'services/diagnostics/log_error.dart';
import 'services/diagnostics/text_store.dart';
import 'services/feedback/feedback_sender.dart';
import 'services/local_notifications.dart';
import 'services/notifications.dart';
import 'services/reminder_watch.dart';
import 'services/updates/update_source.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final device = await DeviceInfo.load();
  final dir = (await getApplicationSupportDirectory()).path;
  final errorLog = ErrorLog(
    FileTextStore(File('$dir/error_log.jsonl')),
    os: device.os,
  );
  captureErrors(errorLog);
  attachErrorLog(errorLog);
  registerAssetLicenses();
  // Open the database and read settings before the first frame so the app
  // starts in the stored locale and theme.
  final db = AppDatabase.open();
  final settings = await SettingsRepository(db).load();
  final feedback = FeedbackSender(
    store: FileTextStore(File('$dir/feedback_queue.json')),
    client: http.Client(),
    errorLog: errorLog,
  );
  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        initialSettingsProvider.overrideWithValue(settings),
        deviceInfoProvider.overrideWithValue(device),
        errorLogProvider.overrideWithValue(errorLog),
        feedbackSenderProvider.overrideWithValue(feedback),
        reminderWatchProvider.overrideWithValue(
          ReminderWatch(FileTextStore(File('$dir/reminders_scheduled.json'))),
        ),
        if (Platform.isAndroid)
          homeWidgetProvider.overrideWithValue(const ChannelHomeWidget()),
        if (Platform.isAndroid)
          reminderServiceProvider.overrideWithValue(
            LocalNotificationsReminders(),
          ),
        // Beta builds (Firebase App Distribution) check for updates; store
        // builds leave that to the store.
        if (Platform.isAndroid && appFlavor == 'firebase')
          updateSourceProvider.overrideWithValue(const ChannelUpdateSource()),
      ],
      child: const RasikhApp(),
    ),
  );
  // Problem reports that could not be sent earlier are retried now. This
  // does nothing (and connects to nothing) when none are waiting.
  unawaited(feedback.flush());
}
