#include "window_placement.h"

// Andi (1.38.0 in der Zorin-VM): „nach dem Neustart sind ein Widget und das
// Hauptfenster in Vollbild“. Das Hauptfenster merkte sich unter Linux gar
// nichts und ging immer mit der Vorlagen-Größe 1280×720 auf – auf einem
// kleinen Bildschirm (VM, 1024×768) bildschirmbreit.

namespace {

constexpr int kDefaultWidth = 1280;
constexpr int kDefaultHeight = 720;
// Kleiner wird ein gespeichertes Fenster nie (sonst wäre es kaum zu finden).
constexpr int kMinWidth = 300;
constexpr int kMinHeight = 200;
constexpr char kGroup[] = "Hauptfenster";

struct Placement {
  int x = 0;
  int y = 0;
  int width = 0;
  int height = 0;
  // Lage und Größe im normalen (nicht maximierten) Zustand bekannt.
  bool has_rect = false;
  bool maximized = false;
};

Placement g_placement;
guint g_save_source = 0;
bool g_maximize_on_show = false;

gchar* placement_path() {
  return g_build_filename(g_get_user_data_dir(), APPLICATION_ID,
                          "fensterlage.ini", nullptr);
}

bool load(Placement* p) {
  g_autofree gchar* path = placement_path();
  g_autoptr(GKeyFile) file = g_key_file_new();
  if (!g_key_file_load_from_file(file, path, G_KEY_FILE_NONE, nullptr)) {
    return false;
  }
  g_autoptr(GError) error = nullptr;
  p->x = g_key_file_get_integer(file, kGroup, "x", &error);
  if (error == nullptr) p->y = g_key_file_get_integer(file, kGroup, "y", &error);
  if (error == nullptr) {
    p->width = g_key_file_get_integer(file, kGroup, "breite", &error);
  }
  if (error == nullptr) {
    p->height = g_key_file_get_integer(file, kGroup, "hoehe", &error);
  }
  if (error != nullptr) return false;
  // Fehlt „maximiert“, gilt false.
  p->maximized = g_key_file_get_boolean(file, kGroup, "maximiert", nullptr);
  p->has_rect = p->width >= kMinWidth && p->height >= kMinHeight;
  return p->has_rect;
}

void write(const Placement& p) {
  if (!p.has_rect) return;
  g_autoptr(GKeyFile) file = g_key_file_new();
  g_key_file_set_integer(file, kGroup, "x", p.x);
  g_key_file_set_integer(file, kGroup, "y", p.y);
  g_key_file_set_integer(file, kGroup, "breite", p.width);
  g_key_file_set_integer(file, kGroup, "hoehe", p.height);
  g_key_file_set_boolean(file, kGroup, "maximiert", p.maximized);
  g_autofree gchar* path = placement_path();
  g_autofree gchar* dir = g_path_get_dirname(path);
  g_mkdir_with_parents(dir, 0700);
  // Schreibt über eine Zwischendatei – nie eine halbe Datei.
  g_autoptr(GError) error = nullptr;
  if (!g_key_file_save_to_file(file, path, &error)) {
    g_warning("Fensterlage nicht gespeichert: %s", error->message);
  }
}

// Freier Bereich (ohne Leisten) des Bildschirms mit dem Mauszeiger.
bool pointer_workarea(GdkRectangle* area) {
  GdkDisplay* display = gdk_display_get_default();
  if (display == nullptr) return false;
  GdkMonitor* monitor = nullptr;
  GdkSeat* seat = gdk_display_get_default_seat(display);
  GdkDevice* pointer = seat != nullptr ? gdk_seat_get_pointer(seat) : nullptr;
  if (pointer != nullptr) {
    int px = 0;
    int py = 0;
    gdk_device_get_position(pointer, nullptr, &px, &py);
    monitor = gdk_display_get_monitor_at_point(display, px, py);
  }
  if (monitor == nullptr) monitor = gdk_display_get_primary_monitor(display);
  if (monitor == nullptr && gdk_display_get_n_monitors(display) > 0) {
    monitor = gdk_display_get_monitor(display, 0);
  }
  if (monitor == nullptr) return false;
  gdk_monitor_get_workarea(monitor, area);
  return area->width > 0 && area->height > 0;
}

// Liegt die Titelleiste (oberer Rand) sichtbar auf einem Bildschirm? Sonst
// wäre das Fenster nach Abstecken eines Monitors unerreichbar. Liefert den
// freien Bereich dieses Bildschirms.
bool visible_workarea(const Placement& p, GdkRectangle* area) {
  GdkDisplay* display = gdk_display_get_default();
  if (display == nullptr) return false;
  GdkRectangle title = {p.x, p.y, p.width, 40};
  for (int i = 0; i < gdk_display_get_n_monitors(display); i++) {
    GdkRectangle work;
    gdk_monitor_get_workarea(gdk_display_get_monitor(display, i), &work);
    GdkRectangle hit;
    if (gdk_rectangle_intersect(&title, &work, &hit) && hit.width >= 100 &&
        hit.height >= 20) {
      *area = work;
      return true;
    }
  }
  return false;
}

gboolean save_now(gpointer data) {
  g_save_source = 0;
  GtkWindow* window = GTK_WINDOW(data);
  GdkWindow* gdk_window = gtk_widget_get_window(GTK_WIDGET(window));
  // Unsichtbar (Hauptprozess, der nur die Notizzettel öffnet) oder minimiert:
  // nichts merken.
  if (gdk_window == nullptr || !gtk_widget_get_visible(GTK_WIDGET(window))) {
    return G_SOURCE_REMOVE;
  }
  const GdkWindowState state = gdk_window_get_state(gdk_window);
  if (state & (GDK_WINDOW_STATE_ICONIFIED | GDK_WINDOW_STATE_WITHDRAWN)) {
    return G_SOURCE_REMOVE;
  }
  g_placement.maximized = (state & GDK_WINDOW_STATE_MAXIMIZED) != 0;
  // Maximiert, Vollbild oder an den Rand gelegt: die normale Lage behalten,
  // damit das Fenster beim Verkleinern wieder dorthin zurückfindet.
  const bool special =
      (state & (GDK_WINDOW_STATE_MAXIMIZED | GDK_WINDOW_STATE_FULLSCREEN |
                GDK_WINDOW_STATE_TILED)) != 0;
  if (!special) {
    int x = 0;
    int y = 0;
    int width = 0;
    int height = 0;
    gtk_window_get_position(window, &x, &y);
    gtk_window_get_size(window, &width, &height);
    if (width >= kMinWidth && height >= kMinHeight) {
      g_placement.x = x;
      g_placement.y = y;
      g_placement.width = width;
      g_placement.height = height;
      g_placement.has_rect = true;
    }
  }
  write(g_placement);
  return G_SOURCE_REMOVE;
}

// Erst nach einer halben Sekunde Ruhe speichern: Ziehen meldet laufend, und
// beim Maximieren kommt die neue Größe teils vor dem neuen Zustand an.
void schedule_save(GtkWindow* window) {
  if (g_save_source != 0) g_source_remove(g_save_source);
  g_save_source = g_timeout_add(500, save_now, window);
}

gboolean on_configure(GtkWidget* widget, GdkEvent* /*event*/,
                      gpointer /*data*/) {
  schedule_save(GTK_WINDOW(widget));
  return FALSE;
}

gboolean on_window_state(GtkWidget* widget, GdkEventWindowState* /*event*/,
                         gpointer /*data*/) {
  schedule_save(GTK_WINDOW(widget));
  return FALSE;
}

void on_destroy(GtkWidget* /*widget*/, gpointer /*data*/) {
  if (g_save_source != 0) {
    g_source_remove(g_save_source);
    g_save_source = 0;
  }
}

}  // namespace

