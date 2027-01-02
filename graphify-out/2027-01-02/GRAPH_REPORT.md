# Graph Report - .  (2027-01-02)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 86427 nodes · 90329 edges · 142 communities (135 shown, 7 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `fe753987`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- app_localizations.dart
- app_localizations_ar.dart
- app_localizations_bn.dart
- app_localizations_de.dart
- app_localizations_en.dart
- app_localizations_es.dart
- app_localizations_fa.dart
- app_localizations_fr.dart
- app_localizations_hi.dart
- app_localizations_id.dart
- app_localizations_it.dart
- app_localizations_ja.dart
- app_localizations_ko.dart
- app_localizations_nl.dart
- app_localizations_pl.dart
- app_localizations_pt.dart
- app_localizations_ru.dart
- app_localizations_tr.dart
- app_localizations_uk.dart
- app_localizations_ur.dart
- app_localizations_vi.dart
- app_localizations_zh.dart
- fit_state.dart
- nutrition_screen.dart
- package:flutter/material.dart
- exercise_detail_screen.dart
- List
- recovery_player.dart
- settings_screen.dart
- period_calendar_screen.dart
- settings_state.dart
- State
- progress_screen.dart
- meal_ai.dart
- note_kit.dart
- workout_import.dart
- ui_kit.dart
- app_shell.dart
- nutrition_art.dart
- session_screen.dart
- dart:math
- nutrition.dart
- cutout_editor.dart
- medal.dart
- recap_screen.dart
- body_map.dart
- plan_pdf.dart
- glass.dart
- settings_showcase.dart
- wear_shell.dart
- onboarding_screen.dart
- server_card.dart
- backup_zip.dart
- exercise_preview.dart
- workout.dart
- plan_share.dart
- gym_pass_screen.dart
- exercise_art.dart
- sticker_cutout.dart
- trend_screen.dart
- l10n.dart
- profile_screen.dart
- progress_reminder.dart
- exercises_screen.dart
- liquid_notch.dart
- circuit_screen.dart
- note_edit_screen.dart
- period_insights.dart
- food_scanner.dart
- sticker_screen.dart
- measures_screen.dart
- auto_backup.dart
- fit_file.dart
- String get
- flex_backup.dart
- health_cards.dart
- Map
- report_content.dart
- recovery_screen.dart
- live_workout.dart
- ruler_picker.dart
- byok_ai_types.dart
- package:flutter/foundation.dart
- nfc_sheet.dart
- exercise_match.dart
- pressure_screen.dart
- live_session.dart
- rest_alarm.dart
- heart_monitor.dart
- recovery.dart
- detailed_muscles.dart
- librepods_monitor.dart
- sqlite_reader.dart
- desktop.dart
- svg_icon.dart
- routes_screen.dart
- server_link.dart
- _
- profile.dart
- live_recovery.dart
- wear_sync.dart
- food_library.dart
- report_doc.dart
- home_widget_bridge.dart
- report_sheet.dart
- moments_screen.dart
- watch_link.dart
- beeper.dart
- supplement_reminder.dart
- realm_reader.dart
- byok_ai_transport.dart
- gymkeeper_backup.dart
- scanner_screen.dart
- byok_credential_store.dart
- FitCore
- AppLocalizations
- byok_ai_service.dart
- body_art.dart
- local_store.dart
- gpx_file.dart
- fit_export.dart
- program_templates.dart
- medal_look.dart
- grocery_list.dart
- scroll_away.dart
- trend_math.dart
- live_channel.dart
- transport_web.dart
- video_export.dart
- day_clock.dart
- app_theme.dart
- circuit.dart
- heart_rate_zones.dart
- nfc_tags.dart
- body_svg.dart
- garmin_exercises.dart
- jesselicious_sync_adapter.dart
- AppLocalizationsZh
- progression.dart
- package:jesselicious_training/coaching_evidence.dart
- period_calendar_screen.dart
- ImportFormat

## God Nodes (most connected - your core abstractions)
1. `_` - 78 edges
2. `_` - 45 edges
3. `_` - 34 edges
4. `AppLocalizations` - 28 edges
5. `FitCore` - 25 edges
6. `FitState` - 25 edges
7. `GymColors` - 19 edges
8. `_` - 17 edges
9. `ReportBlock` - 11 edges
10. `Exercise` - 9 edges

## Surprising Connections (you probably didn't know these)
- `NutritionColors` --extends--> `GymColors`  [EXTRACTED]
  widgets/nutrition_art.dart → theme/app_colors.dart
- `_` --references--> `PeriodPhase`  [EXTRACTED]
  services/cycle_training_insights.dart → models/period.dart
- `NativeHeartMonitorGateway` --implements--> `HeartMonitorGateway`  [EXTRACTED]
  native/heart_monitor_gateway.dart → services/heart_monitor.dart
