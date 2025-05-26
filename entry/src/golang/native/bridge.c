#include "bridge.h"
#include <stdio.h>

void log_info(char *msg) {
    OH_LOG_Print(LOG_APP, LOG_INFO, LOG_DOMAIN, TAG, "%{public}s", msg);
    free(msg);
}

void log_error(char *msg) {
    OH_LOG_Print(LOG_APP, LOG_ERROR, LOG_DOMAIN,TAG, "%{public}s", msg);

    free(msg);
}

void log_warn(char *msg) {
    OH_LOG_Print(LOG_APP, LOG_WARN, LOG_DOMAIN, TAG, "%{public}s", msg);

//     free(msg);
}

void log_debug(char *msg) {
    OH_LOG_Print(LOG_APP, LOG_DEBUG, LOG_DOMAIN, TAG, "%{public}s", msg);
//
//     free(msg);
}

void log_verbose(char *msg) {
    OH_LOG_Print(LOG_APP, LOG_DEBUG, LOG_DOMAIN, TAG, "%{public}s", msg);
    free(msg);
}
