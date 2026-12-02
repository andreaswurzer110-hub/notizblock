package com.example.notizblock

import android.content.Context
import android.text.Spannable
import android.text.SpannableString
import android.text.style.TextAppearanceSpan

// Fett in Startbildschirm-Widgets, das auch Xiaomis Systemschrift „MiSans“
// übersteht (seit 1.37.1, Strichstärke seit 1.37.2).
//
// Ist auf einem Xiaomi-Handy die Schrift „MiSans“ eingestellt (bei manchen
// Modellen ab Werk), bleibt in Widgets alles normal stark, was über
// android:textStyle="bold", textFontWeight 700 oder StyleSpan(BOLD) fett sein
// soll – die Überschrift des Notiz-Widgets war bei einer Nutzerin (Redmi Note
// 11 Pro) nicht fett, die App selbst schon (Flutter umgeht die Xiaomi-Schrift).
//
// Ausgemessen auf Andis Redmi Note 12S (HyperOS 2) mit zwei Test-Widgets:
// - 1.37.1: TextAppearanceSpan("sans-serif", BOLD) – fordert die Schrift neu
//   über den Familiennamen an. Mit MiSans aber nur halbfett (Andi: „passt
//   noch nicht“, im Editor deutlich dicker).
// - 1.37.2: zusätzlich die Strichstärke 'wght' 700 (Stil WidgetFett,
//   values-v26). MiSans ist eine variable Schrift; damit ist sie genau so
//   dick wie das Fett der App. Auf Handys mit der normalen Schrift (Roboto)
//   sieht es aus wie vorher (im Emulator verglichen). „sans-serif-black“ wäre
//   mit MiSans ähnlich, auf allen anderen Handys aber viel zu dick.
// Kursiv (StyleSpan ITALIC) geht ohnehin. Eine mit der App gelieferte Schrift
// hilft NICHT: Widgets werden in einem eingeschränkten Kontext aufgebaut, der
// App-Schriften ignoriert (TextView: `!context.isRestricted()`). Der Stil hier
// wird dagegen schon in der App gelesen und als fertige Werte übertragen.
internal fun widgetBoldSpan(context: Context, italic: Boolean = false) =
    TextAppearanceSpan(
        context,
        if (italic) R.style.WidgetFettKursiv else R.style.WidgetFett
    )

/** [text] ganz fett (siehe oben), z.B. Überschriften und Ordnernamen. */
internal fun widgetBold(context: Context, text: CharSequence): CharSequence {
    val styled = SpannableString(text)
    if (styled.isNotEmpty()) {
        styled.setSpan(
            widgetBoldSpan(context), 0, styled.length, Spannable.SPAN_EXCLUSIVE_EXCLUSIVE
        )
    }
    return styled
}
