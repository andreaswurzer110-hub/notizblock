package com.example.notizblock

import android.content.Context
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

/**
 * Wörterbücher der Rechtschreibprüfung (seit 1.40.1). Sie liegen komprimiert im
 * APK unter `assets/hunspell`; Hunspell braucht aber echte Dateien. Deshalb wird
 * nur das Wörterbuch entpackt, das gerade gebraucht wird (`noBackupFilesDir`,
 * nicht in der Sicherung). Nach einem App-Update wird neu entpackt.
 *
 * Kanal `at.aw.notizblock/hunspell`:
 * - `list` → `{"dir": Ordner, "names": ["de_AT", …]}`
 * - `extract(name)` → true, sobald `<dir>/<name>.aff` und `.dic` da sind
 */
class SpellDictionaries(private val context: Context) {
    private val worker = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())
    private val dir = File(context.noBackupFilesDir, "hunspell")

    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "list" -> run(result) {
                    mapOf("dir" to dir.absolutePath, "names" to names())
                }
                "extract" -> {
                    val name = call.arguments as? String
                    if (name == null) {
                        result.error("args", "Name fehlt", null)
                    } else {
                        run(result) { extract(name) }
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun run(result: MethodChannel.Result, block: () -> Any?) {
        worker.execute {
            try {
                val value = block()
                main.post { result.success(value) }
            } catch (e: Exception) {
                main.post { result.error("hunspell", e.toString(), null) }
            }
        }
    }

    private fun names(): List<String> {
        val files = context.assets.list(ASSETS)?.toSet() ?: emptySet()
        return files.filter { it.endsWith(".aff") }
            .map { it.removeSuffix(".aff") }
            .filter { "$it.dic" in files }
            .sorted()
    }

    @Synchronized
    private fun extract(name: String): Boolean {
        if (name.contains('/') || name.contains("..")) return false
        // Stand des APKs: nach einem Update alte Wörterbücher verwerfen.
        val stamp = context.packageManager
            .getPackageInfo(context.packageName, 0).lastUpdateTime.toString()
        val stampFile = File(dir, "stand.txt")
        if (!stampFile.exists() || stampFile.readText() != stamp) {
            dir.deleteRecursively()
            dir.mkdirs()
            stampFile.writeText(stamp)
        }
        for (ext in listOf("aff", "dic")) {
            val target = File(dir, "$name.$ext")
            if (target.exists()) continue
            val temp = File(dir, "$name.$ext.tmp")
            context.assets.open("$ASSETS/$name.$ext").use { input ->
                temp.outputStream().use { input.copyTo(it) }
            }
            if (!temp.renameTo(target)) {
                temp.delete()
                return false
            }
        }
        return true
    }

    companion object {
        const val CHANNEL = "at.aw.notizblock/hunspell"
        private const val ASSETS = "hunspell"
    }
}
