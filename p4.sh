#!/usr/bin/env bash
set -e

cat << 'EOF' > app/src/main/java/com/blocker/app/MainActivity.kt
package com.blocker.app

import android.Manifest
import android.app.Activity
import android.app.admin.DevicePolicyManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.media.projection.MediaProjectionManager
import android.net.Uri
import android.net.VpnService
import android.os.Build
import android.os.Bundle
import android.os.PowerManager
import android.provider.Settings
import android.text.InputType
import android.widget.EditText
import android.widget.Toast
import androidx.activity.result.contract.ActivityResultContracts
import androidx.appcompat.app.AlertDialog
import androidx.appcompat.app.AppCompatActivity
import androidx.appcompat.app.AppCompatDelegate
import androidx.core.content.ContextCompat
import androidx.core.os.LocaleListCompat
import com.blocker.app.databinding.ActivityMainBinding

class MainActivity : AppCompatActivity() {

    private lateinit var binding: ActivityMainBinding
    private lateinit var prefs: PrefsManager
    private lateinit var usageLimitManager: UsageLimitManager
    private var isBindingUi = false
    private var wantStartGuardAfterPerm = false

    private val notifLauncher = registerForActivityResult(
        ActivityResultContracts.RequestPermission()
    ) { granted ->
        if (granted && wantStartGuardAfterPerm) {
            wantStartGuardAfterPerm = false
            requestScreenCapture()
        }
    }

    private val vpnLauncher = registerForActivityResult(
        ActivityResultContracts.StartActivityForResult()
    ) { res ->
        if (res.resultCode == Activity.RESULT_OK) {
            startVpnService()
        }
        refreshUi()
    }

    private val screenCaptureLauncher = registerForActivityResult(
        ActivityResultContracts.StartActivityForResult()
    ) { res ->
        if (res.resultCode == Activity.RESULT_OK && res.data != null) {
            val intent = Intent(this, BlockerScreenGuardService::class.java).apply {
                action = BlockerScreenGuardService.ACTION_START
                putExtra(BlockerScreenGuardService.EXTRA_RESULT_CODE, res.resultCode)
                putExtra(BlockerScreenGuardService.EXTRA_RESULT_DATA, res.data)
            }
            ContextCompat.startForegroundService(this, intent)
        }
        refreshUi()
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivityMainBinding.inflate(layoutInflater)
        setContentView(binding.root)

        prefs = PrefsManager(this)
        usageLimitManager = UsageLimitManager(this)

        setupClicks()
    }

    override fun onResume() {
        super.onResume()
        refreshUi()
    }

