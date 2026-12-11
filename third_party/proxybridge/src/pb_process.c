#include "pb_internal.h"
#include <tlhelp32.h>

// Minimal NT structures for dynamic NtQueryInformationProcess calls (no ntdll.lib needed).
typedef LONG (NTAPI *PB_NT_QUERY_INFO_PROCESS)(
    HANDLE ProcessHandle,
    ULONG ProcessInformationClass,
    PVOID ProcessInformation,
    ULONG ProcessInformationLength,
    PULONG ReturnLength);

typedef struct _PB_PROCESS_BASIC_INFORMATION {
    LONG      ExitStatus;
    PVOID     PebBaseAddress;
    ULONG_PTR AffinityMask;
    LONG      BasePriority;
    ULONG_PTR UniqueProcessId;
    ULONG_PTR InheritedFromUniqueProcessId;
} PB_PROCESS_BASIC_INFORMATION;

typedef struct _PB_UNICODE_STRING {
    USHORT Length;
    USHORT MaximumLength;
    PWSTR  Buffer;
} PB_UNICODE_STRING;

static PB_NT_QUERY_INFO_PROCESS pb_get_nt_query_info_process(void)
{
    static volatile LONG init_state = 0;
    static PB_NT_QUERY_INFO_PROCESS fn = NULL;
    if (init_state == 2) return fn;
    if (InterlockedCompareExchange(&init_state, 1, 0) == 0)
    {
        HMODULE ntdll = GetModuleHandleW(L"ntdll.dll");
        if (ntdll != NULL)
            fn = (PB_NT_QUERY_INFO_PROCESS)(void *)GetProcAddress(ntdll, "NtQueryInformationProcess");
        InterlockedExchange(&init_state, 2);
    }
    else
    {
        while (init_state != 2) SwitchToThread();
    }
    return fn;
}

static const char *pb_basename(const char *path_or_name)
{
    if (path_or_name == NULL) return "";
    const char *last = path_or_name;
    for (const char *p = path_or_name; *p; p++)
    {
        if (*p == '\\' || *p == '/') last = p + 1;
    }
    return last;
}

BOOL pb_is_inheritance_stop_exe(const char *path_or_name)
{
    const char *base = pb_basename(path_or_name);
    if (base[0] == '\0') return TRUE;
    static const char *const kStop[] = {
        "explorer.exe",
        "svchost.exe",
        "services.exe",
        "wininit.exe",
        "smss.exe",
        "csrss.exe",
        "lsass.exe",
        "sihost.exe",
        "taskhostw.exe",
        "runtimebroker.exe",
        "dllhost.exe",
        "searchhost.exe",
        "startmenuexperiencehost.exe",
        "shellexperiencehost.exe",
        "wmiprvse.exe",
        "spoolsv.exe",
        "winlogon.exe",
        "userinit.exe",
        "system",
        "flclash.exe",
        "flclashcore.exe",
        "flclash-procsvc.exe",
        "flclashhelperservice.exe",
    };
    for (size_t i = 0; i < sizeof(kStop) / sizeof(kStop[0]); i++)
    {
        if (_stricmp(base, kStop[i]) == 0) return TRUE;
    }
    return FALSE;
}

BOOL pb_is_independent_browser_exe(const char *path_or_name)
{
    const char *base = pb_basename(path_or_name);
    if (base[0] == '\0') return FALSE;
    static const char *const kBrowsers[] = {
        "chrome.exe",
        "msedge.exe",
        "firefox.exe",
        "brave.exe",
        "arc.exe",
        "opera.exe",
        "vivaldi.exe",
        "waterfox.exe",
        "librewolf.exe",
        "zen.exe",
        "chromium.exe",
        "iexplore.exe",
    };
    for (size_t i = 0; i < sizeof(kBrowsers) / sizeof(kBrowsers[0]); i++)
    {
        if (_stricmp(base, kBrowsers[i]) == 0) return TRUE;
    }
    return FALSE;
}

