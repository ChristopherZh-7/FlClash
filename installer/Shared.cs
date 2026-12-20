using System;
using System.IO;
using System.Diagnostics;
using System.Drawing;
using System.Text;
using System.Reflection;
using System.Globalization;
using System.Collections.Generic;
using Microsoft.Win32;
using System.Windows.Forms;
using System.Runtime.InteropServices;

[assembly: AssemblyTitle("FlClash Apps for Windows ARM64")]
[assembly: AssemblyProduct("FlClash Apps ARM64")]
[assembly: AssemblyVersion("0.3.3.4")]
[assembly: AssemblyFileVersion("0.3.3.4")]

internal static class App {
    internal const string Name = "FlClash Apps ARM64";
    internal const string Release = "0.3.3.4";
    internal const string UninstallKey = @"Software\Microsoft\Windows\CurrentVersion\Uninstall\FlClash.Apps.ARM64";
    internal static readonly string Root = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "Programs", "FlClash-Apps-ARM64");
    internal static readonly string Exe = Path.Combine(Root, "FlClash.exe");
    internal static readonly string Uninstaller = Path.Combine(Root, "Uninstall.exe");
    internal static readonly string Shortcut = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.Programs), Name + ".lnk");
    internal static readonly string Desktop = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.DesktopDirectory), Name + ".lnk");
    internal static readonly bool Zh = CultureInfo.CurrentUICulture.TwoLetterISOLanguageName == "zh";
    internal static string T(string zh, string en) { return Zh ? zh : en; }
    internal static bool Same(string a, string b) {return String.Equals(a,b,StringComparison.OrdinalIgnoreCase);}
    internal static Stream Resource(string name) {
        Stream stream=Assembly.GetExecutingAssembly().GetManifestResourceStream(name);
        if(stream==null)throw new InvalidDataException(name);
        return stream;
    }
    internal static void CheckClosed(string root) {
        foreach(string n in new[]{"FlClash", "FlClashCore", "ProxiFyre", "FlClashHelperService"}) {
            foreach(Process p in Process.GetProcessesByName(n)) using(p) {
                string path=null;
                try { path=p.MainModule.FileName; } catch(System.ComponentModel.Win32Exception){} catch(InvalidOperationException){}
                if(path!=null && path.StartsWith(root+@"\",StringComparison.OrdinalIgnoreCase))
                    throw new IOException(T("请从托盘退出此版本的 FlClash，然后重试。","Exit this copy of FlClash from the tray, then retry."));
            }
        }
    }
    internal static string Target(string root, string rel) {
        if(String.IsNullOrWhiteSpace(rel) || Path.IsPathRooted(rel) || rel.Contains(":") || rel.Contains("..")) throw new InvalidDataException(rel);
        string path=Path.GetFullPath(Path.Combine(root,rel));
        if(!path.StartsWith(root+@"\",StringComparison.OrdinalIgnoreCase))throw new InvalidDataException(rel);
        for(string p=path;p!=null && p.Length>=root.Length;p=Path.GetDirectoryName(p)) {
            if((Directory.Exists(p)||File.Exists(p)) && (File.GetAttributes(p)&FileAttributes.ReparsePoint)!=0) throw new IOException("Reparse point: "+p);
        }
        return path;
    }
    internal static void Link(string file, bool remove) {
        if(remove && !File.Exists(file))return;
        dynamic shell=Activator.CreateInstance(Type.GetTypeFromProgID("WScript.Shell"));
        dynamic link=shell.CreateShortcut(file);
        try {
            if(File.Exists(file) && !Same((string)link.TargetPath, Exe))return;
            if(remove){File.Delete(file);return;}
            link.TargetPath=Exe; link.WorkingDirectory=Root; link.Description=Name; link.IconLocation=Exe+",0";link.Save();
        } finally { Marshal.FinalReleaseComObject(link); Marshal.FinalReleaseComObject(shell); }
    }
    internal static void Fail(Exception ex) {
        MessageBox.Show(ex.Message,Name,MessageBoxButtons.OK,MessageBoxIcon.Error);
    }
    internal static void RemoveEmpty(string p) {
        if(Directory.Exists(p) && Directory.GetFileSystemEntries(p).Length==0) Directory.Delete(p);
    }
}
