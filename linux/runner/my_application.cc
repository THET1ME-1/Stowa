#include "my_application.h"

#include <flutter_linux/flutter_linux.h>
#ifdef GDK_WINDOWING_X11
#include <gdk/gdkx.h>
#endif

#include <cstring>

#include "flutter/generated_plugin_registrant.h"
#include "web_render.h"

struct _MyApplication {
  GtkApplication parent_instance;
  char** dart_entrypoint_arguments;
  // окно одно на все запуски: второй запуск только выводит его вперёд
  GtkWindow* window;
  // stowa/clipboard: картинка и файлы из буфера, тот же договор, что у Android
  FlMethodChannel* clipboard;
  // stowa/html: HTML заметки — снимком и в PDF через WebKitGTK
  FlMethodChannel* html;
};

G_DEFINE_TYPE(MyApplication, my_application, GTK_TYPE_APPLICATION)

// Called when first Flutter frame received.
static void first_frame_cb(MyApplication* self, FlView* view) {
  gtk_widget_show(gtk_widget_get_toplevel(GTK_WIDGET(view)));
}

// ——— буфер обмена ———

// Первая картинка буфера как есть: {bytes, mime, name}. Есть в буфере текст — это вставка
// текста (Word, браузер кладут рядом картинку выделения), картинку не берём — как на Android.
static FlValue* clipboard_image(GtkClipboard* clipboard) {
  if (gtk_clipboard_wait_is_text_available(clipboard)) return nullptr;
  GdkAtom* targets = nullptr;
  gint count = 0;
  if (!gtk_clipboard_wait_for_targets(clipboard, &targets, &count)) return nullptr;
  FlValue* result = nullptr;
  for (gint index = 0; index < count && result == nullptr; index++) {
    g_autofree gchar* name = gdk_atom_name(targets[index]);
    if (!g_str_has_prefix(name, "image/")) continue;
    GtkSelectionData* data = gtk_clipboard_wait_for_contents(clipboard, targets[index]);
    if (data == nullptr) continue;
    gint length = 0;
    const guchar* bytes = gtk_selection_data_get_data_with_length(data, &length);
    if (bytes != nullptr && length > 0) {
      result = fl_value_new_map();
      fl_value_set_string_take(result, "bytes", fl_value_new_uint8_list(bytes, length));
      fl_value_set_string_take(result, "mime", fl_value_new_string(name));
      fl_value_set_string_take(result, "name", fl_value_new_string(""));
    }
    gtk_selection_data_free(data);
  }
  g_free(targets);
  return result;
}

// Файлы, скопированные в «Файлах» и других проводниках: пути на диске. Рядом с ними
// проводник кладёт и текст — сами пути; вставка тогда должна приложить файлы, а не
// напечатать их адреса.
static FlValue* clipboard_files(GtkClipboard* clipboard) {
  g_auto(GStrv) uris = gtk_clipboard_wait_for_uris(clipboard);
  if (uris == nullptr) return nullptr;
  FlValue* paths = fl_value_new_list();
  for (gchar** uri = uris; *uri != nullptr; uri++) {
    g_autofree gchar* path = g_filename_from_uri(*uri, nullptr, nullptr);
    if (path != nullptr) fl_value_append_take(paths, fl_value_new_string(path));
  }
  if (fl_value_get_length(paths) == 0) {
    fl_value_unref(paths);
    return nullptr;
  }
  return paths;
}

static void clipboard_call_cb(FlMethodChannel* channel, FlMethodCall* call, gpointer user_data) {
  const gchar* method = fl_method_call_get_name(call);
  GtkClipboard* clipboard = gtk_clipboard_get(GDK_SELECTION_CLIPBOARD);
  g_autoptr(FlMethodResponse) response = nullptr;
  if (strcmp(method, "hasImage") == 0) {
    g_autoptr(FlValue) image = clipboard_image(clipboard);
    g_autoptr(FlValue) has = fl_value_new_bool(image != nullptr);
    response = FL_METHOD_RESPONSE(fl_method_success_response_new(has));
  } else if (strcmp(method, "image") == 0) {
    g_autoptr(FlValue) image = clipboard_image(clipboard);
    response = FL_METHOD_RESPONSE(fl_method_success_response_new(image));
  } else {
    response = FL_METHOD_RESPONSE(fl_method_not_implemented_response_new());
  }
  fl_method_call_respond(call, response, nullptr);
}

// Ctrl+V при любой раскладке: клавиша та же, что у латинской «v» в любой группе
static gboolean is_v_key(GdkEventKey* event) {
  GdkKeymapKey* keys = nullptr;
  gint count = 0;
  gboolean found = FALSE;
  if (gdk_keymap_get_entries_for_keyval(gdk_keymap_get_for_display(gdk_display_get_default()), GDK_KEY_v, &keys, &count)) {
    for (gint index = 0; index < count; index++) {
      if (keys[index].keycode == event->hardware_keycode) found = TRUE;
    }
    g_free(keys);
  }
  return found;
}