BOOL pb_is_webview_host_exe(const char *path_or_name)
{
    const char *base = pb_basename(path_or_name);
    if (base[0] == '\0') return FALSE;
    return _stricmp(base, "msedgewebview2.exe") == 0 ||
           _stricmp(base, "wwahost.exe") == 0;
}

static BOOL pb_wcs_starts_with_ci(const WCHAR *s, const WCHAR *prefix)
{
    while (*prefix)
    {
        WCHAR a = *s++;
        WCHAR b = *prefix++;
        if (a >= L'A' && a <= L'Z') a = (WCHAR)(a - L'A' + L'a');
        if (b >= L'A' && b <= L'Z') b = (WCHAR)(b - L'A' + L'a');
        if (a != b) return FALSE;
    }
    return TRUE;
}

BOOL pb_extract_webview_exe_name_from_cmdline(const WCHAR *cmdline, char *out, DWORD out_size)
{
    if (cmdline == NULL || out == NULL || out_size < 6) return FALSE;
    out[0] = '\0';
    static const WCHAR kFlag[] = L"--webview-exe-name=";
    const size_t flag_len = (sizeof(kFlag) / sizeof(kFlag[0])) - 1;

    for (const WCHAR *p = cmdline; *p; p++)
    {
        if (*p != L'-') continue;
        if (p != cmdline && p[-1] != L' ' && p[-1] != L'\t' && p[-1] != L'"') continue;
        if (!pb_wcs_starts_with_ci(p, kFlag)) continue;

        const WCHAR *val = p + flag_len;
        BOOL quoted = FALSE;
        if (*val == L'"') { quoted = TRUE; val++; }
        const WCHAR *end = val;
        while (*end)
        {
            if (quoted) { if (*end == L'"') break; }
            else { if (*end == L' ' || *end == L'\t' || *end == L'"') break; }
            end++;
        }
        size_t wlen = (size_t)(end - val);
        if (wlen < 5 || wlen >= 260) return FALSE;

        // Reject path separators or traversal; keep only a clean executable filename.
        for (size_t i = 0; i < wlen; i++)
        {
            if (val[i] == L'\\' || val[i] == L'/' || val[i] == L':' || val[i] == L';' || val[i] == L',')
                return FALSE;
        }
        // Must end with ".exe" (case-insensitive).
        if (!pb_wcs_starts_with_ci(val + wlen - 4, L".exe")) return FALSE;

        WCHAR wbuf[264];
        memcpy(wbuf, val, wlen * sizeof(WCHAR));
        wbuf[wlen] = L'\0';
        int n = WideCharToMultiByte(CP_UTF8, 0, wbuf, -1, out, (int)out_size, NULL, NULL);
        return n > 0;
    }
    return FALSE;
}

typedef struct {
    DWORD     pid;
    ULONGLONG create_time;
    ULONGLONG cached_tick;
    DWORD     ppid;
    char      exe_path[MAX_PROCESS_NAME];
    char      webview_host[260];
} PB_PROC_META_SLOT;

#define PB_PROC_META_SLOTS 256
#define PB_PROC_META_TTL_MS 10000
static PB_PROC_META_SLOT g_proc_meta_cache[PB_PROC_META_SLOTS];
static SRWLOCK g_proc_meta_lock = SRWLOCK_INIT;

static ULONGLONG pb_filetime_to_u64(const FILETIME *ft)
{
    return (((ULONGLONG)ft->dwHighDateTime) << 32) | (ULONGLONG)ft->dwLowDateTime;
}

