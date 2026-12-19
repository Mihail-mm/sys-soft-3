#include "context.h"
#include <string.h>

static void slot(Generator *g, const char *name, uint32_t offset) {
    Slot *s = allocate(g->analysis, sizeof *s);
    if (!s) return;
    *s = (Slot){name, offset, g->slots};
    g->slots = s;
}

static void order_blocks(BasicBlock *b, bool *seen, BasicBlock **order, size_t *index) {
    if (!b || seen[b->id]) return;
    seen[b->id] = true;
    order_blocks(b->next, seen, order, index);
    order_blocks(b->on_false, seen, order, index);
    order_blocks(b->on_true, seen, order, index);
    order[--*index] = b;
}

static const char *label(Generator *g, const BasicBlock *b) {
    return format(g, "b%zu_%s", b->id, g->fn->name);
}

void compile_function(Generator *g, const Function *fn) {
    g->fn = fn;
    g->slots = NULL;
    uint32_t arg_bytes = 0;
    for (Variable *v = fn->parameters; v; v = v->next) arg_bytes += CELL_BYTES;
    // The saved FP and return address occupy one cell above the arguments.
    uint32_t offset = 0u - arg_bytes - CELL_BYTES;
    for (Variable *v = fn->parameters; v; v = v->next) {
        slot(g, v->name, offset);
        offset += CELL_BYTES;
    }
    group(g, format(g, "fn_%s", fn->name));
    slot(g, fn->name, 0);
    immediate(g, "push", 0);
    offset = CELL_BYTES;
    for (Variable *v = fn->locals; v; v = v->next) {
        slot(g, v->name, offset);
        immediate(g, "push", 0);
        offset += CELL_BYTES;
    }

    size_t n = fn->cfg.count;
    BasicBlock **order = allocate(g->analysis, n * sizeof *order);
    bool *seen = allocate(g->analysis, n * sizeof *seen);
    if (!order || !seen) return;
    // Reverse postorder keeps the entry first even in the presence of back edges.
    size_t first = n;
    order_blocks(fn->cfg.entry, seen, order, &first);
    for (size_t i = first; i < n; ++i) {
        BasicBlock *b = order[i];
        group(g, label(g, b));
        for (Operation *op = b->first; op; op = op->next) {
            expression(g, op);
            emit(g, "drop", NULL);
        }
        if (b == fn->cfg.exit) {
            immediate(g, "load", 0);
            immediate(g, "ret", arg_bytes);
        } else if (b->condition) {
            expression(g, b->condition);
            emit(g, "jz", label(g, b->on_false));
            emit(g, "jmp", label(g, b->on_true));
        } else {
            emit(g, "jmp", label(g, b->next));
        }
    }
}
