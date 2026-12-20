using namespace System;
using namespace System::Reflection;
int main(array<String^>^ args){
    try{
        auto a=Assembly::LoadFrom(args[0]);
        auto t=a->GetType("Socksifier.Socksifier",true);
        for each (Type^ x in a->GetExportedTypes())
            for each (MemberInfo^ m in x->GetMembers(BindingFlags::DeclaredOnly|BindingFlags::Public|BindingFlags::Instance|BindingFlags::Static))
                Console::WriteLine(x->FullName+" "+m->ToString());
        return t->GetMethod("AssociateProcessNameToProxy")==nullptr ? 2:0;
    }catch(Exception^ error){
        for(;error!=nullptr;error=error->InnerException)Console::WriteLine(error->GetType()->FullName+" "+error->Message);
        return 1;
    }
}