    private fun setupClicks() {
        binding.btnQuickLang.setOnClickListener {
            val next = if (prefs.languageCode == "ar-EG") "en" else "ar-EG"
            prefs.languageCode = next
            AppCompatDelegate.setApplicationLocales(LocaleListCompat.forLanguageTags(next))
        }

        binding.btnOpenSettingsTop.setOnClickListener {
            requireAdminThen {
                startActivity(Intent(this, SettingsActivity::class.java))
            }
        }

        binding.cardSettings.setOnClickListener {
            requireAdminThen {
                startActivity(Intent(this, SettingsActivity::class.java))
            }
        }

        binding.cardAppBlocker.setOnClickListener {
            requireAdminThen {
                startActivity(Intent(this, AppBlockerActivity::class.java))
            }
        }

        binding.cardLimits.setOnClickListener {
            requireAdminThen {
                startActivity(Intent(this, LimitsActivity::class.java))
            }
        }

        binding.btnMasterProtect.setOnClickListener {
            if (!BlockerVpnService.isRunning) {
                prepareAndStartVpn()
            }
            if (!BlockerScreenGuardService.isRunning) {
                prepareAndStartScreenGuard()
            } else {
                stopScreenGuardService()
            }
        }

        binding.switchVpn.setOnCheckedChangeListener { _, checked ->
            if (isBindingUi) return@setOnCheckedChangeListener
            if (checked) {
                prepareAndStartVpn()
            } else {
                if (isStrictBlocked()) {
                    requireAdminThen(onCancel = { refreshUi() }) {
                        stopVpnService()
                    }
                } else {
                    stopVpnService()
                }
            }
        }

        binding.switchLiveGuard.setOnCheckedChangeListener { _, checked ->
            if (isBindingUi) return@setOnCheckedChangeListener
            if (checked) {
                prepareAndStartScreenGuard()
            } else {
                if (isStrictBlocked()) {
                    requireAdminThen(onCancel = { refreshUi() }) {
                        stopScreenGuardService()
                    }
                } else {
                    stopScreenGuardService()
                }
            }
        }

        binding.switchFemaleBlur.setOnCheckedChangeListener { _, checked ->
            if (isBindingUi) return@setOnCheckedChangeListener
            if (!checked && isStrictBlocked()) {
                requireAdminThen(onCancel = { refreshUi() }) {
                    prefs.isFemaleBlurEnabled = false
                    refreshUi()
                }
            } else {
                prefs.isFemaleBlurEnabled = checked
            }
        }

        binding.switchNsfwBlur.setOnCheckedChangeListener { _, checked ->
            if (isBindingUi) return@setOnCheckedChangeListener
            if (!checked && isStrictBlocked()) {
                requireAdminThen(onCancel = { refreshUi() }) {
                    prefs.isNsfwBlurEnabled = false
                    refreshUi()
                }
            } else {
                prefs.isNsfwBlurEnabled = checked
            }
        }

        binding.btnPermOverlay.setOnClickListener {
            if (!Settings.canDrawOverlays(this)) {
                val i = Intent(
                    Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                    Uri.parse("package:$packageName")
                )
                startActivity(i)
            }
        }

        binding.btnPermAccessibility.setOnClickListener {
            Toast.makeText(this, R.string.set_restricted_tip, Toast.LENGTH_LONG).show()
            startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS))
        }

        binding.btnPermUsage.setOnClickListener {
            startActivity(Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS))
        }

        binding.btnPermAdmin.setOnClickListener {
            val admin = ComponentName(this, BlockerAdminReceiver::class.java)
            val intent = Intent(DevicePolicyManager.ACTION_ADD_DEVICE_ADMIN).apply {
                putExtra(DevicePolicyManager.EXTRA_DEVICE_ADMIN, admin)
                putExtra(
                    DevicePolicyManager.EXTRA_ADD_EXPLANATION,
                    getString(R.string.device_admin_desc)
                )
            }
            startActivity(intent)
        }

        binding.btnPermBattery.setOnClickListener {
            try {
                val i = Intent(
                    Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
                    Uri.parse("package:$packageName")
                )
                startActivity(i)
            } catch (_: Exception) {
                startActivity(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))
            }
        }
    }

    private fun refreshUi() {
        isBindingUi = true

        binding.tvStreakDays.text = getString(R.string.streak_days_fmt, prefs.getCleanDays())
        binding.tvStatSites.text = prefs.blockedCount.toString()
        binding.tvStatBlurs.text = prefs.blurredCount.toString()
        binding.tvStatSearches.text = prefs.blockedSearchesCount.toString()
        binding.tvStatKicks.text = prefs.pornKickCount.toString()

        val vpnOn = BlockerVpnService.isRunning
        val guardOn = BlockerScreenGuardService.isRunning
        val accessOn = BlockerAccessibilityService.isServiceRunning

        binding.switchVpn.isChecked = vpnOn
        binding.switchLiveGuard.isChecked = guardOn
        binding.switchFemaleBlur.isChecked = prefs.isFemaleBlurEnabled
        binding.switchNsfwBlur.isChecked = prefs.isNsfwBlurEnabled

        when {
            vpnOn && guardOn && accessOn -> {
                binding.tvHeroTitle.setText(R.string.hero_protected)
                binding.tvHeroSub.setText(R.string.hero_sub_ready)
                binding.tvHeroStatusBadge.text = "100%"
                binding.btnMasterProtect.setText(R.string.btn_stop_guard)
            }
            vpnOn || guardOn || accessOn -> {
                binding.tvHeroTitle.setText(R.string.hero_partial)
                binding.tvHeroSub.setText(R.string.hero_sub_setup)
                binding.tvHeroStatusBadge.text = "PARTIAL"
                binding.btnMasterProtect.setText(
                    if (guardOn) R.string.btn_stop_guard else R.string.btn_start_all
                )
            }
            else -> {
                binding.tvHeroTitle.setText(R.string.hero_off)
                binding.tvHeroSub.setText(R.string.hero_sub_setup)
                binding.tvHeroStatusBadge.text = "OFF"
                binding.btnMasterProtect.setText(R.string.btn_start_all)
            }
        }

        binding.btnPermOverlay.text = formatPermRow(
            getString(R.string.perm_overlay),
            Settings.canDrawOverlays(this)
        )
        binding.btnPermAccessibility.text = formatPermRow(
            getString(R.string.perm_accessibility),
            BlockerAccessibilityService.isServiceRunning
        )
        binding.btnPermUsage.text = formatPermRow(
            getString(R.string.perm_usage),
            usageLimitManager.hasUsagePermission()
        )
        binding.btnPermAdmin.text = formatPermRow(
            getString(R.string.perm_admin),
            isDeviceAdminActive()
        )
        binding.btnPermBattery.text = formatPermRow(
            getString(R.string.perm_battery),
            isIgnoringBatteryOptimizations()
        )

        isBindingUi = false
    }

    private fun formatPermRow(label: String, granted: Boolean): String {
        val tag = if (granted) "✅ ${getString(R.string.perm_ok)}" else "⚠️ ${getString(R.string.perm_fix)}"
        return "$tag  •  $label"
    }

    private fun isDeviceAdminActive(): Boolean {
        val dpm = getSystemService(Context.DEVICE_POLICY_SERVICE) as DevicePolicyManager
        val admin = ComponentName(this, BlockerAdminReceiver::class.java)
        return dpm.isAdminActive(admin)
    }

    private fun isIgnoringBatteryOptimizations(): Boolean {
        val pm = getSystemService(PowerManager::class.java)
        return pm.isIgnoringBatteryOptimizations(packageName)
    }

    private fun prepareAndStartVpn() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS)
            != PackageManager.PERMISSION_GRANTED
        ) {
            notifLauncher.launch(Manifest.permission.POST_NOTIFICATIONS)
        }
        val prep = VpnService.prepare(this)
        if (prep != null) {
            vpnLauncher.launch(prep)
        } else {
            startVpnService()
            refreshUi()
        }
    }

    private fun startVpnService() {
        val i = Intent(this, BlockerVpnService::class.java).apply {
            action = BlockerVpnService.ACTION_START
        }
        ContextCompat.startForegroundService(this, i)
    }

    private fun stopVpnService() {
        val i = Intent(this, BlockerVpnService::class.java).apply {
            action = BlockerVpnService.ACTION_STOP
        }
        startService(i)
        binding.root.postDelayed({ refreshUi() }, 250L)
    }

    private fun prepareAndStartScreenGuard() {
        if (!Settings.canDrawOverlays(this)) {
            Toast.makeText(this, R.string.perm_overlay, Toast.LENGTH_LONG).show()
            startActivity(
                Intent(
                    Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                    Uri.parse("package:$packageName")
                )
            )
            refreshUi()
            return
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS)
            != PackageManager.PERMISSION_GRANTED
        ) {
            wantStartGuardAfterPerm = true
            notifLauncher.launch(Manifest.permission.POST_NOTIFICATIONS)
            return
        }
        requestScreenCapture()
    }

    private fun requestScreenCapture() {
        val mpm = getSystemService(MediaProjectionManager::class.java)
        screenCaptureLauncher.launch(mpm.createScreenCaptureIntent())
    }

    private fun stopScreenGuardService() {
        val i = Intent(this, BlockerScreenGuardService::class.java).apply {
            action = BlockerScreenGuardService.ACTION_STOP
        }
        startService(i)
        binding.root.postDelayed({ refreshUi() }, 250L)
    }

    private fun isStrictBlocked(): Boolean =
        prefs.isStrictLockMode && prefs.hasPin() && !prefs.isAdminUnlocked()

    private fun requireAdminThen(onCancel: (() -> Unit)? = null, action: () -> Unit) {
        if (!prefs.hasPin() || (!prefs.isAntiTamperEnabled && !prefs.isStrictLockMode) || prefs.isAdminUnlocked()) {
            action()
            return
        }
        val input = EditText(this).apply {
            inputType = InputType.TYPE_CLASS_NUMBER or InputType.TYPE_NUMBER_VARIATION_PASSWORD
            hint = getString(R.string.lock_pin_hint)
        }
        AlertDialog.Builder(this)
            .setTitle(R.string.lock_title_admin)
            .setView(input)
            .setPositiveButton(R.string.lock_btn_unlock) { _, _ ->
                if (prefs.verifyPin(input.text.toString().trim())) {
                    prefs.grantAdminUnlock()
                    action()
                } else {
                    Toast.makeText(this, R.string.lock_wrong_pin, Toast.LENGTH_SHORT).show()
                    onCancel?.invoke()
                }
            }
            .setNegativeButton(R.string.btn_cancel) { _, _ ->
                onCancel?.invoke()
            }
            .setOnCancelListener {
                onCancel?.invoke()
            }
            .show()
    }
}
EOF