static BOOL pb_query_proc_meta(DWORD pid, DWORD *out_ppid, ULONGLONG *out_create_time,
                               char *out_exe, DWORD out_exe_size,
                               char *out_webview_host, DWORD out_webview_size)
{
    if (out_ppid) *out_ppid = 0;
    if (out_create_time) *out_create_time = 0;
    if (out_exe && out_exe_size > 0) out_exe[0] = '\0';
    if (out_webview_host && out_webview_size > 0) out_webview_host[0] = '\0';
    if (pid == 0 || pid == 4) return FALSE;

    ULONGLONG now = GetTickCount64();
    int slot_idx = (int)(pid % PB_PROC_META_SLOTS);

    // Fast path: check cached metadata (still verify creation time if needed, or trust 10s TTL for live connections).
    AcquireSRWLockShared(&g_proc_meta_lock);
    PB_PROC_META_SLOT *s = &g_proc_meta_cache[slot_idx];
    if (s->pid == pid && s->cached_tick != 0 && (now - s->cached_tick) < PB_PROC_META_TTL_MS)
    {
        if (out_ppid) *out_ppid = s->ppid;
        if (out_create_time) *out_create_time = s->create_time;
        if (out_exe && out_exe_size > 0) strncpy_s(out_exe, out_exe_size, s->exe_path, _TRUNCATE);
        if (out_webview_host && out_webview_size > 0) strncpy_s(out_webview_host, out_webview_size, s->webview_host, _TRUNCATE);
        ReleaseSRWLockShared(&g_proc_meta_lock);
        return TRUE;
    }
    ReleaseSRWLockShared(&g_proc_meta_lock);

    HANDLE h = OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, FALSE, pid);
    if (h == NULL) return FALSE;

    FILETIME ft_create = {0}, ft_exit = {0}, ft_kern = {0}, ft_user = {0};
    ULONGLONG create_time = 0;
    if (GetProcessTimes(h, &ft_create, &ft_exit, &ft_kern, &ft_user))
        create_time = pb_filetime_to_u64(&ft_create);

    char exe_buf[MAX_PROCESS_NAME];
    exe_buf[0] = '\0';
    WCHAR wpath[MAX_PATH];
    DWORD wlen = MAX_PATH;
    if (QueryFullProcessImageNameW(h, 0, wpath, &wlen))
        WideCharToMultiByte(CP_UTF8, 0, wpath, -1, exe_buf, (int)sizeof(exe_buf), NULL, NULL);

    DWORD ppid = 0;
    char wv_host[260];
    wv_host[0] = '\0';
    PB_NT_QUERY_INFO_PROCESS ntq = pb_get_nt_query_info_process();
    if (ntq != NULL)
    {
        PB_PROCESS_BASIC_INFORMATION pbi;
        memset(&pbi, 0, sizeof(pbi));
        if (ntq(h, 0 /* ProcessBasicInformation */, &pbi, (ULONG)sizeof(pbi), NULL) == 0)
            ppid = (DWORD)(ULONG_PTR)pbi.InheritedFromUniqueProcessId;

        if (pb_is_webview_host_exe(exe_buf))
        {
            // ProcessCommandLineInformation (60) works with PROCESS_QUERY_LIMITED_INFORMATION on Win8.1/10/11.
            BYTE cmd_buf[4096];
            ULONG ret_len = 0;
            if (ntq(h, 60 /* ProcessCommandLineInformation */, cmd_buf, (ULONG)sizeof(cmd_buf), &ret_len) == 0)
            {
                const PB_UNICODE_STRING *us = (const PB_UNICODE_STRING *)cmd_buf;
                if (us->Buffer != NULL && us->Length > 0)
                {
                    size_t chars = us->Length / sizeof(WCHAR);
                    if (chars > 1800) chars = 1800;
                    WCHAR tmp[1804];
                    memcpy(tmp, us->Buffer, chars * sizeof(WCHAR));
                    tmp[chars] = L'\0';
                    pb_extract_webview_exe_name_from_cmdline(tmp, wv_host, (DWORD)sizeof(wv_host));
                }
            }
        }
    }
    CloseHandle(h);

    AcquireSRWLockExclusive(&g_proc_meta_lock);
    PB_PROC_META_SLOT *w = &g_proc_meta_cache[slot_idx];
    w->pid = pid;
    w->create_time = create_time;
    w->cached_tick = now;
    w->ppid = ppid;
    strncpy_s(w->exe_path, sizeof(w->exe_path), exe_buf, _TRUNCATE);
    strncpy_s(w->webview_host, sizeof(w->webview_host), wv_host, _TRUNCATE);
    ReleaseSRWLockExclusive(&g_proc_meta_lock);

    if (out_ppid) *out_ppid = ppid;
    if (out_create_time) *out_create_time = create_time;
    if (out_exe && out_exe_size > 0) strncpy_s(out_exe, out_exe_size, exe_buf, _TRUNCATE);
    if (out_webview_host && out_webview_size > 0) strncpy_s(out_webview_host, out_webview_size, wv_host, _TRUNCATE);
    return exe_buf[0] != '\0' || ppid != 0;
}