- `NativeLibrePodsGateway` --implements--> `LibrePodsGateway`  [EXTRACTED]
  native/librepods_gateway.dart → services/librepods_monitor.dart
- `NativeWearOngoingGateway` --implements--> `WearOngoingGateway`  [EXTRACTED]
  native/wear_ongoing_gateway.dart → services/wear_ongoing.dart

## Import Cycles
- None detected.

## Communities (142 total, 7 thin omitted)

### Community 0 - "app_localizations.dart"
Cohesion: 0.00
Nodes (3422): app_localizations_ar.dart, app_localizations_bn.dart, app_localizations_de.dart, app_localizations_en.dart, app_localizations_es.dart, app_localizations_fa.dart, app_localizations_fr.dart, app_localizations_hi.dart (+3414 more)

### Community 1 - "app_localizations_ar.dart"
Cohesion: 0.00
Nodes (3391): about, aboutBasedOn, aboutBlurb, aboutGymmane, aboutMedicalDevice, aboutMedicalDeviceWhy, actActive, activityGuidance (+3383 more)

### Community 2 - "app_localizations_bn.dart"
Cohesion: 0.00
Nodes (3391): about, aboutBasedOn, aboutBlurb, aboutGymmane, aboutMedicalDevice, aboutMedicalDeviceWhy, actActive, activityGuidance (+3383 more)

### Community 3 - "app_localizations_de.dart"
Cohesion: 0.00
Nodes (3391): about, aboutBasedOn, aboutBlurb, aboutGymmane, aboutMedicalDevice, aboutMedicalDeviceWhy, actActive, activityGuidance (+3383 more)

### Community 4 - "app_localizations_en.dart"
Cohesion: 0.00
Nodes (3391): about, aboutBasedOn, aboutBlurb, aboutGymmane, aboutMedicalDevice, aboutMedicalDeviceWhy, actActive, activityGuidance (+3383 more)

### Community 5 - "app_localizations_es.dart"
Cohesion: 0.00
Nodes (3391): about, aboutBasedOn, aboutBlurb, aboutGymmane, aboutMedicalDevice, aboutMedicalDeviceWhy, actActive, activityGuidance (+3383 more)

### Community 6 - "app_localizations_fa.dart"
Cohesion: 0.00
Nodes (3391): about, aboutBasedOn, aboutBlurb, aboutGymmane, aboutMedicalDevice, aboutMedicalDeviceWhy, actActive, activityGuidance (+3383 more)

### Community 7 - "app_localizations_fr.dart"
Cohesion: 0.00
Nodes (3391): about, aboutBasedOn, aboutBlurb, aboutGymmane, aboutMedicalDevice, aboutMedicalDeviceWhy, actActive, activityGuidance (+3383 more)

### Community 8 - "app_localizations_hi.dart"
Cohesion: 0.00
Nodes (3391): about, aboutBasedOn, aboutBlurb, aboutGymmane, aboutMedicalDevice, aboutMedicalDeviceWhy, actActive, activityGuidance (+3383 more)

### Community 9 - "app_localizations_id.dart"
Cohesion: 0.00
Nodes (3391): about, aboutBasedOn, aboutBlurb, aboutGymmane, aboutMedicalDevice, aboutMedicalDeviceWhy, actActive, activityGuidance (+3383 more)

### Community 10 - "app_localizations_it.dart"
Cohesion: 0.00
Nodes (3391): about, aboutBasedOn, aboutBlurb, aboutGymmane, aboutMedicalDevice, aboutMedicalDeviceWhy, actActive, activityGuidance (+3383 more)

### Community 11 - "app_localizations_ja.dart"
Cohesion: 0.00
Nodes (3391): about, aboutBasedOn, aboutBlurb, aboutGymmane, aboutMedicalDevice, aboutMedicalDeviceWhy, actActive, activityGuidance (+3383 more)

### Community 12 - "app_localizations_ko.dart"
Cohesion: 0.00
Nodes (3391): about, aboutBasedOn, aboutBlurb, aboutGymmane, aboutMedicalDevice, aboutMedicalDeviceWhy, actActive, activityGuidance (+3383 more)

### Community 13 - "app_localizations_nl.dart"
Cohesion: 0.00
Nodes (3391): about, aboutBasedOn, aboutBlurb, aboutGymmane, aboutMedicalDevice, aboutMedicalDeviceWhy, actActive, activityGuidance (+3383 more)

### Community 14 - "app_localizations_pl.dart"
Cohesion: 0.00
Nodes (3391): about, aboutBasedOn, aboutBlurb, aboutGymmane, aboutMedicalDevice, aboutMedicalDeviceWhy, actActive, activityGuidance (+3383 more)

### Community 15 - "app_localizations_pt.dart"
Cohesion: 0.00
Nodes (3391): about, aboutBasedOn, aboutBlurb, aboutGymmane, aboutMedicalDevice, aboutMedicalDeviceWhy, actActive, activityGuidance (+3383 more)