void window_placement_restore(GtkWindow* window) {
  Placement saved;
  GdkRectangle area;
  if (load(&saved) && visible_workarea(saved, &area)) {
    // Nie größer als der freie Bereich (Bildschirm inzwischen kleiner).
    saved.width = MIN(saved.width, area.width);
    saved.height = MIN(saved.height, area.height);
    gtk_window_set_default_size(window, saved.width, saved.height);
    gtk_window_move(window, saved.x, saved.y);
    g_maximize_on_show = saved.maximized;
    g_placement = saved;
    return;
  }
  // Erster Start (oder gespeicherte Lage auf keinem Bildschirm mehr): mittig
  // auf dem Bildschirm mit dem Mauszeiger. Höchstens 85 % des freien Bereichs –
  // so groß maximiert GNOME (Mutter) ein neues Fenster nicht von selbst.
  if (!pointer_workarea(&area)) {
    gtk_window_set_default_size(window, kDefaultWidth, kDefaultHeight);
    return;
  }
  int width = kDefaultWidth;
  int height = kDefaultHeight;
  if (load(&saved)) {
    width = saved.width;
    height = saved.height;
  }
  width = MIN(width, area.width * 85 / 100);
  height = MIN(height, area.height * 85 / 100);
  gtk_window_set_default_size(window, width, height);
  gtk_window_move(window, area.x + (area.width - width) / 2,
                  area.y + (area.height - height) / 2);
}

void window_placement_before_show(GtkWindow* window) {
  if (!g_maximize_on_show) return;
  g_maximize_on_show = false;
  gtk_window_maximize(window);
}

void window_placement_track(GtkWindow* window) {
  g_signal_connect(window, "configure-event", G_CALLBACK(on_configure),
                   nullptr);
  g_signal_connect(window, "window-state-event", G_CALLBACK(on_window_state),
                   nullptr);
  g_signal_connect(window, "destroy", G_CALLBACK(on_destroy), nullptr);
}