int pb_collect_ancestor_exes(DWORD pid, const char *self_process_name,
                             char out_exes[][MAX_PROCESS_NAME], int max_exes)
{
    if (pid == 0 || pid == 4 || max_exes <= 0 || out_exes == NULL) return 0;
    if (pb_is_inheritance_stop_exe(self_process_name) ||
        pb_is_independent_browser_exe(self_process_name))
        return 0;

    BOOL is_wv = pb_is_webview_host_exe(self_process_name);
    char fallback_wv_host[260];
    fallback_wv_host[0] = '\0';

    DWORD cur_pid = pid;
    DWORD cur_ppid = 0;
    ULONGLONG cur_create = 0;
    char cur_wv[260];
    if (!pb_query_proc_meta(cur_pid, &cur_ppid, &cur_create, NULL, 0, cur_wv, (DWORD)sizeof(cur_wv)))
        return 0;
    if (is_wv && cur_wv[0] != '\0')
        strncpy_s(fallback_wv_host, sizeof(fallback_wv_host), cur_wv, _TRUNCATE);

    DWORD visited[8];
    int visited_n = 0;
    visited[visited_n++] = cur_pid;

    int count = 0;
    for (int hop = 0; hop < 6 && count < max_exes; hop++)
    {
        if (cur_ppid == 0 || cur_ppid == 4) break;
        BOOL seen = FALSE;
        for (int v = 0; v < visited_n; v++)
            if (visited[v] == cur_ppid) { seen = TRUE; break; }
        if (seen) break;
        if (visited_n < 8) visited[visited_n++] = cur_ppid;

        DWORD next_ppid = 0;
        ULONGLONG parent_create = 0;
        char parent_exe[MAX_PROCESS_NAME];
        char parent_wv[260];
        if (!pb_query_proc_meta(cur_ppid, &next_ppid, &parent_create,
                                parent_exe, (DWORD)sizeof(parent_exe),
                                parent_wv, (DWORD)sizeof(parent_wv)))
            break;

        // PID-reuse guard: parent must have been created at or before child.
        if (cur_create != 0 && parent_create != 0 && parent_create > cur_create)
            break;

        if (is_wv && fallback_wv_host[0] == '\0' && parent_wv[0] != '\0')
            strncpy_s(fallback_wv_host, sizeof(fallback_wv_host), parent_wv, _TRUNCATE);

        if (parent_exe[0] != '\0')
        {
            if (pb_is_inheritance_stop_exe(parent_exe))
                break;

            if (!pb_is_webview_host_exe(parent_exe))
            {
                BOOL dup = FALSE;
                for (int k = 0; k < count; k++)
                {
                    if (_stricmp(out_exes[k], parent_exe) == 0) { dup = TRUE; break; }
                }
                if (!dup)
                {
                    strncpy_s(out_exes[count], MAX_PROCESS_NAME, parent_exe, _TRUNCATE);
                    count++;
                }
            }
        }

        cur_pid = cur_ppid;
        cur_ppid = next_ppid;
        cur_create = parent_create;
    }

    // WebView2 detached fallback: if --webview-exe-name=<Host.exe> was present and
    // not already represented in the collected ancestors, append it last.
    if (is_wv && fallback_wv_host[0] != '\0' && count < max_exes &&
        !pb_is_inheritance_stop_exe(fallback_wv_host) &&
        !pb_is_independent_browser_exe(fallback_wv_host))
    {
        BOOL covered = FALSE;
        for (int k = 0; k < count; k++)
        {
            if (_stricmp(pb_basename(out_exes[k]), fallback_wv_host) == 0)
            {
                covered = TRUE;
                break;
            }
        }
        if (!covered)
        {
            strncpy_s(out_exes[count], MAX_PROCESS_NAME, fallback_wv_host, _TRUNCATE);
            count++;
        }
    }

    return count;
}