### Community 16 - "app_localizations_ru.dart"
Cohesion: 0.00
Nodes (3391): about, aboutBasedOn, aboutBlurb, aboutGymmane, aboutMedicalDevice, aboutMedicalDeviceWhy, actActive, activityGuidance (+3383 more)

### Community 17 - "app_localizations_tr.dart"
Cohesion: 0.00
Nodes (3391): about, aboutBasedOn, aboutBlurb, aboutGymmane, aboutMedicalDevice, aboutMedicalDeviceWhy, actActive, activityGuidance (+3383 more)

### Community 18 - "app_localizations_uk.dart"
Cohesion: 0.00
Nodes (3391): about, aboutBasedOn, aboutBlurb, aboutGymmane, aboutMedicalDevice, aboutMedicalDeviceWhy, actActive, activityGuidance (+3383 more)

### Community 19 - "app_localizations_ur.dart"
Cohesion: 0.00
Nodes (3391): about, aboutBasedOn, aboutBlurb, aboutGymmane, aboutMedicalDevice, aboutMedicalDeviceWhy, actActive, activityGuidance (+3383 more)

### Community 20 - "app_localizations_vi.dart"
Cohesion: 0.00
Nodes (3391): about, aboutBasedOn, aboutBlurb, aboutGymmane, aboutMedicalDevice, aboutMedicalDeviceWhy, actActive, activityGuidance (+3383 more)

### Community 21 - "app_localizations_zh.dart"
Cohesion: 0.00
Nodes (3391): about, aboutBasedOn, aboutBlurb, aboutGymmane, aboutMedicalDevice, aboutMedicalDeviceWhy, actActive, activityGuidance (+3383 more)

### Community 22 - "fit_state.dart"
Cohesion: 0.00
Nodes (1822): AwardId? get, BodyweightEntry? get, _, 4, activeBatches, activeDays, activeExercise, activeExerciseId (+1814 more)

### Community 23 - "nutrition_screen.dart"
Cohesion: 0.00
Nodes (656): Batch get, _, _activeCancellation, adding, _aiTagLabel, _aiTags, aminoName, _aminoShort (+648 more)

### Community 24 - "package:flutter/material.dart"
Cohesion: 0.01
Nodes (459): body_map.dart, ../catalog/detailed_muscles.dart, charts.dart, coaching_evidence_sheet.dart, dialogs.dart, entrance.dart, file_thumb.dart, glass.dart (+451 more)

### Community 25 - "exercise_detail_screen.dart"
Cohesion: 0.01
Nodes (360): ../app/desktop.dart, ../catalog/exercise_catalog.dart, circuit_screen.dart, exercises_screen.dart, history_screen.dart, ladder_sheet.dart, ../models/place.dart, ../models/route_track.dart (+352 more)

### Community 26 - "List"
Cohesion: 0.01
Nodes (273): bool get, bBackBase, bBackFills, bBackHits, bBackLite, DateTime, double?, add (+265 more)

### Community 27 - "recovery_player.dart"
Cohesion: 0.01
Nodes (260): BreathPattern get, dart:async, Duration get, EditableText, FixedExtentScrollController, FormState, home_folder.dart, available (+252 more)

### Community 28 - "settings_screen.dart"
Cohesion: 0.01
Nodes (250): about_screen.dart, DesktopScope, app/jesselicious_app.dart, backup_preflight_sheet.dart, byok_request_preview_sheet.dart, food_privacy_sheet.dart, help_topics.dart, InheritedWidget (+242 more)

### Community 29 - "period_calendar_screen.dart"
Cohesion: 0.01
Nodes (228): absorbency, action, at, capacityMl, cervicalMucus, clotLevel, cycleLength, date (+220 more)

### Community 30 - "settings_state.dart"
Cohesion: 0.01
Nodes (220): Locale get, addCustomGear, _adoptDeviceLanguage, alarmAllowed, alarmAskedAt, alarmSound, alarmSoundName, alarmSoundPath (+212 more)

### Community 31 - "State"
Cohesion: 0.01
Nodes (217): AnimationController, AppShell, _AppShellState, AutomaticKeepAliveClientMixin, _AddFoodSheet, _AddFoodSheetState, _BatchEditor, _BatchEditorState (+209 more)

### Community 32 - "progress_screen.dart"
Cohesion: 0.02
Nodes (128): ../models/progress_shot.dart, build, CompareScreen, _CompareScreenState, createState, dispose, _picker, _shot (+120 more)

### Community 33 - "meal_ai.dart"
Cohesion: 0.01
Nodes (209): food_library.dart, a, add, AiDraft, AiDraftOption, AiFlag, AiFood, AiFoodPick (+201 more)

### Community 34 - "note_kit.dart"
Cohesion: 0.01
Nodes (176): _Corners, _SoftCopy, _AminoRadar, _FastRing, Color track,, CustomPainter, EdgeInsets, exercise_preview.dart (+168 more)

