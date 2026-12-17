package rs.carwashgo.wash_location

import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationManager
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.mockito.Mockito
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull

internal class WashLocationPluginTest {
    @Test
    fun nepoznataMetodaNijeImplementirana() {
        val result = Mockito.mock(MethodChannel.Result::class.java)
        WashLocationPlugin().onMethodCall(MethodCall("other", null), result)
        Mockito.verify(result).notImplemented()
    }

    @Test
    fun bezAndroidKontekstaLokacijaNijeDostupna() {
        for (method in listOf(WashLocationPlugin.PERMISSION, WashLocationPlugin.READ)) {
            val result = Mockito.mock(MethodChannel.Result::class.java)
            WashLocationPlugin().onMethodCall(MethodCall(method, null), result)
            Mockito.verify(result).success(mapOf("status" to "unavailable"))
        }
    }

    @Test
    fun odgovorNaDijalogZaDozvolu() {
        val granted = PackageManager.PERMISSION_GRANTED
        val denied = PackageManager.PERMISSION_DENIED
        assertEquals(mapOf("status" to "granted"), WashLocationPlugin.permissionReply(intArrayOf(denied, granted)))
        assertEquals(mapOf("status" to "permissionDenied"), WashLocationPlugin.permissionReply(intArrayOf(denied, denied)))
        assertEquals(mapOf("status" to "permissionDenied"), WashLocationPlugin.permissionReply(intArrayOf()))
    }

    @Test
    fun rezultatDijalogaBezCekanjaSeSamoPrihvata() {
        val plugin = WashLocationPlugin()
        assertEquals(true, plugin.onRequestPermissionsResult(9124, arrayOf(), intArrayOf()))
        assertEquals(false, plugin.onRequestPermissionsResult(1, arrayOf(), intArrayOf()))
    }

    @Test
    fun procitanaPozicijaNosiKoordinate() {
        val location = Mockito.mock(Location::class.java)
        Mockito.`when`(location.latitude).thenReturn(44.8176)
        Mockito.`when`(location.longitude).thenReturn(20.4633)
        assertEquals(
            mapOf("status" to "location", "latitude" to 44.8176, "longitude" to 20.4633),
            WashLocationPlugin.located(location),
        )
    }

    @Test
    fun gpsImaPrednostAMrezaJeRezerva() {
        val manager = Mockito.mock(LocationManager::class.java)
        Mockito.`when`(manager.isProviderEnabled(LocationManager.GPS_PROVIDER)).thenReturn(false)
        Mockito.`when`(manager.isProviderEnabled(LocationManager.NETWORK_PROVIDER)).thenReturn(true)
        assertEquals(LocationManager.NETWORK_PROVIDER, WashLocationPlugin.bestProvider(manager))

        Mockito.`when`(manager.isProviderEnabled(LocationManager.GPS_PROVIDER)).thenReturn(true)
        assertEquals(LocationManager.GPS_PROVIDER, WashLocationPlugin.bestProvider(manager))
    }

    @Test
    fun bezUkljucenogIzvoraNemaPozicije() {
        val manager = Mockito.mock(LocationManager::class.java)
        assertNull(WashLocationPlugin.bestProvider(manager))
    }
}
