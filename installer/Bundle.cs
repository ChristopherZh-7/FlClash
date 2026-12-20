using System;
using System.IO;
using System.IO.Compression;
using System.Text;
using System.Diagnostics;
using System.Security.Cryptography;
using System.Collections.Generic;
using System.Runtime.InteropServices;
using Microsoft.Win32;
using System.ServiceProcess;

internal static class Bundle {
    const string Vc="VC_redist.arm64.exe";
    const string Driver="Windows.Packet.Filter.3.6.2.1.ARM64.msi";
    internal const string VcHash="5139E1440C3A20B92153A4DB561C069A0175AAF76C276C3E5B6F56099EDCF4B0";
    internal const string DriverHash="B13C6832C9E5C0C14948BBF5C17CCBE65DFF55C0F6069DF01494D97EBD1F3D69";
    static readonly Version MinVc=new Version(14,44,35211,0);
    static readonly Version MinDriver=new Version(3,6,1,0);
    static readonly string SystemDir=Environment.SystemDirectory;
    [DllImport("kernel32.dll",SetLastError=true)]
    static extern bool IsWow64Process2(IntPtr handle,out ushort process,out ushort native);
    internal static void CheckOS() {
        ushort process,native;
        if(!IsWow64Process2(new IntPtr(-1),out process,out native)||native!=0xaa64 ||
           Convert.ToInt32(Registry.GetValue(@"HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion","CurrentBuildNumber","0"))<22000)
            throw new PlatformNotSupportedException(App.T("需要 Windows 11 ARM64。","Requires Windows 11 on ARM64."));
        if(!Environment.Is64BitProcess || Convert.ToInt32(Registry.GetValue(@"HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full","Release",0))<533320)
            throw new PlatformNotSupportedException(App.T("请通过 Windows 更新安装 .NET Framework 4.8.1。","Please install .NET Framework 4.8.1 through Windows Update."));
    }
    static Version VersionOf(string file){
        if(!File.Exists(file))return new Version(0,0,0,0);
        var v=FileVersionInfo.GetVersionInfo(file);
        return new Version(v.FileMajorPart,v.FileMinorPart,v.FileBuildPart,v.FilePrivatePart);
    }
    internal static bool RuntimeRegistered(){
        using(var key=Registry.LocalMachine.OpenSubKey(@"SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\arm64")){
            if(key==null || Convert.ToInt32(key.GetValue("Installed",0))!=1)return false;
            return new Version(Convert.ToInt32(key.GetValue("Major",0)),Convert.ToInt32(key.GetValue("Minor",0)),Convert.ToInt32(key.GetValue("Bld",0)),0)>=MinVc;
        }
    }
    internal static bool RuntimeReady(){
        foreach(string name in new[]{"msvcp140.dll","msvcp140_atomic_wait.dll","vcruntime140.dll"})
            if(VersionOf(Path.Combine(SystemDir,name))<MinVc)return false;
        return File.Exists(Path.Combine(SystemDir,"ucrtbase.dll")) && RuntimeRegistered();
    }
    internal static bool DriverPresent(){
        var version=VersionOf(Path.Combine(SystemDir,@"drivers\ndisrd.sys"));
        if(version.Major>3)throw new InvalidOperationException(App.T("已安装更新主版本的网络驱动，安装程序不会降级。","A newer major network driver version is installed. Setup will not downgrade it."));
        return version>=MinDriver && Registry.GetValue(@"HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\ndisrd","ImagePath",null)!=null;
    }
    internal static bool DriverActive(){
        try{using(var sc=new ServiceController("ndisrd"))return sc.Status==ServiceControllerStatus.Running;}
        catch(InvalidOperationException){return false;}catch(System.ComponentModel.Win32Exception){return false;}
    }
    static string Hash(Stream stream){
        using(var sha=SHA256.Create())return BitConverter.ToString(sha.ComputeHash(stream)).Replace("-","");
    }
    static string HashFile(string path){using(var s=File.OpenRead(path))return Hash(s);}
    internal static Dictionary<string,string> Manifest(){
        var files=new Dictionary<string,string>(StringComparer.OrdinalIgnoreCase);
        using(var reader=new StreamReader(App.Resource("Hashes"),Encoding.UTF8)){
            string line;
            while((line=reader.ReadLine())!=null)files.Add(line.Substring(65),line.Substring(0,64));
        }
        if(files[@"Setup\"+Vc]!=VcHash || files[@"Setup\"+Driver]!=DriverHash ||
           files.ContainsKey(@"AppRouter\app-config.json") || !files.ContainsKey(@"AppRouter\ProxiFyre.exe") ||
           !files.ContainsKey("FlClash.exe") || !files.ContainsKey(@"data\app.so") || !files.ContainsKey("Uninstall.exe"))
            throw new InvalidDataException("Invalid application manifest.");
        return files;
    }
    // When stage is null all resources are checked in memory without running setup.
    internal static void Unpack(string stage, Action<int> progress){
        var files=Manifest();
        int total=files.Count;
        using(var data=App.Resource("Bundle"))
        using(var archive=new ZipArchive(data,ZipArchiveMode.Read)){
            foreach(var item in archive.Entries){
                var name=item.FullName.Replace('/','\\');
                string expected;
                if(!files.TryGetValue(name,out expected))throw new InvalidDataException(name);
                string actual;
                using(var stream=item.Open()){
                    if(stage==null) actual=Hash(stream);
                    else {
                        string path=App.Target(stage,name);
                        Directory.CreateDirectory(Path.GetDirectoryName(path));
                        using(var output=new FileStream(path,FileMode.CreateNew,FileAccess.Write,FileShare.None))stream.CopyTo(output);
                        actual=HashFile(path);
                    }
                }
                if(actual!=expected)throw new InvalidDataException("SHA-256: "+name);
                files.Remove(name);
                progress(5+50*(total-files.Count)/total);
            }
        }
        if(files.Count!=0)throw new InvalidDataException("Missing application files.");
    }
    static bool RunPackage(string stage, bool vc){
        string path=App.Target(stage,@"Setup\"+(vc?Vc:Driver));
        // Keep the verified vendor package read-locked while Windows opens it.
        using(var stream=File.OpenRead(path)){
            if(Hash(stream)!=(vc?VcHash:DriverHash))throw new InvalidDataException(Path.GetFileName(path));
            string command=vc?path:Path.Combine(SystemDir,"msiexec.exe");
            string args=vc?((RuntimeRegistered()?"/repair":"/install")+" /passive /norestart")
                          :("/i \""+path+"\" /passive /norestart");
            using(var p=Process.Start(new ProcessStartInfo(command,args){UseShellExecute=true,Verb="runas",WorkingDirectory=SystemDir})){
                if(p==null)throw new IOException("Could not start "+Path.GetFileName(path));
                p.WaitForExit();
                if(p.ExitCode==3010 || p.ExitCode==1641)return true;
                if(p.ExitCode==0 || (vc && (p.ExitCode==1638 || p.ExitCode==unchecked((int)0x80070666)) && RuntimeReady()))return false;
                throw new IOException(Path.GetFileName(path)+"  "+App.T("安装失败，错误码 ","failed with code ")+p.ExitCode);
            }
        }
    }
    internal static bool Dependencies(string stage,Action<int,string> status){
        return Plan(RuntimeReady,DriverPresent,DriverActive,delegate(bool vc){return RunPackage(stage,vc);},status);
    }
    internal static bool Plan(Func<bool> runtime,Func<bool> driver,Func<bool> running,Func<bool,bool> run,Action<int,string> status){
        bool restart=false;
        if(!runtime()){
            status(58,App.T("正在安装 Microsoft Visual C++ 运行库…","Installing the Microsoft Visual C++ runtime…"));
            restart=run(true);
            if(!restart && !runtime())throw new IOException(App.T("无法验证 ARM64 运行库，请重启后重试。","Could not verify the ARM64 runtime. Restart and retry."));
        }
        if(!driver()){
            status(73,App.T("正在安装 Windows Packet Filter 网络驱动…","Installing the Windows Packet Filter driver…"));
            bool driverRestart=run(false);
            if(!driverRestart && !driver())throw new IOException(App.T("网络驱动未正确安装，请重启后重试。","Could not verify the network driver. Restart and retry."));
            restart|=driverRestart;
        }
        return restart || !running();
    }
    internal static void Deploy(string stage, string root, Action register){
        var files=Manifest();
        var newFiles=new List<string>();
        var originals=new List<string>();
        var backup=Path.Combine(stage,"previous");
        if(Directory.Exists(root) && Directory.GetFileSystemEntries(root).Length>0 &&
           !File.Exists(App.Target(root,"Uninstall.exe")))throw new IOException(App.T("安装目录已被其他文件占用。","The destination already contains another installation."));
        try{
            foreach(string rel in files.Keys){
                if(rel.StartsWith(@"Setup\",StringComparison.OrdinalIgnoreCase))continue;
                string src=App.Target(stage,rel),dest=App.Target(root,rel);
                Directory.CreateDirectory(Path.GetDirectoryName(dest));
                if(File.Exists(dest)){
                    string saved=App.Target(backup,rel);
                    Directory.CreateDirectory(Path.GetDirectoryName(saved));
                    File.Move(dest,saved);
                    originals.Add(rel);
                }
                File.Move(src,dest);
                newFiles.Add(rel);
            }
            register();
        }catch{
            foreach(var rel in newFiles)File.Delete(App.Target(root,rel));
            foreach(var rel in originals)File.Move(App.Target(backup,rel),App.Target(root,rel));
            throw;
        }
    }
    internal static void Register(bool desktop){
        App.Link(App.Shortcut,false);
        if(desktop)App.Link(App.Desktop,false);
        using(var k=Registry.CurrentUser.CreateSubKey(App.UninstallKey)){
            k.SetValue("DisplayName",App.Name);
            k.SetValue("DisplayVersion",App.Release);
            k.SetValue("InstallLocation",App.Root);
            k.SetValue("DisplayIcon",App.Exe);
            k.SetValue("UninstallString","\""+App.Uninstaller+"\"");
            k.SetValue("NoModify",1); k.SetValue("NoRepair",1);
        }
    }
    // Only remove files from this build's manifest in this run's randomly named staging directory.
    internal static void ClearStage(string stage,bool committed){
        if(!Path.GetFileName(stage).StartsWith(".FlClash-Setup-")||!Directory.Exists(stage))return;
        var dirs=new SortedSet<string>(StringComparer.OrdinalIgnoreCase);
        foreach(string rel in Manifest().Keys){
            foreach(string part in new[]{rel,Path.Combine("previous",rel)}){
                if(!committed && part!=rel)continue;
                string path=App.Target(stage,part);
                if(File.Exists(path))File.Delete(path);
                for(string d=Path.GetDirectoryName(path); d.Length>=stage.Length; d=Path.GetDirectoryName(d))dirs.Add(d);
            }
        }
        foreach(var d in dirs.Reverse())App.RemoveEmpty(d);
    }
}
