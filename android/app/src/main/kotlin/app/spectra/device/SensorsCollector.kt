package app.spectra.device

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorManager

/** Sensor type keys shared by the `sensors` section and the live stream. */
val sensorKeys: Map<String, Int> = mapOf(
    "accelerometer" to Sensor.TYPE_ACCELEROMETER,
    "gyroscope" to Sensor.TYPE_GYROSCOPE,
    "magnetometer" to Sensor.TYPE_MAGNETIC_FIELD,
    "light" to Sensor.TYPE_LIGHT,
    "proximity" to Sensor.TYPE_PROXIMITY,
    "barometer" to Sensor.TYPE_PRESSURE,
    "ambientTemperature" to Sensor.TYPE_AMBIENT_TEMPERATURE,
    "gravity" to Sensor.TYPE_GRAVITY,
    "stepCounter" to Sensor.TYPE_STEP_COUNTER,
)

class SensorsCollector(private val context: Context) {
    fun read(): Map<String, Any?> {
        val sm = context.getSystemService(Context.SENSOR_SERVICE) as? SensorManager
        return mapOf(
            "total" to safe { sm?.getSensorList(Sensor.TYPE_ALL)?.size },
            "available" to safe {
                sensorKeys.filter { sm?.getDefaultSensor(it.value) != null }.keys.toList()
            },
            // The name the platform gives each default sensor (chip and model).
            "names" to safe {
                sensorKeys.mapNotNull { (key, type) ->
                    sm?.getDefaultSensor(type)?.name?.takeIf { it.isNotBlank() }?.let { key to it }
                }.toMap()
            },
            "proximityMaxCm" to safe {
                sm?.getDefaultSensor(Sensor.TYPE_PROXIMITY)?.maximumRange?.toDouble()
            },
        )
    }
}
