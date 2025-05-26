#pragma once

#include <stddef.h>
#include <stdint.h>
#include <malloc.h>
#include <hilog/log.h>

#define TAG "GoZeroTier"

extern void log_info(char *msg);

extern void log_error(char *msg);

extern void log_warn(char *msg);

extern void log_debug(char *msg);

extern void log_verbose(char *msg);