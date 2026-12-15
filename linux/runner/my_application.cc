#include "my_application.h"

#include <flutter_linux/flutter_linux.h>
#ifdef GDK_WINDOWING_X11
#include <gdk/gdkx.h>
#endif

#include "flutter/generated_plugin_registrant.h"

struct _MyApplication {
  GtkApplication parent_instance;
  char** dart_entrypoint_arguments;
  // "Open with": the files the app was started with, and those sent to it
  // while it runs, held until Dart says it listens ("watch").
  GPtrArray* launch_files;
  GPtrArray* pending_files;
  gboolean dart_watching;
  GtkWindow* window;
  FlMethodChannel* open_with_channel;
};

static const char kOpenWithChannel[] = "vaibe_piano/open_with";

G_DEFINE_TYPE(MyApplication, my_application, GTK_TYPE_APPLICATION)

// Called when first Flutter frame received.
static void first_frame_cb(MyApplication* self, FlView* view) {
  gtk_widget_show(gtk_widget_get_toplevel(GTK_WIDGET(view)));
}

static FlValue* paths_value(GPtrArray* paths) {
  FlValue* list = fl_value_new_list();
  for (guint i = 0; i < paths->len; i++) {
    fl_value_append_take(
        list, fl_value_new_string(static_cast<gchar*>(paths->pdata[i])));
  }
  return list;
}

static void send_pending_files(MyApplication* self) {
  if (!self->dart_watching || self->open_with_channel == nullptr ||
      self->pending_files->len == 0) {
    return;
  }
  g_autoptr(FlValue) paths = paths_value(self->pending_files);
  fl_method_channel_invoke_method(self->open_with_channel, "openFiles", paths,
                                  nullptr, nullptr, nullptr);
  g_ptr_array_set_size(self->pending_files, 0);
}

static void open_with_method_call_cb(FlMethodChannel* channel,
                                     FlMethodCall* method_call,
                                     gpointer user_data) {
  MyApplication* self = MY_APPLICATION(user_data);
  const gchar* method = fl_method_call_get_name(method_call);
  g_autoptr(FlMethodResponse) response = nullptr;

  if (g_strcmp0(method, "launchFiles") == 0) {
    g_autoptr(FlValue) paths = paths_value(self->launch_files);
    response = FL_METHOD_RESPONSE(fl_method_success_response_new(paths));
  } else if (g_strcmp0(method, "watch") == 0) {
    self->dart_watching = TRUE;
    response = FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
  } else {
    response = FL_METHOD_RESPONSE(fl_method_not_implemented_response_new());
  }

  fl_method_call_respond(method_call, response, nullptr);
  send_pending_files(self);
}

// The absolute paths of the files among the arguments: a file manager gives
// them as paths or as file:// URIs.
static void add_file_paths(GPtrArray* paths, gchar** arguments) {
  for (gchar** argument = arguments; *argument != nullptr; argument++) {
    if ((*argument)[0] == '-') {
      continue;
    }
    g_autoptr(GFile) file = g_file_new_for_commandline_arg(*argument);
    gchar* path = g_file_get_path(file);
    if (path != nullptr) {
      g_ptr_array_add(paths, path);
    }
  }
}

