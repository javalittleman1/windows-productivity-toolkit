param(
    [Parameter(Mandatory=$true)][ValidateSet('Selection','Window','Hover','Ocr')][string]$Mode,
    [long]$Hwnd = 0,
    [int]$X = 0,
    [int]$Y = 0,
    [int]$Width = 0,
    [int]$Height = 0,
    [Parameter(Mandatory=$true)][string]$OutputFile
)

$ErrorActionPreference = 'Stop'
$utf8 = [System.Text.UTF8Encoding]::new($false)

function Get-ElementText($Element, [bool]$AllowName = $false) {
    if ($null -eq $Element) { return '' }
    if ($Element.Current.IsPassword) { return '' }
    $pattern = $null
    if ($Element.TryGetCurrentPattern([System.Windows.Automation.TextPattern]::Pattern, [ref]$pattern)) {
        $text = $pattern.DocumentRange.GetText(100000)
        if ($text.Trim().Length) { return $text.TrimEnd() }
    }
    $pattern = $null
    if ($Element.TryGetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern, [ref]$pattern)) {
        if ($pattern.Current.Value.Length) { return $pattern.Current.Value }
    }
    if ($AllowName) { return $Element.Current.Name }
    return ''
}

function Get-SelectedText {
    $element = [System.Windows.Automation.AutomationElement]::FocusedElement
    $walker = [System.Windows.Automation.TreeWalker]::RawViewWalker
    for ($i = 0; $element -and $i -lt 15; $i++) {
        if ($element.Current.IsPassword) { return '' }
        $pattern = $null
        if ($element.TryGetCurrentPattern([System.Windows.Automation.TextPattern]::Pattern, [ref]$pattern)) {
            $parts = @($pattern.GetSelection() | ForEach-Object { $_.GetText(100000) })
            $text = $parts -join [Environment]::NewLine
            if ($text.Length) { return $text }
        }
        if ($element.Current.NativeWindowHandle -eq $Hwnd) { break }
        $element = $walker.GetParent($element)
    }
    return ''
}

function Get-WindowText {
    $root = [System.Windows.Automation.AutomationElement]::FromHandle([IntPtr]$Hwnd)
    $text = Get-ElementText $root
    if ($text.Length) { return $text }
    $elements = $root.FindAll([System.Windows.Automation.TreeScope]::Descendants,
        [System.Windows.Automation.Condition]::TrueCondition)
    $parts = [System.Collections.Generic.List[string]]::new()
    foreach ($element in $elements) {
        try {
            $type = $element.Current.ControlType
            if ($type -in @([System.Windows.Automation.ControlType]::Text,
                            [System.Windows.Automation.ControlType]::Edit,
                            [System.Windows.Automation.ControlType]::Document)) {
                $text = Get-ElementText $element ($type -eq [System.Windows.Automation.ControlType]::Text)
                if ($text.Trim().Length -and !$parts.Contains($text)) { $parts.Add($text) }
            }
        } catch { }
        if (($parts -join '').Length -ge 100000) { break }
    }
    return $parts -join [Environment]::NewLine
}

function Await-Result($Operation, [Type]$ResultType) {
    $method = [System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
        $_.Name -eq 'AsTask' -and $_.IsGenericMethod -and
        $_.GetGenericArguments().Count -eq 1 -and $_.GetParameters().Count -eq 1 -and
        $_.GetParameters()[0].ParameterType.Name -eq ('IAsyncOperation' + [char]96 + '1')
    } | Select-Object -First 1
    $task = $method.MakeGenericMethod($ResultType).Invoke($null, @($Operation))
    $task.Wait()
    return $task.Result
}

function Get-OcrText {
    if ($Width -lt 2 -or $Height -lt 2) { return '' }
    Add-Type -AssemblyName System.Drawing
    Add-Type -AssemblyName System.Runtime.WindowsRuntime
    $null = [Windows.Storage.Streams.IRandomAccessStream, Windows.Storage.Streams, ContentType=WindowsRuntime]
    $null = [Windows.Graphics.Imaging.BitmapDecoder, Windows.Graphics.Imaging, ContentType=WindowsRuntime]
    $null = [Windows.Graphics.Imaging.SoftwareBitmap, Windows.Graphics.Imaging, ContentType=WindowsRuntime]
    $null = [Windows.Media.Ocr.OcrEngine, Windows.Foundation, ContentType=WindowsRuntime]
    $null = [Windows.Media.Ocr.OcrResult, Windows.Foundation, ContentType=WindowsRuntime]
    $bitmap = [System.Drawing.Bitmap]::new($Width, $Height)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $stream = [System.IO.MemoryStream]::new()
    try {
        $graphics.CopyFromScreen($X, $Y, 0, 0, $bitmap.Size)
        $bitmap.Save($stream, [System.Drawing.Imaging.ImageFormat]::Png)
        $stream.Position = 0
        $random = [System.IO.WindowsRuntimeStreamExtensions]::AsRandomAccessStream($stream)
        $decoder = Await-Result ([Windows.Graphics.Imaging.BitmapDecoder]::CreateAsync($random)) ([Windows.Graphics.Imaging.BitmapDecoder])
        $softwareBitmap = Await-Result ($decoder.GetSoftwareBitmapAsync()) ([Windows.Graphics.Imaging.SoftwareBitmap])
        $engine = [Windows.Media.Ocr.OcrEngine]::TryCreateFromUserProfileLanguages()
        if (!$engine) { throw 'Windows OCR language is unavailable.' }
        $result = Await-Result ($engine.RecognizeAsync($softwareBitmap)) ([Windows.Media.Ocr.OcrResult])
        return $result.Text
    } finally {
        $graphics.Dispose()
        $bitmap.Dispose()
        $stream.Dispose()
    }
}

try {
    if ($Mode -eq 'Ocr') {
        $text = Get-OcrText
    } else {
        Add-Type -AssemblyName UIAutomationClient
        Add-Type -AssemblyName UIAutomationTypes
        Add-Type -AssemblyName WindowsBase
        switch ($Mode) {
            'Selection' { $text = Get-SelectedText }
            'Window' { $text = Get-WindowText }
            'Hover' {
                $point = [System.Windows.Point]::new($X, $Y)
                $element = [System.Windows.Automation.AutomationElement]::FromPoint($point)
                $text = Get-ElementText $element $true
            }
        }
    }
    [System.IO.File]::WriteAllText($OutputFile, [string]$text, $utf8)
} catch {
    [System.IO.File]::WriteAllText("$OutputFile.err", $_.Exception.Message, $utf8)
    exit 2
}