cat << 'EOF' > app/src/main/java/com/blocker/app/AppBlockerActivity.kt
package com.blocker.app

import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.drawable.Drawable
import android.os.Bundle
import android.text.Editable
import android.text.InputType
import android.text.TextWatcher
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.BaseAdapter
import android.widget.EditText
import android.widget.ImageView
import android.widget.TextView
import androidx.appcompat.app.AlertDialog
import androidx.appcompat.app.AppCompatActivity
import androidx.lifecycle.lifecycleScope
import com.blocker.app.databinding.ActivityAppBlockerBinding
import com.google.android.material.switchmaterial.SwitchMaterial
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.util.Locale

class AppBlockerActivity : AppCompatActivity() {

    private data class AppEntry(
        val pkg: String,
        val label: String,
        val icon: Drawable
    )

    private lateinit var binding: ActivityAppBlockerBinding
    private lateinit var prefs: PrefsManager
    private var allApps: List<AppEntry> = emptyList()
    private var filteredApps: List<AppEntry> = emptyList()
    private lateinit var adapter: AppListAdapter

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivityAppBlockerBinding.inflate(layoutInflater)
        setContentView(binding.root)

        prefs = PrefsManager(this)
        adapter = AppListAdapter()
        binding.lvApps.adapter = adapter