### Community 35 - "workout_import.dart"
Cohesion: 0.01
Nodes (175): ../catalog/opengym_ids.dart, flex_backup.dart, _anyWeight, archive, atEnd, _backupOf, best, bodyKg (+167 more)

### Community 36 - "ui_kit.dart"
Cohesion: 0.01
Nodes (157): double dash, gap,, FilterQuality, FocusNode, IndexedWidgetBuilder, ScrollController get, ScrollMetricsNotification, actions, AppSheet (+149 more)

### Community 37 - "app_shell.dart"
Cohesion: 0.01
Nodes (155): amount, _animatedScreen, _appKey, _awardWait, _bar, _blurAgain, _blurQueued, _blurred (+147 more)

### Community 38 - "nutrition_art.dart"
Cohesion: 0.01
Nodes (151): @immutable, Color track, from, to,, double protein, carbs,, GradientTransform, required Size size,
  double, GymColors, ThemeExtension, ValueListenable (+143 more)

### Community 39 - "session_screen.dart"
Cohesion: 0.01
Nodes (148): active, _add, _added, _addRow, all, already, _announce, _asksEffort (+140 more)

### Community 40 - "dart:math"
Cohesion: 0.02
Nodes (104): Animation, Color, Color get, dart:math, OverlayEntry, package:image/image.dart, routine_folder.dart, ByokFoodImageFailure (+96 more)

### Community 41 - "nutrition.dart"
Cohesion: 0.02
Nodes (131): Macros get, Meal, _addAmino, Amino, aminoProtein, aminoScores, amount, animal (+123 more)

### Community 42 - "cutout_editor.dart"
Cohesion: 0.01
Nodes (157): BuildContext, CustomClipper, dart:isolate, dart:ui, GymColors get, Image, ImageDescriptor?, ImmutableBuffer? (+149 more)

### Community 43 - "medal.dart"
Cohesion: 0.02
Nodes (127): AwardId, ../catalog/awards.dart, ../catalog/medal_look.dart, FragmentShader?, medal.dart, ../services/gallery.dart, at, avatar (+119 more)

### Community 44 - "recap_screen.dart"
Cohesion: 0.02
Nodes (129): a, _at, avg, _backdrop, before, _bigRow, _bottom, build (+121 more)

### Community 45 - "body_map.dart"
Cohesion: 0.01
Nodes (144): BodyArt get, ../catalog/body_art.dart, ../catalog/body_svg.dart, ../catalog/merged_exercises.dart, package:sync/detailed_muscles.dart, package:sync/sync.dart, Path, return (+136 more)

### Community 46 - "plan_pdf.dart"
Cohesion: 0.02
Nodes (123): at, _bars, buildReportPdf, _day, _flow, _group, _head, _isoDay (+115 more)

### Community 47 - "glass.dart"
Cohesion: 0.02
Nodes (115): byId, DetailedRegion, DetailedTarget, DetailedTargetType, id, kDetailedDefaults, label, neck (+107 more)

### Community 48 - "settings_showcase.dart"
Cohesion: 0.02
Nodes (82): gym_pass_card.dart, InheritedNotifier, HeartMonitorController, services/librepods_monitor.dart, LibrePodsMonitor, WatchLink, Widget, build (+74 more)

### Community 49 - "wear_shell.dart"
Cohesion: 0.02
Nodes (113): static VoidCallback?, wear_sync.dart, _active, _ambient, _arm, attach, _back, build (+105 more)

### Community 50 - "onboarding_screen.dart"
Cohesion: 0.02
Nodes (92): build, _ButtonNavScrim, child, _column, createState, dispose, dragDevices, initState (+84 more)

### Community 51 - "server_card.dart"
Cohesion: 0.04
Nodes (47): DateTime get, int get, _after, at, _copy, countFrom, elapsedAt, end (+39 more)

### Community 52 - "backup_zip.dart"
Cohesion: 0.02
Nodes (106): alarm_store.dart, ArchiveFile?, media_store.dart, add, added, alarm, _alarmDir, alarmPath (+98 more)

### Community 53 - "exercise_preview.dart"
Cohesion: 0.02
Nodes (103): Alignment, BoxFit, exercise_art.dart, Exercise get, exercise_media.dart, ImageErrorWidgetBuilder?, ImageFrameBuilder?, local_image.dart (+95 more)

### Community 54 - "workout.dart"
Cohesion: 0.02
Nodes (104): day_clock.dart, alts, archived, avgMinutes, BodyweightEntry, chained, color, copyWith (+96 more)

### Community 55 - "plan_share.dart"
Cohesion: 0.02
Nodes (101): 0, addRoutine, addRoutines, body, _candidates, cell, clock, col (+93 more)

### Community 56 - "gym_pass_screen.dart"
Cohesion: 0.02
Nodes (95): GymPass get, code, copyWith, ../models/gym_pass.dart, format, fromJson, GymPass, hue (+87 more)

