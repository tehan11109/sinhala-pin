// SinhalaPin.exe: runs SinhalaPin.ps1 inside this program, so no PowerShell window appears.
using System;
using System.Drawing;
using System.IO;
using System.Management.Automation;
using System.Management.Automation.Runspaces;
using System.Reflection;
using System.Threading;
using System.Windows.Forms;

[assembly: AssemblyTitle("Sinhala Pin")]
[assembly: AssemblyDescription("Sinhala captions for CapCut")]
[assembly: AssemblyProduct("Sinhala Pin")]
[assembly: AssemblyCompany("Tehan")]
[assembly: AssemblyCopyright("Copyright © 2026 Tehan")]
[assembly: AssemblyVersion("1.0.0.0")]
[assembly: AssemblyFileVersion("1.0.0.0")]

static class Launcher
{
    [STAThread]
    static int Main(string[] args)
    {
        string script = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "SinhalaPin.ps1");
        try
        {
            if (!File.Exists(script)) throw new FileNotFoundException("SinhalaPin.ps1 is missing. Please install Sinhala Pin again.");
            UseAppIcon();
            InitialSessionState state = InitialSessionState.CreateDefault();
            state.ExecutionPolicy = Microsoft.PowerShell.ExecutionPolicy.Bypass;   // this process only
            using (Runspace space = RunspaceFactory.CreateRunspace(state))
            {
                space.ApartmentState = ApartmentState.STA;
                space.ThreadOptions = PSThreadOptions.UseCurrentThread;
                space.Open();
                using (PowerShell ps = PowerShell.Create())
                {
                    ps.Runspace = space;
                    ps.AddCommand(script);
                    foreach (string a in args) ps.AddArgument(a);
                    ps.Invoke();
                }
            }
            return 0;
        }
        catch (Exception e)
        {
            MessageBox.Show(e.Message, "Sinhala Pin could not start", MessageBoxButtons.OK, MessageBoxIcon.Error);
            return 1;
        }
    }

    // Windows Forms shows its own icon on windows that set none; make ours the default instead.
    static void UseAppIcon()
    {
        try
        {
            using (Stream s = Assembly.GetExecutingAssembly().GetManifestResourceStream("icon"))
                typeof(Form).GetField("defaultIcon", BindingFlags.NonPublic | BindingFlags.Static).SetValue(null, new Icon(s, SystemInformation.IconSize));
        }
        catch { }
    }
}
