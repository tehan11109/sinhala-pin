# SinhalaPin - small always-on-top Singlish -> Sinhala Unicode converter
Add-Type -AssemblyName System.Windows.Forms, System.Drawing

$HAL = [char]0x0DCA; $ZWJ = [char]0x200D
. (Join-Path $PSScriptRoot 'fm.ps1')

# Consonants: latin -> code point (longest keys first, case-sensitive)
$cons = @(
  @('nndh',0x0DB3), @('nnd',0x0DAC), @('nng',0x0D9F),
  @('Th',0x0DAE), @('Dh',0x0DB0), @('gh',0x0D9D), @('Ch',0x0DA1), @('ph',0x0DB5),
  @('bh',0x0DB7), @('Sh',0x0DC2), @('sh',0x0DC1), @('GN',0x0DA5), @('KN',0x0DA4),
  @('dh',0x0DAF), @('ch',0x0DA0), @('kh',0x0D9B), @('th',0x0DAD),
  @('k',0x0D9A), @('g',0x0D9C), @('c',0x0DA0), @('j',0x0DA2), @('t',0x0DA7),
  @('d',0x0DA9), @('n',0x0DB1), @('p',0x0DB4), @('b',0x0DB6), @('m',0x0DB8),
  @('y',0x0DBA), @('r',0x0DBB), @('l',0x0DBD), @('v',0x0DC0), @('w',0x0DC0),
  @('s',0x0DC3), @('h',0x0DC4), @('f',0x0DC6), @('N',0x0DAB), @('L',0x0DC5),
  @('T',0x0DA8), @('D',0x0DAA), @('K',0x0D9B), @('G',0x0D9D), @('J',0x0DA3),
  @('P',0x0DB5), @('B',0x0DB9), @('C',0x0DA1), @('S',0x0DC2)
)
# Vowels: latin, independent letter, sign after consonant (0 = inherent 'a')
$vow = @(
  @('aa',0x0D86,0x0DCF), @('Aa',0x0D88,0x0DD1), @('AA',0x0D88,0x0DD1),
  @('ai',0x0D93,0x0DDB), @('au',0x0D96,0x0DDE), @('ii',0x0D8A,0x0DD3),
  @('ee',0x0D92,0x0DDA), @('uu',0x0D8C,0x0DD6), @('oo',0x0D95,0x0DDD),
  @('A',0x0D87,0x0DD0), @('a',0x0D85,0), @('i',0x0D89,0x0DD2),
  @('u',0x0D8B,0x0DD4), @('e',0x0D91,0x0DD9), @('o',0x0D94,0x0DDC)
)

function Find-Key([string]$s, [int]$i, $list) {
  foreach ($it in $list) {
    $k = $it[0]
    if ($i + $k.Length -le $s.Length -and $s.Substring($i, $k.Length) -ceq $k) { return ,$it }
  }
  return $null
}

function Convert-Singlish([string]$s) {
  $sb = New-Object System.Text.StringBuilder
  $i = 0; $n = $s.Length
  while ($i -lt $n) {
    $c = Find-Key $s $i $cons
    if ($c) {
      [void]$sb.Append([char]$c[1]); $i += $c[0].Length
      # rakaransaya (kra) / yansaya (kYa)
      if ($c[1] -ne 0x0DBB -and $i + 1 -lt $n -and $s[$i] -ceq 'r' -and (Find-Key $s ($i + 1) $vow)) {
        [void]$sb.Append($HAL).Append($ZWJ).Append([char]0x0DBB); $i++
      } elseif ($i -lt $n -and $s[$i] -ceq 'Y') {
        [void]$sb.Append($HAL).Append($ZWJ).Append([char]0x0DBA); $i++
      }
      $v = Find-Key $s $i $vow
      if ($v) { if ($v[2]) { [void]$sb.Append([char]$v[2]) }; $i += $v[0].Length }
      else { [void]$sb.Append($HAL) }
      continue
    }
    $v = Find-Key $s $i $vow
    if ($v) { [void]$sb.Append([char]$v[1]); $i += $v[0].Length; continue }
    if ($s[$i] -ceq 'x') { [void]$sb.Append([char]0x0D82); $i++; continue }
    [void]$sb.Append($s[$i]); $i++
  }
  $sb.ToString()
}