### Community 57 - "exercise_art.dart"
Cohesion: 0.02
Nodes (93): Codec?, Duration, original,
  still,
  webp,, assetPath, assets, ExerciseArtworkManifest, ExerciseArtworkMapping, ExerciseArtworkProvider (+85 more)

### Community 58 - "sticker_cutout.dart"
Cohesion: 0.02
Nodes (94): a, alpha, any, area, auto, best, bg, big (+86 more)

### Community 59 - "trend_screen.dart"
Cohesion: 0.02
Nodes (91): required List, _bestRange, _BigTrend, build, _card, _chips, color, createState (+83 more)

### Community 60 - "l10n.dart"
Cohesion: 0.02
Nodes (88): app_localizations.dart, catalog_es.dart, catalog_it.dart, catalog_pt.dart, catalog_ru.dart, catalog_uk.dart, catalog_vi.dart, catalog_zh.dart (+80 more)

### Community 61 - "profile_screen.dart"
Cohesion: 0.02
Nodes (84): DetailedMuscleSelection, gym_pass_screen.dart, ../models/profile.dart, recap_screen.dart, _armed, _avatar, _back, badgeColor (+76 more)

### Community 62 - "progress_reminder.dart"
Cohesion: 0.03
Nodes (78): AndroidFlutterLocalNotificationsPlugin, AndroidNotificationDetails get, DarwinNotificationDetails get, Future, notif_sound.dart, package:flutter_local_notifications/flutter_local_notifications.dart, package:timezone/timezone.dart, period_product_timer.dart (+70 more)

### Community 63 - "exercises_screen.dart"
Cohesion: 0.03
Nodes (80): Exercise? copyOf,
  String, package:flutter/semantics.dart, active, _ActiveFilter, _activeFilterKeys, _activeFilters, advanced, aliasCtrl (+72 more)

### Community 64 - "liquid_notch.dart"
Cohesion: 0.03
Nodes (74): CapturedThemes, Color sourceColor,, double neck, shoulder,, Duration? duration,
  bool, Duration enterDuration,, GlobalKey, IconData? icon,
  Color, OverlayState (+66 more)

### Community 65 - "circuit_screen.dart"
Cohesion: 0.03
Nodes (74): Circuit get, ../models/circuit.dart, _Phase get, _add, build, _c, _chip, circuit (+66 more)

### Community 66 - "note_edit_screen.dart"
Cohesion: 0.02
Nodes (136): color, copyWith, createdAt, ../models/note.dart, date, exerciseId, folder, fromJson (+128 more)

### Community 67 - "period_insights.dart"
Cohesion: 0.03
Nodes (74): PeriodMetricSummary? get, add, addFlowAndClots, addProductEvent, addSymptoms, addWorkout, average, averageWorkoutMinutes (+66 more)

### Community 68 - "food_scanner.dart"
Cohesion: 0.03
Nodes (72): Client, meal_ai.dart, R, barcode, beginsWith, brand, _cacheImage, carbs (+64 more)

### Community 69 - "sticker_screen.dart"
Cohesion: 0.01
Nodes (159): Color a,, ../features/workout_video_share/instagram_story.dart, ../features/workout_video_share/video_export.dart, File?, package:file_picker/file_picker.dart, package:flutter/rendering.dart, package:share_plus/share_plus.dart, plan_import_sheet.dart (+151 more)

### Community 70 - "measures_screen.dart"
Cohesion: 0.03
Nodes (69): _Field, _Field get, pressure_screen.dart, _active, _around, _bestMeasureRange, _bigValue, _body (+61 more)

### Community 71 - "auto_backup.dart"
Cohesion: 0.03
Nodes (67): backup_zip.dart, local_store.dart, package:archive/archive.dart, _afterWorkout, _again, AutoBackupMode, _away, _busy (+59 more)

### Community 72 - "fit_file.dart"
Cohesion: 0.03
Nodes (64): ../catalog/garmin_exercises.dart, _activityTimer, archive, ascent, base, _build, bytes, category (+56 more)

### Community 73 - "String get"
Cohesion: 0.04
Nodes (57): AiProviderId get, byok_ai_transport.dart, byok_ai_types.dart, byok_provider_adapter.dart, dart:convert, AnthropicByokProvider, buildRequest, displayName (+49 more)

### Community 74 - "flex_backup.dart"
Cohesion: 0.03
Nodes (61): Archive, fit_file.dart, gpx_file.dart, bodyweightId, byDay, categories, _categoryMuscle, _date (+53 more)

### Community 75 - "health_cards.dart"
Cohesion: 0.03
Nodes (63): period_daily_comparison_card.dart, ../screens/measures_screen.dart, steps_card.dart, String title, source,, String? value,, _allow, _asking, avg (+55 more)

