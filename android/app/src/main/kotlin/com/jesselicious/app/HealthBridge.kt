package com.jesselicious.app

import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.health.connect.AggregateRecordsGroupedByPeriodResponse
import android.health.connect.AggregateRecordsRequest
import android.health.connect.AggregateRecordsResponse
import android.health.connect.HealthConnectException
import android.health.connect.HealthConnectManager
import android.health.connect.HealthPermissions
import android.health.connect.InsertRecordsResponse
import android.health.connect.RecordIdFilter
import android.health.connect.LocalTimeRangeFilter
import android.health.connect.ReadRecordsRequestUsingFilters
import android.health.connect.ReadRecordsResponse
import android.health.connect.TimeInstantRangeFilter
import android.health.connect.datatypes.ActiveCaloriesBurnedRecord
import android.health.connect.datatypes.AggregationType
import android.health.connect.datatypes.BloodPressureRecord
import android.health.connect.datatypes.BodyTemperatureRecord
import android.health.connect.datatypes.CervicalMucusRecord
import android.health.connect.datatypes.DistanceRecord
import android.health.connect.datatypes.ElevationGainedRecord
import android.health.connect.datatypes.ExerciseSessionRecord
import android.health.connect.datatypes.ExerciseSessionType
import android.health.connect.datatypes.FloorsClimbedRecord
import android.health.connect.datatypes.HeartRateRecord
import android.health.connect.datatypes.HeartRateVariabilityRmssdRecord
import android.health.connect.datatypes.Metadata
import android.health.connect.datatypes.MenstruationFlowRecord
import android.health.connect.datatypes.MenstruationPeriodRecord
import android.health.connect.datatypes.OxygenSaturationRecord
import android.health.connect.datatypes.Record
import android.health.connect.datatypes.RespiratoryRateRecord
import android.health.connect.datatypes.SleepSessionRecord
import android.health.connect.datatypes.SkinTemperatureRecord
import android.health.connect.datatypes.StepsRecord
import android.health.connect.datatypes.TotalCaloriesBurnedRecord
import android.health.connect.datatypes.Vo2MaxRecord
import android.health.connect.datatypes.WeightRecord
import android.os.Build
import android.os.OutcomeReceiver
import androidx.annotation.RequiresApi
import io.flutter.plugin.common.MethodChannel
import java.time.Instant
import java.time.LocalDateTime
import java.time.Period
import java.time.ZoneId
import java.util.concurrent.atomic.AtomicBoolean
import java.util.concurrent.atomic.AtomicInteger

object HealthBridge {
    const val CHANNEL = "jesselicious/health"
    private const val REQUEST_CODE = 4271
    private var pending: MethodChannel.Result? = null
    var channel: MethodChannel? = null

    private val supported get() = Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE

    private const val MAX_ROWS = 20000

    private val metrics = mapOf(
        "hrv" to "android.permission.health.READ_HEART_RATE_VARIABILITY",
        "vo2Max" to "android.permission.health.READ_VO2_MAX",
        "spo2" to "android.permission.health.READ_OXYGEN_SATURATION",
        "respiration" to "android.permission.health.READ_RESPIRATORY_RATE",
        "bloodPressure" to "android.permission.health.READ_BLOOD_PRESSURE",
        "temperature" to "android.permission.health.READ_BODY_TEMPERATURE",
        "skinTemperatureDelta" to "android.permission.health.READ_SKIN_TEMPERATURE",
        "sleep" to "android.permission.health.READ_SLEEP",
        "deepSleep" to "android.permission.health.READ_SLEEP",
        "remSleep" to "android.permission.health.READ_SLEEP",
        "distance" to "android.permission.health.READ_DISTANCE",
        "floors" to "android.permission.health.READ_FLOORS_CLIMBED",
        "elevation" to "android.permission.health.READ_ELEVATION_GAINED",
        "activeKcal" to "android.permission.health.READ_ACTIVE_CALORIES_BURNED",
        "workoutHr" to "android.permission.health.READ_HEART_RATE",
        "totalKcal" to "android.permission.health.READ_TOTAL_CALORIES_BURNED",
        "weight" to "android.permission.health.READ_WEIGHT",
        "writeWorkouts" to "android.permission.health.WRITE_EXERCISE",
        "menstruation" to "android.permission.health.READ_MENSTRUATION",
        "writeMenstruation" to "android.permission.health.WRITE_MENSTRUATION",
        "cervicalMucus" to "android.permission.health.READ_CERVICAL_MUCUS",
        "writeCervicalMucus" to "android.permission.health.WRITE_CERVICAL_MUCUS",
        "steps" to "android.permission.health.READ_STEPS",
    )

