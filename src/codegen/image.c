#include "context.h"
#include <stdarg.h>
#include <inttypes.h>

const char *format(Generator *g, const char *fmt, ...) {
    va_list args;
    va_start(args, fmt);
    int len = vsnprintf(NULL, 0, fmt, args);
    va_end(args);
    if (len < 0) {
        g->analysis->failed = true;
        return NULL;
    }
    char *text = allocate(g->analysis, (size_t)len + 1);
    if (text) {
        va_start(args, fmt);
        vsnprintf(text, (size_t)len + 1, fmt, args);
        va_end(args);
    }
    return text;
}

void group(Generator *g, const char *name) {
    CodeGroup *block = allocate(g->analysis, sizeof *block);
    if (!block) return;
    block->label = name;
    if (g->image.last) g->image.last->next = block;
    else g->image.first = block;
    g->image.last = block;
}

void emit(Generator *g, const char *mnemonic, const char *operand) {
    CodeGroup *block = g->image.last;
    Instruction *ins = allocate(g->analysis, sizeof *ins);
    if (!ins) return;
    ins->mnemonic = mnemonic;
    ins->operand = operand;
    if (block->last) block->last->next = ins;
    else block->first = ins;
    block->last = ins;
    g->code_size += operand ? 5 : 1;
}

void immediate(Generator *g, const char *mnemonic, uint32_t value) {
    emit(g, mnemonic, format(g, "0x%08" PRIx32, value));
}

bool write_listing(FILE *out, const ProgramImage *image) {
    fputs("[section code]\n", out);
    for (CodeGroup *b = image->first; b; b = b->next) {
        fprintf(out, "\n%s:\n", b->label);
        for (Instruction *i = b->first; i; i = i->next)
            fprintf(out, "    %s%s%s\n", i->mnemonic, i->operand ? " " : "", i->operand ? i->operand : "");
    }
    fputs("\n[section ram]\n", out);
    for (DataItem *d = image->data; d; d = d->next) {
        fprintf(out, "%s:\n", d->label);
        for (size_t i = 0; i < d->count; ++i)
            fprintf(out, "    dd 0x%08" PRIx32 "\n", d->words[i]);
    }
    return !ferror(out);
}