// Process resolution: src-port -> PID lookups and the PID cache.

// Reusable grow-only scratch buffer for the TCP/UDP owner-PID tables. These lookups run
// only on the single packet-processor thread (NUM_PACKET_THREADS == 1) and each call
// finishes scanning before the next one, so one shared buffer is safe and lets us skip a
// malloc/free of the (potentially tens-of-KB) table on every new connection. Freed in Stop.

void *pidtbl_reserve(DWORD need)
{
    if (need > g_pidtbl_cap)
    {
        DWORD newcap = g_pidtbl_cap ? g_pidtbl_cap : 16384;
        while (newcap < need)
        {
            if (newcap > (0xFFFFFFFFu / 2)) { newcap = need; break; }
            newcap *= 2;
        }
        char *nb = (char *)realloc(g_pidtbl_buf, newcap);
        if (nb == NULL) return NULL;   // keep the old buffer intact on failure
        g_pidtbl_buf = nb;
        g_pidtbl_cap = newcap;
    }
    return g_pidtbl_buf;
}

// Fetches an owner-PID table into the shared scratch buffer. The table can grow between the
// size query and the fetch (busy machine, many sockets); a single-shot size-then-fetch then
// fails with ERROR_INSUFFICIENT_BUFFER, the lookup returns PID 0 and the connection is
// silently treated as unowned (DIRECT, not logged). Add headroom and retry instead.
static void *owner_table_fetch(BOOL udp, ULONG af)
{
    DWORD size = 0, rc;
#define OWNER_CALL(buf, szp) (udp ? GetExtendedUdpTable((buf), (szp), FALSE, af, UDP_TABLE_OWNER_PID, 0) \
                                  : GetExtendedTcpTable((buf), (szp), FALSE, af, TCP_TABLE_OWNER_PID_ALL, 0))
    if (g_pidtbl_buf != NULL)
    {
        // Fast path: the scratch buffer from the previous lookup is normally big enough, which
        // saves the separate sizing call (it walks the whole table too, so it costs about as
        // much as the fetch itself).
        size = g_pidtbl_cap;
        rc = OWNER_CALL(g_pidtbl_buf, &size);
        if (rc == NO_ERROR) return g_pidtbl_buf;
        if (rc != ERROR_INSUFFICIENT_BUFFER) return NULL;
    }
    else
    {
        rc = OWNER_CALL(NULL, &size);
        if (rc != ERROR_INSUFFICIENT_BUFFER && rc != NO_ERROR) return NULL;
    }
    for (int attempt = 0; attempt < 4; attempt++)
    {
        size += size / 4 + 4096;
        void *t = pidtbl_reserve(size);
        if (t == NULL) return NULL;
        DWORD got = size;
        rc = OWNER_CALL(t, &got);
        if (rc == NO_ERROR) return t;
        if (rc != ERROR_INSUFFICIENT_BUFFER) return NULL;
        size = got;   // grew again: retry with the size it asked for
    }
    return NULL;
#undef OWNER_CALL
}

