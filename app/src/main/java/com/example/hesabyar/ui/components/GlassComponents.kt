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
