package com.example.gps_geofence.location_api

import android.location.Location

/**
 * Domain model representing a circular geographical geofence zone.
 *
 * @property targetLat Center latitude of the geofence.
 * @property targetLng Center longitude of the geofence.
 * @property radiusMeters Geofence boundary radius in meters.
 */
open class NativeGeofence(
    val targetLat: Double,
    val targetLng: Double,
    val radiusMeters: Double
) {
    /**
     * Calculates the distance in meters between the target geofence center
     * and the given [currentLat], [currentLng] coordinates.
     */
    open fun distanceToTarget(currentLat: Double, currentLng: Double): Double {
        return try {
            val results = FloatArray(1)
            Location.distanceBetween(targetLat, targetLng, currentLat, currentLng, results)
            results[0].toDouble()
        } catch (_: Throwable) {
            haversineDistance(targetLat, targetLng, currentLat, currentLng)
        }
    }

    /**
     * Checks if the given [currentLat], [currentLng] coordinates reside within
     * the geofence radius.
     */
    open fun isInsideZone(currentLat: Double, currentLng: Double): Boolean {
        return distanceToTarget(currentLat, currentLng) <= radiusMeters
    }

    companion object {
        private const val EARTH_RADIUS_METERS = 6371000.0

        /**
         * Haversine formula calculation used as a fallback if Android Location framework
         * is not initialized (e.g. in local JVM unit test environments).
         */
        fun haversineDistance(
            lat1: Double, lon1: Double,
            lat2: Double, lon2: Double
        ): Double {
            val dLat = Math.toRadians(lat2 - lat1)
            val dLon = Math.toRadians(lon2 - lon1)
            val a = Math.sin(dLat / 2) * Math.sin(dLat / 2) +
                    Math.cos(Math.toRadians(lat1)) * Math.cos(Math.toRadians(lat2)) *
                    Math.sin(dLon / 2) * Math.sin(dLon / 2)
            val c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a))
            return EARTH_RADIUS_METERS * c
        }
    }
}
