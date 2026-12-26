# Sinhala Pin

CapCut can't do Sinhala. So you type it on some website, convert it to FM, copy it, switch back and paste it, for every line.

Sinhala Pin is a small Windows app that does all of that in one window that stays on top of CapCut. Made for people editing on one screen.

**Download: https://sinhala-pin.vercel.app** (Windows 10 and 11)

![Sinhala Pin](screenshot.png)

## How to use it

1. Type Singlish (`mama gedhara yanawaa`), or paste your whole Sinhala script.
2. Highlight a line and press Ctrl+C. It copies as FM font code.
3. Press Ctrl+V in CapCut.
4. Pick an FM font, like FM Abhaya. You need one on your PC. It isn't included.

Common English words stay in English. Put anything else in square brackets to keep it: `[Photoshop]`. English letters look wrong in an FM font, so give those words their own text box with a normal font.

## Windows says "unknown publisher"

The installer isn't signed, because certificates cost money. Click **More info**, then **Run anyway**. Or read the code here and run it yourself:

```powershell
powershell -STA -ExecutionPolicy Bypass -File .\SinhalaPin.ps1
```

## Files

- `SinhalaPin.ps1`: the app. Save it as UTF-8 with BOM, or pasting Sinhala mixed with English breaks.
- `fm.ps1`: turns Sinhala Unicode into FM code.
- `installer/`: run `installer/build.ps1` to build the setup file. Needs [NSIS](https://nsis.sourceforge.io).

Made by Tehan. Built with PowerShell and Claude Code.
