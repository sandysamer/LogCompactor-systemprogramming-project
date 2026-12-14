
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

[System.Windows.Forms.Application]::EnableVisualStyles()

$script:InputFile = ""
$script:WorkDirectory = ""

$form = New-Object System.Windows.Forms.Form
$form.Text = "Log Compactor"
$form.Size = New-Object System.Drawing.Size(760, 590)
$form.StartPosition = "CenterScreen"
$form.FormBorderStyle = "FixedSingle"
$form.MaximizeBox = $false
$form.BackColor = [System.Drawing.Color]::FromArgb(245, 247, 250)

$title = New-Object System.Windows.Forms.Label
$title.Text = "LOG COMPACTOR"
$title.Font = New-Object System.Drawing.Font("Segoe UI", 22, [System.Drawing.FontStyle]::Bold)
$title.ForeColor = [System.Drawing.Color]::FromArgb(30, 55, 90)
$title.Location = New-Object System.Drawing.Point(25, 20)
$title.Size = New-Object System.Drawing.Size(680, 45)
$form.Controls.Add($title)

$subtitle = New-Object System.Windows.Forms.Label
$subtitle.Text = "Remove duplicate keys and keep their latest values."
$subtitle.Font = New-Object System.Drawing.Font("Segoe UI", 10)
$subtitle.Location = New-Object System.Drawing.Point(28, 68)
$subtitle.Size = New-Object System.Drawing.Size(680, 25)
$form.Controls.Add($subtitle)

$inputLabel = New-Object System.Windows.Forms.Label
$inputLabel.Text = "Select input log file:"
$inputLabel.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
$inputLabel.Location = New-Object System.Drawing.Point(30, 115)
$inputLabel.Size = New-Object System.Drawing.Size(250, 25)
$form.Controls.Add($inputLabel)

$pathBox = New-Object System.Windows.Forms.TextBox
$pathBox.Location = New-Object System.Drawing.Point(30, 145)
$pathBox.Size = New-Object System.Drawing.Size(535, 30)
$pathBox.ReadOnly = $true
$form.Controls.Add($pathBox)

$browseButton = New-Object System.Windows.Forms.Button
$browseButton.Text = "Browse"
$browseButton.Location = New-Object System.Drawing.Point(580, 143)
$browseButton.Size = New-Object System.Drawing.Size(120, 32)
$form.Controls.Add($browseButton)

$runButton = New-Object System.Windows.Forms.Button
$runButton.Text = "COMPACT"
$runButton.Location = New-Object System.Drawing.Point(30, 195)
$runButton.Size = New-Object System.Drawing.Size(670, 45)
$runButton.BackColor = [System.Drawing.Color]::FromArgb(25, 105, 150)
$runButton.ForeColor = [System.Drawing.Color]::White
$runButton.FlatStyle = "Flat"
$runButton.Font = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Bold)
$runButton.Enabled = $false
$form.Controls.Add($runButton)

$statusLabel = New-Object System.Windows.Forms.Label
$statusLabel.Text = "Status: Waiting for input file"
$statusLabel.Location = New-Object System.Drawing.Point(30, 255)
$statusLabel.Size = New-Object System.Drawing.Size(670, 25)
$statusLabel.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
$statusLabel.ForeColor = [System.Drawing.Color]::FromArgb(90, 90, 90)
$form.Controls.Add($statusLabel)

$resultLabel = New-Object System.Windows.Forms.Label
$resultLabel.Text = "Compacted output:"
$resultLabel.Location = New-Object System.Drawing.Point(30, 295)
$resultLabel.Size = New-Object System.Drawing.Size(300, 25)
$resultLabel.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
$form.Controls.Add($resultLabel)

$outputBox = New-Object System.Windows.Forms.TextBox
$outputBox.Location = New-Object System.Drawing.Point(30, 325)
$outputBox.Size = New-Object System.Drawing.Size(670, 145)
$outputBox.Multiline = $true
$outputBox.ScrollBars = "Vertical"
$outputBox.ReadOnly = $true
$outputBox.Font = New-Object System.Drawing.Font("Consolas", 10)
$form.Controls.Add($outputBox)