// Implements GApplication::activate. A second start shows the window there is.
static void my_application_activate(GApplication* application) {
  MyApplication* self = MY_APPLICATION(application);
  if (self->window != nullptr) {
    gtk_window_present(self->window);
    return;
  }

  GtkWindow* window =
      GTK_WINDOW(gtk_application_window_new(GTK_APPLICATION(application)));
  self->window = window;

  // Use a header bar when running in GNOME as this is the common style used
  // by applications and is the setup most users will be using (e.g. Ubuntu
  // desktop).
  // If running on X and not using GNOME then just use a traditional title bar
  // in case the window manager does more exotic layout, e.g. tiling.
  // If running on Wayland assume the header bar will work (may need changing
  // if future cases occur).
  gboolean use_header_bar = TRUE;
#ifdef GDK_WINDOWING_X11
  GdkScreen* screen = gtk_window_get_screen(window);
  if (GDK_IS_X11_SCREEN(screen)) {
    const gchar* wm_name = gdk_x11_screen_get_window_manager_name(screen);
    if (g_strcmp0(wm_name, "GNOME Shell") != 0) {
      use_header_bar = FALSE;
    }
  }
#endif
  if (use_header_bar) {
    GtkHeaderBar* header_bar = GTK_HEADER_BAR(gtk_header_bar_new());
    gtk_widget_show(GTK_WIDGET(header_bar));
    gtk_header_bar_set_title(header_bar, "vaibe_piano");
    gtk_header_bar_set_show_close_button(header_bar, TRUE);
    gtk_window_set_titlebar(window, GTK_WIDGET(header_bar));
  } else {
    gtk_window_set_title(window, "vaibe_piano");
  }

  gtk_window_set_default_size(window, 1280, 720);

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

  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  self->open_with_channel = fl_method_channel_new(
      fl_engine_get_binary_messenger(fl_view_get_engine(view)),
      kOpenWithChannel, FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(
      self->open_with_channel, open_with_method_call_cb, self, nullptr);

  gtk_widget_grab_focus(GTK_WIDGET(view));
}

// Implements GApplication::open: files sent by a second start ("Open with"
// while the app runs) go to Dart, the window coming to the front.
static void my_application_open(GApplication* application, GFile** files,
                                gint n_files, const gchar* hint) {
  MyApplication* self = MY_APPLICATION(application);
  GPtrArray* paths =
      self->window == nullptr ? self->launch_files : self->pending_files;
  for (gint i = 0; i < n_files; i++) {
    gchar* path = g_file_get_path(files[i]);
    if (path != nullptr) {
      g_ptr_array_add(paths, path);
    }
  }

  if (self->window == nullptr) {
    g_application_activate(application);
    return;
  }

  gtk_window_present(self->window);
  send_pending_files(self);
}

// Implements GApplication::local_command_line. In a release build the app
// runs once: a second start hands its files, or just itself, to the first
// over D-Bus and ends. A debug build runs beside the installed app.
static gboolean my_application_local_command_line(GApplication* application,
                                                  gchar*** arguments,
                                                  int* exit_status) {
  MyApplication* self = MY_APPLICATION(application);
  // Strip out the first argument as it is the binary name.
  self->dart_entrypoint_arguments = g_strdupv(*arguments + 1);

  g_autoptr(GPtrArray) paths = g_ptr_array_new_with_free_func(g_free);
  add_file_paths(paths, self->dart_entrypoint_arguments);

  g_autoptr(GError) error = nullptr;
  if (!g_application_register(application, nullptr, &error)) {
    g_warning("Failed to register: %s", error->message);
    *exit_status = 1;
    return TRUE;
  }

  *exit_status = 0;

  if (g_application_get_is_remote(application)) {
    if (paths->len == 0) {
      g_application_activate(application);
    } else {
      GFile** files = g_new0(GFile*, paths->len);
      for (guint i = 0; i < paths->len; i++) {
        files[i] = g_file_new_for_path(static_cast<gchar*>(paths->pdata[i]));
      }
      g_application_open(application, files, paths->len, "");
      for (guint i = 0; i < paths->len; i++) {
        g_object_unref(files[i]);
      }
      g_free(files);
    }

    GDBusConnection* connection =
        g_application_get_dbus_connection(application);
    if (connection != nullptr) {
      g_dbus_connection_flush_sync(connection, nullptr, nullptr);
    }
    return TRUE;
  }

  for (guint i = 0; i < paths->len; i++) {
    g_ptr_array_add(self->launch_files,
                    g_strdup(static_cast<gchar*>(paths->pdata[i])));
  }

  g_application_activate(application);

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
  g_clear_pointer(&self->launch_files, g_ptr_array_unref);
  g_clear_pointer(&self->pending_files, g_ptr_array_unref);
  g_clear_object(&self->open_with_channel);
  G_OBJECT_CLASS(my_application_parent_class)->dispose(object);
}

static void my_application_class_init(MyApplicationClass* klass) {
  G_APPLICATION_CLASS(klass)->activate = my_application_activate;
  G_APPLICATION_CLASS(klass)->open = my_application_open;
  G_APPLICATION_CLASS(klass)->local_command_line =
      my_application_local_command_line;
  G_APPLICATION_CLASS(klass)->startup = my_application_startup;
  G_APPLICATION_CLASS(klass)->shutdown = my_application_shutdown;
  G_OBJECT_CLASS(klass)->dispose = my_application_dispose;
}

static void my_application_init(MyApplication* self) {
  self->launch_files = g_ptr_array_new_with_free_func(g_free);
  self->pending_files = g_ptr_array_new_with_free_func(g_free);
}

MyApplication* my_application_new() {
  // Set the program name to the application ID, which helps various systems
  // like GTK and desktop environments map this running application to its
  // corresponding .desktop file. This ensures better integration by allowing
  // the application to be recognized beyond its binary name.
  g_set_prgname(APPLICATION_ID);

#ifdef NDEBUG
  GApplicationFlags flags = G_APPLICATION_HANDLES_OPEN;
#else
  GApplicationFlags flags = static_cast<GApplicationFlags>(
      G_APPLICATION_HANDLES_OPEN | G_APPLICATION_NON_UNIQUE);
#endif

  return MY_APPLICATION(g_object_new(my_application_get_type(),
                                     "application-id", APPLICATION_ID, "flags",
                                     flags, nullptr));
}