    private val sessionTypes = mapOf(
        "strength" to ExerciseSessionType.EXERCISE_SESSION_TYPE_STRENGTH_TRAINING,
        "running" to ExerciseSessionType.EXERCISE_SESSION_TYPE_RUNNING,
        "treadmill" to ExerciseSessionType.EXERCISE_SESSION_TYPE_RUNNING_TREADMILL,
        "walking" to ExerciseSessionType.EXERCISE_SESSION_TYPE_WALKING,
        "biking" to ExerciseSessionType.EXERCISE_SESSION_TYPE_BIKING,
        "stationaryBike" to ExerciseSessionType.EXERCISE_SESSION_TYPE_BIKING_STATIONARY,
        "rowing" to ExerciseSessionType.EXERCISE_SESSION_TYPE_ROWING_MACHINE,
        "elliptical" to ExerciseSessionType.EXERCISE_SESSION_TYPE_ELLIPTICAL,
        "stairs" to ExerciseSessionType.EXERCISE_SESSION_TYPE_STAIR_CLIMBING_MACHINE,
        "swimming" to ExerciseSessionType.EXERCISE_SESSION_TYPE_SWIMMING_POOL,
        "hiit" to ExerciseSessionType.EXERCISE_SESSION_TYPE_HIGH_INTENSITY_INTERVAL_TRAINING,
        "calisthenics" to ExerciseSessionType.EXERCISE_SESSION_TYPE_CALISTHENICS,
        "yoga" to ExerciseSessionType.EXERCISE_SESSION_TYPE_YOGA,
        "stretching" to ExerciseSessionType.EXERCISE_SESSION_TYPE_STRETCHING,
        "football" to ExerciseSessionType.EXERCISE_SESSION_TYPE_SOCCER,
        "basketball" to ExerciseSessionType.EXERCISE_SESSION_TYPE_BASKETBALL,
        "volleyball" to ExerciseSessionType.EXERCISE_SESSION_TYPE_VOLLEYBALL,
        "tennis" to ExerciseSessionType.EXERCISE_SESSION_TYPE_TENNIS,
        "padel" to ExerciseSessionType.EXERCISE_SESSION_TYPE_RACQUETBALL,
        "badminton" to ExerciseSessionType.EXERCISE_SESSION_TYPE_BADMINTON,
        "squash" to ExerciseSessionType.EXERCISE_SESSION_TYPE_SQUASH,
        "table-tennis" to ExerciseSessionType.EXERCISE_SESSION_TYPE_TABLE_TENNIS,
        "handball" to ExerciseSessionType.EXERCISE_SESSION_TYPE_HANDBALL,
        "rugby" to ExerciseSessionType.EXERCISE_SESSION_TYPE_RUGBY,
        "boxing" to ExerciseSessionType.EXERCISE_SESSION_TYPE_BOXING,
        "martial-arts" to ExerciseSessionType.EXERCISE_SESSION_TYPE_MARTIAL_ARTS,
        "climbing" to ExerciseSessionType.EXERCISE_SESSION_TYPE_ROCK_CLIMBING,
        "skiing" to ExerciseSessionType.EXERCISE_SESSION_TYPE_SKIING,
        "surfing" to ExerciseSessionType.EXERCISE_SESSION_TYPE_SURFING,
        "dance" to ExerciseSessionType.EXERCISE_SESSION_TYPE_DANCING,
        "golf" to ExerciseSessionType.EXERCISE_SESSION_TYPE_GOLF,
    )

