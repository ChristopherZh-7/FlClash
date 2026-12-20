using System;
using System.IO;
using System.Drawing;
using System.Reflection;
using System.Collections.Generic;
using System.Windows.Forms;

internal static class Test {
    static Assembly Package;
    static Type Bundle;
    static object Call(string name,params object[] p){
        try { return Bundle.GetMethod(name,BindingFlags.Static|BindingFlags.NonPublic).Invoke(null,p); }
        catch(TargetInvocationException t){throw t.InnerException;}
    }
    static void Assert(bool condition,string name){
        if(!condition)throw new Exception("FAIL "+name);
        Console.WriteLine("PASS "+name);
    }
    static void Simulate(bool vc,bool driver,bool reboot,bool cancel,string expected){
        string sequence="";
        Func<bool> runtime=delegate{return vc;};
        Func<bool> present=delegate{return driver;};
        Func<bool> active=delegate{return driver && !reboot;};
        Func<bool,bool> launch=delegate(bool v){
            sequence+=v?"V":"D";
            if(cancel)throw new OperationCanceledException();
            if(v)vc=true;else driver=true;
            return reboot;
        };
        bool result=false,interrupted=false;
        try { result=(bool)Call("Plan",runtime,present,active,launch,new Action<int,string>(delegate(int p,string s){})); }catch(OperationCanceledException){interrupted=true;}
        Assert(sequence==expected && interrupted==cancel && reboot==result,
           "planned vendor calls ["+sequence+"] restart="+reboot+" cancelled="+cancel);
    }
    [STAThread] static void Main(string[] args){
        Package=Assembly.LoadFrom(Path.GetFullPath(args[0]));Bundle=Package.GetType("Bundle",true);
        Call("CheckOS");
        bool vc=(bool)Call("RuntimeReady"),driver=(bool)Call("DriverPresent"),active=(bool)Call("DriverActive");
        Console.WriteLine("Read-only host check: runtime="+vc+" driver="+driver+" active="+active);
        Assert(vc && driver && active,"both vendor installs can be skipped on this PC");
        Simulate(false,false,false,false,"VD");
        Simulate(false,true,false,false,"V");
        Simulate(true,false,false,false,"D");
        Simulate(true,true,false,false,"");
        Simulate(false,false,true,false,"VD");
        Simulate(false,false,false,true,"V");
        Simulate(true,false,false,true,"D");
        var sandbox=Path.Combine(Path.GetDirectoryName(Path.GetFullPath(args[0])),"qa-"+Guid.NewGuid().ToString("N").Substring(0,8));
        var stage=Path.Combine(sandbox,".FlClash-Setup-testing");
        var root=Path.Combine(sandbox,"user-install");
        Directory.CreateDirectory(stage);
        Console.WriteLine("QA folder: "+sandbox);
        var files=(Dictionary<string,string>)Call("Manifest");
        Action<int> step=delegate(int x){};
        Call("Unpack",stage,step);
        Assert(files.Count==65 && File.Exists(Path.Combine(stage,@"Setup\VC_redist.arm64.exe")) &&
               File.Exists(Path.Combine(stage,@"Setup\Windows.Packet.Filter.3.6.2.1.ARM64.msi")),"65 verified files including both prerequisites");
        bool registered=false;
        Call("Deploy",stage,root,new Action(delegate{registered=true;}));
        Call("ClearStage",stage,true);
        Assert(registered && File.Exists(Path.Combine(root,@"AppRouter\ProxiFyre.exe")) && File.Exists(Path.Combine(root,"Uninstall.exe")) &&
            File.Exists(Path.Combine(root,"FlClash.exe")) && !Directory.Exists(Path.Combine(root,"Setup")) && !Directory.Exists(stage),"clean application deployment");
        var config=Path.Combine(root,@"AppRouter\app-config.json");Assert(!File.Exists(config),"no bundled user config");
        File.WriteAllText(config,"dummy");
        string testFile=Path.Combine(root,"manifest.json");File.WriteAllText(testFile,"before update");
        Directory.CreateDirectory(stage);Call("Unpack",stage,step);
        bool failed=false;
        try{Call("Deploy",stage,root,new Action(delegate{throw new IOException("fake registration failure");}));}catch(IOException){failed=true;}
        Assert(failed && File.ReadAllText(testFile)=="before update" && File.ReadAllText(config)=="dummy","rollback restores previous files");
        Call("ClearStage",stage,false);
        Directory.CreateDirectory(stage);Call("Unpack",stage,step);
        Call("Deploy",stage,root,new Action(delegate{}));Call("ClearStage",stage,true);
        Assert(File.ReadAllText(testFile)!="before update" && File.ReadAllText(config)=="dummy" && !Directory.Exists(stage),"upgrade preserves local configuration");
        Application.EnableVisualStyles();
        using(var window=(Form)Activator.CreateInstance(Package.GetType("Wizard",true)))
        using(var image=new Bitmap(window.Width,window.Height)){
            window.PerformLayout();
            using(var canvas=Graphics.FromImage(image)){
                canvas.Clear(Color.White);
                foreach(Control child in window.Controls) {
                    if(child is ProgressBar)continue;
                    using(var widget=new Bitmap(child.Width,child.Height)){
                        child.DrawToBitmap(widget,new Rectangle(0,0,child.Width,child.Height));
                        canvas.DrawImageUnscaled(widget,child.Left,child.Top);
                    }
                }
            }
            image.Save(Path.Combine(sandbox,"wizard.png"),System.Drawing.Imaging.ImageFormat.Png);
        }
    }
}
