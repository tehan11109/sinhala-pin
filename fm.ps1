# Sinhala Unicode -> FM (legacy, e.g. FM-Abhaya) font code
function New-Map($h) {
  $d = New-Object 'System.Collections.Generic.Dictionary[string,string]' ([StringComparer]::Ordinal)
  foreach ($k in $h.Keys) { $d[$k] = $h[$k] }
  $d
}
$FM_CONS = New-Map @{ 'ක'='l';'ඛ'='L';'ග'='.';'ඝ'='>';'ඞ'='X';'ඟ'='Õ';'ච'='p';'ඡ'='P';'ජ'='c';'ඣ'='CO';
  'ඤ'='[';'ඥ'='{';'ට'='g';'ඨ'='G';'ඩ'='v';'ඪ'='V';'ණ'='K';'ඬ'='~';'ත'=';';'ථ'=':';'ද'='o';'ධ'='O';
  'න'='k';'ඳ'='|';'ප'='m';'ඵ'='M';'බ'='n';'භ'='N';'ම'='u';'ඹ'='U';'ය'='h';'ර'='r';'ල'=',';'ව'='j';
  'ශ'='Y';'ෂ'='I';'ස'='i';'හ'='y';'ළ'='<';'ෆ'='*' }
$FM_HAL = New-Map @{ 'ච'='É';'ට'='Ü';'ඩ'='â';'බ'='í';'ම'='ï';'ව'='õ';'ර'='¾' }
$FM_SIGN = New-Map @{ 'ා'='d';'ැ'='e';'ෑ'='E';'ි'='s';'ී'='S';'ු'='q';'ූ'='Q';'ෘ'='D';'ෲ'='DD' }
$FM_SPECIAL = New-Map @{ 'ටි'='á';'ඩි'='ä';'ඩී'='ã';'වි'='ú';'වී'='ù';'දි'='È';'දී'='§';'බි'='ì';'බී'='î';
  'මි'='ñ';'ඛි'='Å';'ජි'='ð';'රි'='ß';'රු'='re';'රූ'='rE';'රෑ'='?';'රැ'='/';'ළු'='¿';'ලු'='¨';'දු'='ÿ';
  'ඳු'='÷';'කු'='l=';'තු'=';=';'ගු'='.=';'ශු'='Y=';'කූ'='l+';'තූ'=';+';'ගූ'='.+' }
$FM_IND = New-Map @{ 'අ'='w';'ආ'='wd';'ඇ'='we';'ඈ'='wE';'ඉ'='b';'ඊ'='B';'උ'='W';'ඌ'='W!';'එ'='t';'ඒ'='ta';
  'ඓ'='ft';'ඔ'='T';'ඕ'='´';'ඖ'='T!';'ං'='x';'ඃ'='#' }
$FM_PUNCT = New-Map @{ ','='"';'.'='¡';'?'='@';'/'='$';'%'=']';'('='^';')'='&' }

function ConvertTo-FM([string]$s) {
  $HL = [char]0x0DCA; $ZJ = [char]0x200D
  $sb = New-Object System.Text.StringBuilder
  $i = 0; $n = $s.Length
  while ($i -lt $n) {
    $cs = [string]$s[$i]
    if ($FM_CONS.ContainsKey($cs)) {
      $j = $i + 1
      # ර් (repaya) -> ¾
      if ($cs -eq 'ර' -and $j -lt $n -and $s[$j] -eq $HL -and -not ($j + 2 -lt $n -and $s[$j+1] -eq $ZJ -and ($s[$j+2] -eq [char]0x0DBB -or $s[$j+2] -eq [char]0x0DBA))) {
        [void]$sb.Append('¾'); $j++
        if ($j -lt $n -and $s[$j] -eq $ZJ) { $j++ }
        $i = $j; continue
      }
      $base = $FM_CONS[$cs]; $mod = ''
      if ($j + 2 -lt $n -and $s[$j] -eq $HL -and $s[$j+1] -eq $ZJ) {
        if ($s[$j+2] -eq [char]0x0DBB) { $mod = '%'; $j += 3 }
        elseif ($s[$j+2] -eq [char]0x0DBA) { $mod = 'H'; $j += 3 }
      }
      $vs = if ($j -lt $n) { [string]$s[$j] } else { '' }
      $halOf = { if (-not $mod -and $FM_HAL.ContainsKey($cs)) { $FM_HAL[$cs] } else { $base + $mod + 'a' } }
      switch ($vs) {
        ([string]$HL) { [void]$sb.Append((& $halOf)); $j++; break }
        'ෙ' { [void]$sb.Append('f' + $base + $mod); $j++; break }
        'ේ' { [void]$sb.Append('f' + (& $halOf)); $j++; break }
        'ො' { [void]$sb.Append('f' + $base + $mod + 'd'); $j++; break }
        'ෝ' { [void]$sb.Append('f' + $base + $mod + 'da'); $j++; break }
        'ෞ' { [void]$sb.Append('f' + $base + $mod + '!'); $j++; break }
        'ෛ' { [void]$sb.Append('ff' + $base + $mod); $j++; break }
        default {
          if ($vs -and $FM_SIGN.ContainsKey($vs)) {
            if (-not $mod -and $FM_SPECIAL.ContainsKey($cs + $vs)) { [void]$sb.Append($FM_SPECIAL[$cs + $vs]) }
            else { [void]$sb.Append($base + $mod + $FM_SIGN[$vs]) }
            $j++
          } else { [void]$sb.Append($base + $mod) }
        }
      }
      $i = $j; continue
    }
    if ($FM_IND.ContainsKey($cs)) { [void]$sb.Append($FM_IND[$cs]) }
    elseif ($s[$i] -eq $ZJ) { }
    elseif ($FM_PUNCT.ContainsKey($cs)) { [void]$sb.Append($FM_PUNCT[$cs]) }
    else { [void]$sb.Append($s[$i]) }
    $i++
  }
  $sb.ToString()
}