DWORD get_process_id_from_connection(UINT32 src_ip, UINT16 src_port)
{
    // check cache first
    DWORD cached_pid = get_cached_pid(src_ip, src_port, FALSE);
    if (cached_pid != 0)
        return cached_pid;

    DWORD pid = sockmap_lookup_tcp(src_port);
    if (pid != 0)
    {
        cache_pid(src_ip, src_port, pid, FALSE);
        return pid;
    }
    sockmap_note_scan();

    MIB_TCPTABLE_OWNER_PID *tcp_table = (MIB_TCPTABLE_OWNER_PID *)owner_table_fetch(FALSE, AF_INET);
    if (tcp_table == NULL)
    {
        return 0;
    }

    for (DWORD i = 0; i < tcp_table->dwNumEntries; i++)
    {
        MIB_TCPROW_OWNER_PID *row = &tcp_table->table[i];

        // Skip rows with no owner. A closed connection in TIME_WAIT keeps its local
        // address:port with PID 0; when Windows reuses that ephemeral port for a new
        // connection both rows are listed, and taking the TIME_WAIT one made the new
        // connection look unowned (-> DIRECT, never logged).
        if (row->dwOwningPid == 0)
            continue;

        if (row->dwLocalAddr == src_ip &&
            ntohs((UINT16)row->dwLocalPort) == src_port)
        {
            pid = row->dwOwningPid;
            break;
        }
    }

    // store cache the result
    if (pid != 0)
        cache_pid(src_ip, src_port, pid, FALSE);

    return pid;
}

// Get process ID for UDP connection
DWORD get_process_id_from_udp_connection(UINT32 src_ip, UINT16 src_port)
{
    DWORD cached_pid = get_cached_pid(src_ip, src_port, TRUE);
    if (cached_pid != 0)
        return cached_pid;

    DWORD pid = 0;

    MIB_UDPTABLE_OWNER_PID *udp_table = (MIB_UDPTABLE_OWNER_PID *)owner_table_fetch(TRUE, AF_INET);
    if (udp_table == NULL)
    {
        return 0;
    }

    // First pass: Try exact match (IP + port)
    for (DWORD i = 0; i < udp_table->dwNumEntries; i++)
    {
        MIB_UDPROW_OWNER_PID *row = &udp_table->table[i];

        if (row->dwLocalAddr == src_ip &&
            ntohs((UINT16)row->dwLocalPort) == src_port)
        {
            pid = row->dwOwningPid;
            break;
        }
    }

    // Second pass: If not found, try matching port on 0.0.0.0 (INADDR_ANY)
    // Many UDP applications bind to 0.0.0.0:port instead of specific IP
    if (pid == 0)
    {
        for (DWORD i = 0; i < udp_table->dwNumEntries; i++)
        {
            MIB_UDPROW_OWNER_PID *row = &udp_table->table[i];

            if (row->dwLocalAddr == 0 &&  // 0.0.0.0 (INADDR_ANY)
                ntohs((UINT16)row->dwLocalPort) == src_port)
            {
                pid = row->dwOwningPid;
                break;
            }
        }
    }

    if (pid != 0)
        cache_pid(src_ip, src_port, pid, TRUE);

    return pid;
}

DWORD get_process_id_from_connection_v6(const UINT8 src_ip6[16], UINT16 src_port)
{
    DWORD pid = sockmap_lookup_tcp(src_port);
    if (pid != 0) return pid;
    sockmap_note_scan();

    MIB_TCP6TABLE_OWNER_PID *tcp_table = (MIB_TCP6TABLE_OWNER_PID *)owner_table_fetch(FALSE, AF_INET6);
    if (!tcp_table) return 0;
    for (DWORD i = 0; i < tcp_table->dwNumEntries; i++)
    {
        MIB_TCP6ROW_OWNER_PID *row = &tcp_table->table[i];
        if (row->dwOwningPid == 0) continue;   // TIME_WAIT leftover of a reused port (see IPv4)
        if (ntohs((UINT16)row->dwLocalPort) == src_port &&
            memcmp(row->ucLocalAddr, src_ip6, 16) == 0)
        {
            pid = row->dwOwningPid;
            break;
        }
    }
    return pid;   // buffer is reused, not freed
}

