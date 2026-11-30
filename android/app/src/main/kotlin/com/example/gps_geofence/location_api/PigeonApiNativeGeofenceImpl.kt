package com.example.gps_geofence.location_api

import io.flutter.plugin.common.BinaryMessenger

/**
 * Implementation of [PigeonApiNativeGeofence] that connects the Dart proxy API
 * to the Android [NativeGeofence] domain model.
 */
class PigeonApiNativeGeofenceImpl(
    pigeonRegistrar: LocationApiPigeonProxyApiRegistrar
) : PigeonApiNativeGeofence(pigeonRegistrar) {

    override fun pigeon_defaultConstructor(
        targetLat: Double,
        targetLng: Double,
        radiusMeters: Double
    ): NativeGeofence {
        return NativeGeofence(targetLat, targetLng, radiusMeters)
    }

    override fun distanceToTarget(
        pigeon_instance: NativeGeofence,
        currentLat: Double,
        currentLng: Double
    ): Double {
        return pigeon_instance.distanceToTarget(currentLat, currentLng)
    }

    override fun isInsideZone(
        pigeon_instance: NativeGeofence,
        currentLat: Double,
        currentLng: Double
    ): Boolean {
        return pigeon_instance.isInsideZone(currentLat, currentLng)
    }
}

/**
 * Concrete implementation of [LocationApiPigeonProxyApiRegistrar]
 * providing registration and lifecycle management of [PigeonApiNativeGeofence].
 */
class LocationApiProxyApiRegistrarImpl(
    binaryMessenger: BinaryMessenger
) : LocationApiPigeonProxyApiRegistrar(binaryMessenger) {

    private val nativeGeofenceApi: PigeonApiNativeGeofence by lazy {
        PigeonApiNativeGeofenceImpl(this)
    }

    override fun getPigeonApiNativeGeofence(): PigeonApiNativeGeofence {
        return nativeGeofenceApi
    }
}