        binding.btnBackApps.setOnClickListener { finish() }

        binding.etSearchApps.addTextChangedListener(object : TextWatcher {
            override fun beforeTextChanged(s: CharSequence?, start: Int, count: Int, after: Int) {}
            override fun onTextChanged(s: CharSequence?, start: Int, before: Int, count: Int) {
                filterApps(s?.toString() ?: "")
            }
            override fun afterTextChanged(s: Editable?) {}
        })

        loadInstalledApps()
    }

    private fun loadInstalledApps() {
        lifecycleScope.launch(Dispatchers.IO) {
            val pm = packageManager
            val mainIntent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
            val resolved = pm.queryIntentActivities(mainIntent, PackageManager.MATCH_ALL)
            val seen = HashSet<String>()
            val list = ArrayList<AppEntry>()

            for (ri in resolved) {
                val pkg = ri.activityInfo?.packageName ?: continue
                if (pkg == packageName || !seen.add(pkg)) continue
                val label = ri.loadLabel(pm)?.toString() ?: pkg
                val icon = ri.loadIcon(pm)
                list.add(AppEntry(pkg, label, icon))
            }
            list.sortBy { it.label.lowercase(Locale.getDefault()) }

            withContext(Dispatchers.Main) {
                allApps = list
                filterApps(binding.etSearchApps.text?.toString() ?: "")
            }
        }
    }

    private fun filterApps(query: String) {
        val q = query.trim().lowercase(Locale.getDefault())
        filteredApps = if (q.isEmpty()) {
            allApps
        } else {
            allApps.filter {
                it.label.lowercase(Locale.getDefault()).contains(q) ||
                    it.pkg.lowercase(Locale.getDefault()).contains(q)
            }
        }
        adapter.notifyDataSetChanged()
    }

    private fun showAppPinDialog(app: AppEntry) {
        val input = EditText(this).apply {
            inputType = InputType.TYPE_CLASS_NUMBER or InputType.TYPE_NUMBER_VARIATION_PASSWORD
            hint = getString(R.string.apps_pin_hint)
        }
        AlertDialog.Builder(this)
            .setTitle(getString(R.string.apps_pin_dialog_title, app.label))
            .setView(input)
            .setPositiveButton(R.string.btn_save) { _, _ ->
                prefs.setAppCustomPin(app.pkg, input.text.toString().trim())
                adapter.notifyDataSetChanged()
            }
            .setNegativeButton(R.string.btn_cancel, null)
            .show()
    }

    private inner class AppListAdapter : BaseAdapter() {
        override fun getCount(): Int = filteredApps.size
        override fun getItem(position: Int): AppEntry = filteredApps[position]
        override fun getItemId(position: Int): Long = position.toLong()

        override fun getView(position: Int, convertView: View?, parent: ViewGroup?): View {
            val view = convertView ?: LayoutInflater.from(this@AppBlockerActivity)
                .inflate(R.layout.item_app_row, parent, false)

            val app = getItem(position)
            val ivIcon = view.findViewById<ImageView>(R.id.ivAppIcon)
            val tvName = view.findViewById<TextView>(R.id.tvAppName)
            val tvPinStatus = view.findViewById<TextView>(R.id.tvAppPinStatus)
            val btnSetPin = view.findViewById<TextView>(R.id.btnSetAppPin)
            val switchLock = view.findViewById<SwitchMaterial>(R.id.switchLockApp)

            ivIcon.setImageDrawable(app.icon)
            tvName.text = app.label
            tvPinStatus.setText(
                if (prefs.hasAppCustomPin(app.pkg)) R.string.apps_pin_custom_set
                else R.string.apps_pin_master
            )

            btnSetPin.setOnClickListener { showAppPinDialog(app) }

            switchLock.setOnCheckedChangeListener(null)
            switchLock.isChecked = prefs.lockedAppPackages.contains(app.pkg)
            switchLock.setOnCheckedChangeListener { _, isChecked ->
                val set = HashSet(prefs.lockedAppPackages)
                if (isChecked) set.add(app.pkg) else set.remove(app.pkg)
                prefs.lockedAppPackages = set
            }

            return view
        }
    }
}
EOF

