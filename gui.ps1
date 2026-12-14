
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$folder = $PSScriptRoot
$exe = Join-Path $folder "main.exe"

$form = New-Object System.Windows.Forms.Form
$form.Text = "Log Compactor"
$form.Size = New-Object System.Drawing.Size(850, 700)
$form.StartPosition = "CenterScreen"
$form.BackColor = [System.Drawing.Color]::FromArgb(245, 247, 250)
$form.Font = New-Object System.Drawing.Font("Segoe UI", 10)

$title = New-Object System.Windows.Forms.Label
$title.Text = "LOG COMPACTOR"
$title.Font = New-Object System.Drawing.Font("Segoe UI", 23, [System.Drawing.FontStyle]::Bold)
$title.ForeColor = [System.Drawing.Color]::FromArgb(25, 55, 85)
$title.Location = New-Object System.Drawing.Point(30, 20)
$title.Size = New-Object System.Drawing.Size(500, 45)
$form.Controls.Add($title)

$subtitle = New-Object System.Windows.Forms.Label
$subtitle.Text = "Add records, change values, and keep only the latest value for each key."
$subtitle.Location = New-Object System.Drawing.Point(33, 70)
$subtitle.Size = New-Object System.Drawing.Size(760, 30)
$form.Controls.Add($subtitle)

$keyLabel = New-Object System.Windows.Forms.Label
$keyLabel.Text = "Key"
$keyLabel.Location = New-Object System.Drawing.Point(35, 120)
$keyLabel.Size = New-Object System.Drawing.Size(100, 25)
$form.Controls.Add($keyLabel)

$keyBox = New-Object System.Windows.Forms.TextBox
$keyBox.Location = New-Object System.Drawing.Point(35, 150)
$keyBox.Size = New-Object System.Drawing.Size(300, 32)
$form.Controls.Add($keyBox)

$valueLabel = New-Object System.Windows.Forms.Label
$valueLabel.Text = "Value"
$valueLabel.Location = New-Object System.Drawing.Point(365, 120)
$valueLabel.Size = New-Object System.Drawing.Size(100, 25)
$form.Controls.Add($valueLabel)

$valueBox = New-Object System.Windows.Forms.TextBox
$valueBox.Location = New-Object System.Drawing.Point(365, 150)
$valueBox.Size = New-Object System.Drawing.Size(300, 32)
$form.Controls.Add($valueBox)

$addButton = New-Object System.Windows.Forms.Button
$addButton.Text = "ADD RECORD"
$addButton.Location = New-Object System.Drawing.Point(680, 148)
$addButton.Size = New-Object System.Drawing.Size(130, 35)
$addButton.BackColor = [System.Drawing.Color]::FromArgb(35, 115, 155)
$addButton.ForeColor = [System.Drawing.Color]::White
$addButton.FlatStyle = "Flat"
$form.Controls.Add($addButton)

$recordsLabel = New-Object System.Windows.Forms.Label
$recordsLabel.Text = "Input Records"
$recordsLabel.Font = New-Object System.Drawing.Font("Segoe UI", 12, [System.Drawing.FontStyle]::Bold)
$recordsLabel.Location = New-Object System.Drawing.Point(35, 210)
$recordsLabel.Size = New-Object System.Drawing.Size(300, 30)
$form.Controls.Add($recordsLabel)

$recordsList = New-Object System.Windows.Forms.ListBox
$recordsList.Location = New-Object System.Drawing.Point(35, 245)
$recordsList.Size = New-Object System.Drawing.Size(775, 180)
$recordsList.Font = New-Object System.Drawing.Font("Consolas", 11)
$form.Controls.Add($recordsList)

$outputLabel = New-Object System.Windows.Forms.Label
$outputLabel.Text = "Compacted Output"
$outputLabel.Font = New-Object System.Drawing.Font("Segoe UI", 12, [System.Drawing.FontStyle]::Bold)
$outputLabel.Location = New-Object System.Drawing.Point(35, 440)
$outputLabel.Size = New-Object System.Drawing.Size(300, 30)
$form.Controls.Add($outputLabel)