    fun attach(activity: Activity, channel: MethodChannel) {
        this.channel = channel
        channel.setMethodCallHandler { call, result ->
            if (call.method == "takeUsage") {
                result.success(takeUsage(activity.intent))
                return@setMethodCallHandler
            }
            if (!supported) {
                result.success(if (call.method == "status") "unsupported" else null)
                return@setMethodCallHandler
            }
            when (call.method) {
                "status" -> result.success(status(activity))
                "request" -> request(activity, result)
                "openSettings" -> result.success(openSettings(activity))
                "readSteps" -> readSteps(activity, call.argument<List<List<Number>>>("ranges").orEmpty(), result)
                "metricsGranted" -> result.success(metricsGranted(activity))
                "requestMetrics" -> requestMetrics(activity, call.argument<List<String>>("metrics").orEmpty(), result)
                "readMetric" -> readMetric(
                    activity,
                    call.argument<String>("metric").orEmpty(),
                    call.argument<Number>("from")?.toLong() ?: 0L,
                    call.argument<Number>("to")?.toLong() ?: 0L,
                    result,
                )
                "readPeriods" -> readPeriods(
                    activity,
                    call.argument<Number>("from")?.toLong() ?: 0L,
                    call.argument<Number>("to")?.toLong() ?: 0L,
                    result,
                )
                "readPeriodDetails" -> readPeriodDetails(
                    activity,
                    call.argument<Number>("from")?.toLong() ?: 0L,
                    call.argument<Number>("to")?.toLong() ?: 0L,
                    result,
                )
                "writePeriod" -> writePeriod(
                    activity,
                    call.argument<String>("id").orEmpty(),
                    call.argument<Number>("start")?.toLong() ?: 0L,
                    call.argument<Number>("end")?.toLong() ?: 0L,
                    result,
                )
                "writePeriodDetail" -> writePeriodDetail(
                    activity,
                    call.argument<String>("id").orEmpty(),
                    call.argument<Number>("date")?.toLong() ?: 0L,
                    call.argument<String>("kind").orEmpty(),
                    call.argument<String>("value").orEmpty(),
                    result,
                )
                "writeWorkout" -> writeWorkout(
                    activity,
                    call.argument<String>("id").orEmpty(),
                    call.argument<Number>("start")?.toLong() ?: 0L,
                    call.argument<Number>("end")?.toLong() ?: 0L,
                    call.argument<String>("type").orEmpty(),
                    call.argument<String>("title").orEmpty(),
                    call.argument<String>("notes").orEmpty(),
                    call.argument<Boolean>("manual") ?: false,
                    result,
                )
                "deleteWorkout" -> deleteWorkout(activity, call.argument<String>("id").orEmpty(), result)
                else -> result.notImplemented()
            }
        }
    }

    fun onPermissionResult(requestCode: Int, results: IntArray): Boolean {
        if (requestCode != REQUEST_CODE) return false
        val result = pending ?: return true
        pending = null
        result.success(results.isNotEmpty() && results.all { it == PackageManager.PERMISSION_GRANTED })
        return true
    }

    fun takeUsage(intent: Intent?): Boolean {
        if (intent?.action != Intent.ACTION_VIEW_PERMISSION_USAGE) return false
        intent.action = Intent.ACTION_MAIN
        return true
    }

    @RequiresApi(Build.VERSION_CODES.UPSIDE_DOWN_CAKE)
    private fun status(activity: Activity): String = when {
        activity.getSystemService(HealthConnectManager::class.java) == null -> "unsupported"
        activity.checkSelfPermission(HealthPermissions.READ_STEPS) == PackageManager.PERMISSION_GRANTED -> "granted"
        else -> "denied"
    }

    @RequiresApi(Build.VERSION_CODES.UPSIDE_DOWN_CAKE)
    private fun request(activity: Activity, result: MethodChannel.Result) {
        if (status(activity) == "granted") return result.success(true)
        pending?.success(false)
        pending = result
        activity.requestPermissions(arrayOf(HealthPermissions.READ_STEPS), REQUEST_CODE)
    }

    private fun metricsGranted(activity: Activity): List<String> =
        metrics.filterValues { activity.checkSelfPermission(it) == PackageManager.PERMISSION_GRANTED }.keys.toList()

    @RequiresApi(Build.VERSION_CODES.UPSIDE_DOWN_CAKE)
    private fun requestMetrics(activity: Activity, keys: List<String>, result: MethodChannel.Result) {
        if (activity.getSystemService(HealthConnectManager::class.java) == null) return result.success(false)
        val wanted = keys.mapNotNull { metrics[it] }
            .filter { activity.checkSelfPermission(it) != PackageManager.PERMISSION_GRANTED }
            .distinct()
        if (wanted.isEmpty()) return result.success(keys.all { it in metrics })
        pending?.success(false)
        pending = result
        activity.requestPermissions(wanted.toTypedArray(), REQUEST_CODE)
    }

    @RequiresApi(Build.VERSION_CODES.UPSIDE_DOWN_CAKE)
    private fun canWrite(activity: Activity): HealthConnectManager? {
        val manager = activity.getSystemService(HealthConnectManager::class.java) ?: return null
        val granted = activity.checkSelfPermission(metrics.getValue("writeWorkouts")) == PackageManager.PERMISSION_GRANTED
        return if (granted) manager else null
    }