cat << 'EOF' > app/src/main/java/com/blocker/app/LimitsActivity.kt
package com.blocker.app

import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.drawable.Drawable
import android.os.Bundle
import android.text.InputType
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.BaseAdapter
import android.widget.EditText
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.TextView
import android.widget.Toast
import androidx.appcompat.app.AlertDialog
import androidx.appcompat.app.AppCompatActivity
import androidx.lifecycle.lifecycleScope
import com.blocker.app.databinding.ActivityLimitsBinding
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.util.Locale

class LimitsActivity : AppCompatActivity() {

    private data class LimitAppItem(
        val pkg: String,
        val label: String,
        val icon: Drawable,
        val todayMinutes: Int
    )

    private lateinit var binding: ActivityLimitsBinding
    private lateinit var prefs: PrefsManager
    private lateinit var usageLimitManager: UsageLimitManager
    private var apps: List<LimitAppItem> = emptyList()
    private lateinit var adapter: LimitsAdapter

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivityLimitsBinding.inflate(layoutInflater)
        setContentView(binding.root)

        prefs = PrefsManager(this)
        usageLimitManager = UsageLimitManager(this)
        adapter = LimitsAdapter()
        binding.lvLimits.adapter = adapter

        binding.btnBackLimits.setOnClickListener { finish() }

        if (prefs.phoneDailyLimitMin > 0) binding.etPhoneDaily.setText(prefs.phoneDailyLimitMin.toString())
        if (prefs.phoneWeeklyLimitMin > 0) binding.etPhoneWeekly.setText(prefs.phoneWeeklyLimitMin.toString())
        if (prefs.phoneMonthlyLimitMin > 0) binding.etPhoneMonthly.setText(prefs.phoneMonthlyLimitMin.toString())

        binding.switchFloatingTimer.isChecked = prefs.isFloatingTimerEnabled
        binding.switchFloatingTimer.setOnCheckedChangeListener { _, checked ->
            prefs.isFloatingTimerEnabled = checked
        }

        binding.btnSavePhoneLimits.setOnClickListener {
            prefs.phoneDailyLimitMin = binding.etPhoneDaily.text.toString().trim().toIntOrNull() ?: 0
            prefs.phoneWeeklyLimitMin = binding.etPhoneWeekly.text.toString().trim().toIntOrNull() ?: 0
            prefs.phoneMonthlyLimitMin = binding.etPhoneMonthly.text.toString().trim().toIntOrNull() ?: 0
            Toast.makeText(this, R.string.limits_saved, Toast.LENGTH_SHORT).show()
        }

