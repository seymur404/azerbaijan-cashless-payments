# Reads the CBAR Excel files in data/raw and writes:
#   data/clean/*.csv            tidy tables (one row per month / region)
#   sql/01_create_and_load.sql  the same tables as CREATE + INSERT statements
# Also checks the result against the totals published in the source files.
# Run: powershell -ExecutionPolicy Bypass -File scripts/clean_data.ps1

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$root  = Split-Path $PSScriptRoot -Parent
$raw   = Join-Path $root 'data\raw'
$clean = Join-Path $root 'data\clean'
$sqlDir = Join-Path $root 'sql'
New-Item -ItemType Directory -Force $clean, $sqlDir | Out-Null
$inv = [Globalization.CultureInfo]::InvariantCulture

function Read-Xml($zip, $name) {
    $reader = New-Object IO.StreamReader($zip.GetEntry($name).Open(), [Text.Encoding]::UTF8)
    $doc = New-Object Xml.XmlDocument
    $doc.XmlResolver = $null
    $doc.LoadXml($reader.ReadToEnd())
    $reader.Close()
    return , $doc
}

# Returns the first sheet as a list of rows; each row is a hashtable: column letter -> text
function Read-Sheet($path) {
    $zip = [IO.Compression.ZipFile]::OpenRead($path)
    try {
        $strings = @((Read-Xml $zip 'xl/sharedStrings.xml').DocumentElement.ChildNodes | ForEach-Object {
            (@($_.SelectNodes(".//*[local-name()='t']") | ForEach-Object { $_.InnerText }) -join '')
        })
        $sheetName = ($zip.Entries | Where-Object { $_.FullName -match '^xl/worksheets/sheet\d+\.xml$' } |
            Sort-Object FullName | Select-Object -First 1).FullName
        $sheet = Read-Xml $zip $sheetName
        foreach ($row in $sheet.SelectNodes("//*[local-name()='sheetData']/*[local-name()='row']")) {
            $cells = @{}
            foreach ($c in $row.ChildNodes) {
                $v = $c.SelectSingleNode("*[local-name()='v']")
                if ($null -eq $v) { continue }
                $text = $v.InnerText
                if ($c.GetAttribute('t') -eq 's') { $text = $strings[[int]$text] }
                $cells[($c.GetAttribute('r') -replace '\d', '')] = $text.Trim()
            }
            $cells
        }
    } finally { $zip.Dispose() }
}

function Get-Number($text) {
    $n = 0.0
    if ($text -and [double]::TryParse($text, [Globalization.NumberStyles]::Float, $inv, [ref]$n)) { return [math]::Round($n, 3) }
    return $null   # missing stays missing, it is not turned into 0
}

# Splits yearly summary rows from monthly rows and builds a real date for each month
function Convert-TimeSeries($rows, $map) {
    $year = $null; $monthly = @(); $annual = @{}
    foreach ($r in $rows) {
        $label = $r['A']
        if ($label -notmatch '^\d{1,4}$') { continue }
        $isYear = $label.Length -eq 4
        if ($isYear) { $year = $label }
        $o = [ordered]@{ month = $null }
        if (-not $isYear) { $o.month = '{0}-{1:00}-01' -f $year, [int]$label }
        foreach ($k in $map.Keys) { $o[$k] = Get-Number $r[$map[$k]] }
        if ($isYear) { $annual[$year] = [pscustomobject]$o } else { $monthly += [pscustomobject]$o }
    }
    return @{ monthly = $monthly; annual = $annual }
}

# _k = thousand, _mln = million AZN
$cardMap = [ordered]@{
    cards_total_k = 'B'; cards_contactless_k = 'C'; cards_social_k = 'D'; cards_salary_k = 'E'
    cards_other_debit_k = 'F'; cards_credit_k = 'G'
    cash_atm_count_k = 'J'; cash_atm_mln = 'K'; cash_pos_count_k = 'L'; cash_pos_mln = 'M'
    noncash_atm_count_k = 'N'; noncash_atm_mln = 'O'; noncash_pos_count_k = 'P'; noncash_pos_mln = 'Q'
    pos_contactless_count_k = 'R'; pos_contactless_mln = 'S'
    online_count_k = 'T'; online_mln = 'U'
    online_goods_count_k = 'V'; online_goods_mln = 'W'
    online_services_count_k = 'X'; online_services_mln = 'Y'
    online_transfer_count_k = 'Z'; online_transfer_mln = 'AA'
    noncash_kiosk_count_k = 'AB'; noncash_kiosk_mln = 'AC'
}
$termMap = [ordered]@{
    atm = 'B'; atm_baku = 'C'; atm_regions = 'D'; pos = 'E'; pos_contactless = 'F'
    pos_retail = 'G'; pos_retail_baku = 'H'; pos_baku = 'I'; pos_regions = 'J'
    kiosk = 'K'; kiosk_baku = 'L'; kiosk_regions = 'M'
}
$cards = Convert-TimeSeries (Read-Sheet (Join-Path $raw 'kart_emeliyyatlari.xlsx')) $cardMap
$terms = Convert-TimeSeries (Read-Sheet (Join-Path $raw 'odenis_sebekesi_1.xlsx')) $termMap