### Community 76 - "Map"
Cohesion: 0.03
Nodes (47): femaleBaseLite, femaleBaseMain, femaleFills, femaleHead, femaleHeadCut, femaleHeadInner, femaleHits, bFrontBase (+39 more)

### Community 77 - "report_content.dart"
Cohesion: 0.03
Nodes (59): nutrition_day_goals.dart, at, avg, b, blocks, _bodySummary, budget, d (+51 more)

### Community 78 - "recovery_screen.dart"
Cohesion: 0.03
Nodes (59): recovery_player.dart, _active, _at, build, _byId, changed, createState, _dateLabel (+51 more)

### Community 79 - "live_workout.dart"
Cohesion: 0.03
Nodes (65): bool?, _hex, instagramForTests, instagramInstalled, instagramPlatformForTests, _instagramSupported, shareInstagramStory, _storyChannel (+57 more)

### Community 80 - "ruler_picker.dart"
Cohesion: 0.03
Nodes (58): Axis, required double step,
  String, ScrollController, ScrollNotification, ScrollPhysics, String? clearLabel,
  bool, allowImplicitScrolling, applyTo (+50 more)

### Community 81 - "byok_ai_types.dart"
Cohesion: 0.04
Nodes (57): Exception, AiProviderId, AiProviderIdDetails, AiWorkflowId, allowedAttachmentMimeTypes, attachments, ByokAiConfig, ByokAttachment (+49 more)

### Community 82 - "package:flutter/foundation.dart"
Cohesion: 0.04
Nodes (46): dart:io, package:flutter/foundation.dart, AppIcon, AppIconStyle, asset, available, _channel, current (+38 more)

### Community 83 - "nfc_sheet.dart"
Cohesion: 0.04
Nodes (56): ../screens/start_sheet.dart, static _TodaySheetState?, _Step, back, badge, body, build, child (+48 more)

### Community 84 - "exercise_match.dart"
Cohesion: 0.04
Nodes (54): ../catalog/exercise_aliases.dart, alias, _aliasIndex, ce, cMeaning, _equipment, every, exact (+46 more)

### Community 85 - "pressure_screen.dart"
Cohesion: 0.04
Nodes (46): BpLevel get, MaterialPageRoute, measures_screen.dart, ../models/measure.dart, at, _bestRange, BpLevel, bpLevelColor (+38 more)

### Community 86 - "live_session.dart"
Cohesion: 0.04
Nodes (51): LoggedSet get, clearRest, complete, copy, counts, currentIndex, deload, done (+43 more)

### Community 87 - "rest_alarm.dart"
Cohesion: 0.04
Nodes (50): AndroidFlutterLocalNotificationsPlugin? get, IOSFlutterLocalNotificationsPlugin, IOSFlutterLocalNotificationsPlugin? get, package:timezone/data/latest.dart, _android, _androidAlert, _androidPlugin, _applyAudioContext (+42 more)

### Community 88 - "heart_monitor.dart"
Cohesion: 0.05
Nodes (48): DialogRoute, ModalBottomSheetRoute, ModalRoute, NativeHeartMonitorGateway, Object?, _activeId, available, bpm (+40 more)

### Community 89 - "recovery.dart"
Cohesion: 0.04
Nodes (48): bestHold, BreathPattern, clock, clockOf, cold, coldSec, coldTempC, coldTotalSec (+40 more)

### Community 90 - "detailed_muscles.dart"
Cohesion: 0.05
Nodes (42): _assignment, counts, _data, deleteLabel, detailedCustomLabelNames, _detailedDefaults, DetailedMuscleData, DetailedMuscleFilters (+34 more)

### Community 91 - "librepods_monitor.dart"
Cohesion: 0.05
Nodes (41): heart_monitor.dart, NativeLibrePodsGateway, bpm, _busy, _connectionEpoch, _desired, _dirty, disconnected (+33 more)

### Community 92 - "sqlite_reader.dart"
Cohesion: 0.05
Nodes (39): dart:typed_data, Iterable, bytes, failed, headers, ok, Reply, status (+31 more)

### Community 93 - "desktop.dart"
Cohesion: 0.06
Nodes (39): applyParentData, CardFlow, CardFlowData, column, columnsFor, createRenderObject, debugTypicalAncestorWidgetClass, FlowSlot (+31 more)

### Community 94 - "svg_icon.dart"
Cohesion: 0.05
Nodes (39): package:path_drawing/path_drawing.dart, barbell, barbellThin, bars, build, checkBold, chevronLeft, chevronRight (+31 more)

### Community 95 - "routes_screen.dart"
Cohesion: 0.04
Nodes (45): double get, RouteTrack, activityType, ../models/saved_route.dart, distanceMeters, durationSec, fromJson, id (+37 more)

### Community 96 - "server_link.dart"
Cohesion: 0.05
Nodes (38): ChangeNotifier, AutoBackup, available, busy, check, connect, deleteMedia, dispose (+30 more)