        loadAppsWithUsage()
    }

    private fun loadAppsWithUsage() {
        lifecycleScope.launch(Dispatchers.IO) {
            val pm = packageManager
            val mainIntent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
            val resolved = pm.queryIntentActivities(mainIntent, PackageManager.MATCH_ALL)
            val seen = HashSet<String>()
            val list = ArrayList<LimitAppItem>()

            for (ri in resolved) {
                val pkg = ri.activityInfo?.packageName ?: continue
                if (pkg == packageName || !seen.add(pkg)) continue
                val label = ri.loadLabel(pm)?.toString() ?: pkg
                val icon = ri.loadIcon(pm)
                val todayMin = (usageLimitManager.getAppUsageMillis(pkg, UsageLimitManager.Period.DAILY) / 60_000L).toInt()
                list.add(LimitAppItem(pkg, label, icon, todayMin))
            }
            list.sortWith(
                compareByDescending<LimitAppItem> { prefs.hasAnyLimitForApp(it.pkg) }
                    .thenByDescending { it.todayMinutes }
                    .thenBy { it.label.lowercase(Locale.getDefault()) }
            )

            withContext(Dispatchers.Main) {
                apps = list
                adapter.notifyDataSetChanged()
            }
        }
    }

    private fun showEditLimitDialog(item: LimitAppItem) {
        val box = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(48, 24, 48, 8)
        }
        val etDaily = EditText(this).apply {
            inputType = InputType.TYPE_CLASS_NUMBER
            hint = getString(R.string.limits_daily_hint)
            val cur = prefs.getAppDailyLimit(item.pkg)
            if (cur > 0) setText(cur.toString())
        }
        val etWeekly = EditText(this).apply {
            inputType = InputType.TYPE_CLASS_NUMBER
            hint = getString(R.string.limits_weekly_hint)
            val cur = prefs.getAppWeeklyLimit(item.pkg)
            if (cur > 0) setText(cur.toString())
        }
        val etMonthly = EditText(this).apply {
            inputType = InputType.TYPE_CLASS_NUMBER
            hint = getString(R.string.limits_monthly_hint)
            val cur = prefs.getAppMonthlyLimit(item.pkg)
            if (cur > 0) setText(cur.toString())
        }
        box.addView(etDaily)
        box.addView(etWeekly)
        box.addView(etMonthly)

        AlertDialog.Builder(this)
            .setTitle(item.label)
            .setView(box)
            .setPositiveButton(R.string.btn_save) { _, _ ->
                prefs.setAppLimits(
                    item.pkg,
                    etDaily.text.toString().trim().toIntOrNull() ?: 0,
                    etWeekly.text.toString().trim().toIntOrNull() ?: 0,
                    etMonthly.text.toString().trim().toIntOrNull() ?: 0
                )
                Toast.makeText(this, R.string.limits_saved, Toast.LENGTH_SHORT).show()
                adapter.notifyDataSetChanged()
            }
            .setNegativeButton(R.string.btn_cancel, null)
            .show()
    }

    private inner class LimitsAdapter : BaseAdapter() {
        override fun getCount(): Int = apps.size
        override fun getItem(position: Int): LimitAppItem = apps[position]
        override fun getItemId(position: Int): Long = position.toLong()

        override fun getView(position: Int, convertView: View?, parent: ViewGroup?): View {
            val view = convertView ?: LayoutInflater.from(this@LimitsActivity)
                .inflate(R.layout.item_limit_row, parent, false)

            val item = getItem(position)
            val ivIcon = view.findViewById<ImageView>(R.id.ivLimitAppIcon)
            val tvName = view.findViewById<TextView>(R.id.tvLimitAppName)
            val tvSummary = view.findViewById<TextView>(R.id.tvLimitSummary)
            val btnEdit = view.findViewById<TextView>(R.id.btnEditAppLimit)

            ivIcon.setImageDrawable(item.icon)
            tvName.text = item.label

            val d = prefs.getAppDailyLimit(item.pkg)
            val w = prefs.getAppWeeklyLimit(item.pkg)
            val m = prefs.getAppMonthlyLimit(item.pkg)
            val todayStr = getString(R.string.limits_today_fmt, item.todayMinutes)
            val limitStr = if (d == 0 && w == 0 && m == 0) {
                getString(R.string.limits_none)
            } else {
                "D:${d}m • W:${w}m • M:${m}m"
            }
            tvSummary.text = "$todayStr  |  $limitStr"

            btnEdit.setOnClickListener { showEditLimitDialog(item) }
            return view
        }
    }
}
EOF

cat << 'EOF' > app/src/main/java/com/blocker/app/SettingsActivity.kt
package com.blocker.app

