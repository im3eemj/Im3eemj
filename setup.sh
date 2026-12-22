#!/bin/bash
set -e

mkdir -p app/src/main/java/com/example/hesabyar/ui/theme
mkdir -p app/src/main/java/com/example/hesabyar/ui/components
mkdir -p app/src/main/java/com/example/hesabyar/core
mkdir -p app/src/main/java/com/example/hesabyar/data/db
mkdir -p app/src/main/java/com/example/hesabyar/data/repo
mkdir -p app/src/main/java/com/example/hesabyar/data/prefs
mkdir -p app/src/main/java/com/example/hesabyar/domain
mkdir -p app/src/main/java/com/example/hesabyar/notify
mkdir -p app/src/main/res/values
mkdir -p app/src/main/res/font
mkdir -p app/src/test/java/com/example/hesabyar

for d in core data/db data/repo data/prefs domain notify; do
  touch app/src/main/java/com/example/hesabyar/$d/.gitkeep
done
touch app/src/test/java/com/example/hesabyar/.gitkeep

cat > .gitignore <<'EOF'
*.iml
.gradle/
build/
local.properties
.idea/
.DS_Store
captures/
.externalNativeBuild/
.cxx/
EOF

cat > settings.gradle.kts <<'EOF'
pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
    }
}
rootProject.name = "HesabYar"
include(":app")
EOF

cat > build.gradle.kts <<'EOF'
plugins {
    id("com.android.application") version "8.7.3" apply false
    id("org.jetbrains.kotlin.android") version "2.0.21" apply false
    id("org.jetbrains.kotlin.plugin.compose") version "2.0.21" apply false
    id("com.google.devtools.ksp") version "2.0.21-1.0.28" apply false
    id("com.google.dagger.hilt.android") version "2.52" apply false
}
EOF

cat > gradle.properties <<'EOF'
org.gradle.jvmargs=-Xmx3g -Dfile.encoding=UTF-8
org.gradle.caching=true
android.useAndroidX=true
android.nonTransitiveRClass=true
kotlin.code.style=official
EOF

cat > app/build.gradle.kts <<'EOF'
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("org.jetbrains.kotlin.plugin.compose")
    id("com.google.devtools.ksp")
    id("com.google.dagger.hilt.android")
}

