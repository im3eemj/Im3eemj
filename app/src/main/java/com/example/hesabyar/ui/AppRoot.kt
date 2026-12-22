package com.example.hesabyar.ui

import android.content.Context
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import androidx.navigation.NavGraph.Companion.findStartDestination
import androidx.navigation.compose.*
import org.json.JSONArray
import org.json.JSONObject
import java.math.BigInteger
import java.text.NumberFormat
import java.util.Locale
import java.util.UUID

object Routes {
    const val DASHBOARD = "dashboard"
    const val ACCOUNTS = "accounts"
    const val TRANSACTIONS = "transactions"
    const val INSTALLMENTS = "installments"
    const val MORE = "more"
}

private const val IN = "income"
private const val OUT = "expense"
private const val DUE = "installment"

private data class Entry(
    val id: String,
    val kind: String,
    val account: String,
    val title: String,
    val amount: Long
)

private data class Tab(val route: String, val label: String, val symbol: String)

private val tabs = listOf(
    Tab(Routes.DASHBOARD, "خانه", "⌂"),
    Tab(Routes.ACCOUNTS, "حساب‌ها", "▤"),
    Tab(Routes.TRANSACTIONS, "تراکنش‌ها", "⇄"),
    Tab(Routes.INSTALLMENTS, "اقساط", "◷"),
    Tab(Routes.MORE, "بیشتر", "•••")
)

private fun encode(entries: List<Entry>): String = JSONArray().apply {
    for (e in entries) {
        put(JSONObject().apply {
            put("id", e.id)
            put("kind", e.kind)
            put("account", e.account)
            put("title", e.title)
            put("amount", e.amount)
        })
    }
}.toString()

private fun decode(raw: String): List<Entry> {
    val array = JSONArray(raw)
    return List(array.length()) { i ->
        val o = array.getJSONObject(i)
        Entry(
            o.getString("id"), o.getString("kind"), o.getString("account"),
            o.getString("title"), o.getLong("amount")
        )
    }
}

private fun total(entries: List<Entry>, kind: String): BigInteger =
    entries.filter { it.kind == kind }.fold(BigInteger.ZERO) { sum, e ->
        sum + BigInteger.valueOf(e.amount)
    }

private fun money(value: Number): String =
    NumberFormat.getIntegerInstance(Locale("fa", "IR")).format(value) + " تومان"

@Composable
fun AppRoot() {
    val context = LocalContext.current
    val prefs = remember(context) {
        context.getSharedPreferences("hesabyar_root_v1", Context.MODE_PRIVATE)
    }
    var entries by remember(prefs) {
        mutableStateOf(decode(prefs.getString("entries", "[]") ?: "[]"))
    }

    fun save(next: List<Entry>) {
        prefs.edit().putString("entries", encode(next)).apply()
        entries = next
    }

    val nav = rememberNavController()
    val backStack by nav.currentBackStackEntryAsState()
    val selected = backStack?.destination?.route ?: Routes.DASHBOARD

    CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Rtl) {
        Scaffold(
            bottomBar = {
                NavigationBar {
                    tabs.forEach { tab ->
                        NavigationBarItem(
                            selected = selected == tab.route,
                            onClick = {
                                if (selected != tab.route) {
                                    nav.navigate(tab.route) {
                                        popUpTo(nav.graph.findStartDestination().id) {
                                            saveState = true
                                        }
                                        launchSingleTop = true
                                        restoreState = true
                                    }
                                }
                            },
                            icon = { Text(tab.symbol) },
                            label = { Text(tab.label, maxLines = 1) }
                        )
                    }
                }
            }
        ) { padding ->
            NavHost(
                navController = nav,
                startDestination = Routes.DASHBOARD,
                modifier = Modifier.fillMaxSize().padding(padding)
            ) {
                composable(Routes.DASHBOARD) {
                    Page("داشبورد حساب‌یار") {
                        val income = total(entries, IN)
                        val expense = total(entries, OUT)
                        Info("ماندهٔ کل حساب‌ها", money(income - expense))
                        Info("درآمد ثبت‌شده", money(income))
                        Info("هزینهٔ پرداخت‌شده", money(expense))
                        Info("اقساط پرداخت‌نشده", money(total(entries, DUE)))
                        Button(onClick = { nav.navigate(Routes.TRANSACTIONS) }) {
                            Text("ثبت درآمد یا هزینه")
                        }
                    }
                }

                composable(Routes.ACCOUNTS) {
                    Page("حساب‌ها") {
                        val accounts = entries.groupBy { it.account }
                        if (accounts.isEmpty()) {
                            Text("هنوز حسابی ثبت نشده. در بخش تراکنش‌ها نام حساب را وارد کن؛ مانده‌اش اینجا نمایش داده می‌شود.")
                        }
                        accounts.forEach { (name, items) ->
                            Info(name, money(total(items, IN) - total(items, OUT)))
                        }
                    }
                }

                composable(Routes.TRANSACTIONS) {
                    Page("تراکنش‌ها") {
                        EntryForm(installment = false) { save(entries + it) }
                        Heading("گردش حساب")
                        val history = entries.filter { it.kind != DUE }.asReversed()
                        if (history.isEmpty()) Text("هنوز تراکنشی ثبت نشده.")
                        history.forEach { e ->
                            val label = if (e.kind == IN) "درآمد" else "هزینه"
                            Info("${e.title} · ${e.account}", "$label: ${money(e.amount)}")
                        }
                    }
                }

                composable(Routes.INSTALLMENTS) {
                    Page("اقساط") {
                        EntryForm(installment = true) { save(entries + it) }
                        Heading("در انتظار پرداخت")
                        val pending = entries.filter { it.kind == DUE }
                        if (pending.isEmpty()) Text("قسط پرداخت‌نشده‌ای نداری.")
                        pending.forEach { e ->
                            Card(Modifier.fillMaxWidth()) {
                                Column(Modifier.padding(16.dp)) {
                                    Text("${e.title} · ${e.account}")
                                    Text(money(e.amount))
                                    TextButton(onClick = {
                                        // همان قسط تبدیل به هزینه می‌شود؛ دوبار حساب نمی‌شود.
                                        save(entries.map {
                                            if (it.id == e.id && it.kind == DUE)
                                                it.copy(kind = OUT, title = "قسط: ${it.title}")
                                            else it
                                        })
                                    }) { Text("پرداخت شد") }
                                }
                            }
                        }
                    }
                }

                composable(Routes.MORE) {
                    Page("بیشتر") {
                        Info("واحد پول", "تومان")
                        Info("محل ذخیره", "روی همین دستگاه، در فضای خصوصی برنامه")
                        Info("روش محاسبه", "مانده = درآمد منهای هزینه. تا وقتی «پرداخت شد» را نزنی، قسط از ماندهٔ حساب کم نمی‌شود.")
                        Text("با پاک‌کردن داده‌های برنامه، سوابق این نسخه هم پاک می‌شوند.")
                    }
                }
            }
        }
    }
}

