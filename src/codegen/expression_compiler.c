#include "context.h"
#include <stdlib.h>
#include <string.h>
#include <errno.h>

static void error(Generator *g, const Operation *op, const char *message, const char *name) {
    report(g->analysis, g->fn->file, op->position, false, message, name);
}

static Slot *lookup(Generator *g, const char *name) {
    for (Slot *s = g->slots; s; s = s->next)
        if (!strcmp(s->name, name)) return s;
    return NULL;
}

static void string_literal(Generator *g, const Operation *op) {
    const unsigned char *p = (const unsigned char *)op->text + 1;
    size_t size = strlen(op->text) - 2;
    DataItem *d = allocate(g->analysis, sizeof *d);
    if (!d) return;
    d->words = allocate(g->analysis, (1 + 2 * size) * sizeof *d->words);
    if (!d->words) return;
    d->label = format(g, "str%zu", g->serial++);
    d->count = 1;
    const unsigned char *end = p + size;
    while (p < end) {
        unsigned char c = *p++;
        if (c == '\\' && p < end) {
            c = *p++;
            if (c == 'n') c = '\n';
            else if (c == 'r') c = '\r';
            else if (c == 't') c = '\t';
            else if (c == '0') c = 0;
        }
        d->words[d->count++] = c;
        d->words[d->count++] = VALUE_CHAR;
        ++d->words[0];
    }
    d->next = g->image.data;
    g->image.data = d;
    g->data_size += d->count * sizeof *d->words;
    emit(g, "push", d->label);
    immediate(g, "mark", VALUE_STRING);
}

static void constant(Generator *g, const Operation *op) {
    if (op->literal == NK_STRING) {
        string_literal(g, op);
    } else if (op->literal == NK_BOOL) {
        immediate(g, "push", !strcmp(op->text, "true"));
        immediate(g, "mark", VALUE_BOOL);
    } else if (op->literal == NK_CHAR) {
        if (strlen(op->text) != 3) {
            error(g, op, "expected a single byte character", op->text);
            return;
        }
        immediate(g, "push", (unsigned char)op->text[1]);
        immediate(g, "mark", VALUE_CHAR);
    } else {
        int base = op->literal == NK_HEX ? 16 : op->literal == NK_BITS ? 2 : 10;
        errno = 0;
        unsigned long long value = strtoull(op->text + (base == 2 ? 2 : 0), NULL, base);
        if (errno || value > UINT32_MAX) error(g, op, "integer exceeds 32 bits", op->text);
        else immediate(g, "push", (uint32_t)value);
    }
}

static void call(Generator *g, const Operation *op) {
    const Operation *target = op->operands[0];
    if (target->kind != OP_VARIABLE ||
        (lookup(g, target->text) && strcmp(target->text, g->fn->name))) {
        error(g, op, "indirect calls are unsupported", NULL);
        return;
    }
    const char *name = target->text;
    Function *fn = find_function(g->analysis, name);
    for (size_t i = 1; i < op->count; ++i) expression(g, op->operands[i]);
    if (fn && fn->body) {
        emit(g, "call", format(g, "fn_%s", name));
        return;
    }
    size_t argc = op->count - 1;
    if (!strcmp(name, "read") && !argc) {
        g->read = true;
        emit(g, "call", "rt_read");
    } else if (!strcmp(name, "getc") && !argc) {
        emit(g, "getch", NULL);
    } else if (!strcmp(name, "putc") && argc == 1) {
        emit(g, "dup", NULL);
        emit(g, "putch", NULL);
    } else if ((!strcmp(name, "print") || !strcmp(name, "println")) && argc == 1) {
        g->print = true;
        emit(g, "call", "rt_print");
        if (!strcmp(name, "println")) {
            immediate(g, "push", 10);
            emit(g, "putch", NULL);
        }
    } else if (!strcmp(name, "alloc") && argc == 1) emit(g, "alloc", NULL);
    else if (!strcmp(name, "len") && argc == 1) emit(g, "length", NULL);
    else if (!strcmp(name, "type") && argc == 1) emit(g, "kind", NULL);
    else if (!strcmp(name, "chr") && argc == 1) immediate(g, "mark", VALUE_CHAR);
    else error(g, op, "unknown method or wrong argument count", name);
}

static void binary(Generator *g, const Operation *op) {
    static const struct { const char *token, *instruction; } ops[] = {
        {"+","add"}, {"-","sub"}, {"*","mul"}, {"/","quot"}, {"%","rem"},
        {"&","band"}, {"|","bor"}, {"^","bxor"}, {"<<","shl"}, {">>","shr"},
        {"==","eq"}, {"!=","ne"}, {"<","lt"}, {"<=","le"}, {">","gt"}, {">=","ge"}
    };
    expression(g, op->operands[0]);
    if (!strcmp(op->text, "&&") || !strcmp(op->text, "||")) {
        bool and_op = op->text[0] == '&';
        const char *end = format(g, "logic%zu", g->serial++);
        immediate(g, "push", 0);
        emit(g, "ne", NULL);
        emit(g, "dup", NULL);
        if (!and_op) {
            immediate(g, "push", 0);
            emit(g, "eq", NULL);
        }
        emit(g, "jz", end);
        emit(g, "drop", NULL);
        expression(g, op->operands[1]);
        immediate(g, "push", 0);
        emit(g, "ne", NULL);
        group(g, end);
        return;
    }
    expression(g, op->operands[1]);
    for (size_t i = 0; i < sizeof ops / sizeof *ops; ++i) {
        if (!strcmp(op->text, ops[i].token)) {
            emit(g, ops[i].instruction, NULL);
            return;
        }
    }
    error(g, op, "unsupported operator", op->text);
}

static void index_expr(Generator *g, const Operation *op, const Operation *value) {
    expression(g, op->operands[0]);
    for (size_t i = 1; i < op->count; ++i) {
        expression(g, op->operands[i]);
        if (value && i + 1 == op->count) {
            expression(g, value);
            emit(g, "setidx", NULL);
        } else emit(g, "index", NULL);
    }
}

void expression(Generator *g, const Operation *op) {
    switch (op->kind) {
        case OP_CONSTANT: constant(g, op); break;
        case OP_CALL: call(g, op); break;
        case OP_BINARY: binary(g, op); break;
        case OP_GET: {
            const Operation *place = op->operands[0];
            if (place->kind == OP_INDEX) {
                index_expr(g, place, NULL);
                break;
            }
            Slot *s = lookup(g, place->text);
            if (s) immediate(g, "load", s->offset);
            else error(g, place, "undeclared variable", place->text);
            break;
        }
        case OP_INDEX:
        case OP_VARIABLE:
            error(g, op, "missing GET for value", NULL);
            break;
        case OP_ASSIGN: {
            const Operation *lhs = op->operands[0];
            if (lhs->kind == OP_INDEX) {
                index_expr(g, lhs, op->operands[1]);
                break;
            }
            Slot *s = lookup(g, lhs->text);
            if (!s) {
                error(g, lhs, "undeclared variable", lhs->text);
                break;
            }
            expression(g, op->operands[1]);
            emit(g, "dup", NULL);
            immediate(g, "store", s->offset);
            break;
        }
        case OP_UNARY:
            if (*op->text == '-') immediate(g, "push", 0);
            expression(g, op->operands[0]);
            switch (*op->text) {
                case '-': emit(g, "sub", NULL); break;
                case '+': immediate(g, "mark", VALUE_INT); break;
                case '!': immediate(g, "push", 0); emit(g, "eq", NULL); break;
                case '~': immediate(g, "push", UINT32_MAX); emit(g, "bxor", NULL); break;
            }
            break;
    }
}