# Common English words kept as English (words that clash with Singlish are left out)
$english = New-Object 'System.Collections.Generic.HashSet[string]'
('the and you your for are with this that what when where why how who not but all can will just ' +
 'like love life day days today time new now one two three first best top video reel watch follow ' +
 'share comment subscribe please thanks thank sorry hello hey hi bro sis guys friend friends family ' +
 'is it in of to my our we they he she his her him them was were be been do does did go going come ' +
 'get got make made see look know think want need good great nice cool happy sad funny real fake ' +
 'part full story vlog trip travel food beach hotel tour city village road car bus train phone ' +
 'online live link bio page channel youtube tiktok instagram facebook ok okay yes no wow omg lol ' +
 'sri lanka colombo kandy galle ella sigiriya ceylon island style tips how-to guide review vs ' +
 'from at by or if so up out about into over after before more most very much many some any ' +
 'only also again here there then than too ever never always every last next end start stop ' +
 'night morning evening week month year price free sale offer shop buy order delivery').Split(' ') |
  Where-Object { $_ } | ForEach-Object { [void]$english.Add($_) }

# Converts a whole text: [brackets] = keep as typed, English words kept, Sinhala passes through
function Convert-Text([string]$s, [bool]$autoEn) {
  # Pasted text that is already mostly Sinhala is left exactly as it is
  $si = [regex]::Matches($s, '[඀-෿]').Count
  if ($si -gt 0 -and $si -ge [regex]::Matches($s, '[A-Za-z]').Count) { return $s }
  $parts = [regex]::Split($s, '(\[[^\]]*\]|[A-Za-z]+)')
  $sb = New-Object System.Text.StringBuilder
  foreach ($p in $parts) {
    if (-not $p) { continue }
    if ($p -cnotmatch '[A-Za-z]') { [void]$sb.Append($p) }
    elseif ($p.Length -ge 2 -and $p[0] -eq '[' -and $p[-1] -eq ']') { [void]$sb.Append($p.Substring(1, $p.Length - 2)) }
    elseif ($autoEn -and $english.Contains($p.ToLower()) -and $p -cmatch '^([A-Z]?[a-z]+|[A-Z]+)$') { [void]$sb.Append($p) }
    else { [void]$sb.Append((Convert-Singlish $p)) }
  }
  $sb.ToString()
}

$settingsFile = Join-Path $PSScriptRoot 'settings.json'
$cfg = @{ inSize = 11; outSize = 16; x = -1; y = 40; w = 440; h = 320; autoEn = $true }
if (Test-Path $settingsFile) {
  try { (Get-Content $settingsFile -Raw | ConvertFrom-Json).PSObject.Properties | ForEach-Object { $cfg[$_.Name] = $_.Value } } catch {}
}

if ($args[0] -eq 'test') {
  ($args[1..($args.Count-1)] | ForEach-Object { "$_ => " + (Convert-Text $_ $true) }) | Out-File -Encoding utf8 $env:TEMP\sinhalapin_test.txt
  return
}

# ---------- UI ----------
Add-Type @"
using System; using System.Runtime.InteropServices;
public static class DarkWin {
  [DllImport("dwmapi.dll")] static extern int DwmSetWindowAttribute(IntPtr h, int a, ref int v, int s);
  [DllImport("uxtheme.dll", CharSet = CharSet.Unicode)] static extern int SetWindowTheme(IntPtr h, string a, string b);
  public static void TitleBar(IntPtr h) { int v = 1; DwmSetWindowAttribute(h, 20, ref v, 4); int cap = 0x00161414; DwmSetWindowAttribute(h, 35, ref cap, 4); int txt = 0x00DAE6EC; DwmSetWindowAttribute(h, 36, ref txt, 4); int brd = 0x00303234; DwmSetWindowAttribute(h, 34, ref brd, 4); }
  public static void Scrollbars(IntPtr h) { SetWindowTheme(h, "DarkMode_Explorer", null); }
}
"@

function RGB($r, $g, $b) { [Drawing.Color]::FromArgb($r, $g, $b) }
$C_BG      = RGB 20 20 22
$C_IN      = RGB 31 31 35
$C_OUT     = RGB 36 33 28
$C_TEXT    = RGB 236 230 218
$C_MUTED   = RGB 128 123 116
$C_LINE    = RGB 52 50 48
$C_ACCENT  = RGB 227 162 59
$C_ONACC   = RGB 26 20 8
$F_UI      = New-Object Drawing.Font('Segoe UI', 9)
$F_LABEL   = New-Object Drawing.Font('Segoe UI Semibold', 7.5)