### Community 97 - "_"
Cohesion: 0.05
Nodes (38): _, available, availableOnThisPlatform, byDay, _channel, daily, date, dayKey (+30 more)

### Community 98 - "profile.dart"
Cohesion: 0.05
Nodes (35): awardLine, awardName, _fallbackAwardName, medal3dAsset, medal3dMaps, medal3dSpan, medal3dWidth, medal3dZoom (+27 more)

### Community 99 - "live_recovery.dart"
Cohesion: 0.06
Nodes (35): @visibleForTesting, host.dart, live_channel.dart, ../models/recovery.dart, progress_reminder.dart, _, access, _channel (+27 more)

### Community 100 - "wear_sync.dart"
Cohesion: 0.06
Nodes (35): Directory?, ../features/sync/jesselicious_sync_adapter.dart, package:archive/archive_io.dart, static final WearSync, wear_payload.dart, _apply, _applying, busy (+27 more)

### Community 101 - "food_library.dart"
Cohesion: 0.06
Nodes (35): Macros, PortionKind, approx, asset, b, _byId, cat, cookedYield (+27 more)

### Community 102 - "report_doc.dart"
Cohesion: 0.07
Nodes (34): about, accentCol, cell, delta, gap, head, kicker, label (+26 more)

### Community 103 - "home_widget_bridge.dart"
Cohesion: 0.03
Nodes (66): nutrition_widgets.dart, package:flutter/widgets.dart, package:home_widget/home_widget.dart, package:video_player/video_player.dart, _allPainted, appGroup, bodyDays, bodyKey (+58 more)

### Community 104 - "report_sheet.dart"
Cohesion: 0.07
Nodes (29): RangeReport, DateTimeRange, ../models/report_doc.dart, ../services/plan_pdf.dart, ../services/report_content.dart, build, _busy, _copy (+21 more)

### Community 105 - "moments_screen.dart"
Cohesion: 0.06
Nodes (33): Moment, _add, addMomentsFrom, animation, _bucket, build, _busy, _byDate (+25 more)

### Community 106 - "watch_link.dart"
Cohesion: 0.06
Nodes (33): _address, askPermission, at, available, busy, _ch, didChangeAppLifecycleState, _done (+25 more)

### Community 107 - "beeper.dart"
Cohesion: 0.06
Nodes (31): AudioPlayer?, headphones.dart, package:audioplayers/audioplayers.dart, Beeper, _chime, _chimeContext, chimeOn, chimeWav (+23 more)

### Community 108 - "supplement_reminder.dart"
Cohesion: 0.06
Nodes (30): @pragma, ReceivePort?, _android, _apply, cancel, _darwin, dayOf, enabled (+22 more)

### Community 109 - "realm_reader.dart"
Cohesion: 0.07
Nodes (29): ByteData, _bytes, _cache, _column, context, _d, _floats, has (+21 more)

### Community 110 - "byok_ai_transport.dart"
Cohesion: 0.07
Nodes (29): Completer, dart:collection, package:http/http.dart, bodyBytes, byokAnthropicApiVersion, ByokCancellationToken, ByokCredentialAuth, ByokProviderRequest (+21 more)

### Community 111 - "gymkeeper_backup.dart"
Cohesion: 0.07
Nodes (29): realm_reader.dart, archive, best, _cleanName, days, db, exercises, groups (+21 more)

### Community 112 - "scanner_screen.dart"
Cohesion: 0.07
Nodes (29): _barcode, build, _cameraError, _cameraFailed, _clear, _controller, createState, _detect (+21 more)

### Community 114 - "byok_credential_store.dart"
Cohesion: 0.09
Nodes (25): device_kind.dart, FlutterSecureStorage, package:flutter_secure_storage/flutter_secure_storage.dart, _backend, byokCredentialStorageKey, ByokCredentialStore, ByokSecureStorageBackend, containsKey (+17 more)

### Community 115 - "FitCore"
Cohesion: 0.15
Nodes (25): AwardsState, CircuitState, FitCore, GymPassState, HealthState, LibraryState, MeasuresState, MomentsState (+17 more)

### Community 116 - "AppLocalizations"
Cohesion: 0.08
Nodes (25): AppLocalizations, _AppLocalizationsDelegate, AppLocalizationsAr, AppLocalizationsBn, AppLocalizationsDe, AppLocalizationsEn, AppLocalizationsEs, AppLocalizationsFa (+17 more)

### Community 117 - "byok_ai_service.dart"
Cohesion: 0.08
Nodes (23): anthropic_byok_provider.dart, byok_credential_store.dart, gemini_byok_provider.dart, openai_compatible_byok_provider.dart, package:crypto/crypto.dart, _ByokCancellationSignal, byokConnectionTestExpectedMarker, byokConnectionTestSystemInstruction (+15 more)

### Community 118 - "body_art.dart"
Cohesion: 0.09
Nodes (22): body_art.dart, body_svg.dart, body_svg_female.dart, base, BodyArt, bodyArtFor, femaleBody, fills (+14 more)