$outputBox = New-Object System.Windows.Forms.TextBox
$outputBox.Location = New-Object System.Drawing.Point(35, 475)
$outputBox.Size = New-Object System.Drawing.Size(775, 110)
$outputBox.Multiline = $true
$outputBox.ReadOnly = $true
$outputBox.ScrollBars = "Vertical"
$outputBox.Font = New-Object System.Drawing.Font("Consolas", 11)
$form.Controls.Add($outputBox)

$statusLabel = New-Object System.Windows.Forms.Label
$statusLabel.Text = "Status: Ready"
$statusLabel.Location = New-Object System.Drawing.Point(35, 600)
$statusLabel.Size = New-Object System.Drawing.Size(500, 30)
$statusLabel.ForeColor = [System.Drawing.Color]::DarkSlateGray
$form.Controls.Add($statusLabel)

$compactButton = New-Object System.Windows.Forms.Button
$compactButton.Text = "COMPACT"
$compactButton.Location = New-Object System.Drawing.Point(560, 595)
$compactButton.Size = New-Object System.Drawing.Size(250, 45)
$compactButton.BackColor = [System.Drawing.Color]::FromArgb(20, 105, 145)
$compactButton.ForeColor = [System.Drawing.Color]::White
$compactButton.FlatStyle = "Flat"
$compactButton.Font = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Bold)
$form.Controls.Add($compactButton)

$records = New-Object System.Collections.ArrayList

$addButton.Add_Click({
    $key = $keyBox.Text.Trim()
    $value = $valueBox.Text.Trim()

    if ([string]::IsNullOrWhiteSpace($key) -or
        [string]::IsNullOrWhiteSpace($value)) {
        [System.Windows.Forms.MessageBox]::Show(
            "Please enter both a key and a value.",
            "Missing Data",
            "OK",
            "Warning"
        )
        return
    }

    if ($key.Contains("=") -or $key.Contains("`n") -or
        $value.Contains("`n")) {
        [System.Windows.Forms.MessageBox]::Show(
            "Keys cannot contain '=' or line breaks.",
            "Invalid Input",
            "OK",
            "Warning"
        )
        return
    }

    if ($key.Length -ge 50 -or $value.Length -ge 100) {
        [System.Windows.Forms.MessageBox]::Show(
            "Key must be shorter than 50 characters and value shorter than 100 characters.",
            "Input Too Long",
            "OK",
            "Warning"
        )
        return
    }

    [void]$records.Add("$key=$value")
    [void]$recordsList.Items.Add("$key=$value")

    $keyBox.Clear()
    $valueBox.Clear()
    $keyBox.Focus()

    $outputBox.Clear()
    $statusLabel.Text = "Status: Record added successfully"
})

$compactButton.Add_Click({
    if ($records.Count -eq 0) {
        [System.Windows.Forms.MessageBox]::Show(
            "Please add at least one record first.",
            "No Records",
            "OK",
            "Warning"
        )
        return
    }

    if (-not (Test-Path $exe)) {
        [System.Windows.Forms.MessageBox]::Show(
            "main.exe was not found. Compile main.c first.",
            "Missing C Program",
            "OK",
            "Error"
        )
        return
    }

    try {
        $inputPath = Join-Path $folder "log.txt"
        $outputPath = Join-Path $folder "compacted.txt"

        $encoding = New-Object System.Text.UTF8Encoding($false)
        [System.IO.File]::WriteAllLines(
            $inputPath,
            [string[]]$records.ToArray(),
            $encoding
        )

        Push-Location $folder
        try {
            & $exe
            $exitCode = $LASTEXITCODE
        }
        finally {
            Pop-Location
        }

        if ($exitCode -ne 0 -or -not (Test-Path $outputPath)) {
            throw "The C program could not compact the input records."
        }

        $result = [System.IO.File]::ReadAllText($outputPath)
        $outputBox.Text = $result
        $statusLabel.Text = "Status: Compaction completed successfully!"
        $statusLabel.ForeColor = [System.Drawing.Color]::DarkGreen
    }
    catch {
        $statusLabel.Text = "Status: Compaction failed"
        [System.Windows.Forms.MessageBox]::Show(
            $_.Exception.Message,
            "Error",
            "OK",
            "Error"
        )
    }
})

[void]$form.ShowDialog()
