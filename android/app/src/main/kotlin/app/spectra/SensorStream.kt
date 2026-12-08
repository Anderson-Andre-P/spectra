package app.spectra

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Handler
import android.os.Looper
import app.spectra.device.safe
import app.spectra.device.sensorKeys
import io.flutter.plugin.common.EventChannel

/** Streams the latest value of every available sensor about every 500 ms. */
class SensorStream(context: Context) : EventChannel.StreamHandler, SensorEventListener {
    private val manager = context.getSystemService(Context.SENSOR_SERVICE) as? SensorManager
    private val handler = Handler(Looper.getMainLooper())
    private val latest = HashMap<String, List<Double>>()
    private val keyByType = sensorKeys.entries.associate { it.value to it.key }
    private var sink: EventChannel.EventSink? = null

    private val ticker = object : Runnable {
        override fun run() {
            val s = sink ?: return
            if (latest.isNotEmpty()) s.success(HashMap<String, Any?>(latest))
            handler.postDelayed(this, INTERVAL_MS)
        }
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        sink = events
        sensorKeys.values.forEach { type ->
            safe {
                manager?.getDefaultSensor(type)?.let {
                    manager.registerListener(this, it, SensorManager.SENSOR_DELAY_UI)
                }
            }
        }
        handler.postDelayed(ticker, INTERVAL_MS)
    }

    override fun onCancel(arguments: Any?) {
        handler.removeCallbacks(ticker)
        safe { manager?.unregisterListener(this) }
        sink = null
        latest.clear()
    }

    override fun onSensorChanged(event: SensorEvent) {
        val key = keyByType[event.sensor.type] ?: return
        val n = when (event.sensor.type) {
            Sensor.TYPE_ACCELEROMETER, Sensor.TYPE_GYROSCOPE,
            Sensor.TYPE_MAGNETIC_FIELD, Sensor.TYPE_GRAVITY -> 3
            else -> 1
        }
        latest[key] = (0 until n).map { event.values[it].toDouble() }
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) = Unit

    private companion object {
        const val INTERVAL_MS = 500L
    }
}
