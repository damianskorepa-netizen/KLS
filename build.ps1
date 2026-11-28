$src = Join-Path $PSScriptRoot 'src\hra.html'
$s = [IO.File]::ReadAllText($src)
if ($s -match '__dbg') { 'DBG LEFT'; exit 1 }
$enc = New-Object Text.UTF8Encoding $false
$root = $PSScriptRoot
$style = "<style>:root{padding-top:env(safe-area-inset-top,0px);padding-bottom:env(safe-area-inset-bottom,0px)}body{margin:0;font:14px system-ui,sans-serif}img{max-width:100%}[hidden]{display:none!important}</style>"

# 1) single-file copy for opening on the computer
$plain = "<!doctype html>`n<html lang=""cs""><head><meta charset=""utf-8""><meta name=""viewport"" content=""width=device-width,initial-scale=1,viewport-fit=cover"">`n$style`n</head><body>`n" + $s + "`n</body></html>"
[IO.File]::WriteAllText("$root\fluffynator.html", $plain, $enc)

# 2) website: web\hra\index.html is the installable game, web\version.json tells phones a new build exists
$build = Get-Date -Format 'yyyyMMddHHmmss'
$date = Get-Date -Format 'd. M. yyyy HH:mm'
$update = @"
<div id="upd" hidden style="position:fixed;left:50%;top:calc(8px + env(safe-area-inset-top,0px));transform:translateX(-50%);z-index:99;background:#ffe27a;color:#14111f;font:bold 15px system-ui,sans-serif;padding:10px 16px;border-radius:6px;box-shadow:0 4px 0 #000;cursor:pointer">Je nová verze hry – klepni pro načtení</div>
<script>
window.KEETY_BUILD='$build';
(function(){
  if('serviceWorker' in navigator&&location.protocol==='https:')navigator.serviceWorker.register('../sw.js',{scope:'../'}).catch(function(){});
  var u=document.getElementById('upd');u.onclick=function(){location.reload()};
  function chk(atStart){fetch('../version.json?'+Date.now(),{cache:'no-store'}).then(function(r){return r.json()}).then(function(v){
    if(!v||!v.build||v.build===window.KEETY_BUILD)return;
    // right after launch: just load the new game; mid-game: ask, so progress is not lost
    if(atStart&&sessionStorage.getItem('keetyReload')!==v.build){sessionStorage.setItem('keetyReload',v.build);location.reload()}else u.hidden=false;
  }).catch(function(){})}
  chk(true);
  document.addEventListener('visibilitychange',function(){if(!document.hidden)chk(false)});
})();
</script>
"@
$game = "<!doctype html>`n<html lang=""cs""><head><meta charset=""utf-8"">" +
  "<meta name=""viewport"" content=""width=device-width,initial-scale=1,viewport-fit=cover,user-scalable=no"">" +
  "<link rel=""manifest"" href=""../manifest.webmanifest""><meta name=""theme-color"" content=""#14111f"">" +
  "<meta name=""mobile-web-app-capable"" content=""yes""><meta name=""apple-mobile-web-app-capable"" content=""yes"">" +
  "<meta name=""apple-mobile-web-app-status-bar-style"" content=""black-translucent""><meta name=""apple-mobile-web-app-title"" content=""Ketty Life"">" +
  "<link rel=""apple-touch-icon"" href=""../apple-touch-icon.png""><link rel=""icon"" href=""../icon-192.png"">`n$style`n</head><body>`n" + $s + "`n" + $update + "`n</body></html>"
[IO.File]::WriteAllText("$root\web\hra\index.html", $game, $enc)
[IO.File]::WriteAllText("$root\web\version.json", "{""build"":""$build"",""date"":""$date""}", $enc)
$sw = "$root\web\sw.js"
$t = [IO.File]::ReadAllText($sw) -replace "const VERSION = '[^']*'", ("const VERSION = 'keety-" + $build + "'")
[IO.File]::WriteAllText($sw, $t, $enc)
# Netlify: never let browsers keep an old game or service worker
[IO.File]::WriteAllText("$root\web\_headers", "/*`n  Cache-Control: no-cache`n/manifest.webmanifest`n  Content-Type: application/manifest+json`n", $enc)
"built $build"
