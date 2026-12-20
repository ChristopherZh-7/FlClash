using System;
using System.IO;
using System.Drawing;
using System.Diagnostics;
using System.Windows.Forms;
using System.Threading;
using System.Threading.Tasks;

internal sealed class Wizard:Form {
    readonly Color ink=Color.FromArgb(24,36,57),sub=Color.FromArgb(68,85,106),accent=Color.FromArgb(21,91,185);
    readonly Button main=new Button(),cancel=new Button();
    readonly CheckBox desktop=new CheckBox();
    readonly ProgressBar bar=new ProgressBar();
    readonly Label status,vc,driver;
    bool busy,finished;
    static string T(string zh,string en){return App.T(zh,en);}
    Label Line(string text,int x,int y,int width,int height,float size,Color color,bool bold){
        var label=new Label{Text=text,Location=new Point(x,y),Size=new Size(width,height),ForeColor=color,BackColor=Color.Transparent,
            TextAlign=ContentAlignment.MiddleLeft,AutoEllipsis=true,UseMnemonic=false,Font=new Font(Font.FontFamily,size,bold?FontStyle.Bold:FontStyle.Regular)};
        Controls.Add(label);return label;
    }
    void ButtonStyle(Button b,string caption,int x,bool primary){
        b.Text=caption;b.Location=new Point(x,375);b.Size=new Size(126,38);b.FlatStyle=FlatStyle.Flat;b.FlatAppearance.BorderSize=primary?0:1;
        b.BackColor=primary?accent:Color.White;b.ForeColor=primary?Color.White:sub;b.FlatAppearance.BorderColor=Color.FromArgb(195,205,220);
        Controls.Add(b);
    }
    public Wizard(){
        SuspendLayout();
        AutoScaleDimensions=new SizeF(96,96);AutoScaleMode=AutoScaleMode.Dpi;
        Font=new Font(App.Zh?"Microsoft YaHei UI":"Segoe UI",10);
        Text=T("安装 FlClash Apps","FlClash Apps Setup");
        Icon=Icon.ExtractAssociatedIcon(Application.ExecutablePath);
        StartPosition=FormStartPosition.CenterScreen;FormBorderStyle=FormBorderStyle.FixedDialog;MaximizeBox=false;
        ClientSize=new Size(584,438);BackColor=Color.White;
        var icon=new PictureBox{Location=new Point(29,28),Size=new Size(50,50),Image=Icon.ToBitmap(),SizeMode=PictureBoxSizeMode.Zoom};Controls.Add(icon);
        Line("FlClash Apps",95,16,455,45,18,ink,true);
        Line("Windows 11 ARM64   /   0.3.3.4",97,58,420,23,9,sub,false);
        Line(T("安装到当前用户的开始菜单","Install for the current Windows user"),30,101,526,30,11,ink,true);
        Line(@"%LOCALAPPDATA%\Programs\FlClash-Apps-ARM64",30,130,532,25,9,sub,false);
        Line("Microsoft Visual C++ ARM64",30,167,322,28,10,ink,false);
        Line("Windows Packet Filter ARM64",30,199,322,28,10,ink,false);
        vc=Line("",352,167,201,28,10,accent,false);driver=Line("",352,199,201,28,10,accent,false);
        vc.TextAlign=driver.TextAlign=ContentAlignment.MiddleRight;
        desktop.Text=T("创建桌面快捷方式","Create a desktop shortcut");desktop.Checked=true;desktop.ForeColor=ink;
        desktop.Location=new Point(32,238);desktop.Size=new Size(515,26);Controls.Add(desktop);
        status=Line("",30,269,526,67,9.5f,sub,false);
        bar.Location=new Point(32,346);bar.Size=new Size(520,5);bar.Visible=false;Controls.Add(bar);
        ButtonStyle(cancel,T("取消","Cancel"),288,false);
        ButtonStyle(main,T("安装","Install"),426,true);
        main.Click+=Install;cancel.Click+=delegate{Close();};
        AcceptButton=main;CancelButton=cancel;FormClosing+=delegate(object o,FormClosingEventArgs e){if(busy && e.CloseReason==CloseReason.UserClosing)e.Cancel=true;};
        SetComponents();
        ResumeLayout(false);
    }
    void SetComponents(){
        bool runtime=Bundle.RuntimeReady(),filter=Bundle.DriverPresent();
        string installed=T("已安装 · 跳过","Installed · skip"),add=T("将安装","Will install");
        vc.Text=runtime?installed:add;driver.Text=filter?installed:add;
        status.Text=!runtime || !filter
            ? T("安装缺少的组件时，Windows 会请求管理员确认。网络驱动可能导致短暂断网。卸载应用时将保留这两个共享组件。",
                "Windows will ask for administrator approval for missing components. The driver may briefly interrupt networking. Both shared components remain after uninstall.")
            : T("两个组件均已安装，无需重新安装。当前运行的其他版本不会被关闭。","Both components are installed. Setup leaves other running versions open.");
    }
    void Progress(int p,string message){
        if(InvokeRequired){BeginInvoke(new Action<int,string>(Progress),p,message);return;}
        bar.Value=p; status.Text=message;
    }
    async void Install(object sender,EventArgs eventArgs){
        if(busy)return;
        if(finished){Close();return;}
        busy=true;main.Enabled=cancel.Enabled=desktop.Enabled=false;bar.Visible=true;
        string stage=Path.Combine(Path.GetDirectoryName(App.Root),".FlClash-Setup-"+Guid.NewGuid().ToString("N"));
        bool committed=false;
        try{
            Bundle.CheckOS(); App.CheckClosed(App.Root);
            var targetDrive=new DriveInfo(Path.GetPathRoot(stage));
            if(targetDrive.AvailableFreeSpace<380L*1024*1024)throw new IOException(T("磁盘可用空间不足。","Insufficient disk space."));
            string unpack=T("正在校验并解压安装文件…","Verifying and extracting files…");
            Progress(2,unpack);
            bool restart=await Task.Run(delegate{
                Directory.CreateDirectory(stage);
                Bundle.Unpack(stage,delegate(int n){Progress(n,unpack);});
                return Bundle.Dependencies(stage,Progress);
            });
            Progress(90,T("正在安装 FlClash Apps…","Installing FlClash Apps…"));
            App.CheckClosed(App.Root);
            Bundle.Deploy(stage,App.Root,delegate{Bundle.Register(desktop.Checked);});
            committed=true;
            finished=true;
            vc.Text=driver.Text=T("已安装","Installed");
            bool running=Process.GetProcessesByName("FlClash").Length!=0;
            Progress(100,restart?T("安装完成。请重启 Windows 后，从开始菜单打开 FlClash Apps ARM64。","Installed. Restart Windows before opening FlClash Apps ARM64 from Start."):
                running?T("安装完成。先从托盘退出旧版，再从开始菜单打开 FlClash Apps ARM64。","Installed. Exit the old copy from the tray, then open FlClash Apps ARM64 from Start."):
                T("安装完成。请从开始菜单打开 FlClash Apps ARM64。在「应用」中选择程序和节点，开启进程分流。","Installed. Open FlClash Apps ARM64 from Start. In Apps, choose your programs and a proxy node, then enable process capture."));
            cancel.Visible=false;main.Text=T("完成","Finish");
        }catch(Exception ex){
            App.Fail(ex);
            status.Text=T("安装未完成。可在解决问题后重试。","Installation did not finish. Resolve the issue and retry.");
            main.Text=T("重试","Retry");cancel.Enabled=desktop.Enabled=true;
        }finally{
            try{Bundle.ClearStage(stage,committed);}catch(IOException){}catch(UnauthorizedAccessException){}
            busy=false;main.Enabled=true;
        }
    }
    [STAThread] static int Main(string[] args){
        if(args.Length==1 && args[0]=="/verify"){
            try{Bundle.CheckOS();Bundle.Unpack(null,delegate(int n){});return 0;}catch{return 1;}
        }
        try{
            Application.EnableVisualStyles();Application.SetCompatibleTextRenderingDefault(false);
            Bundle.CheckOS();
            bool first;
            using(var gate=new Mutex(true,@"Local\FlClashAppsARM64Install",out first)){
                if(!first)return 2;
                Application.Run(new Wizard());
            }
            return 0;
        }catch(Exception ex){App.Fail(ex);return 1;}
    }
}