    @RequiresApi(Build.VERSION_CODES.UPSIDE_DOWN_CAKE)
    private fun writeWorkout(
        activity: Activity,
        id: String,
        start: Long,
        end: Long,
        type: String,
        title: String,
        notes: String,
        manual: Boolean,
        result: MethodChannel.Result,
    ) {
        val manager = canWrite(activity)
        if (manager == null || id.isEmpty() || end <= start) return result.success(false)
        try {
            val metadata = Metadata.Builder()
                .setClientRecordId(id)
                .setClientRecordVersion(System.currentTimeMillis())
                .setRecordingMethod(
                    if (manual) Metadata.RECORDING_METHOD_MANUAL_ENTRY else Metadata.RECORDING_METHOD_ACTIVELY_RECORDED,
                )
                .build()
            val record = ExerciseSessionRecord.Builder(
                metadata,
                Instant.ofEpochMilli(start),
                Instant.ofEpochMilli(end),
                sessionTypes[type] ?: ExerciseSessionType.EXERCISE_SESSION_TYPE_OTHER_WORKOUT,
            ).apply {
                if (title.isNotEmpty()) setTitle(title)
                if (notes.isNotEmpty()) setNotes(notes)
            }.build()
            manager.insertRecords(
                listOf(record),
                activity.mainExecutor,
                object : OutcomeReceiver<InsertRecordsResponse, HealthConnectException> {
                    override fun onResult(response: InsertRecordsResponse) = result.success(true)

                    override fun onError(error: HealthConnectException) = result.success(false)
                },
            )
        } catch (e: Exception) {
            result.success(false)
        }
    }

    @RequiresApi(Build.VERSION_CODES.UPSIDE_DOWN_CAKE)
    private fun readPeriods(activity: Activity, from: Long, to: Long, result: MethodChannel.Result) {
        val manager = activity.getSystemService(HealthConnectManager::class.java)
        if (manager == null || to <= from ||
            activity.checkSelfPermission(metrics.getValue("menstruation")) != PackageManager.PERMISSION_GRANTED
        ) return result.success(null)
        val filter = TimeInstantRangeFilter.Builder()
            .setStartTime(Instant.ofEpochMilli(from))
            .setEndTime(Instant.ofEpochMilli(to))
            .build()
        val rows = mutableListOf<Map<String, Any>>()
        fun page(token: Long?) {
            val builder = ReadRecordsRequestUsingFilters.Builder(MenstruationPeriodRecord::class.java)
                .setTimeRangeFilter(filter)
                .setPageSize(1000)
            if (token != null) builder.setPageToken(token)
            try {
                manager.readRecords(
                    builder.build(),
                    activity.mainExecutor,
                    object : OutcomeReceiver<ReadRecordsResponse<MenstruationPeriodRecord>, HealthConnectException> {
                        override fun onResult(response: ReadRecordsResponse<MenstruationPeriodRecord>) {
                            response.records
                                .filter { it.metadata.dataOrigin.packageName != activity.packageName }
                                .forEach { record ->
                                    rows.add(
                                        mapOf(
                                            "id" to record.metadata.id,
                                            "start" to record.startTime.toEpochMilli(),
                                            "end" to record.endTime.toEpochMilli(),
                                        ),
                                    )
                                }
                            val next = response.nextPageToken
                            if (next != -1L && rows.size < MAX_ROWS) page(next) else result.success(rows)
                        }

                        override fun onError(error: HealthConnectException) {
                            result.success(if (rows.isEmpty()) null else rows)
                        }
                    },
                )
            } catch (e: Exception) {
                result.success(if (rows.isEmpty()) null else rows)
            }
        }
        page(null)
    }

