package rs.carwashgo.wash_location

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationManager
import android.os.CancellationSignal
import android.os.Handler
import android.os.Looper
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.core.location.LocationManagerCompat
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry

/**
 * Jednokratno čitanje lokacije kada perač započne pranje.
 *
 * Protokol (kanal, metode i oblik odgovora) opisan je na jednom mestu, u `lib/wash_location.dart`.
 * [PERMISSION] po potrebi traži dozvolu i čeka korisnika koliko god treba. [READ] nikad ne traži dozvolu,
 * već jednom čita poziciju preko [LocationManagerCompat.getCurrentLocation], sa rokom [TIMEOUT_MILLIS].
 * Odgovor je uvek mapa sa ključem `status`; greške se ne bacaju, jer početak pranja ne sme da zavisi od lokacije.
 */
class WashLocationPlugin : FlutterPlugin, MethodChannel.MethodCallHandler, ActivityAware,
    PluginRegistry.RequestPermissionsResultListener {

    private lateinit var channel: MethodChannel
    private var context: Context? = null
    private var binding: ActivityPluginBinding? = null
    private var waitingForPermission: MethodChannel.Result? = null
    // Lenjo: JVM testovi prave plugin bez Android glavne niti.
    private val main by lazy { Handler(Looper.getMainLooper()) }

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        context = flutterPluginBinding.applicationContext
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, CHANNEL)
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        context = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            PERMISSION -> askPermission(result)
            READ -> read(result)
            else -> result.notImplemented()
        }
    }

    private fun askPermission(result: MethodChannel.Result) {
        val appContext = context
        if (appContext == null) {
            result.success(status(UNAVAILABLE))
            return
        }
        if (hasPermission(appContext)) {
            result.success(status(GRANTED))
            return
        }
        val activity: Activity? = binding?.activity
        if (activity == null || waitingForPermission != null) {
            result.success(status(PERMISSION_DENIED))
            return
        }
        waitingForPermission = result
        ActivityCompat.requestPermissions(activity, PERMISSIONS, PERMISSION_REQUEST)
    }

    private fun read(result: MethodChannel.Result) {
        val appContext = context
        when {
            appContext == null -> result.success(status(UNAVAILABLE))
            !hasPermission(appContext) -> result.success(status(PERMISSION_DENIED))
            else -> locate(appContext, result)
        }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray): Boolean {
        if (requestCode != PERMISSION_REQUEST) return false
        val result = waitingForPermission ?: return true
        waitingForPermission = null
        result.success(permissionReply(grantResults))
        return true
    }

    private fun hasPermission(context: Context): Boolean = PERMISSIONS.any {
        ContextCompat.checkSelfPermission(context, it) == PackageManager.PERMISSION_GRANTED
    }

    private fun locate(context: Context, result: MethodChannel.Result) {
        val manager = context.getSystemService(Context.LOCATION_SERVICE) as LocationManager?
        val provider = manager?.let(::bestProvider)
        if (manager == null || provider == null) {
            result.success(status(UNAVAILABLE))
            return
        }
        var answered = false
        val cancel = CancellationSignal()
        fun answer(reply: Map<String, Any>) {
            if (answered) return
            answered = true
            result.success(reply)
        }
        val timeout = Runnable {
            cancel.cancel()
            answer(status(UNAVAILABLE))
        }
        try {
            LocationManagerCompat.getCurrentLocation(
                manager,
                provider,
                cancel,
                ContextCompat.getMainExecutor(context),
            ) { location: Location? ->
                main.removeCallbacks(timeout)
                answer(location?.let(::located) ?: status(UNAVAILABLE))
            }
            main.postDelayed(timeout, TIMEOUT_MILLIS)
        } catch (_: SecurityException) {
            answer(status(PERMISSION_DENIED))
        } catch (_: IllegalArgumentException) {
            answer(status(UNAVAILABLE))
        }
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        this.binding = binding
        binding.addRequestPermissionsResultListener(this)
    }

    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) = onAttachedToActivity(binding)

    override fun onDetachedFromActivity() {
        binding?.removeRequestPermissionsResultListener(this)
        binding = null
        waitingForPermission?.success(status(PERMISSION_DENIED))
        waitingForPermission = null
    }

    companion object {
        const val CHANNEL = "carwash/wash_location"
        const val PERMISSION = "permission"
        const val READ = "read"
        const val GRANTED = "granted"
        const val LOCATED = "location"
        const val PERMISSION_DENIED = "permissionDenied"
        const val UNAVAILABLE = "unavailable"
        const val TIMEOUT_MILLIS = 10_000L
        private const val PERMISSION_REQUEST = 9124

        private val PERMISSIONS = arrayOf(
            Manifest.permission.ACCESS_FINE_LOCATION,
            Manifest.permission.ACCESS_COARSE_LOCATION,
        )

        fun status(value: String): Map<String, Any> = mapOf("status" to value)

        /** Dovoljna je i približna lokacija; prazan niz znači da je dijalog prekinut, pa dozvola nije data. */
        fun permissionReply(grantResults: IntArray): Map<String, Any> =
            status(if (grantResults.any { it == PackageManager.PERMISSION_GRANTED }) GRANTED else PERMISSION_DENIED)

        fun located(location: Location): Map<String, Any> =
            mapOf("status" to LOCATED, "latitude" to location.latitude, "longitude" to location.longitude)

        /** GPS je tačniji, mreža brža; bez uključenog izvora lokacija nije dostupna. */
        fun bestProvider(manager: LocationManager): String? = listOf(
            LocationManager.GPS_PROVIDER,
            LocationManager.NETWORK_PROVIDER,
        ).firstOrNull { runCatching { manager.isProviderEnabled(it) }.getOrDefault(false) }
    }
}