$regionRows = @(Read-Sheet (Join-Path $raw 'odenis_sebekesi_2.xlsx') | Where-Object { $_['I'] -match 'economic region$|^TOTAL$' })
$regionAll = @($regionRows | ForEach-Object {
    [pscustomobject][ordered]@{
        region = $_['A'] -replace '\s+iqtisadi rayonu$', ''
        region_en = $_['I'] -replace '\s+economic region$', ''
        atm = Get-Number $_['B']; atm_volume_mln = Get-Number $_['C']
        pos = Get-Number $_['D']; pos_contactless = Get-Number $_['E']; pos_volume_mln = Get-Number $_['F']
        kiosk = Get-Number $_['G']; kiosk_volume_mln = Get-Number $_['H']
    }
})
$regionTotal = $regionAll | Where-Object { $_.region_en -eq 'TOTAL' }
$regions = @($regionAll | Where-Object { $_.region_en -ne 'TOTAL' })

# ---------- write CSV and SQL ----------
function Format-Value($v, [bool]$sql) {
    if ($null -eq $v) { if ($sql) { return 'NULL' } else { return '' } }
    if ($v -is [string]) { if ($sql) { return "'" + $v.Replace("'", "''") + "'" } else { return $v } }
    return $v.ToString('0.###', $inv)
}
$tables = [ordered]@{ card_transactions = $cards.monthly; terminals = $terms.monthly; regions_2026_10 = $regions }
$sql = New-Object Collections.Generic.List[string]
$sql.Add('-- Generated by scripts/clean_data.ps1. Source: Central Bank of Azerbaijan, tables 4.3, 4.4, 4.5')
$sql.Add('BEGIN TRANSACTION;')
foreach ($t in $tables.Keys) {
    $data = $tables[$t]
    $cols = @($data[0].PSObject.Properties.Name)
    $csv = @($cols -join ',') + @($data | ForEach-Object { $r = $_; ($cols | ForEach-Object { Format-Value $r.$_ $false }) -join ',' })
    [IO.File]::WriteAllLines((Join-Path $clean "$t.csv"), [string[]]$csv, (New-Object Text.UTF8Encoding($true)))
    $defs = $cols | ForEach-Object {
        if ($_ -in 'month', 'region') { "  $_ TEXT PRIMARY KEY" } elseif ($_ -eq 'region_en') { "  $_ TEXT" } else { "  $_ REAL" } }
    $sql.Add("DROP TABLE IF EXISTS $t;")
    $sql.Add("CREATE TABLE $t (`r`n" + ($defs -join ",`r`n") + "`r`n);")
    foreach ($r in $data) { $sql.Add("INSERT INTO $t VALUES (" + (($cols | ForEach-Object { Format-Value $r.$_ $true }) -join ', ') + ');') }
}
$sql.Add('COMMIT;')
[IO.File]::WriteAllLines((Join-Path $sqlDir '01_create_and_load.sql'), $sql, (New-Object Text.UTF8Encoding($false)))

# ---------- checks ----------
function Show-Check($name, $bad) {
    $bad = @($bad | Where-Object { $_ })
    if ($bad.Count) { "DIFF  $name -> " + (@($bad) -join '; ') } else { "OK    $name" }
}
function Find-Gap($series) {
    $prev = $null
    foreach ($r in $series) {
        $d = [datetime]::ParseExact($r.month, 'yyyy-MM-dd', $inv)
        if ($prev -and $d -ne $prev.AddMonths(1)) { $r.month }
        $prev = $d
    }
}
foreach ($t in $tables.Keys) { "$t : $(@($tables[$t]).Count) rows" }
"cards $($cards.monthly[0].month) .. $($cards.monthly[-1].month); terminals $($terms.monthly[0].month) .. $($terms.monthly[-1].month)"
Show-Check 'cards: no missing months' (Find-Gap $cards.monthly)
Show-Check 'terminals: no missing months' (Find-Gap $terms.monthly)
foreach ($c in 'cash_atm_mln', 'cash_pos_mln', 'noncash_pos_mln', 'online_mln', 'online_transfer_mln', 'noncash_kiosk_mln') {
    $bad = foreach ($y in ($cards.annual.Keys | Sort-Object)) {
        $m = @($cards.monthly | Where-Object { $_.month.StartsWith($y) -and $null -ne $_.$c })
        $a = $cards.annual[$y].$c
        if ($m.Count -eq 12 -and $null -ne $a) {
            $s = ($m | Measure-Object $c -Sum).Sum
            if ([math]::Abs($s - $a) -gt [math]::Max(0.5, 0.001 * $a)) { "$y months=$([math]::Round($s,1)) year=$a" }
        }
    }
    Show-Check "12 months = published year: $c" $bad
}
Show-Check 'online = goods + services + transfers' ($cards.monthly | Where-Object { $null -ne $_.online_transfer_mln -and
    [math]::Abs($_.online_mln - $_.online_goods_mln - $_.online_services_mln - $_.online_transfer_mln) -gt 0.5 } | ForEach-Object { $_.month })
Show-Check 'ATM: Baku + regions = total' ($terms.monthly | Where-Object { $_.atm -ne $_.atm_baku + $_.atm_regions } | ForEach-Object { $_.month })
Show-Check 'POS: Baku + regions = total' ($terms.monthly | Where-Object { $_.pos -ne $_.pos_baku + $_.pos_regions } | ForEach-Object { $_.month })
foreach ($c in 'atm', 'atm_volume_mln', 'pos', 'pos_volume_mln', 'kiosk') {
    $s = ($regions | Measure-Object $c -Sum).Sum
    Show-Check "regions add up to total: $c" $(if ([math]::Abs($s - $regionTotal.$c) -gt 0.05) { "$s vs $($regionTotal.$c)" })
}