$saveButton = New-Object System.Windows.Forms.Button
$saveButton.Text = "Save Output As..."
$saveButton.Location = New-Object System.Drawing.Point(480, 490)
$saveButton.Size = New-Object System.Drawing.Size(220, 38)
$saveButton.Enabled = $false
$form.Controls.Add($saveButton)

$browseButton.Add_Click({
    $dialog = New-Object System.Windows.Forms.OpenFileDialog
    $dialog.Title = "Select a log file"
    $dialog.Filter = "Text files (*.txt)|*.txt|All files (*.*)|*.*"

    if ($dialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $script:InputFile = $dialog.FileName
        $pathBox.Text = $script:InputFile
        $runButton.Enabled = $true
        $saveButton.Enabled = $false
        $outputBox.Clear()
        $statusLabel.Text = "Status: Input file selected"
    }
})

$runButton.Add_Click({
    $runButton.Enabled = $false
    $saveButton.Enabled = $false
    $outputBox.Clear()
    $statusLabel.Text = "Status: Processing..."
    $form.Refresh()

    try {
        $projectDirectory = $PSScriptRoot
        $exePath = Join-Path $projectDirectory "main.exe"

        if (-not (Test-Path $exePath)) {
            throw "main.exe was not found. Please compile main.c first."
        }

        if (-not (Test-Path $script:InputFile)) {
            throw "The selected input file does not exist."
        }

        $script:WorkDirectory = Join-Path $env:TEMP ("LogCompactor_" + [guid]::NewGuid().ToString())
        New-Item -ItemType Directory -Path $script:WorkDirectory | Out-Null

        Copy-Item $exePath (Join-Path $script:WorkDirectory "main.exe")
        Copy-Item $script:InputFile (Join-Path $script:WorkDirectory "log.txt")

        $processInfo = New-Object System.Diagnostics.ProcessStartInfo
        $processInfo.FileName = Join-Path $script:WorkDirectory "main.exe"
        $processInfo.WorkingDirectory = $script:WorkDirectory
        $processInfo.UseShellExecute = $false
        $processInfo.CreateNoWindow = $true
        $processInfo.RedirectStandardOutput = $true
        $processInfo.RedirectStandardError = $true

        $process = New-Object System.Diagnostics.Process
        $process.StartInfo = $processInfo

        [void]$process.Start()
        $programOutput = $process.StandardOutput.ReadToEnd()
        $programErrors = $process.StandardError.ReadToEnd()
        $process.WaitForExit()

        $resultPath = Join-Path $script:WorkDirectory "compacted.txt"

        if ($process.ExitCode -ne 0 -or -not (Test-Path $resultPath)) {
            throw "Compaction failed. $programOutput $programErrors"
        }

        $outputBox.Text = [System.IO.File]::ReadAllText($resultPath)
        $statusLabel.Text = "Status: Compaction completed successfully!"
        $statusLabel.ForeColor = [System.Drawing.Color]::FromArgb(20, 130, 70)
        $saveButton.Enabled = $true
    }
    catch {
        $statusLabel.Text = "Status: Compaction failed"
        $statusLabel.ForeColor = [System.Drawing.Color]::Red
        [System.Windows.Forms.MessageBox]::Show(
            $_.Exception.Message,
            "Error",
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Error
        ) | Out-Null
    }
    finally {
        $runButton.Enabled = $true
    }
})

$saveButton.Add_Click({
    if (-not $script:WorkDirectory) {
        return
    }

    $resultPath = Join-Path $script:WorkDirectory "compacted.txt"

    $dialog = New-Object System.Windows.Forms.SaveFileDialog
    $dialog.Title = "Save compacted output"
    $dialog.Filter = "Text files (*.txt)|*.txt"
    $dialog.FileName = "compacted.txt"

    if ($dialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        Copy-Item $resultPath $dialog.FileName -Force
        [System.Windows.Forms.MessageBox]::Show(
            "Output saved successfully!",
            "Success",
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Information
        ) | Out-Null
    }
})

[void]$form.ShowDialog()
