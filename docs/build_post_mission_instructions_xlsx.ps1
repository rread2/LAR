$ErrorActionPreference = "Stop"
$outPath = Join-Path $PSScriptRoot "post_mission_event_instructions.xlsx"
$na = "N/A"

$overviews = @(
    @("Suppressor", "5-10", "The Envelope Winner chooses a player who cannot fail the mission during the first 30 seconds of each mission (hunter activation has no effect on them until 30 seconds have passed). This lasts for the rest of the full game.", "Winner name replaces Envelope Winner in display."),
    @("Blackmail", "5-10", "The Envelope Winner gains a one-time ability to take the Captain title in a future round lobby before a mission starts. Additional instructions are shown only to them.", ""),
    @("No Confidence", "5-10", "The Envelope Winner chooses First Pick, who must vote before anyone else for the rest of this full game. Their first vote in each voting round is revealed to all players.", ""),
    @("Recount", "5-10", "The Envelope Winner gains a one-time ability to overturn a passed crew vote from Vote Results, sending everyone back to the round lobby and counting it as a failed vote. Additional instructions are shown only to them.", ""),
    @("Cloak", "5-10", "The Envelope Winner assigns the Cloak to another player. That player may press K once during a mission to reduce their strikes by 1; five extra flying guards spawn and the Cloak is spent for the rest of the full game.", ""),
    @("Mysterious Device", "5-10", "The Envelope Winner chooses another player, then chooses whether to increase or decrease that player movement speed by 15% for the rest of the full game.", ""),
    @("Lab Test", "7-10", "The Envelope Winner picks a player, who picks another player. The second pick privately learns whether the first pick is Human or Hybrid.", ""),
    @("Interrogation", "7-10", "The Envelope Winner picks First Pick, who chooses Second Pick from two candidates. First Pick privately learns whether Second Pick is Human or Hybrid.", ""),
    @("Confide", "7-10", "The Envelope Winner picks First Pick, who privately learns whether the Envelope Winner is Human or Hybrid.", "")
)