android {
    namespace = "com.example.hesabyar"
    compileSdk = 35

    defaultConfig {
        applicationId = "com.example.hesabyar"
        minSdk = 26
        targetSdk = 35
        versionCode = 1
        versionName = "1.0"
    }

    buildTypes {
        release {
            isMinifyEnabled = false
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions {
        jvmTarget = "17"
    }
    buildFeatures {
        compose = true
    }
    packaging {
        resources.excludes += "/META-INF/{AL2.0,LGPL2.1}"
    }
}

ksp {
    arg("room.schemaLocation", "$projectDir/schemas")
}

dependencies {
    implementation("androidx.core:core-ktx:1.15.0")
    implementation("androidx.activity:activity-compose:1.9.3")
    implementation("androidx.fragment:fragment-ktx:1.8.5")
    implementation("androidx.lifecycle:lifecycle-runtime-compose:2.8.7")
    implementation("androidx.lifecycle:lifecycle-viewmodel-compose:2.8.7")

    val composeBom = platform("androidx.compose:compose-bom:2024.10.01")
    implementation(composeBom)
    implementation("androidx.compose.ui:ui")
    implementation("androidx.compose.ui:ui-graphics")
    implementation("androidx.compose.material3:material3")
    implementation("androidx.compose.material:material-icons-extended")
    implementation("androidx.navigation:navigation-compose:2.8.3")

    implementation("com.google.dagger:hilt-android:2.52")
    ksp("com.google.dagger:hilt-compiler:2.52")
    implementation("androidx.hilt:hilt-navigation-compose:1.2.0")

    implementation("androidx.room:room-runtime:2.6.1")
    implementation("androidx.room:room-ktx:2.6.1")
    ksp("androidx.room:room-compiler:2.6.1")

    implementation("androidx.datastore:datastore-preferences:1.1.1")
    implementation("androidx.work:work-runtime-ktx:2.9.1")
    implementation("androidx.biometric:biometric:1.1.0")

    testImplementation("junit:junit:4.13.2")
}
EOF

cat > app/src/main/AndroidManifest.xml <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">

    <application
        android:name=".App"
        android:allowBackup="false"
        android:label="@string/app_name"
        android:supportsRtl="true"
        android:theme="@style/Theme.HesabYar">

        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:windowSoftInputMode="adjustResize">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
    </application>
</manifest>
EOF

cat > app/src/main/res/values/themes.xml <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="Theme.HesabYar" parent="android:Theme.Material.NoActionBar">
        <item name="android:windowBackground">@color/bg_deep</item>
        <item name="android:statusBarColor">@android:color/transparent</item>
        <item name="android:navigationBarColor">@android:color/transparent</item>
    </style>
</resources>
EOF

cat > app/src/main/res/values/colors.xml <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="bg_deep">#FF0B0D1A</color>
</resources>
EOF

cat > app/src/main/res/values/strings.xml <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="app_name">حساب‌یار</string>

    <string name="tab_dashboard">داشبورد</string>
    <string name="tab_accounts">حساب‌ها</string>
    <string name="tab_transactions">تراکنش‌ها</string>
    <string name="tab_installments">اقساط</string>
    <string name="tab_more">بیشتر</string>

    <string name="welcome_title">به حساب‌یار خوش آمدی</string>
    <string name="welcome_subtitle">دخل و خرجت را هوشمند مدیریت کن</string>
    <string name="total_balance">موجودی کل</string>
    <string name="color_income">درآمد</string>
    <string name="color_expense">هزینه</string>
    <string name="color_installment">قسط</string>
    <string name="color_saving">پس‌انداز</string>
    <string name="placeholder_soon">این بخش در مراحل بعد ساخته می‌شود</string>
</resources>
EOF

BASE=app/src/main/java/com/example/hesabyar

cat > $BASE/App.kt <<'EOF'
package com.example.hesabyar

import android.app.Application
import dagger.hilt.android.HiltAndroidApp

@HiltAndroidApp
class App : Application()
EOF

cat > $BASE/MainActivity.kt <<'EOF'
package com.example.hesabyar

import android.graphics.Color
import android.os.Bundle
import androidx.activity.SystemBarStyle
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.fragment.app.FragmentActivity
import com.example.hesabyar.ui.AppRoot
import com.example.hesabyar.ui.theme.HesabYarTheme
import dagger.hilt.android.AndroidEntryPoint

@AndroidEntryPoint
class MainActivity : FragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge(
            statusBarStyle = SystemBarStyle.dark(Color.TRANSPARENT),
            navigationBarStyle = SystemBarStyle.dark(Color.TRANSPARENT)
        )
        setContent {
            HesabYarTheme {
                AppRoot()
            }
        }
    }
}
EOF

cat > $BASE/ui/theme/Color.kt <<'EOF'
package com.example.hesabyar.ui.theme

import androidx.compose.ui.graphics.Color

val BgDeep = Color(0xFF0B0D1A)
val BgMid = Color(0xFF151933)

val PastelBlue = Color(0xFF8EC5FF)
val PastelRed = Color(0xFFFF9AA2)
val PastelGreen = Color(0xFFA8E6CF)
val PastelYellow = Color(0xFFFFE29A)
val PastelPurple = Color(0xFFC3B1E1)

val TextPrimary = Color(0xFFF4F5FA)
val TextSecondary = Color(0xFFA9AEC7)

// رنگ‌های معنایی ثابت
val IncomeColor = PastelGreen
val ExpenseColor = PastelRed
val InstallmentColor = PastelYellow
val SavingColor = PastelBlue
EOF

cat > $BASE/ui/theme/Type.kt <<'EOF'
package com.example.hesabyar.ui.theme

import androidx.compose.material3.Typography
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import com.example.hesabyar.R

val Vazir = FontFamily(
    Font(R.font.vazirmatn_regular, FontWeight.Normal),
    Font(R.font.vazirmatn_medium, FontWeight.Medium),
    Font(R.font.vazirmatn_bold, FontWeight.Bold)
)

