Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$form = New-Object Windows.Forms.Form
$form.Text = '深空渡 API Key 设置'
$form.StartPosition = 'CenterScreen'
$form.ClientSize = New-Object Drawing.Size(460, 140)
$form.FormBorderStyle = 'FixedDialog'
$form.MaximizeBox = $false
$form.MinimizeBox = $false
$form.TopMost = $true

$label = New-Object Windows.Forms.Label
$label.Text = '请粘贴你的深空渡 API Key（以 skd- 开头）：'
$label.Location = New-Object Drawing.Point(16, 16)
$label.AutoSize = $true

$inputBox = New-Object Windows.Forms.TextBox
$inputBox.Location = New-Object Drawing.Point(16, 44)
$inputBox.Width = 428
$inputBox.UseSystemPasswordChar = $true

$save = New-Object Windows.Forms.Button
$save.Text = '保存'
$save.Location = New-Object Drawing.Point(364, 86)
$save.Width = 80
$save.Add_Click({
    $key = $inputBox.Text.Trim()
    if ([string]::IsNullOrWhiteSpace($key)) {
        [void][Windows.Forms.MessageBox]::Show('请先粘贴 API Key。', '深空渡')
        return
    }
    if (-not $key.StartsWith('skd-')) {
        $confirm = [Windows.Forms.MessageBox]::Show(
            '深空渡 API Key 通常以 skd- 开头，确定要保存当前内容吗？',
            '深空渡',
            [Windows.Forms.MessageBoxButtons]::YesNo,
            [Windows.Forms.MessageBoxIcon]::Warning
        )
        if ($confirm -ne [Windows.Forms.DialogResult]::Yes) {
            return
        }
    }
    try {
        [Environment]::SetEnvironmentVariable('SHENKONGDU_API_KEY', $key, 'User')
        if ([string]::IsNullOrWhiteSpace([Environment]::GetEnvironmentVariable('SHENKONGDU_API_KEY', 'User'))) {
            throw 'Save failed.'
        }
        $inputBox.Clear()
        [void][Windows.Forms.MessageBox]::Show('已保存！请完全退出并重启 Codex，然后继续。', '深空渡')
        $form.Close()
    } catch {
        [void][Windows.Forms.MessageBox]::Show('写入 Windows 用户环境变量失败，请改用 cmd 执行 setx 命令。', '深空渡')
    }
})

$form.Controls.AddRange(@($label, $inputBox, $save))
$form.AcceptButton = $save
$form.Add_Shown({ $inputBox.Focus() })
[void]$form.ShowDialog()