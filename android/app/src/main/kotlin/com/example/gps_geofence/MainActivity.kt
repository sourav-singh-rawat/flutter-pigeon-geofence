package com.example.gps_geofence

import com.example.gps_geofence.location_api.LocationApiProxyApiRegistrarImpl
import com.example.gps_geofence.location_api.LocationControlApi
import com.example.gps_geofence.location_api.LocationControlApiImpl
import com.example.gps_geofence.location_api.StreamLocationUpdatesEventChannel
import com.example.gps_geofence.location_api.StreamLocationUpdatesStreamHandler
import com.example.gps_geofence.location_api.StreamLocationUpdatesStreamHandlerImpl
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var locationControlApi: LocationControlApiImpl? = null
    private var streamEventChannel: StreamLocationUpdatesEventChannel? = null
    private var proxyRegistrar: LocationApiProxyApiRegistrarImpl? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val messenger = flutterEngine.dartExecutor.binaryMessenger

        // 1. Setup LocationControlApi
        val controlApi = LocationControlApiImpl(applicationContext) { this }
        locationControlApi = controlApi
        LocationControlApi.setUp(messenger, controlApi)

        // 2. Setup StreamLocationUpdatesStreamHandler
        val streamHandler = StreamLocationUpdatesStreamHandlerImpl(applicationContext)
        streamEventChannel = StreamLocationUpdatesStreamHandler.register(messenger, streamHandler)

        // 3. Setup ProxyApi for NativeGeofence
        val registrar = LocationApiProxyApiRegistrarImpl(messenger)
        proxyRegistrar = registrar
        registrar.setUp()
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        locationControlApi?.handlePermissionResult(requestCode, permissions, grantResults)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        LocationControlApi.setUp(messenger, null)
        streamEventChannel?.setStreamHandler(null)
        streamEventChannel = null
        proxyRegistrar?.tearDown()
        proxyRegistrar = null
        locationControlApi = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