    @RequiresApi(Build.VERSION_CODES.UPSIDE_DOWN_CAKE)
    private fun readPeriodDetails(activity: Activity, from: Long, to: Long, result: MethodChannel.Result) {
        val manager = activity.getSystemService(HealthConnectManager::class.java)
        if (manager == null || to <= from) return result.success(null)
        val canReadFlow = activity.checkSelfPermission(metrics.getValue("menstruation")) == PackageManager.PERMISSION_GRANTED
        val canReadMucus = activity.checkSelfPermission(metrics.getValue("cervicalMucus")) == PackageManager.PERMISSION_GRANTED
        if (!canReadFlow && !canReadMucus) return result.success(emptyList<Map<String, Any>>())
        val filter = TimeInstantRangeFilter.Builder()
            .setStartTime(Instant.ofEpochMilli(from))
            .setEndTime(Instant.ofEpochMilli(to))
            .build()
        val rows = mutableListOf<Map<String, Any>>()

        fun readMucus() {
            if (!canReadMucus) return result.success(rows)
            fun page(token: Long?) {
                val builder = ReadRecordsRequestUsingFilters.Builder(CervicalMucusRecord::class.java)
                    .setTimeRangeFilter(filter)
                    .setPageSize(1000)
                if (token != null) builder.setPageToken(token)
                try {
                    manager.readRecords(
                        builder.build(),
                        activity.mainExecutor,
                        object : OutcomeReceiver<ReadRecordsResponse<CervicalMucusRecord>, HealthConnectException> {
                            override fun onResult(response: ReadRecordsResponse<CervicalMucusRecord>) {
                                response.records
                                    .filter { it.metadata.dataOrigin.packageName != activity.packageName }
                                    .forEach { record ->
                                        val appearance = when (record.appearance) {
                                            CervicalMucusRecord.CervicalMucusAppearance.APPEARANCE_DRY -> "dry"
                                            CervicalMucusRecord.CervicalMucusAppearance.APPEARANCE_STICKY -> "sticky"
                                            CervicalMucusRecord.CervicalMucusAppearance.APPEARANCE_CREAMY -> "creamy"
                                            CervicalMucusRecord.CervicalMucusAppearance.APPEARANCE_WATERY -> "watery"
                                            CervicalMucusRecord.CervicalMucusAppearance.APPEARANCE_EGG_WHITE -> "eggWhite"
                                            else -> "unknown"
                                        }
                                        if (appearance != "unknown") {
                                            rows.add(
                                                mapOf(
                                                    "id" to record.metadata.id,
                                                    "date" to record.time.toEpochMilli(),
                                                    "kind" to "cervicalMucus",
                                                    "value" to appearance,
                                                ),
                                            )
                                        }
                                    }
                                val next = response.nextPageToken
                                if (next != -1L && rows.size < MAX_ROWS) page(next) else result.success(rows)
                            }

                            override fun onError(error: HealthConnectException) {
                                result.success(if (rows.isEmpty()) null else rows)
                            }
                        },
                    )
                } catch (e: Exception) {
                    result.success(if (rows.isEmpty()) null else rows)
                }
            }
            page(null)
        }

        fun readFlow() {
            if (!canReadFlow) return readMucus()
            fun page(token: Long?) {
                val builder = ReadRecordsRequestUsingFilters.Builder(MenstruationFlowRecord::class.java)
                    .setTimeRangeFilter(filter)
                    .setPageSize(1000)
                if (token != null) builder.setPageToken(token)
                try {
                    manager.readRecords(
                        builder.build(),
                        activity.mainExecutor,
                        object : OutcomeReceiver<ReadRecordsResponse<MenstruationFlowRecord>, HealthConnectException> {
                            override fun onResult(response: ReadRecordsResponse<MenstruationFlowRecord>) {
                                response.records
                                    .filter { it.metadata.dataOrigin.packageName != activity.packageName }
                                    .forEach { record ->
                                        val flow = when (record.flow) {
                                            MenstruationFlowRecord.MenstruationFlowType.FLOW_LIGHT -> "light"
                                            MenstruationFlowRecord.MenstruationFlowType.FLOW_MEDIUM -> "medium"
                                            MenstruationFlowRecord.MenstruationFlowType.FLOW_HEAVY -> "heavy"
                                            else -> "unknown"
                                        }
                                        if (flow != "unknown") {
                                            rows.add(
                                                mapOf(
                                                    "id" to record.metadata.id,
                                                    "date" to record.time.toEpochMilli(),
                                                    "kind" to "flow",
                                                    "value" to flow,
                                                ),
                                            )
                                        }
                                    }
                                val next = response.nextPageToken
                                if (next != -1L && rows.size < MAX_ROWS) page(next) else readMucus()
                            }

                            override fun onError(error: HealthConnectException) = readMucus()
                        },
                    )
                } catch (e: Exception) {
                    readMucus()
                }
            }
            page(null)
        }

        readFlow()
    }

    @RequiresApi(Build.VERSION_CODES.UPSIDE_DOWN_CAKE)
    private fun writePeriod(activity: Activity, id: String, start: Long, end: Long, result: MethodChannel.Result) {
        val manager = activity.getSystemService(HealthConnectManager::class.java)
        if (manager == null || id.isEmpty() || end <= start ||
            activity.checkSelfPermission(metrics.getValue("writeMenstruation")) != PackageManager.PERMISSION_GRANTED
        ) return result.success(false)
        try {
            val metadata = Metadata.Builder()
                .setClientRecordId(id)
                .setClientRecordVersion(System.currentTimeMillis())
                .setRecordingMethod(Metadata.RECORDING_METHOD_MANUAL_ENTRY)
                .build()
            val startInstant = Instant.ofEpochMilli(start)
            val endInstant = Instant.ofEpochMilli(end)
            val zone = ZoneId.systemDefault()
            val record = MenstruationPeriodRecord.Builder(metadata, startInstant, endInstant)
                .setStartZoneOffset(zone.rules.getOffset(startInstant))
                .setEndZoneOffset(zone.rules.getOffset(endInstant))
                .build()
            manager.insertRecords(
                listOf(record),
                activity.mainExecutor,
                object : OutcomeReceiver<InsertRecordsResponse, HealthConnectException> {
                    override fun onResult(response: InsertRecordsResponse) = result.success(true)

                    override fun onError(error: HealthConnectException) = result.success(false)
                },
            )
        } catch (e: Exception) {
            result.success(false)
        }
    }

