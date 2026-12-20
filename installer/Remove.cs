using System;
using System.Diagnostics;
using System.IO;
using System.Text;
using System.Windows.Forms;
using System.Collections.Generic;
using Microsoft.Win32;
using System.Threading;

internal static class Remove {
    [STAThread] static int Main(string[] args) {
        Application.EnableVisualStyles();
        try {
            if(App.Same(Application.ExecutablePath,App.Uninstaller)) {
                App.CheckClosed(App.Root);
                string msg=App.T("卸载 FlClash Apps ARM64？\n将保留订阅、用户设置及两个共享组件。","Uninstall FlClash Apps ARM64?\nYour profiles, settings and both shared components will be kept.");
                if(MessageBox.Show(msg, App.Name, MessageBoxButtons.YesNo, MessageBoxIcon.Question, MessageBoxDefaultButton.Button2)!=DialogResult.Yes)return 0;
                string tmp=Path.Combine(Path.GetTempPath(),"FlClash-Remove-"+Guid.NewGuid().ToString("N")+".exe");
                File.Copy(App.Uninstaller,tmp,false);
                Process.Start(new ProcessStartInfo(tmp,"/remove") {UseShellExecute=false,WorkingDirectory=Path.GetTempPath()});
                return 0;
            }
            if(args.Length!=1 || args[0]!="/remove" || !Path.GetFileName(Application.ExecutablePath).StartsWith("FlClash-Remove-") ||
               !App.Same(Path.GetDirectoryName(Application.ExecutablePath),Path.GetTempPath().TrimEnd('\\'))) return 1;
            using(var key=Registry.CurrentUser.OpenSubKey(App.UninstallKey)){
                if(key==null || !App.Same(key.GetValue("InstallLocation") as string,App.Root) ||
                    !App.Same(key.GetValue("DisplayVersion") as string,App.Release))return 1;
            }
            Thread.Sleep(600);
            App.CheckClosed(App.Root);
            var dirs=new SortedSet<string>(StringComparer.OrdinalIgnoreCase);
            var paths=new List<string>();
            using(var list=new StreamReader(App.Resource("Files"),Encoding.UTF8)) {
                string line;
                while ((line=list.ReadLine())!=null)paths.Add(App.Target(App.Root,line));
            }
            foreach(string rel in new[]{@"AppRouter\app-config.json",@"AppRouter\app-config.json.new","Uninstall.exe"}) paths.Add(App.Target(App.Root,rel));
            foreach(string p in paths){
                if(File.Exists(p)) File.Delete(p);
                for(string d=Path.GetDirectoryName(p); d.Length>=App.Root.Length; d=Path.GetDirectoryName(d))dirs.Add(d);
            }
            foreach(string dir in dirs.Reverse())App.RemoveEmpty(dir);
            App.Link(App.Shortcut,true);
            App.Link(App.Desktop,true);
            Registry.CurrentUser.DeleteSubKey(App.UninstallKey,false);
            MessageBox.Show(App.T("已卸载。共享驱动和运行库已保留。","Uninstalled. The shared driver and runtime were kept."),App.Name);
            return 0;
        }catch(Exception e){App.Fail(e);return 1;}
    }
}
