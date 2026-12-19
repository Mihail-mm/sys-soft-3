#pragma once

#include "cfg/cfg.h"
#include "codegen/image.h"

// The image and diagnostics share the lifetime of the analysis.
ProgramImage generate(Analysis *analysis, const char *entry);
