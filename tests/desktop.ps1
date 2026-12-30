$ErrorActionPreference='Stop'
New-Item evidence -ItemType Directory -Force | Out-Null
Add-Type -AssemblyName System.Drawing
Add-Type @'
using System;
using System.Runtime.InteropServices;
public class Desktop {
 [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern IntPtr FindWindowEx(IntPtr p,IntPtr prev,string cls,string title);
 [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int SendMessage(IntPtr w,int msg,int len,System.Text.StringBuilder s);
 public static void Diagnose(){
 var box=FindWindow("#32770","Pingu Desktop");
 if(box==IntPtr.Zero)return;
 IntPtr child=IntPtr.Zero;
 while((child=FindWindowEx(box,child,"Static",null))!=IntPtr.Zero){
 var s=new System.Text.StringBuilder(512);SendMessage(child,13,512,s);Console.WriteLine("Dialog: "+s.ToString());}
 }
 [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
 [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern IntPtr FindWindow(string cls,string title);
 [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr w, [Out] int[] r);
 [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr w);
 [DllImport("user32.dll")] public static extern int GetWindowLong(IntPtr w,int index);
 [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr w,uint msg,IntPtr wp,IntPtr lp);
 [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr w,out uint pid);
}
'@
[void][Desktop]::SetProcessDPIAware()
function Check-Pet($name){
 for($i=0;$i -lt 60;$i++){
  $w=[Desktop]::FindWindow('Pingu Desktop','Pingu Desktop')
  if($w -ne 0 -and [Desktop]::IsWindowVisible($w)){break}
  Start-Sleep -Milliseconds 200
 }
 [Desktop]::Diagnose()
 Write-Host "handle $w visible $([Desktop]::IsWindowVisible($w)) style $([Desktop]::GetWindowLong($w,-20))"
 if(!$w){throw "No Pingu window at $name"}
 [uint32]$owner=0
 [void][Desktop]::GetWindowThreadProcessId($w,[ref]$owner)
 $proc=Get-Process -Id $owner
 if($proc.Path -ne $installed){throw "Wrong path $($proc.Path)"}
 Start-Sleep -Seconds 2
 if(![Desktop]::IsWindowVisible($w) -or !([Desktop]::GetWindowLong($w,-20) -band 8)){throw 'Not visible and topmost'}
 $rect=New-Object int[] 4
 if(![Desktop]::GetWindowRect($w,$rect)){throw 'No rectangle'}
 $bmp=New-Object System.Drawing.Bitmap(400,350)
 $g=[Drawing.Graphics]::FromImage($bmp)
 $g.CopyFromScreen($rect[0],$rect[1],0,0,$bmp.Size,[Drawing.CopyPixelOperation]::SourceCopy)
 $g.Dispose()
 $bmp.Save("$pwd\evidence\$name.png",[Drawing.Imaging.ImageFormat]::Png)
 $orange=0;$white=0;$black=0;$red=0
 for($x=125;$x -lt 275;$x+=2){
  for($y=78;$y -lt 266;$y+=2){
   $c=$bmp.GetPixel($x,$y)
   if($y -gt 230 -and $c.R -gt 165 -and $c.G -gt 55 -and $c.G -lt 190 -and $c.B -lt 115){$orange++}
   if($y -lt 136 -and $c.R -gt 130 -and $c.G -lt 110 -and $c.B -lt 130){$red++}
   if($y -lt 136 -and $c.R -lt 95 -and $c.G -lt 95 -and $c.B -lt 95){$black++}
   if($y -gt 155 -and $y -lt 222 -and $c.R -gt 180 -and $c.G -gt 160 -and $c.B -gt 120){$white++}
  }
 }
 Write-Host "$name PID $owner head=$black beak=$red belly=$white feet=$orange"
 if($black -lt 140 -or $red -lt 12 -or $white -lt 270 -or $orange -lt 75){throw 'Pingu pixels missing'}
 $bmp.Dispose()
 [void][Desktop]::PostMessage($w,16,0,0)
 if(!$proc.WaitForExit(5000)){throw 'Did not quit'}
}
$installed="$env:LOCALAPPDATA\PinguDesktop\Pingu.exe"
$lnk=Join-Path ([Environment]::GetFolderPath('DesktopDirectory')) 'Pingu Desktop.lnk'
$hash=(Get-FileHash .\PinguSetup.exe).Hash
if($hash -ne (Get-Content SHA256SUMS).Split(' ')[0]){throw 'Hash mismatch'}
Write-Host "SHA256 $hash"
$setup=Start-Process .\PinguSetup.exe -PassThru
for($i=0;$i -lt 60;$i++){
 $setup.Refresh()
 if($setup.MainWindowHandle -ne 0){break}
 Start-Sleep -Milliseconds 200
}
if($setup.MainWindowTitle -ne 'Pingu Desktop'){throw 'No installer dialog'}
[void][Desktop]::PostMessage($setup.MainWindowHandle,273,1,0)
if(!$setup.WaitForExit(12000) -or $setup.ExitCode -ne 0){throw 'Installation failed'}
if((Get-FileHash $installed).Hash -ne $hash){throw 'Installed file mismatch'}
if(!(Test-Path $lnk)){throw 'No desktop shortcut'}
Check-Pet 'installed'
Start-Process -FilePath $lnk
Check-Pet 'shortcut'
Write-Host 'PASS: install and desktop shortcut'