import android.os.Bundle
import android.text.InputType
import android.widget.EditText
import android.widget.Toast
import androidx.appcompat.app.AlertDialog
import androidx.appcompat.app.AppCompatActivity
import androidx.appcompat.app.AppCompatDelegate
import androidx.core.os.LocaleListCompat
import com.blocker.app.databinding.ActivitySettingsBinding

class SettingsActivity : AppCompatActivity() {

    private lateinit var binding: ActivitySettingsBinding
    private lateinit var prefs: PrefsManager

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivitySettingsBinding.inflate(layoutInflater)
        setContentView(binding.root)

        prefs = PrefsManager(this)
        binding.btnBackSettings.setOnClickListener { finish() }

        if (prefs.languageCode == "en") {
            binding.rbLangEn.isChecked = true
        } else {
            binding.rbLangEg.isChecked = true
        }
        binding.rgLanguage.setOnCheckedChangeListener { _, checkedId ->
            val tag = if (checkedId == R.id.rbLangEn) "en" else "ar-EG"
            if (tag != prefs.languageCode) {
                prefs.languageCode = tag
                AppCompatDelegate.setApplicationLocales(LocaleListCompat.forLanguageTags(tag))
            }
        }

        binding.switchSolidBlack.isChecked = prefs.isSolidBlackCover
        binding.switchSolidBlack.setOnCheckedChangeListener { _, c -> prefs.isSolidBlackCover = c }

        binding.switchKickPorn.isChecked = prefs.isKickOnExplicitEnabled
        binding.switchKickPorn.setOnCheckedChangeListener { _, c -> prefs.isKickOnExplicitEnabled = c }

        binding.switchSearchGuard.isChecked = prefs.isSearchGuardEnabled
        binding.switchSearchGuard.setOnCheckedChangeListener { _, c -> prefs.isSearchGuardEnabled = c }

        binding.switchAntiTamper.isChecked = prefs.isAntiTamperEnabled
        binding.switchAntiTamper.setOnCheckedChangeListener { _, c -> prefs.isAntiTamperEnabled = c }

        binding.switchStrictLock.isChecked = prefs.isStrictLockMode
        binding.switchStrictLock.setOnCheckedChangeListener { _, c -> prefs.isStrictLockMode = c }

        when (prefs.blurSensitivity) {
            0 -> binding.rbSensNormal.isChecked = true
            1 -> binding.rbSensHigh.isChecked = true
            else -> binding.rbSensMax.isChecked = true
        }
        binding.rgSensitivity.setOnCheckedChangeListener { _, checkedId ->
            prefs.blurSensitivity = when (checkedId) {
                R.id.rbSensNormal -> 0
                R.id.rbSensHigh -> 1
                else -> 2
            }
        }

        binding.btnSetMasterPin.setOnClickListener {
            val input = EditText(this).apply {
                inputType = InputType.TYPE_CLASS_NUMBER or InputType.TYPE_NUMBER_VARIATION_PASSWORD
                hint = getString(R.string.lock_pin_hint)
            }
            AlertDialog.Builder(this)
                .setTitle(R.string.set_master_pin_btn)
                .setView(input)
                .setPositiveButton(R.string.btn_save) { _, _ ->
                    val raw = input.text.toString().trim()
                    if (raw.length >= 4) {
                        prefs.setPin(raw)
                        Toast.makeText(this, R.string.pin_saved, Toast.LENGTH_SHORT).show()
                    }
                }
                .setNegativeButton(R.string.btn_cancel, null)
                .show()
        }

        binding.btnResetStreak.setOnClickListener {
            prefs.resetStreak()
            Toast.makeText(this, R.string.streak_sub, Toast.LENGTH_SHORT).show()
        }
    }
}
EOF

cat << 'EOF' > app/src/main/java/com/blocker/app/LockOverlayActivity.kt
package com.blocker.app

import android.content.Intent
import android.os.Bundle
import android.view.View
import android.widget.Toast
import androidx.activity.OnBackPressedCallback
import androidx.appcompat.app.AppCompatActivity
import com.blocker.app.databinding.ActivityLockOverlayBinding

class LockOverlayActivity : AppCompatActivity() {

    companion object {
        const val EXTRA_MODE = "extra_mode"
        const val EXTRA_PKG = "extra_pkg"
        const val MODE_ADMIN_PIN = "mode_admin_pin"
        const val MODE_APP_LOCK = "mode_app_lock"
        const val MODE_PORN_KICK = "mode_porn_kick"
        const val MODE_LIMIT_REACHED = "mode_limit_reached"
    }

