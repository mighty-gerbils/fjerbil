Get-Volume | Format-Table DriveLetter, FileSystemType, Size | Out-String
New-Item -ItemType Directory C:\try | Out-Null; Set-Location C:\try
Invoke-WebRequest -OutFile fj.zip https://codeberg.org/forgejo-contrib/forgejo-cli/releases/download/v0.7.0/forgejo-cli-x86_64-windows.zip
Expand-Archive fj.zip x
$exe = (Get-ChildItem x -Recurse -Filter *.exe)[0].FullName
Copy-Item $exe plain.exe
foreach ($a in 'xpress4k', 'xpress16k', 'lzx') { Copy-Item plain.exe "$a.exe"; compact /c /exe:$a "$a.exe" | Out-String; compact /q "$a.exe" | Out-String; fsutil wof queryfile "$a.exe"; fsutil file queryallocranges offset=0 length=99999999 "$a.exe" | Select-Object -Last 1 }
Copy-Item plain.exe ntfs.exe; compact /c ntfs.exe | Out-String
New-Item -ItemType Directory moved | Out-Null; Copy-Item lzx.exe moved/copied.exe
Add-Type -Namespace W -Name K -MemberDefinition '[DllImport("kernel32.dll", CharSet=CharSet.Unicode)] public static extern uint GetCompressedFileSizeW(string n, out uint h);'
$h = 0
foreach ($f in 'plain.exe', 'xpress4k.exe', 'xpress16k.exe', 'lzx.exe', 'ntfs.exe', 'moved/copied.exe') {
  $p = (Resolve-Path $f).Path; $on = [W.K]::GetCompressedFileSizeW($p, [ref]$h); & $p version | Select-Object -First 1
  $t = 1..31 | ForEach-Object { (Measure-Command { & $p version | Out-Null }).TotalMilliseconds } | Sort-Object
  "$f size $((Get-Item $p).Length) on disk $on, start $([math]::Round($t[15], 1)) ms"
}
