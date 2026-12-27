/*
 * Terminal modes for HighLine::MRuby::Terminal.
 *
 * On systems without termios every function returns nil, as they do for
 * files that are not terminals.
 */
#include <mruby.h>
#include <mruby/array.h>
#include <mruby/class.h>
#include <mruby/string.h>

#if !defined(_WIN32)
#include <string.h>
#include <sys/ioctl.h>
#include <termios.h>
#include <unistd.h>
#define HIGHLINE_TERMIOS
#endif

/* Terminal.size(fd) -> [columns, rows] or nil */
static mrb_value
terminal_size(mrb_state *mrb, mrb_value self)
{
  mrb_int fd;
  mrb_get_args(mrb, "i", &fd);

#if defined(HIGHLINE_TERMIOS) && defined(TIOCGWINSZ)
  struct winsize size;
  if (ioctl((int)fd, TIOCGWINSZ, &size) == 0 && size.ws_col > 0) {
    mrb_value values[2];
    values[0] = mrb_fixnum_value(size.ws_col);
    values[1] = mrb_fixnum_value(size.ws_row);
    return mrb_ary_new_from_values(mrb, 2, values);
  }
#endif
  return mrb_nil_value();
}

/* Terminal.disable_echo(fd) -> String with the previous mode, or nil */
static mrb_value
terminal_disable_echo(mrb_state *mrb, mrb_value self)
{
  mrb_int fd;
  mrb_get_args(mrb, "i", &fd);

#ifdef HIGHLINE_TERMIOS
  struct termios mode;
  if (tcgetattr((int)fd, &mode) == 0) {
    /* Allocate before changing the mode, because it may raise. */
    mrb_value saved = mrb_str_new(mrb, (const char*)&mode, sizeof(mode));
    /* mruby does not turn SIGINT into an exception: the program would end
       without restoring the mode. Without ISIG, Ctrl-C is read as "\x03". */
    mode.c_lflag &= ~(tcflag_t)(ECHO | ICANON | ISIG);
    mode.c_cc[VMIN] = 1;
    mode.c_cc[VTIME] = 0;
    if (tcsetattr((int)fd, TCSADRAIN, &mode) == 0) return saved;
  }
#endif
  return mrb_nil_value();
}

/* Terminal.restore(fd, mode) -> nil */
static mrb_value
terminal_restore(mrb_state *mrb, mrb_value self)
{
  mrb_int fd;
  const char *saved;
  mrb_int size;
  mrb_get_args(mrb, "is", &fd, &saved, &size);

#ifdef HIGHLINE_TERMIOS
  struct termios mode;
  if (size != (mrb_int)sizeof(mode)) {
    mrb_raise(mrb, E_ARGUMENT_ERROR, "invalid terminal mode");
  }
  memcpy(&mode, saved, sizeof(mode));
  tcsetattr((int)fd, TCSADRAIN, &mode);
#endif
  return mrb_nil_value();
}

void
mrb_mruby_highline_gem_init(mrb_state *mrb)
{
  struct RClass *highline = mrb_define_class(mrb, "HighLine", mrb->object_class);
  struct RClass *terminal = mrb_define_class_under(mrb, highline, "Terminal", mrb->object_class);
  struct RClass *mruby = mrb_define_module_under(mrb, highline, "MRuby");
  struct RClass *mruby_terminal = mrb_define_class_under(mrb, mruby, "Terminal", terminal);

  mrb_define_class_method(mrb, mruby_terminal, "size", terminal_size, MRB_ARGS_REQ(1));
  mrb_define_class_method(mrb, mruby_terminal, "disable_echo", terminal_disable_echo, MRB_ARGS_REQ(1));
  mrb_define_class_method(mrb, mruby_terminal, "restore", terminal_restore, MRB_ARGS_REQ(2));
}

void
mrb_mruby_highline_gem_final(mrb_state *mrb)
{
}
