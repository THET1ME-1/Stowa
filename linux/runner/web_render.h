#ifndef RUNNER_WEB_RENDER_H_
#define RUNNER_WEB_RENDER_H_

#include <flutter_linux/flutter_linux.h>

// stowa/html: HTML заметки рисует WebKitGTK системы — снимком для чтения и печатью в PDF.
// Библиотека подгружается при первом вызове; её нет — «available» отвечает false, и Stowa
// показывает HTML исходником.
FlMethodChannel* web_render_channel_new(FlBinaryMessenger* messenger);

#endif  // RUNNER_WEB_RENDER_H_
