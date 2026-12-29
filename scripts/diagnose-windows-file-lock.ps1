param([Parameter(Mandatory = $true)][string]$RemainingRoot)

$source = @'
using System;
using System.Runtime.InteropServices;
using System.Runtime.InteropServices.ComTypes;
using System.Text;
public static class RestartManagerProbe {
  [StructLayout(LayoutKind.Sequential)] public struct UniqueProcess { public int ProcessId; public System.Runtime.InteropServices.ComTypes.FILETIME StartTime; }
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] public struct ProcessInfo {
    public UniqueProcess Process;
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 256)] public string AppName;
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 64)] public string ServiceShortName;
    public int ApplicationType;
    public uint AppStatus;
    public uint TerminalSessionId;
    [MarshalAs(UnmanagedType.Bool)] public bool Restartable;
  }
  [DllImport("rstrtmgr.dll", CharSet = CharSet.Unicode)] public static extern int RmStartSession(out uint handle, int flags, StringBuilder key);
  [DllImport("rstrtmgr.dll", CharSet = CharSet.Unicode)] public static extern int RmRegisterResources(uint handle, uint fileCount, string[] files, uint appCount, IntPtr apps, uint serviceCount, IntPtr services);
  [DllImport("rstrtmgr.dll")] public static extern int RmGetList(uint handle, out uint needed, ref uint count, [In, Out] ProcessInfo[] processes, out uint reasons);
  [DllImport("rstrtmgr.dll")] public static extern int RmEndSession(uint handle);
  public static object Probe(string[] paths) {
    uint handle;
    var key = new StringBuilder(33);
    int start = RmStartSession(out handle, 0, key);
    if (start != 0) return new { status = "start_failed", code = start, pids = new int[0] };
    try {
      int register = RmRegisterResources(handle, (uint)paths.Length, paths, 0, IntPtr.Zero, 0, IntPtr.Zero);
      if (register != 0) return new { status = "register_failed", code = register, pids = new int[0] };
      uint needed, count = 0, reasons;
      int first = RmGetList(handle, out needed, ref count, null, out reasons);
      if (first == 0) return new { status = "ok", code = 0, pids = new int[0] };
      if (first != 234) return new { status = "list_failed", code = first, pids = new int[0] };
      var items = new ProcessInfo[needed];
      count = needed;
      int second = RmGetList(handle, out needed, ref count, items, out reasons);
      if (second != 0) return new { status = "list_failed", code = second, pids = new int[0] };
      var pids = new int[count];
      for (int i = 0; i < count; i++) pids[i] = items[i].Process.ProcessId;
      return new { status = "ok", code = 0, pids = pids };
    } finally { RmEndSession(handle); }
  }
}
'@

Add-Type -TypeDefinition $source -ErrorAction Stop
$paths = @(Get-ChildItem -LiteralPath $RemainingRoot -File -Recurse -ErrorAction Stop | ForEach-Object { $_.FullName })
if ($paths.Count -eq 0) { '{"status":"no_files","owners":[]}' }
else {
  $resources = @($paths | ForEach-Object {
    $path = $_
    $probe = [RestartManagerProbe]::Probe(@($path))
    $owners = @($probe.pids | ForEach-Object {
      $processId = $_
      $process = Get-Process -Id $processId -ErrorAction SilentlyContinue
      [pscustomobject]@{ pid = $processId; name = $(if ($process) { $process.ProcessName } else { $null }) }
    })
    [pscustomobject]@{ path = [IO.Path]::GetFileName($path); status = $probe.status; code = $probe.code; owners = $owners }
  })
  [pscustomobject]@{ status = 'ok'; resources = $resources } | ConvertTo-Json -Compress -Depth 6
}