    @RequiresApi(Build.VERSION_CODES.UPSIDE_DOWN_CAKE)
    private fun writePeriodDetail(
        activity: Activity,
        id: String,
        date: Long,
        kind: String,
        value: String,
        result: MethodChannel.Result,
    ) {
        val manager = activity.getSystemService(HealthConnectManager::class.java)
        val permission = when (kind) {
            "flow" -> metrics.getValue("writeMenstruation")
            "cervicalMucus" -> metrics.getValue("writeCervicalMucus")
            else -> return result.success(false)
        }
        if (manager == null || id.isEmpty() ||
            activity.checkSelfPermission(permission) != PackageManager.PERMISSION_GRANTED
        ) return result.success(false)
        try {
            val metadata = Metadata.Builder()
                .setClientRecordId(id)
                .setClientRecordVersion(System.currentTimeMillis())
                .setRecordingMethod(Metadata.RECORDING_METHOD_MANUAL_ENTRY)
                .build()
            val instant = Instant.ofEpochMilli(date)
            val record: Record = when (kind) {
                "flow" -> {
                    val flow = when (value) {
                        "light" -> MenstruationFlowRecord.MenstruationFlowType.FLOW_LIGHT
                        "medium" -> MenstruationFlowRecord.MenstruationFlowType.FLOW_MEDIUM
                        "heavy" -> MenstruationFlowRecord.MenstruationFlowType.FLOW_HEAVY
                        else -> return result.success(false)
                    }
                    MenstruationFlowRecord.Builder(metadata, instant, flow).build()
                }
                else -> {
                    val appearance = when (value) {
                        "dry" -> CervicalMucusRecord.CervicalMucusAppearance.APPEARANCE_DRY
                        "sticky" -> CervicalMucusRecord.CervicalMucusAppearance.APPEARANCE_STICKY
                        "creamy" -> CervicalMucusRecord.CervicalMucusAppearance.APPEARANCE_CREAMY
                        "watery" -> CervicalMucusRecord.CervicalMucusAppearance.APPEARANCE_WATERY
                        "eggWhite" -> CervicalMucusRecord.CervicalMucusAppearance.APPEARANCE_EGG_WHITE
                        else -> return result.success(false)
                    }
                    CervicalMucusRecord.Builder(
                        metadata,
                        instant,
                        CervicalMucusRecord.CervicalMucusSensation.SENSATION_UNKNOWN,
                        appearance,
                    ).build()
                }
            }
            manager.insertRecords(
                listOf(record),
                activity.mainExecutor,
                object : OutcomeReceiver<InsertRecordsResponse, HealthConnectException> {
                    override fun onResult(response: InsertRecordsResponse) = result.success(true)

                    override fun onError(error: HealthConnectException) = result.success(false)
                },
            )
        } catch (e: Exception) {
            result.success(false)
        }
    }

    @RequiresApi(Build.VERSION_CODES.UPSIDE_DOWN_CAKE)
    private fun deleteWorkout(activity: Activity, id: String, result: MethodChannel.Result) {
        val manager = canWrite(activity)
        if (manager == null || id.isEmpty()) return result.success(false)
        try {
            manager.deleteRecords(
                listOf(RecordIdFilter.fromClientRecordId(ExerciseSessionRecord::class.java, id)),
                activity.mainExecutor,
                object : OutcomeReceiver<Void, HealthConnectException> {
                    override fun onResult(response: Void?) = result.success(true)

                    override fun onError(error: HealthConnectException) = result.success(false)
                },
            )
        } catch (e: Exception) {
            result.success(false)
        }
    }

