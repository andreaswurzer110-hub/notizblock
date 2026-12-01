package com.example.notizblock

import android.graphics.Typeface
import android.text.Spannable
import android.text.SpannableString
import android.text.style.TextAppearanceSpan

// Fett in Startbildschirm-Widgets, das auch Xiaomis Systemschrift „MiSans“
// übersteht (seit 1.37.1).
//
// Ist auf einem Xiaomi-Handy die Schrift „MiSans“ eingestellt (bei manchen
// Modellen ab Werk), bleibt in Widgets alles normal stark, was über
// android:textStyle="bold", textFontWeight 700 oder StyleSpan(BOLD) fett sein
// soll – die Überschrift des Notiz-Widgets war bei einer Nutzerin (Redmi Note
// 11 Pro) nicht fett, die App selbst schon (Flutter umgeht die Xiaomi-Schrift).
// Ausgemessen am 2026-12-01 auf Andis Redmi Note 12S (HyperOS 2) mit einem
// Test-Widget aus 15 Varianten: Fett bleibt nur, wenn die Schrift neu über den
// Familiennamen angefordert wird – TextAppearanceSpan("sans-serif", BOLD). Das
// behält zugleich die Schrift des Handys (MiSans bleibt MiSans) und ist auf
// allen anderen Handys das gewohnte Fett. Kursiv (StyleSpan ITALIC) geht
// ohnehin. Eine mit der App gelieferte Schrift hilft NICHT: Widgets werden
// in einem eingeschränkten Kontext aufgebaut, der App-Schriften ignoriert
// (TextView: `!context.isRestricted()`).
internal fun widgetBoldSpan(italic: Boolean = false) = TextAppearanceSpan(
    "sans-serif",
    if (italic) Typeface.BOLD_ITALIC else Typeface.BOLD,
    0, null, null
)

/** [text] ganz fett (siehe oben), z.B. Überschriften und Ordnernamen. */
internal fun widgetBold(text: CharSequence): CharSequence {
    val styled = SpannableString(text)
    if (styled.isNotEmpty()) {
        styled.setSpan(widgetBoldSpan(), 0, styled.length, Spannable.SPAN_EXCLUSIVE_EXCLUSIVE)
    }
    return styled
}