@Composable
private fun Page(title: String, content: @Composable ColumnScope.() -> Unit) {
    Column(
        modifier = Modifier.fillMaxSize()
            .verticalScroll(rememberScrollState()).padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp)
    ) {
        Text(title, style = MaterialTheme.typography.headlineSmall)
        content()
        Spacer(Modifier.height(12.dp))
    }
}

@Composable
private fun Heading(text: String) {
    Text(text, style = MaterialTheme.typography.titleMedium)
}

@Composable
private fun Info(title: String, value: String) {
    Card(Modifier.fillMaxWidth()) {
        Column(
            Modifier.padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(4.dp)
        ) {
            Text(title, style = MaterialTheme.typography.labelLarge)
            Text(value, style = MaterialTheme.typography.bodyLarge)
        }
    }
}

@Composable
private fun EntryForm(installment: Boolean, onAdd: (Entry) -> Unit) {
    var account by rememberSaveable { mutableStateOf("نقدی") }
    var title by rememberSaveable { mutableStateOf("") }
    var amount by rememberSaveable { mutableStateOf("") }
    var kind by rememberSaveable { mutableStateOf(OUT) }
    var error by rememberSaveable { mutableStateOf("") }

    if (!installment) {
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            FilterChip(
                selected = kind == OUT,
                onClick = { kind = OUT },
                label = { Text("هزینه") }
            )
            FilterChip(
                selected = kind == IN,
                onClick = { kind = IN },
                label = { Text("درآمد") }
            )
        }
    }

    OutlinedTextField(
        value = account, onValueChange = { account = it },
        label = { Text("نام حساب؛ مثلاً نقدی یا بانک") },
        singleLine = true, modifier = Modifier.fillMaxWidth()
    )
    OutlinedTextField(
        value = title, onValueChange = { title = it },
        label = { Text(if (installment) "عنوان قسط" else "شرح تراکنش") },
        singleLine = true, modifier = Modifier.fillMaxWidth()
    )
    OutlinedTextField(
        value = amount, onValueChange = { amount = it },
        label = { Text("مبلغ به تومان") },
        singleLine = true, modifier = Modifier.fillMaxWidth(),
        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number)
    )

    if (error.isNotEmpty()) Text(error, color = MaterialTheme.colorScheme.error)

    Button(onClick = {
        val digits = amount.trim()
            .replace("٬", "").replace(",", "")
            .map { it.digitToIntOrNull()?.toString() ?: it.toString() }
            .joinToString("")
        val value = digits.toLongOrNull()
        if (account.isBlank() || title.isBlank() || value == null || value <= 0) {
            error = "نام حساب، شرح و یک مبلغ صحیح بزرگ‌تر از صفر وارد کن."
        } else {
            onAdd(
                Entry(
                    UUID.randomUUID().toString(), if (installment) DUE else kind,
                    account.trim(), title.trim(), value
                )
            )
            title = ""
            amount = ""
            error = ""
        }
    }) {
        Text(if (installment) "ثبت قسط" else "ثبت تراکنش")
    }
}
