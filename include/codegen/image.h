#pragma once

#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <stdbool.h>

typedef struct Instruction {
    const char *mnemonic;
    const char *operand;
    struct Instruction *next;
} Instruction;

typedef struct CodeGroup {
    const char *label;
    Instruction *first, *last;
    struct CodeGroup *next;
} CodeGroup;

typedef struct DataItem {
    const char *label;
    uint32_t *words;
    size_t count;
    struct DataItem *next;
} DataItem;

typedef struct {
    CodeGroup *first, *last;
    DataItem *data;
} ProgramImage;

bool write_listing(FILE *out, const ProgramImage *image);
