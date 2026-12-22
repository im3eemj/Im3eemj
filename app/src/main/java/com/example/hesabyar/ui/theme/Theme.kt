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
