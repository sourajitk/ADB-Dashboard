// Adapted from Uptime's installer by Sourajit Karmakar. See LICENSE and NOTICE.
using System.Diagnostics;
using System.IO;
using System.IO.Compression;
using System.Reflection;
using System.Security.Principal;
using Microsoft.Win32;

namespace AdbDashboardSetup;

public sealed record ExistingInstall(string Directory, bool IsAllUsers);

public sealed class InstallerEngine
{
    private const string AppName = "ADB Dashboard";
    private const string UninstallKey = @"Software\Microsoft\Windows\CurrentVersion\Uninstall\AdbDashboard";
    private const string Uninstaller = "Uninstall.exe";
    private string? _pendingSelfDelete;
    public bool IsUninstall { get; private set; } =
        string.Equals(Path.GetFileName(Environment.ProcessPath), Uninstaller, StringComparison.OrdinalIgnoreCase);
    public bool IsAllUsers { get; set; }
    public bool IsScopeExplicit { get; private set; }
    public bool LaunchApp { get; private set; }
    public string? CustomInstallPath { get; private set; }
    public int StartPage { get; private set; }

    private static string DefaultAllUsersPath => Path.Combine(
        Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles), AppName);

    public string GetTargetInstallPath() => IsAllUsers ? DefaultAllUsersPath :
        CustomInstallPath ?? Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
            "Programs", AppName);

    public static string AppPath(string folder) => Path.Combine(folder, "app", "adb_dashboard.exe");

    public bool ParseCommandLine(string[] args)
    {
        bool silent = false;
        foreach (string arg in args)
        {
            switch (arg.ToLowerInvariant())
            {
                case "/s": case "/silent": silent = true; break;
                case "/uninstall": IsUninstall = true; break;
                case "/allusers": IsAllUsers = IsScopeExplicit = true; break;
                case "/currentuser": IsAllUsers = false; IsScopeExplicit = true; break;
                case "/launch": LaunchApp = true; break;
                case "/nolaunch": LaunchApp = false; break;
                case "/continue": StartPage = 2; break;
                default:
                    if (arg.StartsWith("/dir=", StringComparison.OrdinalIgnoreCase))
                    {
                        CustomInstallPath = arg[5..];
                        IsScopeExplicit = true;
                    }
                    break;
            }
        }

        if (DetectExistingInstallation() is { } existing)
        {
            IsAllUsers = existing.IsAllUsers;
            CustomInstallPath ??= existing.Directory;
        }
        return silent;
    }

    private static bool IsAdministrator()
    {
        using var identity = WindowsIdentity.GetCurrent();
        return new WindowsPrincipal(identity).IsInRole(WindowsBuiltInRole.Administrator);
    }

    public bool NeedsElevation(bool isAllUsers) => isAllUsers && !IsAdministrator();

    public string[] BuildElevationArguments(string path, bool isAllUsers, bool uninstall, bool silent, bool launch)
    {
        var arguments = new List<string> {
            silent ? "/silent" : "/continue", isAllUsers ? "/allusers" : "/currentuser"
        };
        if (!isAllUsers) arguments.Add($"/dir={path}");
        if (uninstall) arguments.Add("/uninstall");
        if (launch) arguments.Add("/launch");
        return arguments.ToArray();
    }

    public static int? RunElevated(string[] args, bool wait)
    {
        try
        {
            var start = new ProcessStartInfo(Environment.ProcessPath!) { Verb = "runas", UseShellExecute = true };
            foreach (var arg in args) start.ArgumentList.Add(arg);
            using var process = Process.Start(start);
            if (process == null) return null;
            if (!wait) return 0;
            process.WaitForExit();
            return process.ExitCode;
        }
        catch (System.ComponentModel.Win32Exception)
        {
            return null;
        }
    }

    public int RunSilent()
    {
        try
        {
            var path = GetTargetInstallPath();
            if (NeedsElevation(IsAllUsers))
                return RunElevated(BuildElevationArguments(path, IsAllUsers, IsUninstall, silent: true, LaunchApp), wait: true) ?? 1;

            if (IsUninstall) PerformUninstall(IsAllUsers);
            else PerformInstall(path, IsAllUsers, LaunchApp);
            return 0;
        }
        catch (Exception error)
        {
            Console.Error.WriteLine(error.Message);
            return 1;
        }
    }

    private static RegistryKey RegistryRoot(bool allUsers) =>
        allUsers ? Registry.LocalMachine : Registry.CurrentUser;

    private static string? RegisteredPath(bool scope)
    {
        using var key = RegistryRoot(scope).OpenSubKey(UninstallKey);
        return key?.GetValue("InstallLocation") as string;
    }

    public ExistingInstall? DetectExistingInstallation()
    {
        if (IsScopeExplicit)
            return RegisteredPath(IsAllUsers) is { } path ? new(path, IsAllUsers) : null;
        if (RegisteredPath(false) is { } user) return new(user, false);
        return RegisteredPath(true) is { } machine ? new(machine, true) : null;
    }

    private static string ShortcutPath(bool allUsers) => Path.Combine(
        Environment.GetFolderPath(allUsers ? Environment.SpecialFolder.CommonPrograms : Environment.SpecialFolder.Programs),
        AppName + ".lnk");

    private static bool SamePath(string? first, string second) =>
        string.Equals(first, second, StringComparison.OrdinalIgnoreCase);

    private static void RejectReparsePoints(string path)
    {
        for (var folder = new DirectoryInfo(path); folder != null; folder = folder.Parent)
        {
            if (folder.Exists && (folder.Attributes & FileAttributes.ReparsePoint) != 0)
                throw new IOException($"Setup cannot use a redirected folder: {folder.FullName}");
        }
    }

    private static void EnsureAppClosed(string path)
    {
        foreach (var process in Process.GetProcessesByName("adb_dashboard"))
        {
            using (process)
            {
                string? executable;
                try { executable = process.MainModule?.FileName; }
                catch (System.ComponentModel.Win32Exception) { continue; }
                catch (InvalidOperationException) { continue; }
                if (SamePath(executable, AppPath(path)))
                    throw new IOException("Close ADB Dashboard and try again.");
            }
        }
    }

    private static void RegisterInstallation(string path, bool allUsers)
    {
        var exe = AppPath(path);
        var scope = allUsers ? "/allusers" : "/currentuser";
        var command = $"\"{Path.Combine(path, Uninstaller)}\" /uninstall {scope}";
        using var key = RegistryRoot(allUsers).CreateSubKey(UninstallKey);
        key.SetValue("DisplayName", AppName);
        key.SetValue("DisplayVersion", FileVersionInfo.GetVersionInfo(exe).ProductVersion ?? "");
        key.SetValue("Publisher", "Sourajit Karmakar");
        key.SetValue("InstallLocation", path);
        key.SetValue("DisplayIcon", exe);
        key.SetValue("UninstallString", command);
        key.SetValue("QuietUninstallString", command + " /silent");
        key.SetValue("URLInfoAbout", "https://github.com/sourajitk/ADB-Dashboard");
        key.SetValue("NoModify", 1);
        key.SetValue("NoRepair", 1);
    }

    private static void WithInstallLock(Action action)
    {
        using var mutex = new Mutex(false, @"Global\AdbDashboardSetup");
        try
        {
            if (!mutex.WaitOne(0))
                throw new IOException("Another ADB Dashboard setup is already running.");
        }
        catch (AbandonedMutexException) { }
        try { action(); }
        finally { mutex.ReleaseMutex(); }
    }

    public void PerformInstall(string path, bool allUsers, bool launchApp, Action<string, int>? progress = null)
    {
        path = NormalizePath(path, allUsers);
        WithInstallLock(() => Install(path, allUsers, progress));
        if (launchApp) LaunchApplication(AppPath(path));
    }

    private static string NormalizePath(string path, bool allUsers)
    {
        if (!Path.IsPathFullyQualified(path))
            throw new IOException("Select an absolute installation folder.");
        path = Path.TrimEndingDirectorySeparator(Path.GetFullPath(path));
        if (allUsers && !SamePath(path, DefaultAllUsersPath))
            throw new IOException("All-users installation uses the ADB Dashboard folder under Program Files.");
        RejectReparsePoints(path);
        return path;
    }

    private static void Install(string path, bool allUsers, Action<string, int>? progress)
    {
        var registered = RegisteredPath(allUsers);
        bool upgrading = SamePath(registered, path);
        if (registered != null && !upgrading)
            throw new IOException($"ADB Dashboard is already installed at {registered}.");
        if (!upgrading && Directory.Exists(path) && Directory.EnumerateFileSystemEntries(path).Any())
            throw new IOException("Select an empty installation folder.");
        EnsureAppClosed(path);

        var app = Path.Combine(path, "app");
        var uninstaller = Path.Combine(path, Uninstaller);
        var backup = Path.Combine(path, "previous-app");
        var shortcut = ShortcutPath(allUsers);
        var stage = Path.Combine(path, "new-app");
        foreach (var folder in new[] { app, backup, stage }) RejectReparsePoints(folder);
        if (Directory.Exists(backup) && !Directory.Exists(app)) Directory.Move(backup, app);
        if (Directory.Exists(backup)) Directory.Delete(backup, recursive: true);
        if (Directory.Exists(stage)) Directory.Delete(stage, recursive: true);
        Directory.CreateDirectory(stage);
        bool swapped = false;
        bool createdUninstaller = false;
        try
        {
            progress?.Invoke("Extracting application files…", 25);
            using var payload = Assembly.GetExecutingAssembly().GetManifestResourceStream("AdbDashboard.Bundle.zip")
                ?? throw new InvalidOperationException("This installer is missing its Windows application bundle.");
            using var zip = new ZipArchive(payload, ZipArchiveMode.Read);
            zip.ExtractToDirectory(stage);

            progress?.Invoke("Installing ADB Dashboard…", 70);
            if (Directory.Exists(app)) Directory.Move(app, backup);
            Directory.Move(stage, app);
            swapped = true;
            if (!File.Exists(uninstaller))
            {
                File.Copy(Environment.ProcessPath!, uninstaller);
                createdUninstaller = true;
            }

            progress?.Invoke("Creating the Start menu shortcut…", 85);
            ShellLinkHelper.CreateShortcut(shortcut, AppPath(path), AppName, app);
            RegisterInstallation(path, allUsers);
            progress?.Invoke("Installation complete.", 100);
        }
        catch
        {
            if (swapped) Directory.Delete(app, recursive: true);
            if (Directory.Exists(backup)) Directory.Move(backup, app);
            if (createdUninstaller) File.Delete(uninstaller);
            if (!upgrading)
            {
                File.Delete(shortcut);
                RegistryRoot(allUsers).DeleteSubKeyTree(UninstallKey, throwOnMissingSubKey: false);
            }
            throw;
        }
        finally
        {
            if (Directory.Exists(stage)) Directory.Delete(stage, recursive: true);
        }

        if (Directory.Exists(backup)) Directory.Delete(backup, recursive: true);
    }

    public void PerformUninstall(bool allUsers, Action<string, int>? progress = null)
    {
        WithInstallLock(() =>
        {
            var installed = RegisteredPath(allUsers) ?? throw new IOException("ADB Dashboard is not installed for this scope.");
            var path = NormalizePath(installed, allUsers);
            EnsureAppClosed(path);
            progress?.Invoke("Removing application files…", 40);
            foreach (var name in new[] { "app", "previous-app", "new-app" })
            {
                var folder = Path.Combine(path, name);
                RejectReparsePoints(folder);
                if (Directory.Exists(folder)) Directory.Delete(folder, recursive: true);
            }

            var uninstaller = Path.Combine(path, Uninstaller);
            if (SamePath(Environment.ProcessPath, uninstaller)) _pendingSelfDelete = uninstaller;
            else File.Delete(uninstaller);
            File.Delete(ShortcutPath(allUsers));
            RegistryRoot(allUsers).DeleteSubKeyTree(UninstallKey, throwOnMissingSubKey: false);
            if (Directory.Exists(path) && !Directory.EnumerateFileSystemEntries(path).Any()) Directory.Delete(path);
            progress?.Invoke("Uninstallation complete.", 100);
        });
    }

    public void RunPendingSelfDelete()
    {
        if (_pendingSelfDelete == null) return;
        // The running executable cannot be deleted until its process exits.
        var start = new ProcessStartInfo(Path.Combine(Environment.SystemDirectory, "WindowsPowerShell", "v1.0", "powershell.exe"))
        {
            UseShellExecute = false,
            CreateNoWindow = true
        };
        start.Environment["ADB_DASHBOARD_UNINSTALLER"] = _pendingSelfDelete;
        start.ArgumentList.Add("-NoProfile");
        start.ArgumentList.Add("-Command");
        start.ArgumentList.Add($"Wait-Process -Id {Environment.ProcessId} -ErrorAction SilentlyContinue; " +
            "Remove-Item -LiteralPath $env:ADB_DASHBOARD_UNINSTALLER -ErrorAction SilentlyContinue; " +
            "$dir = Split-Path -LiteralPath $env:ADB_DASHBOARD_UNINSTALLER; " +
            "if (!(Get-ChildItem -LiteralPath $dir -Force | Select-Object -First 1)) { [IO.Directory]::Delete($dir) }");
        try { Process.Start(start)?.Dispose(); }
        catch (System.ComponentModel.Win32Exception) { /* The uninstaller can be deleted manually. */ }
    }

    public static void LaunchApplication(string exe)
    {
        var start = IsAdministrator()
            ? new ProcessStartInfo(Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.Windows), "explorer.exe"))
            : new ProcessStartInfo(exe) { WorkingDirectory = Path.GetDirectoryName(exe)!, UseShellExecute = true };
        if (!start.UseShellExecute) start.ArgumentList.Add(exe);
        Process.Start(start)?.Dispose();
    }
}
