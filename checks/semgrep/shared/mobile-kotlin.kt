// Fixtures for mobile-kotlin.yaml
fun save(prefs: SharedPreferences, token: String, theme: String, webView: WebView) {
    // ruleid: va-android-token-in-shared-preferences
    prefs.edit().putString("auth_token", token).apply()
    // ok: va-android-token-in-shared-preferences
    prefs.edit().putString("theme", theme).apply()
    // ruleid: va-android-webview-file-access
    webView.settings.allowUniversalAccessFromFileURLs = true
    // ok: va-android-webview-file-access
    webView.settings.allowFileAccess = false
}

fun saveEncrypted(context: Context, masterKey: MasterKey, token: String) {
    val securePrefs = EncryptedSharedPreferences.create(context, "auth", masterKey, AES256_SIV, AES256_GCM)
    // ok: va-android-token-in-shared-preferences
    securePrefs.edit().putString("auth_token", token).apply()
}

fun saveEncryptedOtherName(context: Context, masterKey: MasterKey, token: String) {
    val store = EncryptedSharedPreferences.create(context, "auth", masterKey, AES256_SIV, AES256_GCM)
    // ok: va-android-token-in-shared-preferences
    store.edit().putString("auth_token", token).apply()
}

fun savePlain(context: Context, token: String) {
    val store = context.getSharedPreferences("auth", Context.MODE_PRIVATE)
    // ruleid: va-android-token-in-shared-preferences
    store.edit().putString("refresh_token", token).apply()
}
