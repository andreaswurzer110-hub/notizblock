#include "my_application.h"

#include <flutter_linux/flutter_linux.h>
#ifdef GDK_WINDOWING_X11
#include <gdk/gdkx.h>
#endif

#include "flutter/generated_plugin_registrant.h"
#include "window_placement.h"

struct _MyApplication {
  GtkApplication parent_instance;
  char** dart_entrypoint_arguments;
};

G_DEFINE_TYPE(MyApplication, my_application, GTK_TYPE_APPLICATION)

// Called when first Flutter frame received.
static void first_frame_cb(MyApplication* self, FlView* view) {
  GtkWidget* window = gtk_widget_get_toplevel(GTK_WIDGET(view));
  // Hauptfenster: gespeichertes „maximiert“ erst jetzt (window_placement.h).
  window_placement_before_show(GTK_WINDOW(window));
  gtk_widget_show(window);
}

// Implements GApplication::activate.
static void my_application_activate(GApplication* application) {
  MyApplication* self = MY_APPLICATION(application);
  GtkWindow* window =
      GTK_WINDOW(gtk_application_window_new(GTK_APPLICATION(application)));

  // Use a header bar when running in GNOME as this is the common style used
  // by applications and is the setup most users will be using (e.g. Ubuntu
  // desktop).
  // If running on X and not using GNOME then just use a traditional title bar
  // in case the window manager does more exotic layout, e.g. tiling.
  // If running on Wayland assume the header bar will work (may need changing
  // if future cases occur).
  //
  // IM SNAP (seit 1.31.11) KEINE Header Bar und KEIN Icon-Name – beides löst
  // eine GTK-Symbolsuche aus, und die ist im Snap teuer: Die Symbol-Themes
  // kommen aus gtk-common-themes/gnome-42-2204, deren icon-theme.cache-Dateien
  // ÄLTER sind als ihre Ordner (100–380 s). GTK verwirft sie deshalb und liest
  // jeden Theme-Unterordner einzeln ein (~1.800 Ordner, `icon-theme.cache`
  // 919-mal geöffnet) – und das, BEVOR die Flutter-Engine startet. Gemessen am
  // 2026-10-05 in WSL: Fenster nach 0,53 s (mit Header Bar 0,65 s) statt
  // 0,30 s, beim ersten Start nach dem Hochfahren 1,6 s; auf einem Notebook-i5
  // ein Vielfaches. Trifft jeden Prozess, also auch jedes Sticky-Fenster.
  // Ohne Header Bar zeichnet unter X11 der Fenstermanager die Titelleiste
  // (der Runner erzwingt X11, siehe main.cc). Auf Wayland bleibt die Header
  // Bar, sonst hätte das Fenster gar keine Titelleiste.
  const gchar* snap_dir = g_getenv("SNAP");
  gboolean use_header_bar = TRUE;
#ifdef GDK_WINDOWING_X11
  GdkScreen* screen = gtk_window_get_screen(window);
  if (GDK_IS_X11_SCREEN(screen)) {
    const gchar* wm_name = gdk_x11_screen_get_window_manager_name(screen);
    if (snap_dir != nullptr || g_strcmp0(wm_name, "GNOME Shell") != 0) {
      use_header_bar = FALSE;
    }
  }
#endif
  if (use_header_bar) {
    GtkHeaderBar* header_bar = GTK_HEADER_BAR(gtk_header_bar_new());
    gtk_widget_show(GTK_WIDGET(header_bar));
    gtk_header_bar_set_title(header_bar, "Notizblock AW");
    gtk_header_bar_set_show_close_button(header_bar, TRUE);
    gtk_window_set_titlebar(window, GTK_WIDGET(header_bar));
  } else {
    gtk_window_set_title(window, "Notizblock AW");
  }

  // Notizzettel (`--sticky-note <id>`) klein starten, Hauptfenster dort, wo es
  // zuletzt war (window_placement.cc).
  //
  // WICHTIG (war real ein Bug bis 1.38.0, Zorin-VM mit 1024×768): Die
  // gespeicherte Größe eines Zettels setzt erst Dart (window_manager). Ist der
  // Fenstermanager beim Anmelden beschäftigt, geht sie verloren und es bleibt
  // die Größe von hier. Mit 1280×720 schnitt Mutter das auf einem kleinen
  // Bildschirm auf 1024×720 zu – die Prüfung in StickyNoteService.
  // pruefeStartLage erkannte nur genau 1280×720 als „verloren“, speicherte das
  // Zugeschnittene, und der Zettel ging ab da immer bildschirmbreit auf.
  // 320×340 MUSS zu StickyNoteService.linuxRunnerSize passen.
  char** args = self->dart_entrypoint_arguments;
  const gboolean is_sticky = args != nullptr && args[0] != nullptr &&
                             g_strcmp0(args[0], "--sticky-note") == 0;
  if (is_sticky) {
    gtk_window_set_default_size(window, 320, 340);
  } else {
    window_placement_restore(window);
    window_placement_track(window);
  }

  // Themed Icon-Name (= App-ID). Wird aufgelöst, sobald das Icon unter diesem
  // Namen im hicolor-Theme installiert ist (manuell: scripts/install_linux.sh
  // legt $APP_ID.png; Flatpak: <app-id>.png). MUSS = APPLICATION_ID sein, sonst
  // findet GTK das Icon nicht (Flatpak-Icon ist nach der App-ID benannt).
  // Im Snap stattdessen direkt die PNG laden (snapcraft kopiert snap/gui/ nach
  // meta/gui/) – ohne Symbolsuche, siehe Header-Bar-Kommentar oben.
  if (snap_dir != nullptr) {
    g_autofree gchar* icon_path = g_build_filename(
        snap_dir, "meta", "gui", "notizblock-aw.png", nullptr);
    gtk_window_set_icon_from_file(window, icon_path, nullptr);
  } else {
    gtk_window_set_icon_name(window, APPLICATION_ID);
  }

  g_autoptr(FlDartProject) project = fl_dart_project_new();
  fl_dart_project_set_dart_entrypoint_arguments(
      project, self->dart_entrypoint_arguments);

  FlView* view = fl_view_new(project);
  GdkRGBA background_color;
  // Background defaults to black, override it here if necessary, e.g. #00000000
  // for transparent.
  gdk_rgba_parse(&background_color, "#000000");
  fl_view_set_background_color(view, &background_color);
  gtk_widget_show(GTK_WIDGET(view));
  gtk_container_add(GTK_CONTAINER(window), GTK_WIDGET(view));

  // Show the window when Flutter renders.
  // Requires the view to be realized so we can start rendering.
  g_signal_connect_swapped(view, "first-frame", G_CALLBACK(first_frame_cb),
                           self);
  gtk_widget_realize(GTK_WIDGET(view));

  fl_register_plugins(FL_PLUGIN_REGISTRY(view));

  gtk_widget_grab_focus(GTK_WIDGET(view));
}

