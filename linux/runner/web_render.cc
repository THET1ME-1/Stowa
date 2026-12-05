#include "web_render.h"

#include <dlfcn.h>
#include <gtk/gtk.h>
#include <gtk/gtkunixprint.h>

#include <cstring>

// Заголовков WebKitGTK у сборки нет: нужные функции берутся из библиотеки при запуске.
// Так Stowa запускается и без неё — HTML тогда показывается исходником.
namespace {

typedef GtkWidget* (*ViewNew)(void);
typedef void (*LoadHtml)(GtkWidget*, const char*, const char*);
typedef void (*Snapshot)(GtkWidget*, int, int, GCancellable*, GAsyncReadyCallback, gpointer);
typedef cairo_surface_t* (*SnapshotFinish)(GtkWidget*, GAsyncResult*, GError**);
typedef void (*SetBackground)(GtkWidget*, const GdkRGBA*);
typedef gpointer (*GetSettings)(GtkWidget*);
typedef void (*SetJavascript)(gpointer, gboolean);
typedef void (*SetZoom)(GtkWidget*, gdouble);
typedef gpointer (*PrintNew)(GtkWidget*);
typedef void (*PrintSettings)(gpointer, GtkPrintSettings*);
typedef void (*PrintSetup)(gpointer, GtkPageSetup*);
typedef void (*Print)(gpointer);

struct WebKit {
  ViewNew view_new;
  LoadHtml load_html;
  Snapshot snapshot;
  SnapshotFinish snapshot_finish;
  SetBackground set_background;
  GetSettings get_settings;
  SetJavascript set_javascript;
  SetZoom set_zoom;
  PrintNew print_new;
  PrintSettings print_settings;
  PrintSetup print_setup;
  Print print;
};

// загружена ли библиотека: 0 — не пробовали, 1 — есть, -1 — нет
int loaded = 0;
WebKit webkit;

// WebKitLoadEvent: страница загружена
constexpr int kLoadFinished = 3;
// WebKitSnapshotRegion: весь документ; WebKitSnapshotOptions: прозрачный фон
constexpr int kFullDocument = 1;
constexpr int kTransparent = 1 << 1;

bool load_webkit() {
  if (loaded != 0) return loaded > 0;
  void* library = dlopen("libwebkit2gtk-4.1.so.0", RTLD_NOW | RTLD_LOCAL);
  if (library == nullptr) library = dlopen("libwebkit2gtk-4.0.so.37", RTLD_NOW | RTLD_LOCAL);
  if (library == nullptr) {
    loaded = -1;
    return false;
  }
  webkit.view_new = reinterpret_cast<ViewNew>(dlsym(library, "webkit_web_view_new"));
  webkit.load_html = reinterpret_cast<LoadHtml>(dlsym(library, "webkit_web_view_load_html"));
  webkit.snapshot = reinterpret_cast<Snapshot>(dlsym(library, "webkit_web_view_get_snapshot"));
  webkit.snapshot_finish = reinterpret_cast<SnapshotFinish>(dlsym(library, "webkit_web_view_get_snapshot_finish"));
  webkit.set_background = reinterpret_cast<SetBackground>(dlsym(library, "webkit_web_view_set_background_color"));
  webkit.get_settings = reinterpret_cast<GetSettings>(dlsym(library, "webkit_web_view_get_settings"));
  webkit.set_javascript = reinterpret_cast<SetJavascript>(dlsym(library, "webkit_settings_set_enable_javascript"));
  webkit.set_zoom = reinterpret_cast<SetZoom>(dlsym(library, "webkit_web_view_set_zoom_level"));
  webkit.print_new = reinterpret_cast<PrintNew>(dlsym(library, "webkit_print_operation_new"));
  webkit.print_settings = reinterpret_cast<PrintSettings>(dlsym(library, "webkit_print_operation_set_print_settings"));
  webkit.print_setup = reinterpret_cast<PrintSetup>(dlsym(library, "webkit_print_operation_set_page_setup"));
  webkit.print = reinterpret_cast<Print>(dlsym(library, "webkit_print_operation_print"));
  const bool complete = webkit.view_new && webkit.load_html && webkit.snapshot && webkit.snapshot_finish && webkit.set_background &&
                        webkit.get_settings && webkit.set_javascript && webkit.set_zoom && webkit.print_new && webkit.print_settings &&
                        webkit.print_setup && webkit.print;
  loaded = complete ? 1 : -1;
  // без видеокарты в окне вне экрана WebKit падал на OpenGL: рисуем без слоёв, как обычная страница
  if (complete) g_setenv("WEBKIT_DISABLE_COMPOSITING_MODE", "1", FALSE);
  return complete;
}

// Одна работа: окно вне экрана со страницей и вызов, которому ответить.
struct Job {
  FlMethodCall* call;
  GtkWidget* window;
  GtkWidget* view;
  double width;
  // печать в PDF: куда, лист и поля (мм); null — снимок
  gchar* pdf_path;
  double margin;
  double paper_width;
  double paper_height;
};

void finish(Job* job, FlMethodResponse* response) {
  fl_method_call_respond(job->call, response, nullptr);
  g_object_unref(job->call);
  gtk_widget_destroy(job->window);
  g_free(job->pdf_path);
  delete job;
}

void fail(Job* job, const char* message) {
  g_autoptr(FlMethodResponse) response = FL_METHOD_RESPONSE(fl_method_error_response_new("web_render", message, nullptr));
  finish(job, response);
}

cairo_status_t append_png(void* closure, const unsigned char* data, unsigned int length) {
  g_byte_array_append(static_cast<GByteArray*>(closure), data, length);
  return CAIRO_STATUS_SUCCESS;
}

// снимок готов: PNG и высота документа в точках при ширине, которую просили
void snapshot_done(GObject* source, GAsyncResult* result, gpointer data) {
  auto* job = static_cast<Job*>(data);
  GError* error = nullptr;
  cairo_surface_t* surface = webkit.snapshot_finish(GTK_WIDGET(source), result, &error);
  if (surface == nullptr) {
    fail(job, error != nullptr ? error->message : "snapshot");
    g_clear_error(&error);
    return;
  }
  GByteArray* png = g_byte_array_new();
  cairo_surface_write_to_png_stream(surface, append_png, png);
  const int width = cairo_image_surface_get_width(surface);
  const int height = cairo_image_surface_get_height(surface);
  cairo_surface_destroy(surface);
  g_autoptr(FlValue) answer = fl_value_new_map();
  fl_value_set_string_take(answer, "png", fl_value_new_uint8_list(png->data, png->len));
  fl_value_set_string_take(answer, "height", fl_value_new_float(width > 0 ? height * job->width / width : 0));
  g_byte_array_unref(png);
  g_autoptr(FlMethodResponse) response = FL_METHOD_RESPONSE(fl_method_success_response_new(answer));
  finish(job, response);
}

// виртуальный принтер «в файл»: имя у него на языке системы («Печатать в файл»)
gboolean pick_file_printer(GtkPrinter* printer, gpointer data) {
  if (!gtk_printer_is_virtual(printer) || !gtk_printer_accepts_pdf(printer)) return FALSE;
  *static_cast<gchar**>(data) = g_strdup(gtk_printer_get_name(printer));
  return TRUE;
}

void printed(gpointer operation, gpointer data) {
  g_autoptr(FlValue) done = fl_value_new_bool(TRUE);
  g_autoptr(FlMethodResponse) response = FL_METHOD_RESPONSE(fl_method_success_response_new(done));
  finish(static_cast<Job*>(data), response);
}

void print_failed(gpointer operation, GError* error, gpointer data) {
  fail(static_cast<Job*>(data), error != nullptr ? error->message : "print");
}

void print_pdf(Job* job) {
  gchar* printer = nullptr;
  gtk_enumerate_printers(pick_file_printer, &printer, nullptr, TRUE);
  if (printer == nullptr) {
    fail(job, "no file printer");
    return;
  }
  g_autoptr(GtkPrintSettings) settings = gtk_print_settings_new();
  gtk_print_settings_set_printer(settings, printer);
  g_free(printer);
  gtk_print_settings_set(settings, GTK_PRINT_SETTINGS_OUTPUT_FILE_FORMAT, "pdf");
  g_autofree gchar* uri = g_filename_to_uri(job->pdf_path, nullptr, nullptr);
  gtk_print_settings_set(settings, GTK_PRINT_SETTINGS_OUTPUT_URI, uri);
  // лист и поля — как в экспорте Obsidian хранилища (WebKit полей из @page не берёт)
  g_autoptr(GtkPageSetup) setup = gtk_page_setup_new();
  GtkPaperSize* paper = gtk_paper_size_new_custom("stowa", "Stowa", job->paper_width, job->paper_height, GTK_UNIT_MM);
  gtk_page_setup_set_paper_size(setup, paper);
  gtk_page_setup_set_orientation(setup, GTK_PAGE_ORIENTATION_PORTRAIT);
  gtk_paper_size_free(paper);
  gtk_page_setup_set_top_margin(setup, job->margin, GTK_UNIT_MM);
  gtk_page_setup_set_bottom_margin(setup, job->margin, GTK_UNIT_MM);
  gtk_page_setup_set_left_margin(setup, job->margin, GTK_UNIT_MM);
  gtk_page_setup_set_right_margin(setup, job->margin, GTK_UNIT_MM);
  gpointer operation = webkit.print_new(job->view);
  webkit.print_settings(operation, settings);
  webkit.print_setup(operation, setup);
  g_signal_connect(operation, "finished", G_CALLBACK(printed), job);
  g_signal_connect(operation, "failed", G_CALLBACK(print_failed), job);
  webkit.print(operation);
}

void load_changed(GtkWidget* view, int event, gpointer data) {
  if (event != kLoadFinished) return;
  auto* job = static_cast<Job*>(data);
  g_signal_handlers_disconnect_by_data(view, data);
  if (job->pdf_path != nullptr) {
    print_pdf(job);
  } else {
    webkit.snapshot(view, kFullDocument, kTransparent, nullptr, snapshot_done, job);
  }
}

// страница в окне вне экрана: [width] точек при масштабе [ratio], скрипты выключены;
// с [pdf_path] после загрузки печатается в PDF, без него — снимается картинкой
void open_page(FlMethodCall* call, const gchar* html, double width, double ratio, const gchar* pdf_path, double margin, double paper_width,
               double paper_height) {
  auto* job = new Job{FL_METHOD_CALL(g_object_ref(call)), gtk_offscreen_window_new(), webkit.view_new(), width, g_strdup(pdf_path), margin, paper_width, paper_height};
  webkit.set_javascript(webkit.get_settings(job->view), FALSE);
  const GdkRGBA clear = {0, 0, 0, 0};
  webkit.set_background(job->view, &clear);
  webkit.set_zoom(job->view, ratio);
  gtk_widget_set_size_request(job->view, static_cast<int>(width * ratio), 1);
  gtk_container_add(GTK_CONTAINER(job->window), job->view);
  gtk_widget_show_all(job->window);
  g_signal_connect(job->view, "load-changed", G_CALLBACK(load_changed), job);
  webkit.load_html(job->view, html, "file:///");
}

double number(FlValue* args, const char* key, double fallback) {
  FlValue* value = fl_value_lookup_string(args, key);
  if (value == nullptr) return fallback;
  if (fl_value_get_type(value) == FL_VALUE_TYPE_FLOAT) return fl_value_get_float(value);
  if (fl_value_get_type(value) == FL_VALUE_TYPE_INT) return static_cast<double>(fl_value_get_int(value));
  return fallback;
}

void call_cb(FlMethodChannel* channel, FlMethodCall* call, gpointer user_data) {
  const gchar* method = fl_method_call_get_name(call);
  FlValue* args = fl_method_call_get_args(call);
  if (strcmp(method, "available") == 0) {
    g_autoptr(FlValue) available = fl_value_new_bool(load_webkit());
    g_autoptr(FlMethodResponse) response = FL_METHOD_RESPONSE(fl_method_success_response_new(available));
    fl_method_call_respond(call, response, nullptr);
    return;
  }
  const bool known = strcmp(method, "snapshot") == 0 || strcmp(method, "pdf") == 0;
  FlValue* html = args != nullptr && fl_value_get_type(args) == FL_VALUE_TYPE_MAP ? fl_value_lookup_string(args, "html") : nullptr;
  if (!known || html == nullptr || fl_value_get_type(html) != FL_VALUE_TYPE_STRING) {
    g_autoptr(FlMethodResponse) response = FL_METHOD_RESPONSE(fl_method_not_implemented_response_new());
    fl_method_call_respond(call, response, nullptr);
    return;
  }
  if (!load_webkit()) {
    g_autoptr(FlMethodResponse) response = FL_METHOD_RESPONSE(fl_method_error_response_new("no_webkit", "WebKitGTK is not installed", nullptr));
    fl_method_call_respond(call, response, nullptr);
    return;
  }
  if (strcmp(method, "snapshot") == 0) {
    open_page(call, fl_value_get_string(html), number(args, "width", 600), number(args, "ratio", 1), nullptr, 0, 0, 0);
    return;
  }
  FlValue* path = fl_value_lookup_string(args, "path");
  if (path == nullptr || fl_value_get_type(path) != FL_VALUE_TYPE_STRING) {
    g_autoptr(FlMethodResponse) response = FL_METHOD_RESPONSE(fl_method_error_response_new("web_render", "no path", nullptr));
    fl_method_call_respond(call, response, nullptr);
    return;
  }
  // PDF — по ширине листа в точках CSS (96 на дюйм), без масштаба
  const double paper_width = number(args, "width_mm", 210);
  const double paper_height = number(args, "height_mm", 297);
  open_page(call, fl_value_get_string(html), paper_width / 25.4 * 96, 1, fl_value_get_string(path), number(args, "margin", 10), paper_width, paper_height);
}

}  // namespace

FlMethodChannel* web_render_channel_new(FlBinaryMessenger* messenger) {
  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  FlMethodChannel* channel = fl_method_channel_new(messenger, "stowa/html", FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(channel, call_cb, nullptr, nullptr);
  return channel;
}
