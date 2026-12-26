#pragma once

#include "cfg/cfg.h"
#include "codegen/image.h"

ProgramImage generate(Analysis *analysis, const char *entry);
