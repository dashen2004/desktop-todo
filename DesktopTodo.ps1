Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[Windows.Forms.Application]::EnableVisualStyles()

$mutex = [Threading.Mutex]::new($false, 'Local\DesktopTodoPad')
try {
    try { $ownsMutex = $mutex.WaitOne(0) }
    catch [Threading.AbandonedMutexException] { $ownsMutex = $true }
    if (-not $ownsMutex) { return }

    $file = Join-Path $PSScriptRoot '待办.txt'
    $encoding = [Text.UTF8Encoding]::new($false)
    $form = [Windows.Forms.Form]::new()
    $form.Text = '桌面待办'
    $form.Size = [Drawing.Size]::new(570, 470)
    $form.MinimumSize = [Drawing.Size]::new(360, 285)
    $form.StartPosition = 'Manual'
    $form.TopMost = $true
    $form.Add_Load({
        $area = [Windows.Forms.Screen]::PrimaryScreen.WorkingArea
        $margin = 16
        $form.Location = [Drawing.Point]::new(
            [Math]::Max($area.Left, $area.Right - $form.Width - $margin),
            $area.Top + $margin
        )
    })
    $form.Font = [Drawing.Font]::new('Microsoft YaHei UI', 11)
    $form.BackColor = [Drawing.ColorTranslator]::FromHtml('#F2F5FA')
    $form.Padding = [Windows.Forms.Padding]::new(16)

    $bar = [Windows.Forms.FlowLayoutPanel]::new()
    $bar.Dock = 'Top'
    $bar.Height = 46

    $add = [Windows.Forms.Button]::new()
    $add.Text = '+ 添加'
    $add.Size = [Drawing.Size]::new(95, 34)
    $add.FlatStyle = 'Flat'
    $add.FlatAppearance.BorderSize = 0
    $add.BackColor = [Drawing.ColorTranslator]::FromHtml('#2457BB')
    $add.ForeColor = [Drawing.Color]::White
    $bar.Controls.Add($add)

    $hint = [Windows.Forms.Label]::new()
    $hint.Text = '点击文字编辑，按住左侧编号拖动排序'
    $hint.Dock = 'Bottom'
    $hint.Height = 29
    $hint.TextAlign = 'BottomLeft'
    $hint.ForeColor = [Drawing.ColorTranslator]::FromHtml('#536279')

    $grid = [Windows.Forms.DataGridView]::new()
    $grid.Dock = 'Fill'
    $grid.BackgroundColor = [Drawing.Color]::White
    $grid.BorderStyle = 'None'
    $grid.GridColor = [Drawing.ColorTranslator]::FromHtml('#DAE2EF')
    $grid.CellBorderStyle = 'SingleHorizontal'
    $grid.ColumnHeadersVisible = $false
    $grid.RowHeadersVisible = $false
    $grid.AllowUserToResizeColumns = $false
    $grid.AllowUserToAddRows = $false
    $grid.AllowUserToDeleteRows = $false
    $grid.AllowUserToResizeRows = $false
    $grid.AllowDrop = $true
    $grid.MultiSelect = $false
    $grid.SelectionMode = 'CellSelect'
    $grid.EditMode = 'EditOnEnter'
    $grid.AutoSizeColumnsMode = 'Fill'
    $grid.RowTemplate.Height = 38
    $grid.DefaultCellStyle.Padding = [Windows.Forms.Padding]::new(8, 0, 8, 0)
    $grid.DefaultCellStyle.ForeColor = [Drawing.ColorTranslator]::FromHtml('#16253D')
    $grid.DefaultCellStyle.SelectionForeColor = $grid.DefaultCellStyle.ForeColor
    $grid.DefaultCellStyle.SelectionBackColor = [Drawing.ColorTranslator]::FromHtml('#DCEAFF')
    $grid.AlternatingRowsDefaultCellStyle.BackColor = [Drawing.ColorTranslator]::FromHtml('#F7F9FE')
    [void]$grid.Columns.Add('Task', '待办')
    $grid.Columns[0].SortMode = 'NotSortable'

    $number = [Windows.Forms.DataGridViewTextBoxColumn]::new()
    $number.Name = 'Number'
    $number.ReadOnly = $true
    $number.SortMode = 'NotSortable'
    $number.AutoSizeMode = 'None'
    $number.Width = 54
    $number.DefaultCellStyle.Alignment = 'MiddleCenter'
    [void]$grid.Columns.Add($number)
    $number.DisplayIndex = 0

    $remove = [Windows.Forms.DataGridViewButtonColumn]::new()
    $remove.Name = 'Remove'
    $remove.Text = '删除'
    $remove.UseColumnTextForButtonValue = $true
    $remove.AutoSizeMode = 'None'
    $remove.Width = 76
    $remove.FlatStyle = 'Flat'
    $remove.DefaultCellStyle.Padding = [Windows.Forms.Padding]::new(5, 4, 5, 4)
    $remove.DefaultCellStyle.ForeColor = [Drawing.ColorTranslator]::FromHtml('#A33B43')
    [void]$grid.Columns.Add($remove)
    $form.Controls.Add($grid)
    $form.Controls.Add($hint)
    $form.Controls.Add($bar)

    $state = @{ Saved = ''; Editor = $null; DragRow = -1; Origin = [Drawing.Point]::Empty; Ready = $false }
    $timer = [Windows.Forms.Timer]::new()
    $timer.Interval = 400

    function Update-Numbers {
        foreach ($row in $grid.Rows) { $row.Cells['Number'].Value = [string]($row.Index + 1) }
    }

    function Save-Todo {
        if (-not $state.Ready) { return }
        $lines = foreach ($row in $grid.Rows) {
            if ($grid.IsCurrentCellInEditMode -and $row.Index -eq $grid.CurrentCell.RowIndex -and $null -ne $state.Editor) {
                $state.Editor.Text
            } else {
                [string]$row.Cells[0].Value
            }
        }
        $content = $lines -join [Environment]::NewLine
        if ($content -ceq $state.Saved) { return }
        try {
            $temp = Join-Path $PSScriptRoot '待办.tmp'
            [IO.File]::WriteAllText($temp, $content, $encoding)
            [IO.File]::Replace($temp, $file, [NullString]::Value)
            $state.Saved = $content
            $form.Text = '桌面待办'
        } catch {
            $form.Text = '桌面待办 · 保存失败'
        }
    }

    try {
        if (-not [IO.File]::Exists($file)) { [IO.File]::WriteAllText($file, '', $encoding) }
        $state.Saved = [IO.File]::ReadAllText($file)
        foreach ($line in [IO.File]::ReadAllLines($file)) {
            [void]$grid.Rows.Add([object[]]@($line))
        }
        Update-Numbers
        $state.Ready = $true
    } catch {
        $grid.ReadOnly = $true
        $grid.AllowDrop = $false
        $add.Enabled = $false
        $form.Text = '桌面待办 · 无法打开待办.txt'
    }

    $onEdit = [EventHandler]{
        $timer.Stop()
        $timer.Start()
    }
    $grid.Add_EditingControlShowing({
        param($sender, $eventArgs)
        if ($null -ne $state.Editor) { $state.Editor.Remove_TextChanged($onEdit) }
        $state.Editor = $eventArgs.Control
        $state.Editor.Add_TextChanged($onEdit)
    })
    $grid.Add_CellEndEdit({ Save-Todo })
    $timer.Add_Tick({
        $timer.Stop()
        Save-Todo
    })

    $add.Add_Click({
        [void]$grid.EndEdit()
        $index = $grid.Rows.Add([object[]]@(''))
        Update-Numbers
        $grid.CurrentCell = $grid.Rows[$index].Cells[0]
        $grid.Focus()
        [void]$grid.BeginEdit($false)
    })
    $grid.Add_CellContentClick({
        param($sender, $eventArgs)
        if (-not $state.Ready -or $eventArgs.RowIndex -lt 0 -or $eventArgs.ColumnIndex -ne $remove.Index) { return }
        $index = $eventArgs.RowIndex
        [void]$grid.EndEdit()
        $grid.Rows.RemoveAt($index)
        Update-Numbers
        Save-Todo
    })

    $grid.Add_MouseDown({
        param($sender, $eventArgs)
        $hit = $grid.HitTest($eventArgs.X, $eventArgs.Y)
        $state.DragRow = -1
        if ($state.Ready -and $eventArgs.Button -eq 'Left' -and $hit.Type -eq 'Cell' -and $hit.ColumnIndex -eq $number.Index) {
            $state.DragRow = $hit.RowIndex
            $state.Origin = $eventArgs.Location
        }
    })
    $grid.Add_MouseMove({
        param($sender, $eventArgs)
        if ($state.DragRow -lt 0 -or $eventArgs.Button -ne 'Left') { return }
        if ([Math]::Abs($eventArgs.Y - $state.Origin.Y) -lt 5) { return }
        [void]$grid.EndEdit()
        [void]$grid.DoDragDrop([string]$state.DragRow, 'Move')
        $state.DragRow = -1
    })
    $grid.Add_DragOver({
        param($sender, $eventArgs)
        $point = $grid.PointToClient([Drawing.Point]::new($eventArgs.X, $eventArgs.Y))
        $hit = $grid.HitTest($point.X, $point.Y)
        if ($state.DragRow -ge 0 -and $hit.RowIndex -ge 0) {
            $eventArgs.Effect = 'Move'
            $grid.Rows[$hit.RowIndex].Selected = $true
        } else {
            $eventArgs.Effect = 'None'
        }
    })
    $grid.Add_DragDrop({
        param($sender, $eventArgs)
        $point = $grid.PointToClient([Drawing.Point]::new($eventArgs.X, $eventArgs.Y))
        $to = $grid.HitTest($point.X, $point.Y).RowIndex
        $from = $state.DragRow
        if ($from -lt 0 -or $to -lt 0 -or $from -eq $to) { return }
        [void]$grid.EndEdit()
        $value = [string]$grid.Rows[$from].Cells[0].Value
        $grid.Rows.RemoveAt($from)
        $grid.Rows.Insert($to, [object[]]@($value))
        Update-Numbers
        $grid.CurrentCell = $grid.Rows[$to].Cells[0]
        Save-Todo
    })

    $form.Add_FormClosing({
        param($sender, $eventArgs)
        [void]$grid.EndEdit()
        $timer.Stop()
        Save-Todo
        if ($form.Text.EndsWith('保存失败') -and $eventArgs.CloseReason -eq 'UserClosing') {
            $eventArgs.Cancel = $true
            [void][Windows.Forms.MessageBox]::Show($form, '待办.txt 保存失败。请检查文件是否被占用，然后重试。')
        }
    })
    try { [Windows.Forms.Application]::Run($form) }
    finally {
        $timer.Dispose()
        $form.Dispose()
    }
} finally {
    if ($ownsMutex) { $mutex.ReleaseMutex() }
    $mutex.Dispose()
}