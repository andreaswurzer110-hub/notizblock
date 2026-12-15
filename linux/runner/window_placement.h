#ifndef RUNNER_WINDOW_PLACEMENT_H_
#define RUNNER_WINDOW_PLACEMENT_H_

#include <gtk/gtk.h>

// Hauptfenster unter Linux (seit 1.38.1): öffnet dort, wo es zuletzt war – mit
// derselben Größe und ggf. maximiert, wie unter Windows
// (windows/runner/win32_window.cpp). Beim ersten Start mittig im freien
// Bereich des Bildschirms mit dem Mauszeiger, nie größer als dieser.
//
// Gespeichert in `<XDG_DATA_HOME>/<APPLICATION_ID>/fensterlage.ini` (neben der
// Datenbank). Notizzettel merken ihre Lage selbst (sticky_state) und nutzen
// das hier NICHT.

// Vor dem ersten Zeigen aufrufen: Größe und Lage gehen so mit dem ersten
// Fenster an den Fenstermanager und nicht verloren, wenn er beim Anmelden
// beschäftigt ist.
void window_placement_restore(GtkWindow* window);

// Ab jetzt Änderungen von Lage, Größe und „maximiert“ mitschreiben.
void window_placement_track(GtkWindow* window);

// Beim ersten Flutter-Bild, direkt vor dem Zeigen: ein gespeichertes
// „maximiert“ anwenden. Nicht früher – window_manager hebt in
// waitUntilReadyToShow ein schon gesetztes Maximieren wieder auf (in WSL
// gesehen: Fenster kam normal und um die Titelleiste zu niedrig).
void window_placement_before_show(GtkWindow* window);

#endif  // RUNNER_WINDOW_PLACEMENT_H_
