package app.spectra

import android.annotation.SuppressLint
import android.content.Context
import android.location.GnssStatus
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.os.Handler
import android.os.Looper
import app.spectra.device.granted
import app.spectra.device.safe
import io.flutter.plugin.common.EventChannel

/**
 * The `app.spectra/gps` stream: `{latitude, longitude, accuracyM,
 * satellitesVisible, satellitesUsed, satellites}` on each location and each satellite
 * report while listened. Needs `ACCESS_FINE_LOCATION` (granted by Dart);
 * without it, or with location services off, the stream errors. See
 * `docs/native-contract.md`. Main thread only.
 */
class GpsStream(context: Context) : EventChannel.StreamHandler {
    private val app = context.applicationContext
    private val manager = app
        .getSystemService(Context.LOCATION_SERVICE) as? LocationManager
    private val main = Handler(Looper.getMainLooper())

    private var sink: EventChannel.EventSink? = null
    private var latitude: Double? = null
    private var longitude: Double? = null
    private var accuracy: Double? = null
    private var visible: Int? = null
    private var used: Int? = null
    private var satellites: List<Map<String, Any>> = emptyList()

    private val listener = object : LocationListener {
        override fun onLocationChanged(location: Location) {
            latitude = location.latitude
            longitude = location.longitude
            accuracy = if (location.hasAccuracy()) location.accuracy.toDouble() else null
            emit()
        }

        @Deprecated("Deprecated in the framework")
        override fun onStatusChanged(provider: String?, status: Int, extras: android.os.Bundle?) = Unit

        override fun onProviderEnabled(provider: String) = Unit

        override fun onProviderDisabled(provider: String) = Unit
    }

    private val status = object : GnssStatus.Callback() {
        override fun onSatelliteStatusChanged(status: GnssStatus) {
            visible = status.satelliteCount
            used = (0 until status.satelliteCount).count { status.usedInFix(it) }
            satellites = (0 until status.satelliteCount).map {
                mapOf(
                    "azimuth" to status.getAzimuthDegrees(it).toDouble(),
                    "elevation" to status.getElevationDegrees(it).toDouble(),
                    "used" to status.usedInFix(it),
                )
            }
            emit()
        }
    }

    @SuppressLint("MissingPermission")
    @Suppress("DEPRECATION")
    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        release()
        val lm = manager
        if (events == null) return
        if (!app.granted(android.Manifest.permission.ACCESS_FINE_LOCATION)) {
            events.error("permission", "ACCESS_FINE_LOCATION is not granted", null)
            events.endOfStream()
            return
        }
        if (lm == null || !lm.isProviderEnabled(LocationManager.GPS_PROVIDER)) {
            events.error("unavailable", "GPS is off", null)
            events.endOfStream()
            return
        }
        sink = events
        try {
            lm.requestLocationUpdates(
                LocationManager.GPS_PROVIDER, 1000L, 0f, listener, Looper.getMainLooper(),
            )
            lm.registerGnssStatusCallback(status, main)
        } catch (e: SecurityException) {
            release()
            events.error("permission", e.message, null)
            events.endOfStream()
        }
    }

    override fun onCancel(arguments: Any?) {
        release()
    }

    /** Stops the updates and forgets the last reading. */
    fun release() {
        sink = null
        latitude = null
        longitude = null
        accuracy = null
        visible = null
        used = null
        satellites = emptyList()
        safe { manager?.removeUpdates(listener) }
        @Suppress("DEPRECATION")
        safe { manager?.unregisterGnssStatusCallback(status) }
    }

    private fun emit() {
        val s = sink ?: return
        s.success(
            mapOf(
                "latitude" to latitude,
                "longitude" to longitude,
                "accuracyM" to accuracy,
                "satellitesVisible" to visible,
                "satellitesUsed" to used,
                "satellites" to satellites,
            ),
        )
    }
}