$instructions = @(
    @("Suppressor", "1", "Picking", "Envelope Winner", "Phase", "You are the Envelope Winner. Choose a player, then Confirm.", "Yes", ""),
    @("Suppressor", "1", "Picking", "Everyone else", "Phase", "Waiting for [Winner] (Envelope Winner) to choose a player.", "No", "[Winner] = envelope winner display name."),
    @("Suppressor", "2", "Done", "Everyone", "Phase", "[First Pick] is Suppressed. Waiting for the Captain to continue.", "No", "Alternate if no pick stored: Suppressor choice is set. Waiting for the Captain to continue."),

    @("Blackmail", $na, "Passive", "Envelope Winner", "Status", "Blackmail: You may become Captain before a mission starts. In a future round lobby, use Take the Captain Title once - then you are Captain for that round. This ability is then spent.", "No", "Placeholder until synced: You are the Envelope Winner. A private Blackmail instruction will appear here."),
    @("Blackmail", $na, "Passive", "Everyone else", "Status", "Waiting for [Winner] (Envelope Winner) to finish Blackmail.", "No", ""),

    @("No Confidence", "1", "Picking First Pick", "Envelope Winner", "Phase", "You are the Envelope Winner. Choose who will be First Pick, then Confirm.", "Yes", ""),
    @("No Confidence", "1", "Picking First Pick", "Everyone else", "Phase", "Waiting for [Winner] (Envelope Winner) to choose First Pick.", "No", ""),
    @("No Confidence", "2", "Done", "Everyone", "Phase", "[First Pick] is First Pick. Waiting for the Captain to continue.", "No", "Alternate: First Pick is set. Waiting for the Captain to continue."),

    @("Recount", $na, "Passive", "Envelope Winner", "Status", "Recount: If the crew vote passes, you may overturn it once from Vote Results using Overturn Vote. Everyone returns to the round lobby and that counts as a failed vote. This ability is then spent.", "No", "If already used: Recount: You have already used Overturn Vote. This ability is spent for the rest of the game."),
    @("Recount", $na, "Passive", "Everyone else", "Status", "Waiting for [Winner] (Envelope Winner) to finish Recount.", "No", ""),

    @("Cloak", "1", "Assigning", "Envelope Winner", "Status", "Cloak: Choose another player to receive the Cloak. They may press K during a mission once to reduce their strike count by 1; when they do, five extra flying guards spawn immediately and the Cloak power is spent for the rest of this full game session. The Captain cannot continue until you choose.", "No", "Private message to envelope winner."),
    @("Cloak", "1", "Assigning", "Envelope Winner", "Phase", "Choose another player to receive the Cloak, then Confirm.", "Yes", ""),
    @("Cloak", "1", "Assigning", "Everyone else", "Phase", "Waiting for [Winner] (Envelope Winner) to assign the Cloak.", "No", ""),
    @("Cloak", "2", "Done", "Everyone", "Phase", "[Recipient] has the Cloak. Waiting for the Captain to continue.", "No", "Alternate: Cloak assignment is complete. Waiting for the Captain to continue."),

    @("Mysterious Device", "1", "Pick target", "Envelope Winner", "Status", "Mysterious Device: Choose one other player as First Pick, then choose whether to increase or decrease their movement speed by 15% for the rest of this full game session. The Captain cannot continue until both choices are locked in.", "No", "Private message to envelope winner."),
    @("Mysterious Device", "1", "Pick target", "Envelope Winner", "Phase", "Choose another player as First Pick, then Confirm.", "Yes", ""),
    @("Mysterious Device", "1", "Pick target", "Everyone else", "Phase", "Waiting for [Winner] (Envelope Winner) to choose First Pick.", "No", ""),
    @("Mysterious Device", "2", "Increase/decrease", "Envelope Winner", "Phase", "First Pick is [First Pick]. Choose whether to increase or decrease their movement speed by 15% for the rest of this full game.", "Direction buttons", ""),
    @("Mysterious Device", "2", "Increase/decrease", "Everyone else", "Phase", "Waiting for [Winner] to choose increase or decrease for [First Pick].", "No", ""),
    @("Mysterious Device", "3", "Done", "Everyone", "Phase", "Mysterious Device: [First Pick] movement speed was [increased/decreased] by 15% for the rest of this full game.", "No", "Alternate: Mysterious Device is complete. Waiting for the Captain to continue."),

    @("Lab Test", "1", "Envelope pick", "Envelope Winner", "Phase", "You are the Envelope Winner. Choose one player, then Confirm.", "Yes", ""),
    @("Lab Test", "1", "Envelope pick", "Everyone else", "Phase", "Waiting for [Winner] (Envelope Winner) to choose one player for Lab Test.", "No", ""),
    @("Lab Test", "2", "First pick chooses", "First Pick", "Phase", "You were selected. Choose another player, then Confirm.", "Yes", ""),
    @("Lab Test", "2", "First pick chooses", "Everyone else", "Phase", "Waiting for [First Pick] to choose another player for Lab Test.", "No", ""),
    @("Lab Test", "3", "Reveal", "Second Pick", "Status", "Lab result: [First Pick] is a [Human/Hybrid].", "No", "Private reveal only to Second Pick."),
    @("Lab Test", "3", "Reveal", "Second Pick", "Phase", "You were chosen as the final subject. The line below is shown only to you.", "No", ""),
    @("Lab Test", "3", "Reveal", "Everyone else", "Phase", "Lab Test is complete. Waiting for the Captain to continue.", "No", ""),

    @("Interrogation", "1", "Envelope pick", "Envelope Winner", "Phase", "You are the Envelope Winner. Choose First Pick, then Confirm.", "Yes", ""),
    @("Interrogation", "1", "Envelope pick", "Everyone else", "Phase", "Waiting for [Winner] (Envelope Winner) to choose First Pick for Interrogation.", "No", ""),
    @("Interrogation", "2", "First pick chooses", "First Pick", "Phase", "You are First Pick. Choose Second Pick from the two players below, then Confirm.", "Yes (2 candidates)", ""),
    @("Interrogation", "2", "First pick chooses", "Everyone else", "Phase", "Waiting for [First Pick] (First Pick) to choose Second Pick for Interrogation.", "No", ""),
    @("Interrogation", "3", "Reveal", "First Pick", "Status", "Interrogation result: [Second Pick] is a [Human/Hybrid].", "No", "Private reveal only to First Pick."),
    @("Interrogation", "3", "Reveal", "First Pick", "Phase", "You were First Pick. The line below is shown only to you.", "No", ""),
    @("Interrogation", "3", "Reveal", "Everyone else", "Phase", "Interrogation is complete. Waiting for the Captain to continue.", "No", ""),

    @("Confide", "1", "Envelope pick", "Envelope Winner", "Phase", "You are the Envelope Winner. Choose First Pick, then Confirm.", "Yes", ""),
    @("Confide", "1", "Envelope pick", "Everyone else", "Phase", "Waiting for [Winner] (Envelope Winner) to choose First Pick for Confide.", "No", ""),
    @("Confide", "2", "Reveal", "First Pick", "Status", "Confide: the Envelope Winner ([Winner]) is a [Human/Hybrid].", "No", "Private reveal only to First Pick."),
    @("Confide", "2", "Reveal", "First Pick", "Phase", "You are First Pick. The line below is shown only to you.", "No", ""),
    @("Confide", "2", "Reveal", "Everyone else", "Phase", "Confide is complete. Waiting for the Captain to continue.", "No", ""),

    @("(All events)", $na, "Footer", "Captain (can continue)", "Footer", "Continue to the round lobby when ready.", "No", "Right column StatusLabel."),
    @("(All events)", $na, "Footer", "Captain (blocked)", "Footer", "Resolve the open items before continuing.", "No", "Right column StatusLabel."),
    @("(All events)", $na, "Footer", "Non-captain", "Footer", "Waiting for the Captain to continue.", "No", "Right column StatusLabel."),

    @("(No event)", $na, $na, "Everyone", "Overview", "No event was selected for this visit.", "No", "When 5-10 players but no event drawn.")
)

