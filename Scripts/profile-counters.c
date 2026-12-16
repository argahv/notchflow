// Read only the resource counters needed by profile.sh. No task inspection or content capture.
#include <errno.h>
#include <inttypes.h>
#include <limits.h>
#include <libproc.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/resource.h>

int main(int argc, char **argv) {
    if (argc != 2) return 2;
    char *end = NULL;
    errno = 0;
    long pid = strtol(argv[1], &end, 10);
    if (errno || !end || *end || pid <= 0 || pid > INT_MAX) return 2;

    struct rusage_info_v2 usage = {0};
    if (proc_pid_rusage((int)pid, RUSAGE_INFO_V2, (rusage_info_t *)&usage) != 0) return 1;
    printf("%" PRIu64 ",%" PRIu64 "\n",
           (uint64_t)(usage.ri_phys_footprint / 1024),
           (uint64_t)usage.ri_pkg_idle_wkups);
    return 0;
}