// Implements GApplication::local_command_line.
static gboolean my_application_local_command_line(GApplication* application,
                                                  gchar*** arguments,
                                                  int* exit_status) {
  MyApplication* self = MY_APPLICATION(application);
  // Strip out the first argument as it is the binary name.
  self->dart_entrypoint_arguments = g_strdupv(*arguments + 1);

  g_autoptr(GError) error = nullptr;
  if (!g_application_register(application, nullptr, &error)) {
    g_warning("Failed to register: %s", error->message);
    *exit_status = 1;
    return TRUE;
  }

  g_application_activate(application);
  *exit_status = 0;

  return TRUE;
}

// Implements GApplication::startup.
static void my_application_startup(GApplication* application) {
  // MyApplication* self = MY_APPLICATION(object);

  // Perform any actions required at application startup.

  G_APPLICATION_CLASS(my_application_parent_class)->startup(application);
}

// Implements GApplication::shutdown.
static void my_application_shutdown(GApplication* application) {
  // MyApplication* self = MY_APPLICATION(object);

  // Perform any actions required at application shutdown.

  G_APPLICATION_CLASS(my_application_parent_class)->shutdown(application);
}

// Implements GObject::dispose.
static void my_application_dispose(GObject* object) {
  MyApplication* self = MY_APPLICATION(object);
  g_clear_pointer(&self->dart_entrypoint_arguments, g_strfreev);
  G_OBJECT_CLASS(my_application_parent_class)->dispose(object);
}

static void my_application_class_init(MyApplicationClass* klass) {
  G_APPLICATION_CLASS(klass)->activate = my_application_activate;
  G_APPLICATION_CLASS(klass)->local_command_line =
      my_application_local_command_line;
  G_APPLICATION_CLASS(klass)->startup = my_application_startup;
  G_APPLICATION_CLASS(klass)->shutdown = my_application_shutdown;
  G_OBJECT_CLASS(klass)->dispose = my_application_dispose;
}

static void my_application_init(MyApplication* self) {}

MyApplication* my_application_new() {
  // Set the program name to the application ID, which helps various systems
  // like GTK and desktop environments map this running application to its
  // corresponding .desktop file. This ensures better integration by allowing
  // the application to be recognized beyond its binary name.
  g_set_prgname(APPLICATION_ID);

  return MY_APPLICATION(g_object_new(my_application_get_type(),
                                     "application-id", APPLICATION_ID, "flags",
                                     G_APPLICATION_NON_UNIQUE, nullptr));
}
