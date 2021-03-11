package co.sageiptv.mobile

import android.content.Context
import androidx.multidex.MultiDex
import androidx.multidex.MultiDexApplication

class BaseApp : MultiDexApplication() {

    override fun attachBaseContext(base: Context?) {
        super.attachBaseContext(base)
        MultiDex.install(this)
    }
}