$form = New-Object Windows.Forms.Form
$form.Text = 'Sinhala Pin'
$form.Size = New-Object Drawing.Size([int]$cfg.w, [int]$cfg.h)
$form.MinimumSize = New-Object Drawing.Size(360, 260)
$form.TopMost = $true
$form.FormBorderStyle = 'SizableToolWindow'
$form.StartPosition = 'Manual'
$px = if ([int]$cfg.x -lt 0) { [Windows.Forms.Screen]::PrimaryScreen.WorkingArea.Width - 460 } else { [int]$cfg.x }
$form.Location = New-Object Drawing.Point($px, [int]$cfg.y)
# Keep the whole window on screen (not under the taskbar)
$wa = [Windows.Forms.Screen]::FromPoint($form.Location).WorkingArea
$form.Location = New-Object Drawing.Point(
  [Math]::Max($wa.Left, [Math]::Min($form.Left, $wa.Right - $form.Width)),
  [Math]::Max($wa.Top, [Math]::Min($form.Top, $wa.Bottom - $form.Height)))
$form.BackColor = $C_BG; $form.ForeColor = $C_TEXT; $form.Font = $F_UI

function New-Label($text, $color) {
  $l = New-Object Windows.Forms.Label
  $l.Text = $text; $l.AutoSize = $true; $l.Font = $F_LABEL; $l.ForeColor = $color
  $l.Margin = New-Object Windows.Forms.Padding(2, 6, 0, 5); $l
}
# A text box with no border, sitting in a padded panel
function New-Box($bg, $font, $fg) {
  $p = New-Object Windows.Forms.Panel
  $p.Dock = 'Fill'; $p.BackColor = $bg; $p.Padding = New-Object Windows.Forms.Padding(12, 9, 4, 9)
  $p.Margin = New-Object Windows.Forms.Padding(0)
  $t = New-Object Windows.Forms.TextBox
  $t.Multiline = $true; $t.Dock = 'Fill'; $t.ScrollBars = 'None'; $t.MaxLength = 0
  $t.BorderStyle = 'None'; $t.BackColor = $bg; $t.ForeColor = $fg; $t.Font = $font
  $p.Controls.Add($t)
  $p.Add_Click({ $this.Controls[0].Focus() })
  ,@($p, $t)
}
$inBox  = New-Box $C_IN  (New-Object Drawing.Font('Segoe UI', [single]$cfg.inSize)) $C_TEXT
$outBox = New-Box $C_OUT (New-Object Drawing.Font('Nirmala UI', [single]$cfg.outSize)) $C_TEXT
$in = $inBox[1]; $out = $outBox[1]

function New-Btn($text, [bool]$primary) {
  $b = New-Object Windows.Forms.Button
  $b.Text = $text; $b.AutoSize = $true; $b.FlatStyle = 'Flat'; $b.Cursor = 'Hand'
  $b.Padding = New-Object Windows.Forms.Padding(10, 2, 10, 2)
  $b.Margin = New-Object Windows.Forms.Padding(0, 0, 6, 0)
  if ($primary) {
    $b.BackColor = $C_ACCENT; $b.ForeColor = $C_ONACC; $b.Font = New-Object Drawing.Font('Segoe UI Semibold', 9)
    $b.FlatAppearance.BorderSize = 0; $b.FlatAppearance.MouseOverBackColor = (RGB 240 182 86)
    $b.FlatAppearance.MouseDownBackColor = (RGB 200 140 45)
  } else {
    $b.BackColor = $C_BG; $b.ForeColor = $C_MUTED
    $b.FlatAppearance.BorderColor = $C_LINE; $b.FlatAppearance.MouseOverBackColor = $C_IN
  }
  $b
}
function New-Chk($text, $on) {
  $c = New-Object Windows.Forms.CheckBox
  $c.Text = $text; $c.Checked = $on; $c.AutoSize = $true; $c.FlatStyle = 'Flat'; $c.Cursor = 'Hand'
  $c.ForeColor = $C_MUTED; $c.Font = New-Object Drawing.Font('Segoe UI', 8.5)
  $c.FlatAppearance.BorderColor = $C_LINE; $c.FlatAppearance.CheckedBackColor = $C_ACCENT
  $c.Margin = New-Object Windows.Forms.Padding(0, 0, 14, 0); $c
}

$btnCopy  = New-Btn 'Copy' $true
$btnClear = New-Btn 'Clear' $false
$chkPin  = New-Chk 'Pin on top' $true
$chkAuto = New-Chk 'Auto-copy' $true
$chkEn   = New-Chk 'Keep English' ([bool]$cfg.autoEn)
$chkFM   = New-Object Windows.Forms.CheckBox   # not shown; holds the FM / Unicode choice
$chkFM.Checked = ($cfg.fm -ne $false)

