package app.stowa.secrets;

import android.content.Context;
import android.content.SharedPreferences;
import android.security.keystore.KeyGenParameterSpec;
import android.security.keystore.KeyProperties;
import android.util.Base64;
import android.util.Log;

import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.security.InvalidKeyException;
import java.security.Key;
import java.security.KeyStore;
import java.security.UnrecoverableKeyException;

import javax.crypto.AEADBadTagException;
import javax.crypto.Cipher;
import javax.crypto.KeyGenerator;
import javax.crypto.SecretKey;
import javax.crypto.spec.GCMParameterSpec;

/**
 * Секреты Stowa: ключ AES лежит в Android Keystore и наружу не выходит, шифротекст — в prefs.
 *
 * Все методы идут под одним замком на процесс. Плагин flutter_secure_storage замка между
 * движками не имел: главное окно и полка «Под рукой» после обновления открывали его разом,
 * каждый заводил свой ключ, на диске оставался один, и вход с ключом ИИ пропадали при
 * следующем запуске (22.12.2026).
 *
 * Стирает секрет только write(null). Не расшифровалось — отвечаем {@link Lost}, запись остаётся.
 */
public final class SecretVault {
    private static final String TAG = "StowaSecrets";
    private static final String FILE = "stowa_secrets";
    private static final String ALIAS = "app.stowa.secrets";
    private static final String TRANSFORMATION = "AES/GCM/NoPadding";
    private static final int IV_SIZE = 12;
    private static final int TAG_BITS = 128;

    /** Стёртый секрет: без пометки его вернуло бы прежнее хранилище. */
    private static final String ERASED = "";

    private static final String LEGACY_FILE = "FlutterSecureStorage";
    private static final String LEGACY_PREFIX = "VGhpcyBpcyB0aGUgcHJlZml4IGZvciBhIHNlY3VyZSBzdG9yYWdlCg_";

    /** Keystore под нагрузкой отвечает «занят»: пробуем ещё, прежде чем сдаться. */
    private static final int[] PAUSES = {80, 250, 700};

    private static final Object LOCK = new Object();

    private SecretVault() {}

    /** Секрет записан, но ключа, которым он закрыт, больше нет. */
    public static final class Lost extends Exception {
        Lost(Exception cause) {
            super(cause.getClass().getSimpleName(), cause);
        }
    }

    private interface Work<T> {
        T run() throws GeneralSecurityException, java.io.IOException;
    }

    public static String where(Context context, String name) {
        synchronized (LOCK) {
            if (prefs(context).contains(name)) return "own";
            return context.getSharedPreferences(LEGACY_FILE, Context.MODE_PRIVATE).contains(LEGACY_PREFIX + name) ? "legacy" : "none";
        }
    }

    public static String read(Context context, String name) throws Exception {
        synchronized (LOCK) {
            String packed = prefs(context).getString(name, ERASED);
            if (packed.equals(ERASED)) return null;
            try {
                return patiently(() -> open(name, packed));
            } catch (Exception error) {
                throw hopeless(error) ? new Lost(error) : error;
            }
        }
    }

    public static void write(Context context, String name, String value) throws Exception {
        synchronized (LOCK) {
            String packed = value == null ? ERASED : close(context, name, value);
            // commit, а не apply: процесс могут убить сразу после «Сохранить»
            if (!prefs(context).edit().putString(name, packed).commit()) throw new java.io.IOException("Секрет не записан на диск");
        }
    }

    public static String adopt(Context context, String name, String value) throws Exception {
        synchronized (LOCK) {
            if (prefs(context).contains(name)) return read(context, name);
            write(context, name, value);
            return value;
        }
    }

    private static SharedPreferences prefs(Context context) {
        return context.getSharedPreferences(FILE, Context.MODE_PRIVATE);
    }

