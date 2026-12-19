#include "context.h"

ProgramImage generate(Analysis *analysis, const char *entry) {
    Generator g = {.analysis = analysis};
    if (analysis->failed) return g.image;
    const Function *main_fn = find_function(analysis, entry);
    if (!main_fn || !main_fn->body || main_fn->parameters) {
        report(analysis, "<entry>", (SourcePosition){1, 0}, false,
               "expected a defined entry method without arguments", entry);
        return g.image;
    }
    group(&g, "start");
    emit(&g, "boot", "heap");
    emit(&g, "call", format(&g, "fn_%s", entry));
    emit(&g, "drop", NULL);
    emit(&g, "hlt", NULL);
    for (const Function *fn = analysis->functions; fn; fn = fn->next)
        if (fn->body) compile_function(&g, fn);
    runtime(&g);
    DataItem **end = &g.image.data;
    while (*end) end = &(*end)->next;
    DataItem *heap = allocate(analysis, sizeof *heap);
    if (heap) {
        heap->label = "heap";
        heap->count = 1;
        heap->words = allocate(analysis, sizeof *heap->words);
        *end = heap;
    }
    if (g.code_size > 65536 || g.data_size + sizeof(uint32_t) > 524288)
        report(analysis, main_fn->file, main_fn->position, false, "image exceeds VM memory", entry);
    return g.image;
}