// Ctrl+V и Shift+Insert: файлы или картинка в буфере уходят приложению («pasted»), и Flutter
// этой клавиши не видит. Текст в буфере — клавиша идёт дальше, в поле ввода, как обычно.
static gboolean key_press_cb(GtkWidget* widget, GdkEventKey* event, gpointer user_data) {
  MyApplication* self = MY_APPLICATION(user_data);
  const GdkModifierType modifiers = static_cast<GdkModifierType>(event->state & gtk_accelerator_get_default_mod_mask());
  const gboolean paste = (modifiers == GDK_CONTROL_MASK && is_v_key(event)) ||
                         (modifiers == GDK_SHIFT_MASK && (event->keyval == GDK_KEY_Insert || event->keyval == GDK_KEY_KP_Insert));
  if (!paste || self->clipboard == nullptr) return FALSE;
  GtkClipboard* clipboard = gtk_clipboard_get(GDK_SELECTION_CLIPBOARD);
  FlValue* payload = nullptr;
  if (FlValue* files = clipboard_files(clipboard)) {
    payload = fl_value_new_map();
    fl_value_set_string_take(payload, "files", files);
  } else if (FlValue* image = clipboard_image(clipboard)) {
    payload = fl_value_new_map();
    fl_value_set_string_take(payload, "image", image);
  }
  if (payload == nullptr) return FALSE;
  fl_method_channel_invoke_method(self->clipboard, "pasted", payload, nullptr, nullptr, nullptr);
  fl_value_unref(payload);
  return TRUE;
}

// Implements GApplication::activate.
static void my_application_activate(GApplication* application) {
  MyApplication* self = MY_APPLICATION(application);
  // Stowa уже открыта: второе окно писало бы в ту же базу и папку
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
    gtk_header_bar_set_title(header_bar, "Stowa");
    gtk_header_bar_set_show_close_button(header_bar, TRUE);
    gtk_window_set_titlebar(window, GTK_WIDGET(header_bar));
  } else {
    gtk_window_set_title(window, "Stowa");
  }

  // рабочее пространство с двумя доками начинается с 1000 точек, меньше — вид телефона
  gtk_window_set_default_size(window, 1440, 900);
  // значок из темы, если Stowa установлена; иначе — свой, из папки data рядом с программой
  g_autofree gchar* exe = g_file_read_link("/proc/self/exe", nullptr);
  g_autofree gchar* folder = exe != nullptr ? g_path_get_dirname(exe) : nullptr;
  g_autofree gchar* icon = folder != nullptr ? g_build_filename(folder, "data", "app.stowa.png", nullptr) : nullptr;
  if (gtk_icon_theme_has_icon(gtk_icon_theme_get_default(), "app.stowa") || icon == nullptr ||
      !gtk_window_set_icon_from_file(window, icon, nullptr)) {
    gtk_window_set_icon_name(window, "app.stowa");
  }

  g_autoptr(FlDartProject) project = fl_dart_project_new();
  fl_dart_project_set_dart_entrypoint_arguments(
      project, self->dart_entrypoint_arguments);

  FlView* view = fl_view_new(project);
  GdkRGBA background_color;
  // фон до первого кадра — графит сайта, без чёрной вспышки
  gdk_rgba_parse(&background_color, "#141517");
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
  self->clipboard = fl_method_channel_new(fl_engine_get_binary_messenger(fl_view_get_engine(view)), "stowa/clipboard", FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(self->clipboard, clipboard_call_cb, self, nullptr);
  self->html = web_render_channel_new(fl_engine_get_binary_messenger(fl_view_get_engine(view)));
  // окно слышит клавишу раньше поля ввода Flutter
  g_signal_connect(window, "key-press-event", G_CALLBACK(key_press_cb), self);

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

  // Stowa уже запущена: просьба уходит ей, и она выводит своё окно вперёд
  g_application_activate(application);
  *exit_status = 0;

  return TRUE;
}

// Implements GApplication::startup.
static void my_application_startup(GApplication* application) {
  G_APPLICATION_CLASS(my_application_parent_class)->startup(application);
}

// Implements GApplication::shutdown.
static void my_application_shutdown(GApplication* application) {
  G_APPLICATION_CLASS(my_application_parent_class)->shutdown(application);
}

// Implements GObject::dispose.
static void my_application_dispose(GObject* object) {
  MyApplication* self = MY_APPLICATION(object);
  g_clear_pointer(&self->dart_entrypoint_arguments, g_strfreev);
  g_clear_object(&self->clipboard);
  g_clear_object(&self->html);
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

  // одна Stowa на сеанс: две копии разом писали бы в одну базу и одну папку хранилища.
  // DEFAULT_FLAGS есть только с GLib 2.74; выпуск собирается на системе старше, где он
  // ещё называется FLAGS_NONE
#if GLIB_CHECK_VERSION(2, 74, 0)
  const GApplicationFlags flags = G_APPLICATION_DEFAULT_FLAGS;
#else
  const GApplicationFlags flags = G_APPLICATION_FLAGS_NONE;
#endif
  return MY_APPLICATION(g_object_new(my_application_get_type(),
                                     "application-id", APPLICATION_ID, "flags",
                                     flags, nullptr));
}