    private lateinit var binding: ActivityLockOverlayBinding
    private lateinit var prefs: PrefsManager
    private var mode: String = MODE_LIMIT_REACHED
    private var targetPkg: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivityLockOverlayBinding.inflate(layoutInflater)
        setContentView(binding.root)

        prefs = PrefsManager(this)

        onBackPressedDispatcher.addCallback(this, object : OnBackPressedCallback(true) {
            override fun handleOnBackPressed() {
                goHome()
            }
        })

        handleIntent(intent)

        binding.btnGoHomeLock.setOnClickListener { goHome() }

        binding.btnUnlockWithPin.setOnClickListener {
            val entered = binding.etUnlockPin.text.toString().trim()
            val pkg = targetPkg
            when (mode) {
                MODE_ADMIN_PIN -> {
                    if (!prefs.hasPin() || prefs.verifyPin(entered)) {
                        prefs.grantAdminUnlock()
                        finish()
                    } else {
                        Toast.makeText(this, R.string.lock_wrong_pin, Toast.LENGTH_SHORT).show()
                    }
                }
                MODE_APP_LOCK, MODE_LIMIT_REACHED -> {
                    if (pkg == null) {
                        goHome()
                        return@setOnClickListener
                    }
                    if (!prefs.canUnlockAppOrPhone(pkg)) {
                        Toast.makeText(this, R.string.lock_no_pin_set, Toast.LENGTH_LONG).show()
                        return@setOnClickListener
                    }
                    if (prefs.verifyAppUnlockPin(pkg, entered)) {
                        val duration = if (mode == MODE_LIMIT_REACHED) 300_000L else 600_000L
                        prefs.grantAppUnlock(pkg, duration)
                        packageManager.getLaunchIntentForPackage(pkg)?.let { startActivity(it) }
                        finish()
                    } else {
                        Toast.makeText(this, R.string.lock_wrong_pin, Toast.LENGTH_SHORT).show()
                    }
                }
                else -> goHome()
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleIntent(intent)
    }

    private fun handleIntent(intent: Intent?) {
        mode = intent?.getStringExtra(EXTRA_MODE) ?: MODE_LIMIT_REACHED
        targetPkg = intent?.getStringExtra(EXTRA_PKG)
        binding.etUnlockPin.setText("")

        val pkg = targetPkg
        if (!pkg.isNullOrBlank()) {
            try {
                val ai = packageManager.getApplicationInfo(pkg, 0)
                binding.ivLockedAppIcon.setImageDrawable(packageManager.getApplicationIcon(ai))
                binding.tvLockedAppName.text = packageManager.getApplicationLabel(ai)
                binding.tvLockedAppName.visibility = View.VISIBLE
            } catch (_: Exception) {
                binding.ivLockedAppIcon.setImageResource(R.mipmap.ic_launcher)
                binding.tvLockedAppName.visibility = View.GONE
            }
        } else {
            binding.ivLockedAppIcon.setImageResource(R.mipmap.ic_launcher)
            binding.tvLockedAppName.visibility = View.GONE
        }

        when (mode) {
            MODE_ADMIN_PIN -> {
                binding.tvLockTitle.setText(R.string.lock_title_admin)
                binding.etUnlockPin.visibility = View.VISIBLE
                binding.btnUnlockWithPin.visibility = View.VISIBLE
            }
            MODE_APP_LOCK -> {
                binding.tvLockTitle.setText(R.string.lock_title_app)
                binding.etUnlockPin.visibility = View.VISIBLE
                binding.btnUnlockWithPin.visibility = View.VISIBLE
            }
            MODE_PORN_KICK -> {
                binding.tvLockTitle.setText(R.string.lock_title_porn)
                binding.etUnlockPin.visibility = View.GONE
                binding.btnUnlockWithPin.visibility = View.GONE
            }
            else -> {
                binding.tvLockTitle.setText(R.string.lock_title_limit)
                binding.etUnlockPin.visibility = View.VISIBLE
                binding.btnUnlockWithPin.visibility = View.VISIBLE
            }
        }
        binding.tvLockMessage.setText(R.string.lock_abdulrahman_msg)
    }

    private fun goHome() {
        val home = Intent(Intent.ACTION_MAIN).apply {
            addCategory(Intent.CATEGORY_HOME)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK
        }
        startActivity(home)
        finish()
    }
}
EOF