# "Copy as  FM | Unicode" switch
$segFM  = New-Btn 'FM' $false
$segUni = New-Btn 'Unicode' $false
foreach ($s in @($segFM, $segUni)) { $s.Margin = New-Object Windows.Forms.Padding(0); $s.Padding = New-Object Windows.Forms.Padding(6, 1, 6, 1) }
function Update-Seg {
  foreach ($pair in @(@($segFM, $chkFM.Checked), @($segUni, -not $chkFM.Checked))) {
    $b = $pair[0]
    if ($pair[1]) { $b.BackColor = $C_OUT; $b.ForeColor = $C_ACCENT; $b.FlatAppearance.BorderColor = $C_ACCENT }
    else { $b.BackColor = $C_BG; $b.ForeColor = $C_MUTED; $b.FlatAppearance.BorderColor = $C_LINE }
  }
}
$segFM.Add_Click({ $chkFM.Checked = $true; Update-Seg })
$segUni.Add_Click({ $chkFM.Checked = $false; Update-Seg })
Update-Seg

# Small "Copied" note that fades out
$status = New-Label '' $C_ACCENT
$status.Anchor = 'Right'
$flash = New-Object Windows.Forms.Timer
$flash.Interval = 1400
$flash.Add_Tick({ $flash.Stop(); $status.Text = '' })
function Show-Status($t) { $status.Text = $t; $flash.Stop(); $flash.Start() }

function Copy-Out {
  if ($out.Text) {
    $t = if ($chkFM.Checked) { ConvertTo-FM $out.Text } else { $out.Text }
    try { [Windows.Forms.Clipboard]::SetText($t); Show-Status (('COPIED  ' + [char]0x00B7 + '  ') + $(if ($chkFM.Checked) { 'FM' } else { 'UNICODE' })) } catch {}
  }
}
$chkFM.Add_CheckedChanged({ if ($chkAuto.Checked) { Copy-Out } })
function Update-Out {
  $timer.Stop()
  $new = Convert-Text $in.Text $chkEn.Checked
  if ($out.Text -cne $new) { $out.Text = $new }
  if ($chkAuto.Checked) { Copy-Out }
}
# Wait until typing pauses before converting/copying (keeps long texts smooth)
$timer = New-Object Windows.Forms.Timer
$timer.Interval = 300
$timer.Add_Tick({ Update-Out })
$in.Add_TextChanged({ $timer.Stop(); $timer.Start() })
$chkEn.Add_CheckedChanged({ Update-Out })

# Zoom: Ctrl + mouse wheel (or Ctrl +/-) over a box changes that box's text size
function Set-Zoom($box, [single]$delta) {
  $size = [Math]::Max(8, [Math]::Min(72, $box.Font.Size + $delta))
  $box.Font = New-Object Drawing.Font($box.Font.FontFamily, [single]$size)
}
foreach ($box in @($in, $out)) {
  $box.Add_MouseWheel({
    if ([Windows.Forms.Control]::ModifierKeys -band [Windows.Forms.Keys]::Control) {
      Set-Zoom $this ([single]([Math]::Sign($_.Delta) * 2))
      ([Windows.Forms.HandledMouseEventArgs]$_).Handled = $true
    }
  })
  $box.Add_KeyDown({
    if ($_.Control -and ($_.KeyCode -eq 'Oemplus' -or $_.KeyCode -eq 'Add')) { Set-Zoom $this 2; $_.SuppressKeyPress = $true }
    elseif ($_.Control -and ($_.KeyCode -eq 'OemMinus' -or $_.KeyCode -eq 'Subtract')) { Set-Zoom $this -2; $_.SuppressKeyPress = $true }
    elseif ($_.Control -and $_.KeyCode -eq 'Enter') { if ($timer.Enabled) { Update-Out }; Copy-Out; $_.SuppressKeyPress = $true }
    elseif ($_.Control -and $_.KeyCode -eq 'C') { Copy-Selection $this; $_.SuppressKeyPress = $true; $_.Handled = $true }
  })
  # Right-click menu that copies the same way as Ctrl+C
  $menu = New-Object Windows.Forms.ContextMenuStrip
  [void]$menu.Items.Add('Copy (Ctrl+C)', $null, { Copy-Selection $this.Owner.SourceControl })
  [void]$menu.Items.Add('Paste', $null, { $this.Owner.SourceControl.Paste() })
  [void]$menu.Items.Add('Select all', $null, { $this.Owner.SourceControl.SelectAll() })
  $box.ContextMenuStrip = $menu
}

