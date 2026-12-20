// Read-only routing checks. No router, driver or proxy is started.
// Supply the PID of WhatsApp's WebView2 network process followed by the
// PID(s) of one or more other WebView2 processes belonging to other apps.
#include "unmanaged.h"
using namespace proxy;
static bool check(bool ok,const char *name) {
    std::cout<<(ok?"PASS ":"FAIL ")<<name<<std::endl;
    return ok;
}
template<class T> static bool live_rows(DWORD pid,const owner_match_rules& rules) {
    iphelper::process_lookup<T> lookup;
    int verified=0;
    for(const auto& session:lookup.get_all_tcp_sessions()) {
        auto owner=lookup.template lookup_process_for_tcp<false>(session);
        if(!owner || owner->id!=pid)continue;
        auto result=flclash::select_for_owner(rules,*owner,[](size_t n){
            return proxy_route_target{true,true,static_cast<uint16_t>(37800+n)};
        });
        if(result.port!=37801)return false;
        ++verified;
    }
    std::cout<<"Live WhatsApp TCP rows (read only): "<<verified<<std::endl;
    return true;
}
int main(int argc,char** argv) {
    if (argc<3) return 2;
    WSADATA ws{};
    if (WSAStartup(MAKEWORD(2,2),&ws))return 5;
    bool ok=true;
    std::multimap<size_t,std::wstring> apps{{0,L"CHATGPT.EXE"},{1,L"WHATSAPP.ROOT.EXE"}};
    std::vector<std::wstring> excludes{L"FLCLASH.EXE",L"PROXIFYRE.EXE"};
    owner_match_rules rules{apps,excludes,true,::GetCurrentProcessId()};
    auto target=[](size_t n){return proxy_route_target{true,true,static_cast<uint16_t>(37800+n)};};
    for (int i=1;i<argc;++i) {
        DWORD pid=std::stoul(argv[i]);
        auto m=flclash::live_image(pid);
        if(!m||!flclash::is_webview(m->name))return 3;
        iphelper::network_process proc(pid,m->name,m->path);
        auto host=flclash::webview_host(proc);
        auto old=select_proxy_port(rules,proc,target);
        auto routed=flclash::select_for_owner(rules,proc,target);
        if(i>1){
            ok&=check(routed.action==proxy_port_action::none,"different WebView2 owner remains direct");
            continue;
        }
        ok&=check(old.action==proxy_port_action::none,"original rule misses WhatsApp helper");
        ok&=check(host && host->name==L"WHATSAPP.ROOT.EXE","verified WhatsApp owner");
        if(!host)return 4;
        ok&=check(routed.action==proxy_port_action::proxy && routed.port==37801,"inherits WhatsApp port");
        ok&=check(live_rows<net::ip_address_v4>(pid,rules),"TCPv4 table");
        ok&=check(live_rows<net::ip_address_v6>(pid,rules),"TCPv6 table");
        apps.clear();
        ok&=check(flclash::select_for_owner(rules,proc,target).action==proxy_port_action::none,"master off");
        apps.emplace(1,host->path);
        ok&=check(flclash::select_for_owner(rules,proc,target).port==37801,"absolute-path rule");
        excludes.push_back(host->name);
        ok&=check(flclash::select_for_owner(rules,proc,target).action==proxy_port_action::none,"excluded host");
        excludes.pop_back();
        excludes.push_back(m->name);
        ok&=check(flclash::select_for_owner(rules,proc,target).action==proxy_port_action::none,"excluded helper");
        excludes.pop_back();
        apps.emplace(2,m->name);
        ok&=check(flclash::select_for_owner(rules,proc,target).port==37802,"explicit helper overrides inheritance");
        apps.clear(); apps.emplace(1,L"WHATSAPP.ROOT.EXE");
        proc.resolved=false;
        ok&=check(flclash::select_for_owner(rules,proc,target).action==proxy_port_action::none,"unresolved owner");
        proc.resolved=true;
        proc.created=m->started-1;
        ok&=check(flclash::select_for_owner(rules,proc,target).action==proxy_port_action::none,"PID reuse");
    }
    iphelper::network_process other(8000,L"other.exe",L"C:\\Demo\\other.exe");
    ok&=check(flclash::select_for_owner(rules,other,target).action==proxy_port_action::none,"unrelated process");
    WSACleanup();
    return ok?0:1;
}