DWORD get_process_id_from_udp_connection_v6(const UINT8 src_ip6[16], UINT16 src_port)
{
    DWORD pid = 0;

    MIB_UDP6TABLE_OWNER_PID *udp_table = (MIB_UDP6TABLE_OWNER_PID *)owner_table_fetch(TRUE, AF_INET6);
    if (udp_table)
    {
        for (DWORD i = 0; i < udp_table->dwNumEntries; i++)
        {
            MIB_UDP6ROW_OWNER_PID *row = &udp_table->table[i];
            if (ntohs((UINT16)row->dwLocalPort) == src_port &&
                (memcmp(row->ucLocalAddr, src_ip6, 16) == 0 ||
                 memcmp(row->ucLocalAddr, "\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0", 16) == 0))
            {
                pid = row->dwOwningPid;
                break;
            }
        }
    }
    return pid;   // buffer is reused, not freed
}

// Basename of a running process from a toolhelp snapshot. Used when the process cannot be
// opened (access denied, protected process) so the rule engine can still match it by name
// instead of letting the connection fall through as DIRECT.
static BOOL process_basename_from_snapshot(DWORD pid, char *name, DWORD name_size)
{
    HANDLE snap = CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0);
    if (snap == INVALID_HANDLE_VALUE) return FALSE;
    PROCESSENTRY32W pe; pe.dwSize = sizeof(pe);
    BOOL found = FALSE;
    if (Process32FirstW(snap, &pe))
    {
        do {
            if (pe.th32ProcessID == pid)
            {
                found = WideCharToMultiByte(CP_UTF8, 0, pe.szExeFile, -1, name, (int)name_size, NULL, NULL) > 0;
                break;
            }
        } while (Process32NextW(snap, &pe));
    }
    CloseHandle(snap);
    return found;
}

BOOL get_process_name_from_pid(DWORD pid, char *name, DWORD name_size)
{
    HANDLE hProcess;
    WCHAR full_path_w[MAX_PATH];
    DWORD path_len = MAX_PATH;

    if (pid == 0)
    {
        return FALSE;
    }

    // ERROR in getting process name for PID 4 reserved by system
    // SMB is managed by system process
    if (pid == 4)
    {
        strncpy_s(name, name_size, "System", _TRUNCATE);
        return TRUE;
    }

    hProcess = OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, FALSE, pid);
    if (hProcess == NULL)
    {
        return process_basename_from_snapshot(pid, name, name_size);
    }

    if (QueryFullProcessImageNameW(hProcess, 0, full_path_w, &path_len))
    {
        // Convert wide string to UTF-8 so Chinese/non-ASCII paths are preserved
        int converted = WideCharToMultiByte(CP_UTF8, 0, full_path_w, -1, name, (int)name_size, NULL, NULL);
        CloseHandle(hProcess);
        return converted > 0;
    }

    CloseHandle(hProcess);
    return process_basename_from_snapshot(pid, name, name_size);
}

//  cache pid
// This can be imprroved
// Need to work on this before releease for potential collusion
// need to remove unwanted entires from table
UINT32 pid_cache_hash(UINT32 src_ip, UINT16 src_port, BOOL is_udp)
{
    UINT32 hash = src_ip ^ ((UINT32)src_port << 16) ^ (is_udp ? 0x80000000 : 0);
    return hash % PID_CACHE_SIZE;
}

DWORD get_cached_pid(UINT32 src_ip, UINT16 src_port, BOOL is_udp)
{
    UINT32 hash = pid_cache_hash(src_ip, src_port, is_udp);
    ULONGLONG current_time = GetTickCount64();
    DWORD pid = 0;

    AcquireSRWLockShared(&lock);

    PID_CACHE_ENTRY *entry = pid_cache[hash];
    while (entry != NULL)
    {
        if (entry->src_ip == src_ip &&
            entry->src_port == src_port &&
            entry->is_udp == is_udp)
        {
            pid = (current_time - entry->timestamp < PID_CACHE_TTL_MS) ? entry->pid : 0;
            break;
        }
        entry = entry->next;
    }

    ReleaseSRWLockShared(&lock);
    return pid;
}