# Ctrl+C: copies the selected part (or everything if nothing is selected) as FM when FM is ticked
function Copy-Selection($box) {
  $t = if ($box.SelectionLength -gt 0) { $box.SelectedText } else { $box.Text }
  if (-not $t) { return }
  if ($box -eq $in) { $t = Convert-Text $t $chkEn.Checked }
  if ($chkFM.Checked) { $t = ConvertTo-FM $t }
  try { [Windows.Forms.Clipboard]::SetText($t); Show-Status ("COPIED  " + [char]0x00B7 + "  " + $(if ($chkFM.Checked) { "FM" } else { "UNICODE" })) } catch {}
}

$form.Add_FormClosing({
  $b = if ($form.WindowState -eq 'Normal') { $form.Bounds } else { $form.RestoreBounds }
  @{ inSize = $in.Font.Size; outSize = $out.Font.Size; x = $b.X; y = $b.Y; w = $b.Width; h = $b.Height; autoEn = $chkEn.Checked; fm = $chkFM.Checked } |
    ConvertTo-Json | Set-Content -Encoding utf8 $settingsFile
})
$btnCopy.Add_Click({ if ($timer.Enabled) { Update-Out }; Copy-Out })
$btnClear.Add_Click({ $in.Clear(); $in.Focus() })
$chkPin.Add_CheckedChanged({ $form.TopMost = $chkPin.Checked })

# ---------- layout ----------
function New-Row($ctrls, $rightCtrl) {
  $row = New-Object Windows.Forms.TableLayoutPanel
  $row.Dock = 'Fill'; $row.AutoSize = $true; $row.ColumnCount = 2; $row.RowCount = 1; $row.Margin = New-Object Windows.Forms.Padding(0)
  [void]$row.ColumnStyles.Add((New-Object Windows.Forms.ColumnStyle('Percent', 100)))
  [void]$row.ColumnStyles.Add((New-Object Windows.Forms.ColumnStyle('AutoSize')))
  $left = New-Object Windows.Forms.FlowLayoutPanel
  $left.AutoSize = $true; $left.WrapContents = $false; $left.Margin = New-Object Windows.Forms.Padding(0)
  $left.Controls.AddRange($ctrls)
  $row.Controls.Add($left, 0, 0)
  if ($rightCtrl) { $row.Controls.Add($rightCtrl, 1, 0) }
  $row
}
$seg = New-Object Windows.Forms.FlowLayoutPanel
$seg.AutoSize = $true; $seg.WrapContents = $false; $seg.Margin = New-Object Windows.Forms.Padding(0)
$copyAs = New-Label 'COPY AS' $C_MUTED; $copyAs.Margin = New-Object Windows.Forms.Padding(0, 7, 8, 0)
$seg.Controls.AddRange(@($copyAs, $segFM, $segUni))

$layout = New-Object Windows.Forms.TableLayoutPanel
$layout.Dock = 'Fill'; $layout.ColumnCount = 1; $layout.Padding = New-Object Windows.Forms.Padding(12, 6, 12, 10)
foreach ($st in @(@('AutoSize', 0), @('Percent', 38), @('AutoSize', 0), @('Percent', 62), @('AutoSize', 0), @('AutoSize', 0))) {
  if ($st[0] -eq 'AutoSize') { [void]$layout.RowStyles.Add((New-Object Windows.Forms.RowStyle('AutoSize'))) }
  else { [void]$layout.RowStyles.Add((New-Object Windows.Forms.RowStyle('Percent', $st[1]))) }
}
$layout.RowCount = 6
$layout.Controls.Add((New-Label 'TYPE SINGLISH OR PASTE' $C_MUTED), 0, 0)
$layout.Controls.Add($inBox[0], 0, 1)
$outHead = New-Row @((New-Label 'SINHALA' $C_MUTED)) $status
$outHead.Margin = New-Object Windows.Forms.Padding(0, 6, 0, 0)
$layout.Controls.Add($outHead, 0, 2)
$layout.Controls.Add($outBox[0], 0, 3)
$actions = New-Row @($btnCopy, $btnClear) $seg
$actions.Margin = New-Object Windows.Forms.Padding(0, 10, 0, 0)
$layout.Controls.Add($actions, 0, 4)
$opts = New-Row @($chkPin, $chkAuto, $chkEn) $null
$opts.Margin = New-Object Windows.Forms.Padding(0, 10, 0, 0)
$layout.Controls.Add($opts, 0, 5)
$form.Controls.Add($layout)

[DarkWin]::TitleBar($form.Handle)
[DarkWin]::Scrollbars($in.Handle); [DarkWin]::Scrollbars($out.Handle)
$form.Add_Shown({ $in.Focus() })
[void]$form.ShowDialog()