    private static String close(Context context, String name, String value) throws Exception {
        // новый ключ сделал бы закрытое прежним нечитаемым: сразу заводим, только когда закрытого нет
        boolean empty = true;
        for (Object sealed : prefs(context).getAll().values()) empty &= ERASED.equals(sealed);
        boolean first = empty;
        try {
            return patiently(() -> seal(name, value, first));
        } catch (Exception error) {
            if (!hopeless(error)) throw error;
            // ключа нет и после повтора: закрытое им уже не открыть, человек вводит всё заново
            Log.w(TAG, "Ключ Keystore потерян, завожу новый");
            keyStore().deleteEntry(ALIAS);
            return patiently(() -> seal(name, value, true));
        }
    }

    private static String seal(String name, String value, boolean mayCreate) throws GeneralSecurityException, java.io.IOException {
        Cipher cipher = Cipher.getInstance(TRANSFORMATION);
        SecretKey key = key();
        if (key == null && !mayCreate) throw new UnrecoverableKeyException("В Keystore нет ключа " + ALIAS);
        cipher.init(Cipher.ENCRYPT_MODE, key == null ? newKey() : key);
        // имя входит в подпись: чужой секрет под этим именем не откроется
        cipher.updateAAD(name.getBytes(StandardCharsets.UTF_8));
        byte[] iv = cipher.getIV();
        byte[] sealed = cipher.doFinal(value.getBytes(StandardCharsets.UTF_8));
        byte[] packed = new byte[iv.length + sealed.length];
        System.arraycopy(iv, 0, packed, 0, iv.length);
        System.arraycopy(sealed, 0, packed, iv.length, sealed.length);
        return Base64.encodeToString(packed, Base64.NO_WRAP);
    }

    private static String open(String name, String text) throws GeneralSecurityException, java.io.IOException {
        SecretKey key = key();
        if (key == null) throw new UnrecoverableKeyException("В Keystore нет ключа " + ALIAS);
        byte[] packed = Base64.decode(text, Base64.NO_WRAP);
        Cipher cipher = Cipher.getInstance(TRANSFORMATION);
        cipher.init(Cipher.DECRYPT_MODE, key, new GCMParameterSpec(TAG_BITS, packed, 0, IV_SIZE));
        cipher.updateAAD(name.getBytes(StandardCharsets.UTF_8));
        return new String(cipher.doFinal(packed, IV_SIZE, packed.length - IV_SIZE), StandardCharsets.UTF_8);
    }

    private static KeyStore keyStore() throws GeneralSecurityException, java.io.IOException {
        KeyStore store = KeyStore.getInstance("AndroidKeyStore");
        store.load(null);
        return store;
    }

    private static SecretKey key() throws GeneralSecurityException, java.io.IOException {
        Key key = keyStore().getKey(ALIAS, null);
        return key instanceof SecretKey ? (SecretKey) key : null;
    }

    private static SecretKey newKey() throws GeneralSecurityException {
        KeyGenerator generator = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore");
        generator.init(new KeyGenParameterSpec.Builder(ALIAS, KeyProperties.PURPOSE_ENCRYPT | KeyProperties.PURPOSE_DECRYPT)
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .setKeySize(256)
                .build());
        return generator.generateKey();
    }

    /** Ключа нет, он испорчен или закрыто другим ключом: ждать тут нечего. */
    private static boolean hopeless(Exception error) {
        return error instanceof AEADBadTagException || error instanceof InvalidKeyException || error instanceof UnrecoverableKeyException;
    }

    private static <T> T patiently(Work<T> work) throws Exception {
        for (int pause : PAUSES) {
            try {
                return work.run();
            } catch (Exception error) {
                // один короткий повтор есть и у безнадёжного: вдруг Keystore ошибся сам
                if (hopeless(error) && pause != PAUSES[0]) throw error;
                Log.w(TAG, "Keystore: " + error.getClass().getSimpleName() + ", повтор через " + pause + " мс");
                Thread.sleep(pause);
            }
        }
        return work.run();
    }
}
