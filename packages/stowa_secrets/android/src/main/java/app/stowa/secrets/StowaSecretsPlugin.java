package app.stowa.secrets;

import android.content.Context;
import android.os.Handler;
import android.os.Looper;

import androidx.annotation.NonNull;

import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;

/** Канал `stowa/secrets`: плагин, а не код окна, поэтому есть и в движке фоновых задач. */
public final class StowaSecretsPlugin implements FlutterPlugin, MethodChannel.MethodCallHandler {
    // Keystore отвечает десятки миллисекунд: главный поток не держим. Поток один на все движки
    private static final ExecutorService WORKER = Executors.newSingleThreadExecutor(work -> new Thread(work, "stowa-secrets"));
    private static final Handler MAIN = new Handler(Looper.getMainLooper());

    private MethodChannel channel;
    private Context context;

    @Override
    public void onAttachedToEngine(@NonNull FlutterPluginBinding binding) {
        context = binding.getApplicationContext();
        channel = new MethodChannel(binding.getBinaryMessenger(), "stowa/secrets");
        channel.setMethodCallHandler(this);
    }

    @Override
    public void onDetachedFromEngine(@NonNull FlutterPluginBinding binding) {
        channel.setMethodCallHandler(null);
        channel = null;
    }

    @Override
    public void onMethodCall(@NonNull MethodCall call, @NonNull MethodChannel.Result result) {
        String name = call.argument("name");
        String value = call.argument("value");
        WORKER.execute(() -> {
            try {
                Object answer;
                switch (call.method) {
                    case "where" -> answer = SecretVault.where(context, name);
                    case "read" -> answer = SecretVault.read(context, name);
                    case "adopt" -> answer = SecretVault.adopt(context, name, value);
                    case "write" -> {
                        SecretVault.write(context, name, value);
                        answer = null;
                    }
                    default -> {
                        MAIN.post(result::notImplemented);
                        return;
                    }
                }
                MAIN.post(() -> result.success(answer));
            } catch (SecretVault.Lost lost) {
                MAIN.post(() -> result.error("lost", lost.getMessage(), null));
            } catch (Exception error) {
                // значения секрета в тексте ошибки нет: только вид сбоя
                MAIN.post(() -> result.error("secrets", error.getClass().getSimpleName(), null));
            }
        });
    }
}