void cache_pid(UINT32 src_ip, UINT16 src_port, DWORD pid, BOOL is_udp)
{
    UINT32 hash = pid_cache_hash(src_ip, src_port, is_udp);
    ULONGLONG current_time = GetTickCount64();

    AcquireSRWLockExclusive(&lock);

    PID_CACHE_ENTRY *entry = pid_cache[hash];
    while (entry != NULL)
    {
        if (entry->src_ip == src_ip &&
            entry->src_port == src_port &&
            entry->is_udp == is_udp)
        {
            entry->pid = pid;
            entry->timestamp = current_time;
            ReleaseSRWLockExclusive(&lock);
            return;
        }
        entry = entry->next;
    }

    PID_CACHE_ENTRY *new_entry = (PID_CACHE_ENTRY *)malloc(sizeof(PID_CACHE_ENTRY));
    if (new_entry != NULL)
    {
        new_entry->src_ip = src_ip;
        new_entry->src_port = src_port;
        new_entry->pid = pid;
        new_entry->timestamp = current_time;
        new_entry->is_udp = is_udp;
        new_entry->next = pid_cache[hash];
        pid_cache[hash] = new_entry;
    }

    ReleaseSRWLockExclusive(&lock);
}

void clear_pid_cache(void)
{
    AcquireSRWLockExclusive(&lock);

    for (int i = 0; i < PID_CACHE_SIZE; i++)
    {
        while (pid_cache[i] != NULL)
        {
            PID_CACHE_ENTRY *to_free = pid_cache[i];
            pid_cache[i] = pid_cache[i]->next;
            free(to_free);
        }
    }

    ReleaseSRWLockExclusive(&lock);
}

// Evict the cached PID for a specific (src_ip, src_port). Called when a new TCP
// connection begins (fresh SYN) on a port: Windows reuses ephemeral ports, so any
// PID cached for that port may belong to the previous, now-closed process. Without
// this, a reused port could be matched against the wrong application's rule for up to
// PID_CACHE_TTL_MS. Forcing a re-lookup here keeps the decision correct.
void remove_cached_pid(UINT32 src_ip, UINT16 src_port, BOOL is_udp)
{
    UINT32 hash = pid_cache_hash(src_ip, src_port, is_udp);

    AcquireSRWLockExclusive(&lock);
    PID_CACHE_ENTRY **pp = &pid_cache[hash];
    while (*pp != NULL)
    {
        if ((*pp)->src_ip == src_ip && (*pp)->src_port == src_port && (*pp)->is_udp == is_udp)
        {
            PID_CACHE_ENTRY *to_free = *pp;
            *pp = (*pp)->next;
            free(to_free);
            break;
        }
        pp = &(*pp)->next;
    }
    ReleaseSRWLockExclusive(&lock);
}

// Prune expired PID-cache entries so the table doesn't grow without bound over a long
// session (entries were previously only ignored on lookup, never freed).
void cleanup_stale_pid_cache(void)
{
    ULONGLONG now = GetTickCount64();

    AcquireSRWLockExclusive(&lock);
    for (int i = 0; i < PID_CACHE_SIZE; i++)
    {
        PID_CACHE_ENTRY **pp = &pid_cache[i];
        while (*pp != NULL)
        {
            if (now - (*pp)->timestamp >= PID_CACHE_TTL_MS)
            {
                PID_CACHE_ENTRY *to_free = *pp;
                *pp = (*pp)->next;
                free(to_free);
            }
            else
            {
                pp = &(*pp)->next;
            }
        }
    }
    ReleaseSRWLockExclusive(&lock);
}

