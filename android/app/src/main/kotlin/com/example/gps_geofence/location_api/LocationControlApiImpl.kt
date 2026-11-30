package com.example.gps_geofence.location_api

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationManager
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import kotlinx.coroutines.CancellableContinuation
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.suspendCancellableCoroutine
import kotlinx.coroutines.withContext
import kotlin.coroutines.resume

/**
 * Implementation of [LocationControlApi] handling one-shot location permission requests
 * and retrieving the last known GPS location.
 */
class LocationControlApiImpl(
    private val context: Context,
    private val activityProvider: () -> Activity? = { null }
) : LocationControlApi {

    companion object {
        const val REQUEST_CODE_LOCATION = 1001
    }

    private var pendingContinuation: CancellableContinuation<PermissionStatus>? = null

    override suspend fun requestPermission(): PermissionStatus {
        if (hasLocationPermission()) {
            return PermissionStatus.GRANTED
        }

        val activity = activityProvider() ?: return PermissionStatus.DENIED

        return suspendCancellableCoroutine { continuation ->
            pendingContinuation?.cancel()
            pendingContinuation = continuation

            continuation.invokeOnCancellation {
                if (pendingContinuation === continuation) {
                    pendingContinuation = null
                }
            }

            ActivityCompat.requestPermissions(
                activity,
                arrayOf(
                    Manifest.permission.ACCESS_FINE_LOCATION,
                    Manifest.permission.ACCESS_COARSE_LOCATION
                ),
                REQUEST_CODE_LOCATION
            )
        }
    }

    override suspend fun getLastKnownLocation(): GpsPoint? = withContext(Dispatchers.IO) {
        if (!hasLocationPermission()) {
            return@withContext null
        }

        val locationManager = context.getSystemService(Context.LOCATION_SERVICE) as? LocationManager
            ?: return@withContext null

        try {
            val providers = listOf(
                LocationManager.GPS_PROVIDER,
                LocationManager.NETWORK_PROVIDER,
                LocationManager.PASSIVE_PROVIDER
            )

            var bestLocation: Location? = null
            for (provider in providers) {
                if (locationManager.isProviderEnabled(provider)) {
                    val location = locationManager.getLastKnownLocation(provider) ?: continue
                    if (bestLocation == null || location.time > bestLocation.time) {
                        bestLocation = location
                    }
                }
            }

            bestLocation?.let { loc ->
                GpsPoint(
                    latitude = loc.latitude,
                    longitude = loc.longitude,
                    speedMps = loc.speed.toDouble(),
                    timestampMs = loc.time
                )
            }
        } catch (_: SecurityException) {
            null
        }
    }

    /**
     * Delegates permission results received from [Activity.onRequestPermissionsResult].
     * Resumes the suspended [requestPermission] call.
     */
    fun handlePermissionResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ): Boolean {
        if (requestCode != REQUEST_CODE_LOCATION) return false

        val continuation = pendingContinuation ?: return false
        pendingContinuation = null

        val isGranted = grantResults.isNotEmpty() && grantResults.any { it == PackageManager.PERMISSION_GRANTED }
        if (isGranted) {
            continuation.resume(PermissionStatus.GRANTED)
            return true
        }

        val activity = activityProvider()
        val isPermanentlyDenied = activity != null &&
            !ActivityCompat.shouldShowRequestPermissionRationale(
                activity,
                Manifest.permission.ACCESS_FINE_LOCATION
            )

        val status = if (isPermanentlyDenied) {
            PermissionStatus.PERMANENTLY_DENIED
        } else {
            PermissionStatus.DENIED
        }
        continuation.resume(status)
        return true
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