private fun Typography.withFont(f: FontFamily) = copy(
    displayLarge = displayLarge.copy(fontFamily = f),
    displayMedium = displayMedium.copy(fontFamily = f),
    displaySmall = displaySmall.copy(fontFamily = f),
    headlineLarge = headlineLarge.copy(fontFamily = f),
    headlineMedium = headlineMedium.copy(fontFamily = f),
    headlineSmall = headlineSmall.copy(fontFamily = f),
    titleLarge = titleLarge.copy(fontFamily = f),
    titleMedium = titleMedium.copy(fontFamily = f),
    titleSmall = titleSmall.copy(fontFamily = f),
    bodyLarge = bodyLarge.copy(fontFamily = f),
    bodyMedium = bodyMedium.copy(fontFamily = f),
    bodySmall = bodySmall.copy(fontFamily = f),
    labelLarge = labelLarge.copy(fontFamily = f),
    labelMedium = labelMedium.copy(fontFamily = f),
    labelSmall = labelSmall.copy(fontFamily = f)
)

val AppTypography = Typography().withFont(Vazir)
EOF

cat > $BASE/ui/theme/Theme.kt <<'EOF'
package com.example.hesabyar.ui.theme

import androidx.compose.material3.LocalContentColor
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.unit.LayoutDirection

private val GlassDarkScheme = darkColorScheme(
    primary = PastelBlue,
    onPrimary = BgDeep,
    secondary = PastelPurple,
    onSecondary = BgDeep,
    tertiary = PastelGreen,
    onTertiary = BgDeep,
    error = PastelRed,
    onError = BgDeep,
    background = BgDeep,
    onBackground = TextPrimary,
    surface = BgMid,
    onSurface = TextPrimary,
    onSurfaceVariant = TextSecondary
)

@Composable
fun HesabYarTheme(content: @Composable () -> Unit) {
    CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Rtl) {
        MaterialTheme(
            colorScheme = GlassDarkScheme,
            typography = AppTypography
        ) {
            CompositionLocalProvider(
                LocalContentColor provides TextPrimary,
                content = content
            )
        }
    }
}
EOF

cat > $BASE/ui/components/GlassComponents.kt <<'EOF'
package com.example.hesabyar.ui.components

import androidx.compose.animation.animateColorAsState
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxScope
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.example.hesabyar.ui.theme.BgDeep
import com.example.hesabyar.ui.theme.BgMid
import com.example.hesabyar.ui.theme.PastelBlue
import com.example.hesabyar.ui.theme.PastelGreen
import com.example.hesabyar.ui.theme.PastelPurple
import com.example.hesabyar.ui.theme.PastelRed
import com.example.hesabyar.ui.theme.TextSecondary

/** پس‌زمینهٔ تیره با هاله‌های رنگی نرم (پایهٔ افکت شیشه‌ای) */
@Composable
fun GlassBackground(
    modifier: Modifier = Modifier,
    content: @Composable BoxScope.() -> Unit
) {
    Box(
        modifier = modifier
            .fillMaxSize()
            .background(Brush.verticalGradient(listOf(BgMid, BgDeep)))
    ) {
        Canvas(Modifier.fillMaxSize()) {
            val w = size.width
            val h = size.height
            val r = size.maxDimension * 0.55f
            drawRect(
                Brush.radialGradient(
                    listOf(PastelPurple.copy(alpha = 0.40f), Color.Transparent),
                    center = Offset(w * 0.9f, h * 0.08f), radius = r
                )
            )
            drawRect(
                Brush.radialGradient(
                    listOf(PastelBlue.copy(alpha = 0.32f), Color.Transparent),
                    center = Offset(w * 0.05f, h * 0.45f), radius = r
                )
            )
            drawRect(
                Brush.radialGradient(
                    listOf(PastelRed.copy(alpha = 0.22f), Color.Transparent),
                    center = Offset(w * 0.85f, h * 0.92f), radius = r
                )
            )
            drawRect(
                Brush.radialGradient(
                    listOf(PastelGreen.copy(alpha = 0.14f), Color.Transparent),
                    center = Offset(w * 0.3f, h * 0.98f), radius = r * 0.7f
                )
            )
        }
        content()
    }
}