$excel = New-Object -ComObject Excel.Application
$excel.Visible = $false
$excel.DisplayAlerts = $false
try {
    $wb = $excel.Workbooks.Add()

    while ($wb.Worksheets.Count -gt 1) {
        $wb.Worksheets.Item($wb.Worksheets.Count).Delete()
    }

    $ws1 = $wb.Worksheets.Item(1)
    $ws1.Name = "Public Overviews"
    $headers1 = @("Event", "Player Count", "Overview Text", "Notes")
    for ($c = 0; $c -lt $headers1.Count; $c++) {
        $ws1.Cells.Item(1, $c + 1).Value2 = $headers1[$c]
        $ws1.Cells.Item(1, $c + 1).Font.Bold = $true
    }
    for ($r = 0; $r -lt $overviews.Count; $r++) {
        for ($c = 0; $c -lt $overviews[$r].Count; $c++) {
            $ws1.Cells.Item($r + 2, $c + 1).Value2 = $overviews[$r][$c]
        }
    }
    $ws1.Columns.Item("A").ColumnWidth = 18
    $ws1.Columns.Item("B").ColumnWidth = 12
    $ws1.Columns.Item("C").ColumnWidth = 90
    $ws1.Columns.Item("D").ColumnWidth = 40
    $ws1.Rows.Item(1).AutoFilter() | Out-Null

    $ws2 = $wb.Worksheets.Add([System.Reflection.Missing]::Value, $wb.Worksheets.Item($wb.Worksheets.Count))
    $ws2.Name = "Phase Instructions"
    $headers2 = @("Event", "Phase #", "Phase Name", "Role", "Block Type", "Instruction Text", "UI Controls", "Notes")
    for ($c = 0; $c -lt $headers2.Count; $c++) {
        $ws2.Cells.Item(1, $c + 1).Value2 = $headers2[$c]
        $ws2.Cells.Item(1, $c + 1).Font.Bold = $true
    }
    for ($r = 0; $r -lt $instructions.Count; $r++) {
        for ($c = 0; $c -lt $instructions[$r].Count; $c++) {
            $ws2.Cells.Item($r + 2, $c + 1).Value2 = $instructions[$r][$c]
        }
    }
    $ws2.Columns.Item("A").ColumnWidth = 18
    $ws2.Columns.Item("B").ColumnWidth = 8
    $ws2.Columns.Item("C").ColumnWidth = 18
    $ws2.Columns.Item("D").ColumnWidth = 18
    $ws2.Columns.Item("E").ColumnWidth = 12
    $ws2.Columns.Item("F").ColumnWidth = 90
    $ws2.Columns.Item("G").ColumnWidth = 14
    $ws2.Columns.Item("H").ColumnWidth = 40
    $ws2.Rows.Item(1).AutoFilter() | Out-Null

    $ws3 = $wb.Worksheets.Add([System.Reflection.Missing]::Value, $wb.Worksheets.Item($wb.Worksheets.Count))
    $ws3.Name = "How to use"
    $readme = @(
        "Post-mission event instructions - editing guide",
        "",
        "Sheet Public Overviews: One row per event. Overview is shown to ALL players at the top of the center column.",
        "Winner display name replaces The Envelope Winner and Envelope Winner in overview text at runtime.",
        "",
        "Sheet Phase Instructions: One row per role per phase (or passive event).",
        "Block Type:",
        "  Overview - public event description (usually only on Public Overviews sheet)",
        "  Status - private winner text or waiting line (second block in center column)",
        "  Phase - action/waiting instructions (third block in center column)",
        "  Footer - right-column captain/status line",
        "",
        "Placeholders: [Winner], [First Pick], [Second Pick], [Recipient], [Human/Hybrid], [increased/decreased]",
        "",
        "After editing, send this file back to apply changes to the game."
    )
    for ($i = 0; $i -lt $readme.Count; $i++) {
        $ws3.Cells.Item($i + 1, 1).Value2 = $readme[$i]
        if ($i -eq 0) { $ws3.Cells.Item($i + 1, 1).Font.Bold = $true }
    }
    $ws3.Columns.Item("A").ColumnWidth = 100

    if (Test-Path $outPath) { Remove-Item $outPath -Force }
    $wb.SaveAs($outPath, 51)
    $wb.Close($false)
    Write-Output "Created: $outPath"
}
finally {
    $excel.Quit()
    [System.Runtime.Interopservices.Marshal]::ReleaseComObject($excel) | Out-Null
    [GC]::Collect()
    [GC]::WaitForPendingFinalizers()
}
