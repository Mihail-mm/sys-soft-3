#include "context.h"

static const uint32_t argument = 0u - 2 * CELL_BYTES;

static void output_text(Generator *g, const char *text) {
    for (; *text; ++text) {
        immediate(g, "push", (unsigned char)*text);
        emit(g, "putch", NULL);
    }
}

static void print_value(Generator *g) {
    group(g, "rt_print");
    immediate(g, "load", argument);
    emit(g, "kind", NULL);
    immediate(g, "push", VALUE_BOOL);
    emit(g, "eq", NULL);
    emit(g, "jz", "rt_char");
    immediate(g, "load", argument);
    emit(g, "jz", "rt_false");
    output_text(g, "true");
    emit(g, "jmp", "rt_done");
    group(g, "rt_false");
    output_text(g, "false");
    emit(g, "jmp", "rt_done");

    group(g, "rt_char");
    immediate(g, "load", argument);
    emit(g, "kind", NULL);
    immediate(g, "push", VALUE_CHAR);
    emit(g, "eq", NULL);
    emit(g, "jz", "rt_sequence");
    immediate(g, "load", argument);
    emit(g, "putch", NULL);
    emit(g, "jmp", "rt_done");

    group(g, "rt_sequence");
    immediate(g, "load", argument);
    emit(g, "kind", NULL);
    immediate(g, "push", VALUE_STRING);
    emit(g, "ge", NULL);
    emit(g, "jz", "rt_int");
    immediate(g, "push", 0);
    group(g, "rt_loop");
    immediate(g, "load", 0);
    immediate(g, "load", argument);
    emit(g, "length", NULL);
    emit(g, "lt", NULL);
    emit(g, "jz", "rt_done");
    immediate(g, "load", argument);
    immediate(g, "load", 0);
    emit(g, "index", NULL);
    emit(g, "call", "rt_print");
    emit(g, "drop", NULL);
    immediate(g, "load", 0);
    immediate(g, "push", 1);
    emit(g, "add", NULL);
    immediate(g, "store", 0);
    emit(g, "jmp", "rt_loop");

    // Keep the magnitude negative so INT32_MIN is representable.
    group(g, "rt_int");
    immediate(g, "load", argument);
    immediate(g, "push", 0);
    emit(g, "lt", NULL);
    emit(g, "jz", "rt_positive");
    output_text(g, "-");
    immediate(g, "load", argument);
    emit(g, "jmp", "rt_number");
    group(g, "rt_positive");
    immediate(g, "push", 0);
    immediate(g, "load", argument);
    emit(g, "sub", NULL);
    group(g, "rt_number");
    emit(g, "call", "rt_digits");
    emit(g, "drop", NULL);
    group(g, "rt_done");
    immediate(g, "push", 0);
    immediate(g, "ret", CELL_BYTES);

    group(g, "rt_digits");
    immediate(g, "load", argument);
    immediate(g, "push", 0u - 10);
    emit(g, "le", NULL);
    emit(g, "jz", "rt_unit");
    immediate(g, "load", argument);
    immediate(g, "push", 10);
    emit(g, "quot", NULL);
    emit(g, "call", "rt_digits");
    emit(g, "drop", NULL);
    group(g, "rt_unit");
    immediate(g, "push", '0');
    immediate(g, "load", argument);
    immediate(g, "push", 10);
    emit(g, "rem", NULL);
    emit(g, "sub", NULL);
    emit(g, "putch", NULL);
    immediate(g, "push", 0);
    immediate(g, "ret", CELL_BYTES);
}

static void read_number(Generator *g) {
    group(g, "rt_read");
    immediate(g, "push", 0);
    immediate(g, "push", 1);
    group(g, "rt_skip");
    emit(g, "getch", NULL);
    emit(g, "dup", NULL);
    immediate(g, "push", ' ');
    emit(g, "gt", NULL);
    emit(g, "jz", "rt_space");
    emit(g, "jmp", "rt_sign");
    group(g, "rt_space");
    emit(g, "jz", "rt_end");
    emit(g, "jmp", "rt_skip");
    group(g, "rt_sign");
    emit(g, "dup", NULL);
    immediate(g, "push", '-');
    emit(g, "eq", NULL);
    emit(g, "jz", "rt_next");
    emit(g, "drop", NULL);
    immediate(g, "push", UINT32_MAX);
    immediate(g, "store", CELL_BYTES);
    group(g, "rt_byte");
    emit(g, "getch", NULL);
    group(g, "rt_next");
    emit(g, "dup", NULL);
    immediate(g, "push", '0');
    emit(g, "ge", NULL);
    emit(g, "jz", "rt_delimiter");
    emit(g, "dup", NULL);
    immediate(g, "push", '9');
    emit(g, "le", NULL);
    emit(g, "jz", "rt_delimiter");
    immediate(g, "push", '0');
    emit(g, "sub", NULL);
    immediate(g, "load", 0);
    immediate(g, "push", 10);
    emit(g, "mul", NULL);
    emit(g, "add", NULL);
    immediate(g, "store", 0);
    emit(g, "jmp", "rt_byte");
    group(g, "rt_delimiter");
    emit(g, "drop", NULL);
    group(g, "rt_end");
    emit(g, "mul", NULL);
    immediate(g, "ret", 0);
}

void runtime(Generator *g) {
    if (g->print) print_value(g);
    if (g->read) read_number(g);
}