    @RequiresApi(Build.VERSION_CODES.UPSIDE_DOWN_CAKE)
    private fun readMetric(activity: Activity, key: String, from: Long, to: Long, result: MethodChannel.Result) {
        val manager = activity.getSystemService(HealthConnectManager::class.java)
        val permission = metrics[key]
        if (manager == null || permission == null || to <= from ||
            activity.checkSelfPermission(permission) != PackageManager.PERMISSION_GRANTED
        ) {
            return result.success(null)
        }
        val reader = Reader(activity, manager, from, to, result)
        when (key) {
            "vo2Max" -> reader.records(Vo2MaxRecord::class.java) {
                listOf(it.time.toEpochMilli().toDouble(), it.vo2MillilitersPerMinuteKilogram)
            }
            "distance" -> reader.daily(DistanceRecord.DISTANCE_TOTAL) { it.inMeters }
            "floors" -> reader.daily(FloorsClimbedRecord.FLOORS_CLIMBED_TOTAL) { it }
            "elevation" -> reader.daily(ElevationGainedRecord.ELEVATION_GAINED_TOTAL) { it.inMeters }
            "activeKcal" -> reader.daily(ActiveCaloriesBurnedRecord.ACTIVE_CALORIES_TOTAL) { it.inCalories / 1000 }
            "hrv" -> reader.records(HeartRateVariabilityRmssdRecord::class.java) {
                listOf(it.time.toEpochMilli().toDouble(), it.heartRateVariabilityMillis)
            }
            "spo2" -> reader.records(OxygenSaturationRecord::class.java) {
                listOf(it.time.toEpochMilli().toDouble(), it.percentage.value)
            }
            "respiration" -> reader.records(RespiratoryRateRecord::class.java) {
                listOf(it.time.toEpochMilli().toDouble(), it.rate)
            }
            "bloodPressure" -> reader.records(BloodPressureRecord::class.java) {
                listOf(
                    it.time.toEpochMilli().toDouble(),
                    it.systolic.inMillimetersOfMercury,
                    it.diastolic.inMillimetersOfMercury,
                )
            }
            "temperature" -> reader.records(BodyTemperatureRecord::class.java) {
                listOf(it.time.toEpochMilli().toDouble(), it.temperature.inCelsius)
            }
            "workoutHr" -> reader.flat(HeartRateRecord::class.java) { record ->
                record.samples.map { listOf(it.time.toEpochMilli().toDouble(), it.beatsPerMinute.toDouble()) }
            }
            "skinTemperatureDelta" -> reader.daily(SkinTemperatureRecord.SKIN_TEMPERATURE_DELTA_AVG) {
                it.inCelsius
            }
            "weight" -> reader.records(WeightRecord::class.java) {
                listOf(it.time.toEpochMilli().toDouble(), it.weight.inGrams / 1000.0)
            }
            "sleep" -> reader.records(SleepSessionRecord::class.java) {
                val start = it.startTime.toEpochMilli()
                val end = it.endTime.toEpochMilli()
                listOf(end.toDouble(), (end - start) / 60000.0)
            }
            "deepSleep" -> reader.flat(SleepSessionRecord::class.java) { record ->
                record.stages
                    .filter { it.type == SleepSessionRecord.StageType.STAGE_TYPE_SLEEPING_DEEP }
                    .map {
                        listOf(
                            it.endTime.toEpochMilli().toDouble(),
                            (it.endTime.toEpochMilli() - it.startTime.toEpochMilli()) / 60000.0,
                        )
                    }
            }
            "remSleep" -> reader.flat(SleepSessionRecord::class.java) { record ->
                record.stages
                    .filter { it.type == SleepSessionRecord.StageType.STAGE_TYPE_SLEEPING_REM }
                    .map {
                        listOf(
                            it.endTime.toEpochMilli().toDouble(),
                            (it.endTime.toEpochMilli() - it.startTime.toEpochMilli()) / 60000.0,
                        )
                    }
            }
            "totalKcal" -> reader.daily(TotalCaloriesBurnedRecord.ENERGY_TOTAL) { it.inCalories / 1000 }
            else -> result.success(null)
        }
    }