### Community 119 - "local_store.dart"
Cohesion: 0.08
Nodes (23): package:shared_preferences/shared_preferences.dart, server/server_link.dart, _csv, decodeState, encode, exportCsv, exportJson, finite (+15 more)

### Community 120 - "gpx_file.dart"
Cohesion: 0.08
Nodes (23): package:xml/xml.dart, _activity, activityFilesFromZip, _children, _childText, fits, gpx, gpxFilesFromZip (+15 more)

### Community 121 - "fit_export.dart"
Cohesion: 0.08
Nodes (23): _body, bytes, _categories, crc, _crcTable, data, define, duration (+15 more)

### Community 122 - "program_templates.dart"
Cohesion: 0.09
Nodes (22): days, details, entries, hasPlan, id, kProgramTemplates, ladders, name (+14 more)

### Community 123 - "medal_look.dart"
Cohesion: 0.10
Nodes (19): base, _bronze, _diamond, _emerald, gem, _gold, icon, ink (+11 more)

### Community 124 - "grocery_list.dart"
Cohesion: 0.11
Nodes (19): ../models/nutrition.dart, FoodCat, category, cookedGrams, groceryForPlans, GroceryItem, groceryWeekPlans, ids (+11 more)

### Community 125 - "scroll_away.dart"
Cohesion: 0.11
Nodes (19): ScrollPosition?, build, child, createState, depth, didChangeDependencies, dim, dispose (+11 more)

### Community 126 - "trend_math.dart"
Cohesion: 0.11
Nodes (18): at, cutoff, fitTrend, from, intercept, mean, mx, my (+10 more)

### Community 127 - "live_channel.dart"
Cohesion: 0.11
Nodes (17): MethodChannel, _busy, changed, _channel, _cleared, _dirty, end, forget (+9 more)

### Community 128 - "transport_web.dart"
Cohesion: 0.12
Nodes (15): dart:js_interop, package:web/web.dart, a, beforeLeave, blob, download, mediaUrl, name (+7 more)

### Community 129 - "video_export.dart"
Cohesion: 0.12
Nodes (15): cancel, finish, frame, _open, path, render, rgba, saveVideoToGallery (+7 more)

### Community 130 - "day_clock.dart"
Cohesion: 0.12
Nodes (15): atClock, base, cutoff, dayCutoffHour, dayOf, early, _isDayValue, kMaxDayCutoff (+7 more)

### Community 131 - "app_theme.dart"
Cohesion: 0.14
Nodes (13): app_colors.dart, static ThemeData get, amoled, AppTheme, _build, d, dark, disp (+5 more)

### Community 132 - "circuit.dart"
Cohesion: 0.14
Nodes (13): Circuit, CircuitStep, copy, exerciseId, fromJson, id, name, rest (+5 more)

### Community 133 - "heart_rate_zones.dart"
Cohesion: 0.15
Nodes (12): b, estimatedMaximumHeartRate, heartRateBandFor, HeartRateZone, HeartRateZoneBand, heartRateZoneFor, heartRateZones, high (+4 more)

### Community 134 - "nfc_tags.dart"
Cohesion: 0.15
Nodes (12): _android, available, cancel, _channel, _listening, load, NfcTags, openSettings (+4 more)

### Community 135 - "body_svg.dart"
Cohesion: 0.29
Nodes (6): bodyBaseLite, bodyBaseMain, bodyViewH, bodyViewW, muscleFills, muscleHits

## Knowledge Gaps
- **84466 isolated node(s):** `_blurTop`, `_pillSpace`, `_firstAwardWait`, `_nextAwardWait`, `_lastRoute` (+84461 more)
  These have ≤1 connection - possible missing edges or undocumented components.
- **7 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `_` connect `nutrition_art.dart` to `dart:math`, `Map`, `glass.dart`, `package:flutter/material.dart`, `List`, `recovery_player.dart`?**
  _High betweenness centrality (0.011) - this node is a cross-community bridge._
- **Why does `AppLocalizations` connect `AppLocalizations` to `app_localizations.dart`, `AppLocalizationsZh`, `l10n.dart`?**
  _High betweenness centrality (0.003) - this node is a cross-community bridge._
- **Why does `_` connect `_` to `recovery_player.dart`, `List`, `live_recovery.dart`, `live_workout.dart`?**
  _High betweenness centrality (0.000) - this node is a cross-community bridge._
- **What connects `_blurTop`, `_pillSpace`, `_firstAwardWait` to the rest of the system?**
  _84466 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `app_localizations.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.0005842827928717499 - nodes in this community are weakly interconnected._
- **Should `app_localizations_ar.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.0005896226415094339 - nodes in this community are weakly interconnected._
- **Should `app_localizations_bn.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.0005896226415094339 - nodes in this community are weakly interconnected._