#pragma once

#include "codegen/codegen.h"
#include "../cfg/internal.h"

enum { CELL_BYTES = 8 };
enum { VALUE_INT = 0, VALUE_BOOL, VALUE_CHAR, VALUE_STRING, VALUE_ARRAY };

typedef struct Slot {
    const char *name;
    uint32_t offset;
    struct Slot *next;
} Slot;

typedef struct {
    Analysis *analysis;
    ProgramImage image;
    const Function *fn;
    Slot *slots;
    size_t serial;
    size_t code_size, data_size;
    bool print, read;
} Generator;

const char *format(Generator *g, const char *fmt, ...);
void group(Generator *g, const char *name);
void emit(Generator *g, const char *mnemonic, const char *operand);
void immediate(Generator *g, const char *mnemonic, uint32_t value);
void expression(Generator *g, const Operation *op);
void runtime(Generator *g);
void compile_function(Generator *g, const Function *fn);