/** کارت شیشه‌ای نیمه‌شفاف با حاشیهٔ درخشان */
@Composable
fun GlassCard(
    modifier: Modifier = Modifier,
    tint: Color = Color.White,
    cornerRadius: Dp = 24.dp,
    contentPadding: PaddingValues = PaddingValues(16.dp),
    onClick: (() -> Unit)? = null,
    content: @Composable ColumnScope.() -> Unit
) {
    val shape = RoundedCornerShape(cornerRadius)
    val base = modifier
        .clip(shape)
        .background(
            Brush.linearGradient(
                listOf(tint.copy(alpha = 0.16f), tint.copy(alpha = 0.05f))
            )
        )
        .border(
            1.dp,
            Brush.linearGradient(
                listOf(Color.White.copy(alpha = 0.45f), Color.White.copy(alpha = 0.05f))
            ),
            shape
        )
    val withClick = if (onClick != null) base.clickable(onClick = onClick) else base
    Column(modifier = withClick.padding(contentPadding), content = content)
}

data class GlassTab(
    val route: String,
    val label: String,
    val icon: ImageVector
)

/** نوار پایین شیشه‌ای و شناور */
@Composable
fun GlassBottomBar(
    tabs: List<GlassTab>,
    selectedRoute: String,
    onSelect: (String) -> Unit,
    modifier: Modifier = Modifier
) {
    val shape = RoundedCornerShape(32.dp)
    Box(
        modifier = modifier
            .navigationBarsPadding()
            .padding(horizontal = 16.dp, vertical = 12.dp)
            .fillMaxWidth()
            .clip(shape)
            .background(Color(0xFF1B2040).copy(alpha = 0.78f))
            .background(
                Brush.linearGradient(
                    listOf(Color.White.copy(alpha = 0.14f), Color.White.copy(alpha = 0.04f))
                )
            )
            .border(
                1.dp,
                Brush.linearGradient(
                    listOf(Color.White.copy(alpha = 0.45f), Color.White.copy(alpha = 0.05f))
                ),
                shape
            )
    ) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 8.dp, vertical = 8.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            tabs.forEach { tab ->
                val selected = tab.route == selectedRoute
                val tint by animateColorAsState(
                    targetValue = if (selected) PastelBlue else TextSecondary,
                    label = "tabTint"
                )
                val bg by animateColorAsState(
                    targetValue = if (selected) PastelBlue.copy(alpha = 0.16f) else Color.Transparent,
                    label = "tabBg"
                )
                Column(
                    modifier = Modifier
                        .weight(1f)
                        .clip(RoundedCornerShape(22.dp))
                        .background(bg)
                        .clickable { onSelect(tab.route) }
                        .padding(vertical = 8.dp),
                    horizontalAlignment = Alignment.CenterHorizontally
                ) {
                    Icon(
                        imageVector = tab.icon,
                        contentDescription = tab.label,
                        tint = tint,
                        modifier = Modifier.size(24.dp)
                    )
                    Text(
                        text = tab.label,
                        style = MaterialTheme.typography.labelSmall,
                        color = tint
                    )
                }
            }
        }
    }
}
EOF

cat > $BASE/ui/AppRoot.kt <<'EOF'
package com.example.hesabyar.ui

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.AccountBalanceWallet
import androidx.compose.material.icons.rounded.CalendarMonth
import androidx.compose.material.icons.rounded.Home
import androidx.compose.material.icons.rounded.MoreHoriz
import androidx.compose.material.icons.rounded.SwapHoriz
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.navigation.NavGraph.Companion.findStartDestination
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.currentBackStackEntryAsState
import androidx.navigation.compose.rememberNavController
import com.example.hesabyar.R
import com.example.hesabyar.ui.components.GlassBackground
import com.example.hesabyar.ui.components.GlassBottomBar
import com.example.hesabyar.ui.components.GlassCard
import com.example.hesabyar.ui.components.GlassTab
import com.example.hesabyar.ui.theme.ExpenseColor
import com.example.hesabyar.ui.theme.IncomeColor
import com.example.hesabyar.ui.theme.InstallmentColor
import com.example.hesabyar.ui.theme.SavingColor
import com.example.hesabyar.ui.theme.TextSecondary

object Routes {
    const val DASHBOARD = "dashboard"
    const val ACCOUNTS = "accounts"
    const val TRANSACTIONS = "transactions"
    const val INSTALLMENTS = "installments"
    const val MORE = "more"
}

@Composable
fun AppRoot() {
    val nav = rememberNavController()
    val backStack by nav.currentBackStackEntryAsStat