    @RequiresApi(Build.VERSION_CODES.UPSIDE_DOWN_CAKE)
    private class Reader(
        val activity: Activity,
        val manager: HealthConnectManager,
        val from: Long,
        val to: Long,
        val result: MethodChannel.Result,
    ) {
        fun <T> daily(type: AggregationType<T>, value: (T) -> Double) {
            val zone = ZoneId.systemDefault()
            val filter = LocalTimeRangeFilter.Builder()
                .setStartTime(LocalDateTime.ofInstant(Instant.ofEpochMilli(from), zone))
                .setEndTime(LocalDateTime.ofInstant(Instant.ofEpochMilli(to), zone))
                .build()
            val request = AggregateRecordsRequest.Builder<T>(filter).addAggregationType(type).build()
            try {
                manager.aggregateGroupByPeriod(
                    request,
                    Period.ofDays(1),
                    activity.mainExecutor,
                    object : OutcomeReceiver<List<AggregateRecordsGroupedByPeriodResponse<T>>, HealthConnectException> {
                        override fun onResult(groups: List<AggregateRecordsGroupedByPeriodResponse<T>>) {
                            result.success(
                                groups.mapNotNull { g ->
                                    val v: T = g.get(type) ?: return@mapNotNull null
                                    listOf(g.startTime.atZone(zone).toInstant().toEpochMilli().toDouble(), value(v))
                                },
                            )
                        }

                        override fun onError(error: HealthConnectException) {
                            result.success(null)
                        }
                    },
                )
            } catch (e: Exception) {
                result.success(null)
            }
        }

        fun <T : Record> records(type: Class<T>, row: (T) -> List<Double>) = flat(type) { listOf(row(it)) }

        fun <T : Record> flat(type: Class<T>, rowsOf: (T) -> List<List<Double>>) {
            val filter = TimeInstantRangeFilter.Builder()
                .setStartTime(Instant.ofEpochMilli(from))
                .setEndTime(Instant.ofEpochMilli(to))
                .build()
            val rows = mutableListOf<List<Double>>()
            fun page(token: Long?) {
                val builder = ReadRecordsRequestUsingFilters.Builder(type)
                    .setTimeRangeFilter(filter)
                    .setPageSize(1000)
                if (token != null) builder.setPageToken(token)
                try {
                    manager.readRecords(
                        builder.build(),
                        activity.mainExecutor,
                        object : OutcomeReceiver<ReadRecordsResponse<T>, HealthConnectException> {
                            override fun onResult(response: ReadRecordsResponse<T>) {
                                response.records.forEach { rows.addAll(rowsOf(it)) }
                                val next = response.nextPageToken
                                if (next != -1L && rows.size < MAX_ROWS) page(next) else result.success(rows)
                            }

                            override fun onError(error: HealthConnectException) {
                                result.success(if (rows.isEmpty()) null else rows)
                            }
                        },
                    )
                } catch (e: Exception) {
                    result.success(if (rows.isEmpty()) null else rows)
                }
            }
            page(null)
        }
    }

    @RequiresApi(Build.VERSION_CODES.UPSIDE_DOWN_CAKE)
    private fun openSettings(activity: Activity): Boolean {
        val tries = listOf(
            Intent(HealthConnectManager.ACTION_MANAGE_HEALTH_PERMISSIONS)
                .putExtra(Intent.EXTRA_PACKAGE_NAME, activity.packageName),
            Intent("android.health.connect.action.HEALTH_HOME_SETTINGS"),
            Intent(android.provider.Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
                .setData(android.net.Uri.fromParts("package", activity.packageName, null)),
        )
        for (intent in tries) {
            try {
                activity.startActivity(intent)
                return true
            } catch (e: Exception) {
            }
        }
        return false
    }

    @RequiresApi(Build.VERSION_CODES.UPSIDE_DOWN_CAKE)
    private fun readSteps(activity: Activity, ranges: List<List<Number>>, result: MethodChannel.Result) {
        val manager = activity.getSystemService(HealthConnectManager::class.java)
        if (manager == null || ranges.isEmpty() || status(activity) != "granted") return result.success(null)
        val counts = LongArray(ranges.size)
        val left = AtomicInteger(ranges.size)
        val failed = AtomicBoolean(false)
        fun finish() {
            if (left.decrementAndGet() == 0) result.success(if (failed.get()) null else counts.toList())
        }
        ranges.forEachIndexed { i, range ->
            val filter = TimeInstantRangeFilter.Builder()
                .setStartTime(Instant.ofEpochMilli(range[0].toLong()))
                .setEndTime(Instant.ofEpochMilli(range[1].toLong()))
                .build()
            val request = AggregateRecordsRequest.Builder<Long>(filter)
                .addAggregationType(StepsRecord.STEPS_COUNT_TOTAL)
                .build()
            try {
                manager.aggregate(
                    request,
                    activity.mainExecutor,
                    object : OutcomeReceiver<AggregateRecordsResponse<Long>, HealthConnectException> {
                        override fun onResult(response: AggregateRecordsResponse<Long>) {
                            counts[i] = response.get(StepsRecord.STEPS_COUNT_TOTAL) ?: 0L
                            finish()
                        }

                        override fun onError(error: HealthConnectException) {
                            failed.set(true)
                            finish()
                        }
                    },
                )
            } catch (e: Exception) {
                failed.set(true)
                finish()
            }
        }
    }
}
