package com.example.gps_geofence.location_api

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import androidx.core.content.ContextCompat

/**
 * Implementation of [StreamLocationUpdatesStreamHandler] providing continuous GPS location
 * updates to Flutter via Pigeon's typed EventChannel.
 *
 * @param context Android context for retrieving system [LocationManager].
 * @param minTimeMs Minimum time interval between location updates in milliseconds (default: 1000ms).
 * @param minDistanceMeters Minimum distance between location updates in meters (default: 1.0m).
 */
class StreamLocationUpdatesStreamHandlerImpl(
    private val context: Context,
    private val minTimeMs: Long = 1000L,
    private val minDistanceMeters: Float = 1.0f
) : StreamLocationUpdatesStreamHandler() {

    private var eventSink: PigeonEventSink<GpsPoint>? = null
    private var locationManager: LocationManager? = null
    private val mainHandler = Handler(Looper.getMainLooper())

    private val locationListener = object : LocationListener {
        override fun onLocationChanged(location: Location) {
            val gpsPoint = GpsPoint(
                latitude = location.latitude,
                longitude = location.longitude,
                speedMps = location.speed.toDouble(),
                timestampMs = location.time
            )
            mainHandler.post {
                eventSink?.success(gpsPoint)
            }
        }

        @Deprecated("Deprecated in Java")
        override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) {}

        override fun onProviderEnabled(provider: String) {}

        override fun onProviderDisabled(provider: String) {}
    }

    override fun onListen(p0: Any?, sink: PigeonEventSink<GpsPoint>) {
        this.eventSink = sink
        val manager = context.getSystemService(Context.LOCATION_SERVICE) as? LocationManager
        if (manager == null) {
            sink.error("UNAVAILABLE", "LocationManager is not available.", null)
            return
        }
        this.locationManager = manager

        if (!hasLocationPermission()) {
            sink.error("PERMISSION_DENIED", "Location permissions are not granted.", null)
            return
        }

        try {
            var registered = false

            if (manager.isProviderEnabled(LocationManager.GPS_PROVIDER)) {
                manager.requestLocationUpdates(
                    LocationManager.GPS_PROVIDER,
                    minTimeMs,
                    minDistanceMeters,
                    locationListener,
                    Looper.getMainLooper()
                )
                registered = true
            }

            if (manager.isProviderEnabled(LocationManager.NETWORK_PROVIDER)) {
                manager.requestLocationUpdates(
                    LocationManager.NETWORK_PROVIDER,
                    minTimeMs,
                    minDistanceMeters,
                    locationListener,
                    Looper.getMainLooper()
                )
                registered = true
            }

            if (!registered) {
                sink.error("PROVIDERS_DISABLED", "Neither GPS nor Network location provider is enabled.", null)
            }
        } catch (e: SecurityException) {
            sink.error("SECURITY_EXCEPTION", e.message, null)
        }
    }

    override fun onCancel(p0: Any?) {
        try {
            locationManager?.removeUpdates(locationListener)
        } catch (_: Exception) {
            // Ignore any cleanup errors
        }
        eventSink = null
        locationManager = null
    }

    private fun hasLocationPermission(): Boolean {
        val fineGranted = ContextCompat.checkSelfPermission(
            context,
            Manifest.permission.ACCESS_FINE_LOCATION
        ) == PackageManager.PERMISSION_GRANTED
        val coarseGranted = ContextCompat.checkSelfPermission(
            context,
            Manifest.permission.ACCESS_COARSE_LOCATION
        ) == PackageManager.PERMISSION_GRANTED
        return fineGranted || coarseGranted
    }
}
