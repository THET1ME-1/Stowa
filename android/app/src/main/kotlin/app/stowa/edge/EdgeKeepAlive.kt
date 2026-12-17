package app.stowa.edge

import android.app.AlarmManager
import android.app.AppOpsManager
import android.content.ActivityNotFoundException
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import android.util.Log

/**
 * Чтобы корешки возвращались, когда Stowa закрыта (тестировщица 17.12.2026: «приложение нужно
 * постоянно держать в фоне»). Смахнутую из недавних Stowa поднимает только сторож-будильник
 * [EdgeWatchdog], а ему нужны три вещи: автозапуск там, где у телефона он свой (Xiaomi, Huawei,
 * Oppo, Vivo — без него смахнутое приложение система не будит вовсе), точные будильники
 * (иначе сторож встаёт через минуты) и батарея без ограничений. [state] — что включено,
 * [open] — экран системы для одного из них. Зовут главное окно и полка.
 */
object EdgeKeepAlive {
    // экраны автозапуска у прошивок со своим «менеджером запуска»; первый, что открывается
    private val autostartScreens = listOf(
        ComponentName("com.miui.securitycenter", "com.miui.permcenter.autostart.AutoStartManagementActivity"),
        ComponentName("com.huawei.systemmanager", "com.huawei.systemmanager.startupmgr.ui.StartupNormalAppListActivity"),
        ComponentName("com.huawei.systemmanager", "com.huawei.systemmanager.optimize.process.ProtectActivity"),
        ComponentName("com.coloros.safecenter", "com.coloros.safecenter.permission.startup.StartupAppListActivity"),
        ComponentName("com.coloros.safecenter", "com.coloros.safecenter.startupapp.StartupAppListActivity"),
        ComponentName("com.oppo.safe", "com.oppo.safe.permission.startup.StartupAppListActivity"),
        ComponentName("com.vivo.permissionmanager", "com.vivo.permissionmanager.activity.BgStartUpManagerActivity"),
        ComponentName("com.iqoo.secure", "com.iqoo.secure.ui.phoneoptimize.AddWhiteListActivity"),
        ComponentName("com.letv.android.letvsafe", "com.letv.android.letvsafe.AutobootManageActivity"),
        ComponentName("com.asus.mobilemanager", "com.asus.mobilemanager.autostart.AutoStartActivity"),
    )

    // экономия батареи для одного приложения в HyperOS и MIUI: «Без ограничений» прямо там
    private val miuiBattery = ComponentName("com.miui.powerkeeper", "com.miui.powerkeeper.ui.HiddenAppsConfigActivity")

    // скрытая операция MIUI «Автозапуск»: 0 — разрешён
    private const val MIUI_AUTOSTART_OP = 10008

    fun state(context: Context): Map<String, Any?> {
        val screen = autostartScreen(context)
        return mapOf(
            "autostartScreen" to (screen != null),
            "autostart" to if (screen == null) null else miuiAutostart(context),
            "alarms" to exactAlarms(context),
            "battery" to unrestricted(context),
        )
    }

    fun open(context: Context, what: String) {
        val intent = when (what) {
            "autostart" -> autostartScreen(context)
            "alarms" ->
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, Uri.parse("package:${context.packageName}")) else null
            "battery" ->
                Intent().setComponent(miuiBattery)
                    .putExtra("package_name", context.packageName)
                    .putExtra("package_label", "Stowa")
                    .takeIf { opens(context, it) }
            else -> null
        } ?: appDetails(context)
        try {
            context.startActivity(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
        } catch (error: Exception) {
            // прошивка закрыла свой экран или поменяла его имя: страница приложения есть всегда
            Log.w(EdgeHandle.TAG, "keep-alive screen $what failed", error)
            try {
                context.startActivity(appDetails(context).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
            } catch (_: ActivityNotFoundException) {
            }
        }
    }

    private fun appDetails(context: Context) = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:${context.packageName}"))

    private fun autostartScreen(context: Context): Intent? =
        autostartScreens.map { Intent().setComponent(it) }.firstOrNull { opens(context, it) }

    private fun opens(context: Context, intent: Intent): Boolean =
        context.packageManager.resolveActivity(intent, PackageManager.MATCH_DEFAULT_ONLY) != null

    // включён ли автозапуск: прошивки, кроме MIUI и HyperOS, этого не говорят — null
    private fun miuiAutostart(context: Context): Boolean? {
        if (!Build.MANUFACTURER.equals("Xiaomi", ignoreCase = true)) return null
        return try {
            val ops = context.getSystemService(AppOpsManager::class.java) ?: return null
            val check = AppOpsManager::class.java.getMethod("checkOpNoThrow", Int::class.javaPrimitiveType, Int::class.javaPrimitiveType, String::class.java)
            check.invoke(ops, MIUI_AUTOSTART_OP, context.applicationInfo.uid, context.packageName) == AppOpsManager.MODE_ALLOWED
        } catch (error: Exception) {
            Log.w(EdgeHandle.TAG, "autostart state unknown", error)
            null
        }
    }

    private fun exactAlarms(context: Context): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.S || context.getSystemService(AlarmManager::class.java)?.canScheduleExactAlarms() == true

    private fun unrestricted(context: Context): Boolean =
        context.getSystemService(PowerManager::class.java)?.isIgnoringBatteryOptimizations(context.packageName) == true
}
