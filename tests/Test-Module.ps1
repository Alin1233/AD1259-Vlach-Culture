<#
.SYNOPSIS
    Offline test suite for the "AD1259 - Vlach Culture" submod.

.DESCRIPTION
    Verifies everything that can be verified without starting the game:

      1. every module file is well-formed XML
      2. SubModule.xml declares every data file, the DLL and its entry type
      3. the generated files are in sync with tools/vlach.config.psd1 (none stale; the
         scripts are ASCII or UTF-8 with BOM)
      4. module XML validates against the game's own XSD schemas (XmlSchemas\)
      5. the XSLT patches, applied to AD1259's real data, change exactly the intended
         settlements / villages / clan / nobles / heroes and nothing else; the new clans
         are consistent (owners, spouses, kingdom)
      6. the settlement selection is complete (no Bulgarian village of a Vlach town missed)
      7. every id referenced by the module (XML and XSLT) exists in the modlist's data; village
         types, voices, troop groups, traits and banner colours are values the game uses
      8. the culture is complete (culture-keyed equipment twins, names, basic troops, and
         every letter exists in the game fonts)
      9. the troop tree is sane (reachable, levels rise, cavalry has horses)
     10. the DLL registers the culture inside the real AD1259.dll and copies the culture-art
         style on a real Gauntlet brush (run in a child process)
     11. the sources also compile with the .NET Framework compiler (C# 5)
     12. the companions are complete (all backstory strings, sensible gear and skills)
     13. Vlach character-creation texts are complete, valid against v1.5.7, and patched cleanly
     14. custom Vlach character-creation artwork atlas and sprites are valid
     15. custom Vlach cultural traits register and patch cleanly

    Exit code 0 when all checks pass, 1 otherwise.

.PARAMETER ModuleDir
    Assembled module to test (default: out\AD1259_Vlach, as produced by build.ps1).
#>
[CmdletBinding()]
param(
    [string]$GameDir = 'C:\Program Files (x86)\Steam\steamapps\common\Mount & Blade II Bannerlord',
    [string]$ModuleDir
)

Set-StrictMode -Version 2
$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
if (-not $ModuleDir) { $ModuleDir = Join-Path $repo 'out\AD1259_Vlach' }
. (Join-Path $repo 'tools\Common.ps1')

$cfg = Read-VlachConfig -Path (Join-Path $repo 'tools\vlach.config.psd1')
$data = Join-Path $ModuleDir 'ModuleData'
$adDir = Join-Path $GameDir 'Modules\AD1259'
$adData = Join-Path $adDir 'ModuleData'
$gameBin = Join-Path $GameDir 'bin\Win64_Shipping_Client'
$script:failed = 0

function Invoke-Check {
    param([string]$Name, [scriptblock]$Body)
    $problems = @()
    try { $problems = @(& $Body) } catch { $problems = @("exception: $($_.Exception.Message)") }
    $problems = @($problems | Where-Object { $_ })
    if ($problems.Count -eq 0) {
        Write-Host "PASS  $Name" -ForegroundColor Green
    } else {
        $script:failed++
        Write-Host "FAIL  $Name" -ForegroundColor Red
        $problems | Select-Object -First 25 | ForEach-Object { Write-Host "        $_" }
        if ($problems.Count -gt 25) { Write-Host "        ... and $($problems.Count - 25) more" }
    }
}

function Get-XsltIds([string]$Path) {
    $text = [IO.File]::ReadAllText($Path)
    return @([regex]::Matches($text, "@id='([^']+)'") | ForEach-Object { $_.Groups[1].Value } | Select-Object -Unique)
}

function Invoke-Xslt([string]$XsltPath, [System.Xml.XmlDocument]$Source) {
    # (Not named $Input: that is a PowerShell automatic variable.)
    $xslt = New-Object System.Xml.Xsl.XslCompiledTransform
    $xslt.Load($XsltPath)
    $sw = New-Object System.IO.StringWriter
    $writer = [System.Xml.XmlWriter]::Create($sw, $xslt.OutputSettings)
    $xslt.Transform([System.Xml.XPath.IXPathNavigable]$Source, [System.Xml.Xsl.XsltArgumentList]$null, $writer)
    $writer.Close()
    $out = New-Object System.Xml.XmlDocument
    $out.LoadXml($sw.ToString())
    return $out
}

function Merge-Folder([string]$Folder, [string]$Root, [string]$Element) {
    $merged = New-DataDocument -Root $Root
    foreach ($f in Get-ChildItem $Folder -Filter '*.xml' | Sort-Object Name) {
        foreach ($n in (Read-XmlFile $f.FullName).SelectNodes("/$Root/$Element")) {
            [void]$merged.DocumentElement.AppendChild($merged.ImportNode($n, $true))
        }
    }
    return $merged
}

function Compare-Patched {
    <# Compares elements by id before/after a patch. $Expected: id -> @{ attribute = expected value }.
       Listed elements must differ exactly by those attribute values; every other element must be
       unchanged. #>
    param([System.Xml.XmlDocument]$Before, [System.Xml.XmlDocument]$After, [string]$XPath, [hashtable]$Expected)
    # Compared by position: an identity-based XSLT keeps document order, and AD1259 contains a
    # few duplicate ids (e.g. dead_lord_ilkhanate_4), so an id-keyed comparison would be wrong.
    $problems = @()
    $beforeNodes = @($Before.SelectNodes($XPath))
    $afterNodes = @($After.SelectNodes($XPath))
    if ($beforeNodes.Count -ne $afterNodes.Count) { return @("element count changed: $($beforeNodes.Count) -> $($afterNodes.Count)") }
    $seen = @{}
    for ($i = 0; $i -lt $beforeNodes.Count; $i++) {
        $b = $beforeNodes[$i]; $a = $afterNodes[$i]; $id = $b.GetAttribute('id')
        if ($a.GetAttribute('id') -ne $id) { $problems += "element $i is $($a.GetAttribute('id')) after patching, expected $id"; continue }
        if ($Expected.ContainsKey($id)) { $seen[$id] = $true; $problems += Test-OnlyAttributesChanged $b $a $Expected[$id] }
        elseif ($b.OuterXml -ne $a.OuterXml) { $problems += "$id changed but is not part of the design" }
    }
    foreach ($id in $Expected.Keys) { if (-not $seen.ContainsKey($id)) { $problems += "$id not found in AD1259 data" } }
    return $problems
}

function Test-OnlyAttributesChanged($before, $after, [hashtable]$expectedValues) {
    foreach ($attr in @($expectedValues.Keys)) {
        if ($before.GetAttribute($attr) -eq $expectedValues[$attr]) {
            return "$($before.GetAttribute('id')): $attr already had the expected value before patching (test would prove nothing)"
        }
    }
    $problems = @()
    foreach ($attr in $expectedValues.Keys) {
        if ($after.GetAttribute($attr) -ne $expectedValues[$attr]) {
            $problems += "$($before.GetAttribute('id')): $attr is '$($after.GetAttribute($attr))', expected '$($expectedValues[$attr])'"
        }
    }
    $b2 = $before.CloneNode($true)
    foreach ($attr in $expectedValues.Keys) { $b2.SetAttribute($attr, $expectedValues[$attr]) }
    if ($b2.OuterXml -ne $after.OuterXml) { $problems += "$($before.GetAttribute('id')): changed beyond $($expectedValues.Keys -join ', ')" }
    return $problems
}

Write-Host "Testing $ModuleDir"
Write-Host "Against $adDir"
Write-Host ''

# ---------------------------------------------------------------------------------
Invoke-Check '1. Module files are well-formed XML' {
    foreach ($f in @(Get-ChildItem $ModuleDir -Recurse -Include *.xml, *.xslt)) {
        try { [void](Read-XmlFile $f.FullName) } catch { "$($f.Name): $($_.Exception.Message)" }
    }
}

# ---------------------------------------------------------------------------------
Invoke-Check '2. SubModule.xml declares every data file, the DLL and its entry type' {
    $sm = Read-XmlFile (Join-Path $ModuleDir 'SubModule.xml')
    if ($sm.SelectSingleNode('/Module/Id').GetAttribute('value') -ne 'AD1259_Vlach') { 'Id is not AD1259_Vlach' }
    $dep = $sm.SelectSingleNode("/Module/DependedModules/DependedModule[@Id='AD1259']")
    if (-not $dep) { 'AD1259 is not a DependedModule' }
    elseif ($dep.GetAttribute('DependentVersion') -ne $cfg.Ad1259Version) { "DependentVersion is not $($cfg.Ad1259Version)" }
    $harmDep = $sm.SelectSingleNode("/Module/DependedModules/DependedModule[@Id='Bannerlord.Harmony']")
    if (-not $harmDep) { 'Bannerlord.Harmony is not a DependedModule' }
    $declared = @{}
    foreach ($x in $sm.SelectNodes('/Module/Xmls/XmlNode/XmlName')) {
        $p = $x.GetAttribute('path'); $declared["$p.xml"] = $true
        if (-not (Test-Path (Join-Path $data "$p.xml"))) { "declared file missing: $p.xml" }
    }
    foreach ($f in Get-ChildItem $data -Filter *.xml) { if (-not $declared.ContainsKey($f.Name)) { "not declared in SubModule.xml: $($f.Name)" } }
    foreach ($f in Get-ChildItem $data -Filter *.xslt) {
        if (-not $declared.ContainsKey(($f.BaseName + '.xml'))) { "$($f.Name) has no declared .xml of the same name, so the game would never apply it" }
    }
    $sub = $sm.SelectSingleNode('/Module/SubModules/SubModule')
    $dll = Join-Path $ModuleDir ('bin\Win64_Shipping_Client\' + $sub.SelectSingleNode('DLLName').GetAttribute('value'))
    if (-not (Test-Path $dll)) { "DLL missing: $dll" }
    else {
        $typeName = $sub.SelectSingleNode('SubModuleClassType').GetAttribute('value')
        $bytes = [IO.File]::ReadAllBytes($dll)
        $ascii = [Text.Encoding]::ASCII.GetString($bytes)
        foreach ($part in $typeName.Split('.')) { if ($ascii.IndexOf($part) -lt 0) { "entry type part '$part' of $typeName not found in the DLL metadata" } }
    }
}

# ---------------------------------------------------------------------------------
Invoke-Check '3. Generated files are in sync with the config' {
    $tmp = Join-Path ([IO.Path]::GetTempPath()) ('ad1259vlach_gen_' + [guid]::NewGuid().ToString('N'))
    try {
        & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $repo 'tools\Generate-ModuleData.ps1') -GameDir $GameDir -OutDir $tmp | Out-Null
        if ($LASTEXITCODE -ne 0) { 'generator failed' }
        foreach ($f in Get-ChildItem $tmp -Filter 'vlach_generated_*.xml') {
            $mine = Join-Path $data $f.Name
            if (-not (Test-Path $mine)) { "missing in module: $($f.Name)"; continue }
            if ((Get-FileHash $f.FullName).Hash -ne (Get-FileHash $mine).Hash) { "$($f.Name) is out of date: run build.ps1 -Generate" }
        }
        foreach ($f in Get-ChildItem $data -Filter 'vlach_generated_*.xml') {
            if (-not (Test-Path (Join-Path $tmp $f.Name))) { "$($f.Name) is no longer generated: delete it" }
        }
    } finally { if (Test-Path $tmp) { Remove-Item -Recurse -Force $tmp } }
    # Windows PowerShell 5.1 reads a .ps1 without a BOM as ANSI, so a non-ASCII letter in a
    # script would be garbled in the files it writes (and this check could not notice).
    foreach ($f in @(Get-ChildItem (Join-Path $repo 'tools'), (Join-Path $repo 'tests') -Filter *.ps1) + (Get-Item (Join-Path $repo 'build.ps1'))) {
        $bytes = [IO.File]::ReadAllBytes($f.FullName)
        $bom = $bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF
        if (-not $bom -and ($bytes | Where-Object { $_ -gt 127 } | Select-Object -First 1)) { "$($f.Name) has non-ASCII text but no UTF-8 BOM" }
    }
}

# ---------------------------------------------------------------------------------
Invoke-Check '4. Module XML validates against the game XSD schemas' {
    $sm = Read-XmlFile (Join-Path $ModuleDir 'SubModule.xml')
    foreach ($x in $sm.SelectNodes('/Module/Xmls/XmlNode/XmlName')) {
        $xsd = Join-Path $GameDir ("XmlSchemas\{0}.xsd" -f $x.GetAttribute('id'))
        if (-not (Test-Path $xsd)) { "no schema $xsd"; continue }
        $file = Join-Path $data ($x.GetAttribute('path') + '.xml')
        $set = New-Object System.Xml.Schema.XmlSchemaSet
        [void]$set.Add($null, $xsd)
        $settings = New-Object System.Xml.XmlReaderSettings
        $settings.ValidationType = [System.Xml.ValidationType]::Schema
        $settings.Schemas = $set
        $script:xsdErrors = New-Object System.Collections.Generic.List[string]
        $settings.add_ValidationEventHandler({ param($s, $e) $script:xsdErrors.Add("line $($e.Exception.LineNumber): $($e.Message)") })
        $reader = [System.Xml.XmlReader]::Create($file, $settings)
        try { while ($reader.Read()) { } } finally { $reader.Close() }
        foreach ($err in $script:xsdErrors) { "$(Split-Path -Leaf $file) $err" }
    }
}

# ---------------------------------------------------------------------------------
Invoke-Check '5a. Settlement patch changes exactly the listed settlements' {
    $xsltIds = Get-XsltIds (Join-Path $data 'vlach_settlements.xslt')
    $diff = Compare-Object ($xsltIds | Sort-Object) (@($cfg.VlachSettlements) | Sort-Object)
    if ($diff) { "XSLT and config disagree: " + (($diff | ForEach-Object { "$($_.SideIndicator)$($_.InputObject)" }) -join ' ') }
    $before = Read-XmlFile (Join-Path $adData 'settlements.xml')
    $after = Invoke-Xslt (Join-Path $data 'vlach_settlements.xslt') $before
    # Village productions: check them, then copy them into $before so that the
    # comparison below only looks at the culture.
    foreach ($vid in $cfg.VillageTypes.Keys) {
        if (@($cfg.VlachSettlements) -notcontains $vid) { "$vid gets a new production but is not a Vlach settlement" }
        $want = "VillageType.$($cfg.VillageTypes[$vid])"
        $b = $before.SelectSingleNode("/Settlements/Settlement[@id='$vid']/Components/Village")
        $a = $after.SelectSingleNode("/Settlements/Settlement[@id='$vid']/Components/Village")
        if (-not $b) { "$vid has no village component"; continue }
        if ($b.GetAttribute('village_type') -eq $want) { "$vid already produces $want (test would prove nothing)" }
        if ($a.GetAttribute('village_type') -ne $want) { "$vid produces $($a.GetAttribute('village_type')), expected $want" }
        $b.SetAttribute('village_type', $want)
    }
    $xsltText = [IO.File]::ReadAllText((Join-Path $data 'vlach_settlements.xslt'))
    $patchedVillages = @([regex]::Matches($xsltText, "@id='([^']+)'\]/Components/Village") | ForEach-Object { $_.Groups[1].Value })
    if (Compare-Object ($patchedVillages | Sort-Object) (@($cfg.VillageTypes.Keys) | Sort-Object)) { "village productions in the XSLT and VillageTypes in the config differ" }
    $expected = @{}
    foreach ($id in $cfg.VlachSettlements) { $expected[$id] = @{ culture = 'Culture.vlach' } }
    Compare-Patched $before $after '/Settlements/Settlement' $expected
}

Invoke-Check '5b. Clan patch changes only the Vlach clan, which stays in Bulgaria' {
    $before = Merge-Folder (Join-Path $adData 'spclans') 'Factions' 'Faction'
    $after = Invoke-Xslt (Join-Path $data 'vlach_clans.xslt') $before
    $main = @($cfg.Clans | Where-Object { $_.Id -eq $cfg.VlachClan })
    if ($main.Count -ne 1) { "Clans in the config must contain $($cfg.VlachClan) once"; return }
    Compare-Patched $before $after '/Factions/Faction' @{ $cfg.VlachClan = @{
        culture = 'Culture.vlach'; name = "{=ad1259vlach_$($cfg.VlachClan)}$($main[0].Name)"
        initial_home_settlement = "Settlement.$($main[0].Home)" } }
    $clan = $after.SelectSingleNode("/Factions/Faction[@id='$($cfg.VlachClan)']")
    if ($clan -and $clan.GetAttribute('super_faction') -ne 'Kingdom.bulgaria') { 'the clan left the Kingdom of Bulgaria' }
}

Invoke-Check '5c. Noble patch changes only the eight Vlach nobles (culture, gear, three names)' {
    $before = Merge-Folder (Join-Path $adData 'lords_main') 'NPCCharacters' 'NPCCharacter'
    $after = Invoke-Xslt (Join-Path $data 'vlach_lords.xslt') $before
    $expected = @{}
    foreach ($id in $cfg.VlachLords) {
        $values = @{ culture = 'Culture.vlach' }
        if ($cfg.RenamedLords.ContainsKey($id)) { $values['name'] = "{=ad1259vlach_$id}$($cfg.RenamedLords[$id])" }
        $expected[$id] = $values
    }
    # Gear: every Vlach noble wears the Vlach noble rosters. Check them, then copy the
    # new <Equipments> into $before so that the comparison only looks at attributes.
    foreach ($id in $cfg.VlachLords) {
        $civ = if (@($cfg.FemaleLords) -contains $id) { 'vlach_noble_lady' } else { 'vlach_lord_noncombat' }
        $a = $after.SelectSingleNode("/NPCCharacters/NPCCharacter[@id='$id']/Equipments")
        $b = $before.SelectSingleNode("/NPCCharacters/NPCCharacter[@id='$id']/Equipments")
        if (-not $a -or -not $b) { "$id has no Equipments"; continue }
        $got = @($a.SelectNodes('EquipmentSet') | ForEach-Object { "$($_.GetAttribute('id'))|$($_.GetAttribute('equipmentType'))" }) -join ' '
        if ($got -ne "vlach_lord_combat| $civ|Civilian") { "$id wears '$got'" }
        [void]$b.ParentNode.ReplaceChild($before.ImportNode($a, $true), $b)
    }
    $female = @((Merge-Folder (Join-Path $adData 'lords_main') 'NPCCharacters' 'NPCCharacter').SelectNodes('/NPCCharacters/NPCCharacter[@is_female=''true'']') |
        ForEach-Object { $_.GetAttribute('id') } | Where-Object { @($cfg.VlachLords) -contains $_ } | Sort-Object)
    if (Compare-Object $female (@($cfg.FemaleLords) | Sort-Object)) { "FemaleLords in the config differ from AD1259: $($female -join ', ')" }
    Compare-Patched $before $after '/NPCCharacters/NPCCharacter' $expected
    $heroes = (Merge-Folder (Join-Path $adData 'heroes') 'Heroes' 'Hero').SelectNodes("/Heroes/Hero[@faction='Faction.$($cfg.VlachClan)']")
    $heroIds = @($heroes | ForEach-Object { $_.GetAttribute('id') } | Sort-Object)
    if (Compare-Object $heroIds (@($cfg.VlachLords) | Sort-Object)) { "config VlachLords differ from the clan's heroes in AD1259: $($heroIds -join ', ')" }
}

Invoke-Check '5d. Hero patch splits the Vlach nobles into the configured clans; new clans are consistent' {
    $before = Merge-Folder (Join-Path $adData 'heroes') 'Heroes' 'Hero'
    $after = Invoke-Xslt (Join-Path $data 'vlach_heroes.xslt') $before
    $expected = @{}; $clanOf = @{}
    foreach ($cl in $cfg.Clans) {
        foreach ($m in $cl.Members) {
            if ($clanOf.ContainsKey($m)) { "$m is in two clans" }
            $clanOf[$m] = $cl.Id
            if ($cl.Id -ne $cfg.VlachClan) { $expected[$m] = @{ faction = "Faction.$($cl.Id)" } }
        }
    }
    if (Compare-Object (@($clanOf.Keys) | Sort-Object) (@($cfg.VlachLords) | Sort-Object)) { 'the clans in the config do not cover exactly the Vlach nobles' }
    # New nobles (wives, children): AD1259 heroes they marry get the spouse attribute.
    # Age and sex come from the character data (AD1259's and the generated file), not the config.
    $ages = @{}; $female = @{}
    $people = @((Merge-Folder (Join-Path $adData 'lords_main') 'NPCCharacters' 'NPCCharacter').SelectNodes('/NPCCharacters/NPCCharacter')) +
              @((Read-XmlFile (Join-Path $data 'vlach_generated_nobles.xml')).SelectNodes('/NPCCharacters/NPCCharacter'))
    foreach ($n in $people) { $ages[$n.GetAttribute('id')] = [int]$n.GetAttribute('age'); $female[$n.GetAttribute('id')] = $n.GetAttribute('is_female') -eq 'true' }
    foreach ($nb in $cfg.NewNobles) {
        if (-not $ages.ContainsKey($nb.Id)) { "new noble $($nb.Id) has no NPCCharacter" }
        $clanOf[$nb.Id] = $nb.Clan
        $sp = Get-Opt $nb 'Spouse'
        if ($sp) {
            if (-not $expected.ContainsKey($sp)) { $expected[$sp] = @{} }
            $expected[$sp]['spouse'] = "Hero.$($nb.Id)"
        }
    }
    Compare-Patched $before $after '/Heroes/Hero' $expected
    # Family consistency over AD1259's patched heroes and the generated ones.
    $all = @{}
    foreach ($h in $after.SelectNodes('/Heroes/Hero')) { $all[$h.GetAttribute('id')] = $h }
    $genHeroes = Read-XmlFile (Join-Path $data 'vlach_generated_heroes.xml')
    foreach ($h in $genHeroes.SelectNodes('/Heroes/Hero')) {
        if ($all.ContainsKey($h.GetAttribute('id'))) { "hero $($h.GetAttribute('id')) is defined twice" }
        $all[$h.GetAttribute('id')] = $h
    }
    foreach ($nb in $cfg.NewNobles) {
        $h = $all[$nb.Id]
        if (-not $h) { "new noble $($nb.Id) has no Hero entry"; continue }
        if ($h.GetAttribute('faction') -ne "Faction.$($nb.Clan)") { "$($nb.Id) is not in $($nb.Clan)" }
        foreach ($rel in 'father', 'mother') {
            $p = $h.GetAttribute($rel) -replace '^Hero\.', ''
            if (-not $p) { continue }
            if (-not $all.ContainsKey($p)) { "$($nb.Id): $rel $p does not exist"; continue }
            if ($ages.ContainsKey($p) -and $ages[$p] - $ages[$nb.Id] -lt 16) { "$($nb.Id) is only $($ages[$p] - $ages[$nb.Id]) years younger than $rel $p" }
            if ($female.ContainsKey($p) -and $female[$p] -ne ($rel -eq 'mother')) { "$($nb.Id): $rel $p has the wrong sex" }
            # A child belongs to the father's clan, as read from the hero data.
            if ($rel -eq 'father' -and $all[$p].GetAttribute('faction') -ne $h.GetAttribute('faction')) { "$($nb.Id) is not in the clan of father $p" }
        }
    }
    foreach ($id in @($all.Keys)) {
        if (-not $clanOf.ContainsKey($id)) { continue }
        $sp = $all[$id].GetAttribute('spouse') -replace '^Hero\.', ''
        if (-not $sp) { continue }
        if (-not $all.ContainsKey($sp)) { "${id}: spouse $sp does not exist"; continue }
        if (($all[$sp].GetAttribute('spouse') -replace '^Hero\.', '') -ne $id) { "$id and $sp are not each other's spouses" }
        if ($female.ContainsKey($id) -and $female.ContainsKey($sp) -and $female[$id] -eq $female[$sp]) { "$id and spouse $sp are of the same sex" }
        if ($all[$sp].GetAttribute('faction') -ne $all[$id].GetAttribute('faction')) { "$id and spouse $sp are in different clans" }
    }
    foreach ($cl in $cfg.Clans) {
        $size = @($clanOf.Keys | Where-Object { $clanOf[$_] -eq $cl.Id }).Count
        if ($size -lt 2) { "clan $($cl.Id) has only $size member(s) and ends when its lord dies" }
    }
    $gen = Read-XmlFile (Join-Path $data 'vlach_generated_clans.xml')
    foreach ($cl in $cfg.Clans) {
        if ($cl.Id -eq $cfg.VlachClan) { continue }
        $f = $gen.SelectSingleNode("/Factions/Faction[@id='$($cl.Id)']")
        if (-not $f) { "clan $($cl.Id) is not generated"; continue }
        if ($f.GetAttribute('super_faction') -ne 'Kingdom.bulgaria') { "$($cl.Id) is not a vassal of Bulgaria" }
        if ($f.GetAttribute('culture') -ne 'Culture.vlach') { "$($cl.Id) is not Vlach" }
        $owner = $f.GetAttribute('owner') -replace '^Hero\.', ''
        if (@($cl.Members) -notcontains $owner) { "$($cl.Id): owner $owner is not a member" }
        $key = $f.GetAttribute('banner_key')
        if ((($key -split '\.').Count % 10) -ne 0) { "$($cl.Id): malformed banner key" }
        if ($key -match '(^|\.)145(\.|$)') { "$($cl.Id): banner still uses the Seneslau red (145)" }
    }
}

# ---------------------------------------------------------------------------------
Invoke-Check '6. Settlement selection is complete and consistent' {
    $doc = Read-XmlFile (Join-Path $adData 'settlements.xml')
    $byId = @{}; foreach ($s in $doc.SelectNodes('/Settlements/Settlement')) { $byId[$s.GetAttribute('id')] = $s }
    $selected = @{}; foreach ($id in $cfg.VlachSettlements) { $selected[$id] = $true }
    $towns = @($cfg.VlachSettlements | Where-Object { $byId.ContainsKey($_) -and $byId[$_].SelectSingleNode('Components/Town') })
    foreach ($t in $towns) {
        if ($byId[$t].GetAttribute('owner') -notmatch '^Faction\.clan_bulgaria_') { "$t is not owned by a Bulgarian clan" }
    }
    foreach ($s in $byId.Values) {
        $v = $s.SelectSingleNode('Components/Village'); if (-not $v) { continue }
        $bound = $v.GetAttribute('bound') -replace '^Settlement\.', ''
        $id = $s.GetAttribute('id')
        if ($towns -contains $bound -and $s.GetAttribute('culture') -eq 'Culture.bulgaria' -and -not $selected.ContainsKey($id)) {
            "village $id of Vlach town $bound is Bulgarian but not selected"
        }
        if ($selected.ContainsKey($id) -and $towns -notcontains $bound -and $s.GetAttribute('culture') -ne 'Culture.hungarian') {
            "village $id is selected but neither belongs to a Vlach town nor is a Hungarian (Transylvanian) village"
        }
    }
}

# ---------------------------------------------------------------------------------
$modlist = 'Native', 'SandBoxCore', 'BirthAndDeath', 'CustomBattle', 'SandBox', 'StoryMode', 'RBM',
           'ExpandedArmouryBL', 'swadian armoury', 'OpenSourceArmory', 'OpenSourceSaddlery', 'OpenSourceWeaponry',
           'Templar Armor', 'Templar Equipment', 'SettlementIconRedesign', 'AD1259'
Invoke-Check '7. Every referenced id exists in the modlist data' {
    $index = New-Object 'System.Collections.Generic.HashSet[string]'
    # Values the game data really uses (case-sensitive), for attributes with no id list in XML.
    $used = @{}
    foreach ($k in 'voice', 'default_group', 'Trait', 'VillageType') { $used[$k] = New-Object 'System.Collections.Generic.HashSet[string]' }
    $readerSettings = New-Object System.Xml.XmlReaderSettings
    $readerSettings.DtdProcessing = [System.Xml.DtdProcessing]::Ignore
    $dirs = @($modlist | ForEach-Object { Join-Path $GameDir "Modules\$_\ModuleData" }) + $data
    foreach ($dir in $dirs) {
        if (-not (Test-Path $dir)) { continue }   # code-only modules (BirthAndDeath, SettlementIconRedesign) have no data
        foreach ($f in Get-ChildItem $dir -Recurse -Filter *.xml) {
            $r = [System.Xml.XmlReader]::Create($f.FullName, $readerSettings)
            try {
                while ($r.Read()) {
                    if ($r.NodeType -eq [System.Xml.XmlNodeType]::Element) {
                        $id = $r.GetAttribute('id'); if ($id) { [void]$index.Add("$($r.LocalName)|$id") }
                        if ($dir -ne $data) {
                            foreach ($k in 'voice', 'default_group') { $v = $r.GetAttribute($k); if ($v) { [void]$used[$k].Add($v) } }
                            if ($r.LocalName -eq 'Trait' -and $id) { [void]$used['Trait'].Add($id) }
                            $vt = $r.GetAttribute('village_type'); if ($vt) { [void]$used['VillageType'].Add(($vt -replace '^VillageType\.', '')) }
                        }
                    }
                }
            } catch [System.Xml.XmlException] { } finally { $r.Close() }   # skip malformed files of other mods
        }
    }
    $kinds = @{ NPCCharacter = @('NPCCharacter'); EquipmentRoster = @('EquipmentRoster'); PartyTemplate = @('MBPartyTemplate')
                BodyProperty = @('BodyProperty'); SkillSet = @('SkillSet'); Item = @('Item', 'CraftedItem'); Culture = @('Culture')
                Settlement = @('Settlement'); Kingdom = @('Kingdom'); Faction = @('Faction'); Hero = @('Hero') }
    $missing = @{}
    foreach ($f in Get-ChildItem $data -Filter *.xml) {
        $doc = Read-XmlFile $f.FullName
        foreach ($attr in $doc.SelectNodes('//@*')) {
            if ($attr.Value -match '^(NPCCharacter|EquipmentRoster|PartyTemplate|BodyProperty|SkillSet|Item|Culture|Settlement|Kingdom|Faction|Hero)\.(.+)$') {
                $kind = $Matches[1]; $ref = $Matches[2]
                if (-not ($kinds[$kind] | Where-Object { $index.Contains("$_|$ref") })) { $missing["$($f.Name): $kind.$ref"] = $true }
            }
        }
        foreach ($set in $doc.SelectNodes('//EquipmentSet[@id]')) {
            if (-not $index.Contains("EquipmentRoster|$($set.GetAttribute('id'))")) { $missing["$($f.Name): EquipmentSet $($set.GetAttribute('id'))"] = $true }
        }
    }
    # References written inside the XSLT patches (attribute values are text there).
    foreach ($f in Get-ChildItem $data -Filter *.xslt) {
        $text = [IO.File]::ReadAllText($f.FullName)
        foreach ($m in [regex]::Matches($text, '>(NPCCharacter|EquipmentRoster|Culture|Settlement|Kingdom|Faction|Hero|VillageType)\.([^<\s]+)<')) {
            $kind = $m.Groups[1].Value; $ref = $m.Groups[2].Value
            $ok = if ($kind -eq 'VillageType') { $used['VillageType'].Contains($ref) } else { [bool]($kinds[$kind] | Where-Object { $index.Contains("$_|$ref") }) }
            if (-not $ok) { $missing["$($f.Name): $kind.$ref"] = $true }
        }
    }
    # Voices, troop groups and traits must be values the game already uses (exact case).
    foreach ($f in Get-ChildItem $data -Filter *.xml) {
        $doc = Read-XmlFile $f.FullName
        foreach ($k in 'voice', 'default_group') {
            foreach ($attr in $doc.SelectNodes("//NPCCharacter/@$k")) { if (-not $used[$k].Contains($attr.Value)) { $missing["$($f.Name): $k '$($attr.Value)' is not used by any game character"] = $true } }
        }
        foreach ($attr in $doc.SelectNodes('//Traits/Trait/@id')) { if (-not $used['Trait'].Contains($attr.Value)) { $missing["$($f.Name): trait '$($attr.Value)' is not used by any game character"] = $true } }
    }
    # Clan banner colours must exist in the AD1259 palette.
    $palette = @((Read-XmlFile (Join-Path $adData 'banner_icons.xml')).SelectNodes('//Color/@id') | ForEach-Object { $_.Value })
    foreach ($cl in $cfg.Clans) {
        $col = Get-Opt $cl 'BannerColor'
        if ($col -and $palette -notcontains $col) { $missing["config: banner colour '$col' of $($cl.Id) is not in the AD1259 palette"] = $true }
    }
    $missing.Keys | Sort-Object
}

# ---------------------------------------------------------------------------------
Invoke-Check '8. Culture is complete' {
    $cu = (Read-XmlFile (Join-Path $data 'vlach_generated_culture.xml')).SelectSingleNode("/SPCultures/Culture[@id='vlach']")
    if (-not $cu) { 'culture vlach missing'; return }
    if ($cu.GetAttribute('is_main_culture') -ne 'true') { 'not a main (playable) culture' }

    # Feats must be real: vanilla/AD1259 feats or custom Vlach feats registered by the DLL.
    $knownFeats = @{}
    foreach ($f in @(Get-ChildItem (Join-Path $adData 'spcultures') -Filter *.xml) + @(Get-ChildItem (Join-Path $GameDir 'Modules\SandBoxCore\ModuleData') -Filter 'spcultures*.xml')) {
        foreach ($x in (Read-XmlFile $f.FullName).SelectNodes('//cultural_feats/feat')) { $knownFeats[$x.GetAttribute('id')] = $true }
    }
    foreach ($vf in 'vlach_carpathian_guides', 'vlach_transhumant_flocks', 'vlach_frontier_horsemen') { $knownFeats[$vf] = $true }
    $feats = @($cu.SelectNodes('cultural_feats/feat') | ForEach-Object { $_.GetAttribute('id') })
    if ($feats.Count -ne 3) { "expected 3 feats, found $($feats.Count)" }
    foreach ($f in $feats) { if (-not $knownFeats.ContainsKey($f)) { "unknown feat $f" } }

    foreach ($list in 'male_names', 'female_names', 'clan_names') { if ($cu.SelectNodes("$list/name").Count -lt 5) { "$list is too short" } }

    # Every Bulgarian roster the game may look up by culture id or tag has a Vlach twin.
    $mine = @{}; foreach ($r in (Read-XmlFile (Join-Path $data 'vlach_generated_equipment.xml')).SelectNodes('/EquipmentRosters/EquipmentRoster')) { $mine[$r.GetAttribute('id')] = $r }
    foreach ($rel in $cfg.EquipmentSources) {
        foreach ($r in (Read-XmlFile (Join-Path $adData $rel)).SelectNodes('/EquipmentRosters/EquipmentRoster')) {
            $id = $r.GetAttribute('id')
            if ($id -notmatch 'bulgaria' -or $id -match $cfg.EquipmentIdExcludePattern) { continue }
            $twin = $id -replace 'bulgaria', 'vlach'
            if (-not $mine.ContainsKey($twin)) { "no Vlach twin for $id"; continue }
            if ($r.HasAttribute('culture') -and $mine[$twin].GetAttribute('culture') -ne 'Culture.vlach') { "$twin is not tagged Culture.vlach" }
            $fb = ($r.SelectNodes('Flags') | ForEach-Object { $_.OuterXml }) -join ''
            $fm = ($mine[$twin].SelectNodes('Flags') | ForEach-Object { $_.OuterXml }) -join ''
            if ($fb -ne $fm) { "$twin flags differ from $id" }
        }
    }
    foreach ($needed in 'player_char_creation_show_vlach', 'player_char_creation_vlach_retainer_m', 'mother_char_creation_none_vlach',
                        'father_char_creation_farmer_vlach', 'comingofage_kid_vlach_cutscene_template', 'vlach_bat_template_medium',
                        'vlach_civ_template_default', 'child_education_equipments_stage_1_page_0_branch_default_vlach') {
        if (-not $mine.ContainsKey($needed)) { "missing roster $needed" }
    }

    # Basic troops must be flagged as such.
    $troops = @{}; foreach ($t in (Read-XmlFile (Join-Path $data 'vlach_generated_troops.xml')).SelectNodes('/NPCCharacters/NPCCharacter')) { $troops[$t.GetAttribute('id')] = $t }
    foreach ($a in 'basic_troop', 'elite_basic_troop') {
        $id = $cu.GetAttribute($a) -replace '^NPCCharacter\.', ''
        if (-not $troops.ContainsKey($id)) { "$a $id is not a Vlach troop" } elseif ($troops[$id].GetAttribute('is_basic_troop') -ne 'true') { "$a $id lacks is_basic_troop" }
    }

    # Every non-ASCII letter of the module's texts must exist in the game's text fonts
    # (Galahad and Fira Sans have the cedilla forms s,t with cedilla but not the comma-below forms).
    $fontGlyphs = @()
    foreach ($fnt in 'Galahad\Galahad.fnt', 'FiraSansExtraCondensed-Regular\FiraSansExtraCondensed-Regular.fnt') {
        $fontText = [IO.File]::ReadAllText((Join-Path $GameDir "GUI\GauntletUI\Fonts\$fnt"))
        $set = New-Object 'System.Collections.Generic.HashSet[int]'
        foreach ($m in [regex]::Matches($fontText, '<char id="(\d+)"')) { [void]$set.Add([int]$m.Groups[1].Value) }
        $fontGlyphs += ,@($fnt, $set)
    }
    foreach ($f in Get-ChildItem $data -Filter *.xml) {
        $doc = Read-XmlFile $f.FullName
        $chars = @{}
        foreach ($attr in $doc.SelectNodes('//@name | //@text')) { foreach ($ch in $attr.Value.ToCharArray()) { if ([int]$ch -gt 127) { $chars[[int]$ch] = $true } } }
        foreach ($code in $chars.Keys) {
            foreach ($fg in $fontGlyphs) { if (-not $fg[1].Contains($code)) { "$($f.Name): '$([char]$code)' (U+$('{0:X4}' -f $code)) is not in the game font $($fg[0])" } }
        }
    }
}

# ---------------------------------------------------------------------------------
Invoke-Check '9. Troop tree is sane' {
    $troops = @{}; foreach ($t in (Read-XmlFile (Join-Path $data 'vlach_generated_troops.xml')).SelectNodes('/NPCCharacters/NPCCharacter')) { $troops[$t.GetAttribute('id')] = $t }
    $rosters = @{}
    foreach ($f in Get-ChildItem (Join-Path $adData 'trooptree_equipment_sets') -Filter *.xml) {
        foreach ($r in (Read-XmlFile $f.FullName).SelectNodes('/EquipmentRosters/EquipmentRoster')) { $rosters[$r.GetAttribute('id')] = $r }
    }
    # The Vlach troops' own gear (later file wins, as in game).
    foreach ($r in (Read-XmlFile (Join-Path $data 'vlach_generated_troop_equipment.xml')).SelectNodes('/EquipmentRosters/EquipmentRoster')) { $rosters[$r.GetAttribute('id')] = $r }
    $reached = @{}
    $queue = New-Object System.Collections.Queue
    foreach ($root in 'vlach_levy', 'vlach_noble_youth') { $queue.Enqueue($root); $reached[$root] = $true }
    while ($queue.Count -gt 0) {
        $id = $queue.Dequeue(); $t = $troops[$id]
        if (-not $t) { "upgrade target $id is not defined"; continue }
        if ($t.GetAttribute('culture') -ne 'Culture.vlach') { "$id is not Vlach culture" }
        foreach ($u in $t.SelectNodes('upgrade_targets/upgrade_target')) {
            $uid = $u.GetAttribute('id') -replace '^NPCCharacter\.', ''
            if ($troops.ContainsKey($uid) -and [int]$troops[$uid].GetAttribute('level') -le [int]$t.GetAttribute('level')) { "$id -> $uid does not raise the level" }
            if (-not $reached.ContainsKey($uid)) { $reached[$uid] = $true; $queue.Enqueue($uid) }
        }
        $bat = $t.SelectSingleNode('Equipments/EquipmentSet[not(@equipmentType)]').GetAttribute('id')
        $r = $rosters[$bat]
        if (-not $r) { "$id battle roster $bat not found"; continue }
        foreach ($set in $r.SelectNodes('EquipmentSet')) {
            $gear = @($set.SelectNodes('Equipment') | ForEach-Object { $_.GetAttribute('id') })
            $mounted = [bool]$set.SelectSingleNode("Equipment[@slot='Horse']")
            if ($t.GetAttribute('default_group') -cmatch 'Cavalry|HorseArcher' -and -not $mounted) { "$id is mounted but a set of $bat has no horse" }
            if ($t.GetAttribute('default_group') -cmatch 'Infantry|Ranged' -and $mounted) { "$id fights on foot but a set of $bat has a horse" }
            if ($t.GetAttribute('default_group') -cmatch 'Ranged|HorseArcher') {
                if (-not ($gear -match '_bow$|^Item\.[a-z_]*bow$')) { "$id is a ranged troop but a set of $bat has no bow" }
                if (-not ($gear -match 'arrows')) { "$id is a ranged troop but a set of $bat has no arrows" }
            }
        }
    }
    foreach ($id in $troops.Keys) { if (-not $reached.ContainsKey($id)) { "$id is not reachable from the basic or noble root" } }
    if ($troops.Count -ne @($cfg.Troops).Count) { "expected $(@($cfg.Troops).Count) troops, found $($troops.Count)" }
}

# ---------------------------------------------------------------------------------
Invoke-Check '10. DLL registers the culture inside the real AD1259.dll' {
    $probe = Join-Path ([IO.Path]::GetTempPath()) ('ad1259vlach_probe_' + [guid]::NewGuid().ToString('N') + '.ps1')
    @'
param($GameBin, $Ad1259Dll, $VlachDll)
$ErrorActionPreference = 'Stop'
$dirs = @($GameBin, (Split-Path $Ad1259Dll), (Split-Path $VlachDll))
[AppDomain]::CurrentDomain.add_AssemblyResolve({ param($s, $e)
    $n = ($e.Name -split ',')[0]
    foreach ($d in $dirs) { $p = Join-Path $d "$n.dll"; if (Test-Path $p) { return [Reflection.Assembly]::LoadFrom($p) } }
    return $null }.GetNewClosure())
$ad = [Reflection.Assembly]::LoadFrom($Ad1259Dll)
$vl = [Reflection.Assembly]::LoadFrom($VlachDll)
$register = $vl.GetType('AD1259Vlach.CultureRegistration').GetMethod('Register', [Type[]]@([Reflection.Assembly], [string]))
$r1 = $register.Invoke($null, @($ad, 'vlach')); "R1|$($r1.Success)|$($r1.Message)"
$defs = $ad.GetType('AD1259.Patches.CustomCultureDefinitions')
foreach ($f in 'AllCultureIds', 'CulturesWithOwnEquipmentsIds', 'EmpireCultureIds', 'AseraiCultureIds', 'BattaniaCultureIds', 'KhuzaitCultureIds', 'SturgiaCultureIds', 'VlandiaCultureIds') {
    "SET|$f|" + $defs.GetField($f, [Reflection.BindingFlags]'Static,Public,NonPublic').GetValue($null).Contains('vlach')
}
[object[]]$callArgs = @('vlach', $null)
$ok = $ad.GetType('AD1259.Patches.CultureMapUtil').GetMethod('TryGetBaseCulture').Invoke($null, $callArgs)
"BASE|$ok|$($callArgs[1])"
$r2 = $register.Invoke($null, @($ad, 'vlach')); "R2|$($r2.Success)|$($r2.Message)"
"SUB|" + $vl.GetType('AD1259Vlach.SubModule').BaseType.FullName
# Culture art: copy a style on a real Gauntlet brush the way AD1259's brush file defines it.
try {
    [void][Reflection.Assembly]::LoadFrom((Join-Path $GameBin 'TaleWorlds.GauntletUI.dll'))
    $brush = New-Object TaleWorlds.GauntletUI.Brush
    $src = New-Object TaleWorlds.GauntletUI.Style (,[TaleWorlds.GauntletUI.BrushLayer[]]@($brush.Layers))
    $src.DefaultStyle = $brush.DefaultStyle
    $src.Name = 'bulgaria'
    $src.GetLayer('Default').AlphaFactor = 0.25
    $brush.AddStyle($src)
    [object[]]$copyArgs = @($brush.PSObject.BaseObject, 'bulgaria', 'vlach')
    $copy = $vl.GetType('AD1259Vlach.CultureArtStyles').GetMethod('CopyStyle').Invoke($null, $copyArgs)
    "ART|$($copy.Name)|$($brush.GetStyle('vlach').GetLayer('Default').AlphaFactor)|$($brush.GetStyle('bulgaria').Name)"
} catch { $e = $_.Exception; while ($e.InnerException) { $e = $e.InnerException }; "ART|ERROR|$($e.GetType().Name): $($e.Message -replace '\|', '/')|" }
# Culture-card sprite: aliases in a real SpriteData, found by the same lookup the widget uses.
try {
    [void][Reflection.Assembly]::LoadFrom((Join-Path $GameBin 'TaleWorlds.TwoDimension.dll'))
    $data = New-Object TaleWorlds.TwoDimension.SpriteData 'probe'
    $sprites = @{}
    foreach ($suffix in '', '_1', '_2', '_3', '_4') {
        $sprites[$suffix] = [Runtime.Serialization.FormatterServices]::GetUninitializedObject([TaleWorlds.TwoDimension.SpriteGeneric])
        $data.Sprites['CharacterCreation\Culture\bulgaria' + $suffix] = $sprites[$suffix]
    }
    $aliases = $vl.GetType('AD1259Vlach.CultureArtStyles').GetMethod('AddSpriteAliases')
    $problems = New-Object 'System.Collections.Generic.List[string]'
    [object[]]$aliasArgs = @($data.PSObject.BaseObject, 'bulgaria', 'vlach', $problems.PSObject.BaseObject)
    $first = $aliases.Invoke($null, $aliasArgs)
    $second = $aliases.Invoke($null, $aliasArgs)
    $same = 0; foreach ($suffix in $sprites.Keys) { if ($data.SpriteExists('CharacterCreation\Culture\vlach' + $suffix) -and [object]::ReferenceEquals($data.GetSprite('CharacterCreation\Culture\vlach' + $suffix), $sprites[$suffix])) { $same++ } }
    "SPRITE|$first|$second|$same|$($problems.Count)"
} catch { $e = $_.Exception; while ($e.InnerException) { $e = $e.InnerException }; "SPRITE|ERROR|$($e.GetType().Name): $($e.Message -replace '\|', '/')|||" }
'@ | Set-Content -Path $probe -Encoding UTF8
    try {
        $lines = & powershell -NoProfile -ExecutionPolicy Bypass -File $probe -GameBin $gameBin `
            -Ad1259Dll (Join-Path $adDir 'bin\Win64_Shipping_Client\AD1259.dll') `
            -VlachDll (Join-Path $ModuleDir 'bin\Win64_Shipping_Client\AD1259.Vlach.dll') 2>&1
        $map = @{}; foreach ($l in $lines) { $parts = "$l".Split('|'); if ($parts.Count -ge 2) { $map[$parts[0] + '|' + $(if ($parts[0] -eq 'SET') { $parts[1] } else { '' })] = $parts } }
        if (-not $map.ContainsKey('R1|')) { "probe did not run: $($lines -join ' / ')"; return }
        if ($map['R1|'][1] -ne 'True') { "first registration failed: $($map['R1|'][2])" }
        foreach ($f in 'AllCultureIds', 'CulturesWithOwnEquipmentsIds', 'EmpireCultureIds') { if ($map["SET|$f"][2] -ne 'True') { "vlach missing from $f" } }
        foreach ($f in 'AseraiCultureIds', 'BattaniaCultureIds', 'KhuzaitCultureIds', 'SturgiaCultureIds', 'VlandiaCultureIds') { if ($map["SET|$f"][2] -ne 'False') { "vlach wrongly added to $f" } }
        if ($map['BASE|'][1] -ne 'True' -or $map['BASE|'][2] -ne 'empire') { "AD1259 maps vlach to '$($map['BASE|'][2])', expected 'empire'" }
        if ($map['R2|'][1] -ne 'True' -or $map['R2|'][2] -notmatch 'already registered') { "second registration not idempotent: $($map['R2|'][2])" }
        if ($map['SUB|'][1] -ne 'TaleWorlds.MountAndBlade.MBSubModuleBase') { "SubModule derives from $($map['SUB|'][1])" }
        if (-not $map.ContainsKey('ART|')) { 'culture-art probe produced no output' }
        elseif ($map['ART|'][1] -ne 'vlach' -or $map['ART|'][2] -ne '0.25' -or $map['ART|'][3] -ne 'bulgaria') { "culture-art style copy failed: $($map['ART|'][1..3] -join ' | ')" }
        if (-not $map.ContainsKey('SPRITE|')) { 'culture-sprite probe produced no output' }
        elseif (($map['SPRITE|'][1..4] -join ',') -ne '5,0,5,0') { "culture-sprite aliases wrong (added, re-added, resolved, problems): $($map['SPRITE|'][1..4] -join ' | ')" }
        # The aliases need the template culture's sprites to exist in AD1259's sprite data.
        $spriteXml = Join-Path $adDir 'GUI\AD1259SpriteData.xml'
        if (-not (Test-Path $spriteXml)) { "AD1259 sprite data not found: $spriteXml" }
        else {
            $names = @{}; foreach ($n in (Read-XmlFile $spriteXml).SelectNodes('//*[SpritePartName]/Name')) { $names[$n.InnerText] = $true }
            foreach ($suffix in '', '_1', '_2', '_3', '_4') {
                $name = 'CharacterCreation\Culture\' + $cfg.TemplateCulture + $suffix
                if (-not $names.ContainsKey($name)) { "AD1259 has no sprite '$name' to alias" }
            }
        }
    } finally { Remove-Item $probe -ErrorAction SilentlyContinue }
}

# ---------------------------------------------------------------------------------
Invoke-Check '11. Sources compile with the .NET Framework compiler (C# 5 fallback)' {
    $csc = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
    if (-not (Test-Path $csc)) { return }   # nothing to verify on this machine
    $tmp = Join-Path ([IO.Path]::GetTempPath()) ('ad1259vlach_fw_' + [guid]::NewGuid().ToString('N') + '.dll')
    $refs = 'TaleWorlds.MountAndBlade', 'TaleWorlds.Library', 'TaleWorlds.Core', 'TaleWorlds.Engine', 'TaleWorlds.Engine.GauntletUI',
            'TaleWorlds.GauntletUI', 'TaleWorlds.TwoDimension', 'TaleWorlds.ObjectSystem', 'TaleWorlds.Localization', 'TaleWorlds.DotNet',
            'TaleWorlds.InputSystem', 'TaleWorlds.CampaignSystem', 'TaleWorlds.ModuleManager' |
            ForEach-Object { "/reference:$(Join-Path $gameBin "$_.dll")" }
    $refs += "/reference:$(Join-Path $GameDir 'Modules\Bannerlord.Harmony\bin\Win64_Shipping_Client\0Harmony.dll')"
    $refs += "/reference:$(Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\netstandard.dll')"
    $src = Get-ChildItem (Join-Path $repo 'src\AD1259.Vlach') -Recurse -Filter *.cs | Select-Object -ExpandProperty FullName
    $output = & $csc /nologo /target:library /warnaserror+ "/out:$tmp" @refs @src 2>&1
    if ($LASTEXITCODE -ne 0) { "framework csc failed: $($output -join ' / ')" }
    Remove-Item $tmp -ErrorAction SilentlyContinue
}

# ---------------------------------------------------------------------------------
Invoke-Check '12. Companions are complete' {
    $strings = @{}
    foreach ($x in (Read-XmlFile (Join-Path $data 'vlach_wanderer_strings.xml')).SelectNodes('/strings/string')) {
        if ($strings.ContainsKey($x.GetAttribute('id'))) { "duplicate string $($x.GetAttribute('id'))" }
        $strings[$x.GetAttribute('id')] = $x.GetAttribute('text')
    }
    $npcs = @{}; foreach ($n in (Read-XmlFile (Join-Path $data 'vlach_generated_wanderers.xml')).SelectNodes('/NPCCharacters/NPCCharacter')) { $npcs[$n.GetAttribute('id')] = $n }
    $skills = @{}; foreach ($n in (Read-XmlFile (Join-Path $data 'vlach_generated_skills.xml')).SelectNodes('/SkillSets/SkillSet')) { $skills[$n.GetAttribute('id')] = $n }
    $rosters = @{}; foreach ($r in (Read-XmlFile (Join-Path $data 'vlach_generated_troop_equipment.xml')).SelectNodes('/EquipmentRosters/EquipmentRoster')) { $rosters[$r.GetAttribute('id')] = $r }
    $parts = 'prebackstory', 'backstory_a', 'backstory_b', 'backstory_c', 'response_1', 'response_2', 'backstory_d', 'generic_backstory'
    $known = @{}
    foreach ($w in $cfg.Wanderers) {
        $n = $npcs[$w.Id]
        if (-not $n) { "$($w.Id) not generated"; continue }
        if ($n.GetAttribute('occupation') -ne 'Wanderer' -or $n.GetAttribute('is_template') -ne 'true' -or $n.GetAttribute('culture') -ne 'Culture.vlach') { "$($w.Id): not a Vlach wanderer template" }
        if ($n.GetAttribute('name') -notmatch '\{FIRSTNAME\}') { "$($w.Id): name has no {FIRSTNAME}" }
        $ss = $n.GetAttribute('skill_template') -replace '^SkillSet\.', ''
        if (-not $skills.ContainsKey($ss)) { "$($w.Id): skill set $ss missing" }
        foreach ($part in $parts) {
            $sid = "$part.$($w.Id)"; $known[$sid] = $true
            if (-not $strings.ContainsKey($sid)) { "missing string $sid" }
            elseif ($strings[$sid] -notmatch '^\{=ad1259vlach_[a-z0-9_]+\}\S') { "$sid has no localisation id or is empty" }
        }
        foreach ($set in $n.SelectNodes('Equipments/EquipmentSet')) {
            $r = $rosters[$set.GetAttribute('id')]
            if (-not $r) { "$($w.Id): roster $($set.GetAttribute('id')) missing"; continue }
            $civ = $set.GetAttribute('equipmentType') -eq 'Civilian'
            foreach ($es in $r.SelectNodes('EquipmentSet')) {
                if (($es.GetAttribute('equipmentType') -eq 'Civilian') -ne $civ) { "$($w.Id): roster $($set.GetAttribute('id')) has the wrong set type" }
                if ($civ) { continue }
                $gear = @($es.SelectNodes('Equipment') | ForEach-Object { $_.GetAttribute('id') })
                $mounted = [bool]$es.SelectSingleNode("Equipment[@slot='Horse']")
                if ($n.GetAttribute('default_group') -cmatch 'Cavalry|HorseArcher' -and -not $mounted) { "$($w.Id) fights mounted but has no horse" }
                if ($n.GetAttribute('default_group') -cmatch 'Infantry|Ranged' -and $mounted) { "$($w.Id) fights on foot but has a horse" }
                if ($n.GetAttribute('default_group') -cmatch 'Ranged|HorseArcher' -and -not (($gear -match '_bow$') -and ($gear -match 'arrows'))) { "$($w.Id) is ranged but lacks a bow or arrows" }
            }
        }
    }
    foreach ($sid in $strings.Keys) { if (-not $known.ContainsKey($sid)) { "string $sid belongs to no companion" } }
    if ($npcs.Count -ne @($cfg.Wanderers).Count) { "expected $(@($cfg.Wanderers).Count) companions, found $($npcs.Count)" }
}

# ---------------------------------------------------------------------------------
Invoke-Check '13. Vlach character-creation texts are complete, valid against v1.5.7, and patched cleanly' {
    $ccFile = Join-Path $data 'vlach_charcreation_strings.xml'
    if (-not (Test-Path $ccFile)) { "missing $ccFile"; return }
    $doc = Read-XmlFile $ccFile
    $xmlStrings = @{}
    $locIds = @{}
    foreach ($x in $doc.SelectNodes('/strings/string')) {
        $id = $x.GetAttribute('id')
        $text = $x.GetAttribute('text')
        if ($xmlStrings.ContainsKey($id)) { "duplicate string id '$id'" }
        $xmlStrings[$id] = $text
        if ($text -notmatch '^\{=(ad1259vlach_cc_[a-z0-9_]+)\}(.+)$') {
            "string '$id' must have a non-empty {=ad1259vlach_cc_...} localisation id"
            continue
        }
        $locId = $Matches[1]
        $body = $Matches[2]
        if ($locIds.ContainsKey($locId)) { "duplicate localisation id '$locId' (on '$id' and '$($locIds[$locId])')" }
        $locIds[$locId] = $id
        # Strip explicit Byzantine/Latin Empire names before checking forbidden terms.
        $cleaned = $body -replace '\b(Byzantine|Latin)\s+Empire\b', ''
        foreach ($bad in 'Calradia', 'Empire', 'Imperial', 'legion') {
            if ($cleaned -match "\b$bad") { "string '$id' contains forbidden term '$bad': $body" }
        }
    }

    $probe = Join-Path ([IO.Path]::GetTempPath()) ('ad1259vlach_cc_' + [guid]::NewGuid().ToString('N') + '.ps1')
    @'
param($GameDir, $GameBin, $VlachDll, $CcStringsXml)
$ErrorActionPreference = 'Stop'
$harmonyDir = Join-Path $GameDir 'Modules\Bannerlord.Harmony\bin\Win64_Shipping_Client'
$storyDir = Join-Path $GameDir 'Modules\StoryMode\bin\Win64_Shipping_Client'
$dirs = @($GameBin, $harmonyDir, $storyDir, (Split-Path $VlachDll))
$resolving = @{}
[AppDomain]::CurrentDomain.add_AssemblyResolve({ param($s, $e)
    $n = ($e.Name -split ',')[0]
    if ($resolving.ContainsKey($n)) { return $null }
    $resolving[$n] = $true
    try { foreach ($d in $dirs) { $p = Join-Path $d "$n.dll"; if (Test-Path $p) { return [Reflection.Assembly]::LoadFrom($p) } }; return $null }
    finally { $resolving.Remove($n) }
}.GetNewClosure())

$core = [Reflection.Assembly]::LoadFrom((Join-Path $GameBin 'TaleWorlds.Core.dll'))
$cs = [Reflection.Assembly]::LoadFrom((Join-Path $GameBin 'TaleWorlds.CampaignSystem.dll'))
$loc = [Reflection.Assembly]::LoadFrom((Join-Path $GameBin 'TaleWorlds.Localization.dll'))
$story = [Reflection.Assembly]::LoadFrom((Join-Path $storyDir 'StoryMode.dll'))
$harm = [Reflection.Assembly]::LoadFrom((Join-Path $harmonyDir '0Harmony.dll'))
$vl = [Reflection.Assembly]::LoadFrom($VlachDll)

# Extract all ldstr literals from CharacterCreationCampaignBehavior and StoryModeCharacterCreationCampaignBehavior.
$ilHelper = @(
    'using System;'
    'using System.Collections.Generic;'
    'using System.Reflection;'
    'using System.Reflection.Emit;'
    'public static class IlStringScan {'
    '    private static readonly OpCode[] S = new OpCode[256], M = new OpCode[256];'
    '    static IlStringScan() {'
    '        foreach (FieldInfo f in typeof(OpCodes).GetFields(BindingFlags.Public | BindingFlags.Static)) {'
    '            if (f.FieldType != typeof(OpCode)) continue;'
    '            OpCode op = (OpCode)f.GetValue(null);'
    '            ushort v = (ushort)op.Value;'
    '            if (v < 256) S[v] = op; else if ((v & 0xFF00) == 0xFE00) M[v & 0xFF] = op;'
    '        }'
    '    }'
    '    public static HashSet<string> CollectStrings(Type t) {'
    '        var set = new HashSet<string>(StringComparer.Ordinal);'
    '        foreach (MethodInfo m in t.GetMethods(BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.Instance | BindingFlags.Static | BindingFlags.DeclaredOnly)) {'
    '            MethodBody body = m.GetMethodBody();'
    '            if (body == null) continue;'
    '            byte[] il = body.GetILAsByteArray();'
    '            Module mod = m.Module;'
    '            int i = 0;'
    '            while (i < il.Length) {'
    '                byte b = il[i++];'
    '                OpCode op = b == 0xFE ? M[il[i++]] : S[b];'
    '                switch (op.OperandType) {'
    '                    case OperandType.InlineNone: break;'
    '                    case OperandType.ShortInlineBrTarget: case OperandType.ShortInlineI: case OperandType.ShortInlineVar: i += 1; break;'
    '                    case OperandType.InlineVar: i += 2; break;'
    '                    case OperandType.InlineBrTarget: case OperandType.InlineI: case OperandType.ShortInlineR: case OperandType.InlineSig:'
    '                    case OperandType.InlineMethod: case OperandType.InlineField: case OperandType.InlineType: case OperandType.InlineTok: i += 4; break;'
    '                    case OperandType.InlineI8: case OperandType.InlineR: i += 8; break;'
    '                    case OperandType.InlineString:'
    '                        set.Add(mod.ResolveString(BitConverter.ToInt32(il, i)));'
    '                        i += 4; break;'
    '                    case OperandType.InlineSwitch: i += 4 + 4 * BitConverter.ToInt32(il, i); break;'
    '                }'
    '            }'
    '        }'
    '        return set;'
    '    }'
    '}'
) -join "`n"
Add-Type -TypeDefinition $ilHelper

$ccStrings = [IlStringScan]::CollectStrings($cs.GetType('TaleWorlds.CampaignSystem.CampaignBehaviors.CharacterCreationCampaignBehavior'))
$smStrings = [IlStringScan]::CollectStrings($story.GetType('StoryMode.GameComponents.CampaignBehaviors.StoryModeCharacterCreationCampaignBehavior'))

$cct = $vl.GetType('AD1259Vlach.CharacterCreationTexts')
$menuMap = $cct.GetField('MenuMappings').GetValue($null)
$optMap = $cct.GetField('OptionMappings').GetValue($null)

$referencedXmlIds = New-Object 'System.Collections.Generic.HashSet[string]'
foreach ($extra in 'ReviewSandboxStringId', 'ReviewStoryStringId', 'YouthMaleDescStringId', 'YouthFemaleDescStringId') {
    [void]$referencedXmlIds.Add($cct.GetField($extra).GetValue($null))
}
foreach ($kv in $menuMap.GetEnumerator()) {
    $mid = $kv.Key
    if (-not $ccStrings.Contains($mid) -and -not $smStrings.Contains($mid)) { "ERR|mapped menu '$mid' not found in v1.5.7 CharacterCreationCampaignBehavior or StoryMode" }
    if ($kv.Value.TitleId) { [void]$referencedXmlIds.Add($kv.Value.TitleId) }
    if ($kv.Value.DescriptionId) { [void]$referencedXmlIds.Add($kv.Value.DescriptionId) }
}
foreach ($kv in $optMap.GetEnumerator()) {
    $oid = $kv.Key
    if (-not $ccStrings.Contains($oid) -and -not $smStrings.Contains($oid)) { "ERR|mapped option '$oid' not found in v1.5.7 CharacterCreationCampaignBehavior or StoryMode" }
    if ($kv.Value.TitleId) { [void]$referencedXmlIds.Add($kv.Value.TitleId) }
    if ($kv.Value.DescriptionId) { [void]$referencedXmlIds.Add($kv.Value.DescriptionId) }
}
foreach ($rid in $referencedXmlIds) { "REF|$rid" }

# Load vlach_charcreation_strings.xml into a real GameTextManager and initialize GameTexts.
$gtm = New-Object TaleWorlds.Core.GameTextManager
$xmlDoc = New-Object System.Xml.XmlDocument
$xmlDoc.Load($CcStringsXml)
$gtm.GetType().GetMethod('LoadFromXML', [Reflection.BindingFlags]'NonPublic,Instance').Invoke($gtm, @($xmlDoc.PSObject.BaseObject)) | Out-Null
[TaleWorlds.Core.GameTexts]::Initialize($gtm)

# Verify Harmony patching succeeds with 2 patches and 0 problems.
$hInst = New-Object HarmonyLib.Harmony 'AD1259.Vlach.TestCC'
$problems = New-Object 'System.Collections.Generic.List[string]'
$patchCount = $cct.GetMethod('Patch').Invoke($null, @($hInst.PSObject.BaseObject, $problems.PSObject.BaseObject))
if ($patchCount -ne 2 -or $problems.Count -ne 0) { "ERR|CharacterCreationTexts.Patch returned $patchCount with $($problems.Count) problem(s): $($problems -join '; ')" }

# Build real CharacterCreationManager, CharacterCreationContent, NarrativeMenus and NarrativeMenuOptions.
$mgrType = $cs.GetType('TaleWorlds.CampaignSystem.CharacterCreationContent.CharacterCreationManager')
$cntType = $cs.GetType('TaleWorlds.CampaignSystem.CharacterCreationContent.CharacterCreationContent')
$menuType = $cs.GetType('TaleWorlds.CampaignSystem.CharacterCreationContent.NarrativeMenu')
$optType = $cs.GetType('TaleWorlds.CampaignSystem.CharacterCreationContent.NarrativeMenuOption')
$cuType = $cs.GetType('TaleWorlds.CampaignSystem.CultureObject')

$mgr = [Runtime.Serialization.FormatterServices]::GetUninitializedObject($mgrType)
$cnt = [Runtime.Serialization.FormatterServices]::GetUninitializedObject($cntType)
$origReview = New-Object TaleWorlds.Localization.TextObject '{=W6pKpEoT}You prepare to set off for a grand adventure in Calradia!'
$cnt.ChangeReviewPageDescription($origReview)

$menusList = New-Object 'TaleWorlds.Library.MBList`1[TaleWorlds.CampaignSystem.CharacterCreationContent.NarrativeMenu]'
$mgrType.GetField('_narrativeMenus', [Reflection.BindingFlags]'NonPublic,Instance').SetValue($mgr, $menusList)
$mgrType.GetField('<CharacterCreationContent>k__BackingField', [Reflection.BindingFlags]'NonPublic,Instance').SetValue($mgr, $cnt)

$menuCtor = $menuType.GetConstructors()[0]
$optCtor = $optType.GetConstructors()[0]
$origByMenu = @{}
$origByOpt = @{}
$firstMenu = $null
foreach ($kv in $menuMap.GetEnumerator()) {
    if ($kv.Key -eq 'narrative_escape_menu') { continue } # test Sandbox flow first
    $ot = New-Object TaleWorlds.Localization.TextObject ("ORIG_TITLE_" + $kv.Key)
    $od = New-Object TaleWorlds.Localization.TextObject ("ORIG_DESC_" + $kv.Key)
    $m = $menuCtor.Invoke([object[]]@($kv.Key, '', '', $ot.PSObject.BaseObject, $od.PSObject.BaseObject, $null, $null))
    $menusList.Add($m)
    $origByMenu[$kv.Key] = @($ot.ToString(), $od.ToString())
    if (-not $firstMenu) { $firstMenu = $m }
}
foreach ($kv in $optMap.GetEnumerator()) {
    $ot = New-Object TaleWorlds.Localization.TextObject $(if ($kv.Key -like 'age_selection_*') { '{=!}30' } else { "ORIG_OPT_TITLE_" + $kv.Key })
    $od = New-Object TaleWorlds.Localization.TextObject ("ORIG_OPT_DESC_" + $kv.Key)
    $o = $optCtor.Invoke([object[]]@($kv.Key, $ot.PSObject.BaseObject, $od.PSObject.BaseObject, $null, $null, $null, $null))
    $firstMenu.AddNarrativeMenuOption($o)
    $origByOpt[$kv.Key] = @($ot.ToString(), $od.ToString())
}

$vlachCu = [Runtime.Serialization.FormatterServices]::GetUninitializedObject($cuType)
$vlachCu.StringId = 'vlach'
$bulgCu = [Runtime.Serialization.FormatterServices]::GetUninitializedObject($cuType)
$bulgCu.StringId = 'bulgaria'
$setSelCu = $cntType.GetField('<SelectedCulture>k__BackingField', [Reflection.BindingFlags]'NonPublic,Instance')
$apply = $cct.GetMethod('Apply')

# 1) Select vlach -> every mapped menu/option/review changes to Vlach text; age title stays '30'.
$setSelCu.SetValue($cnt, $vlachCu)
[void]$apply.Invoke($null, [object[]]@($mgr.PSObject.BaseObject))
if ($cnt.ReviewPageDescription.ToString() -match 'Calradia' -or $cnt.ReviewPageDescription.ToString() -notmatch 'Carpathians') {
    "ERR|vlach ReviewPageDescription was not replaced: $($cnt.ReviewPageDescription)"
}
foreach ($m in $menusList) {
    if ($m.Title.ToString() -eq $origByMenu[$m.StringId][0]) { "ERR|vlach menu '$($m.StringId)' title not replaced" }
    if ($m.Description.ToString() -eq $origByMenu[$m.StringId][1]) { "ERR|vlach menu '$($m.StringId)' description not replaced" }
}
foreach ($o in $firstMenu.CharacterCreationMenuOptions) {
    if ($o.DescriptionText.ToString() -eq $origByOpt[$o.StringId][1]) { "ERR|vlach option '$($o.StringId)' description not replaced" }
    if ($o.StringId -like 'age_selection_*') {
        if ($o.Text.ToString() -ne '30') { "ERR|age option '$($o.StringId)' numeric title was overwritten: $($o.Text)" }
    } elseif ($o.Text.ToString() -eq $origByOpt[$o.StringId][0]) {
        "ERR|vlach option '$($o.StringId)' title not replaced"
    }
}

# 2) Switch to bulgaria -> every menu/option/review restores verbatim to original vanilla text.
$setSelCu.SetValue($cnt, $bulgCu)
[void]$apply.Invoke($null, [object[]]@($mgr.PSObject.BaseObject))
if ($cnt.ReviewPageDescription.ToString() -ne $origReview.ToString()) {
    "ERR|bulgaria ReviewPageDescription was not restored: $($cnt.ReviewPageDescription)"
}
foreach ($m in $menusList) {
    if ($m.Title.ToString() -ne $origByMenu[$m.StringId][0] -or $m.Description.ToString() -ne $origByMenu[$m.StringId][1]) {
        "ERR|bulgaria menu '$($m.StringId)' was not restored"
    }
}
foreach ($o in $firstMenu.CharacterCreationMenuOptions) {
    if ($o.Text.ToString() -ne $origByOpt[$o.StringId][0] -or $o.DescriptionText.ToString() -ne $origByOpt[$o.StringId][1]) {
        "ERR|bulgaria option '$($o.StringId)' was not restored"
    }
}

# 3) Switch back to vlach -> re-applies cleanly.
$setSelCu.SetValue($cnt, $vlachCu)
[void]$apply.Invoke($null, [object[]]@($mgr.PSObject.BaseObject))
if ($cnt.ReviewPageDescription.ToString() -notmatch 'Carpathians') { "ERR|vlach re-apply after bulgaria failed" }

# 4) StoryMode flow: adding narrative_escape_menu switches review description to StoryMode variant and replaces escape menu.
$escOrigTitle = New-Object TaleWorlds.Localization.TextObject 'ORIG_TITLE_escape'
$escOrigDesc = New-Object TaleWorlds.Localization.TextObject 'ORIG_DESC_escape'
$escMenu = $menuCtor.Invoke([object[]]@('narrative_escape_menu', '', '', $escOrigTitle.PSObject.BaseObject, $escOrigDesc.PSObject.BaseObject, $null, $null))
$menusList.Add($escMenu)
[void]$apply.Invoke($null, [object[]]@($mgr.PSObject.BaseObject))
if ($escMenu.Description.ToString() -eq 'ORIG_DESC_escape' -or $cnt.ReviewPageDescription.ToString() -notmatch 'brother') {
    "ERR|StoryMode escape menu or review description not applied: $($cnt.ReviewPageDescription)"
}
$setSelCu.SetValue($cnt, $bulgCu)
[void]$apply.Invoke($null, [object[]]@($mgr.PSObject.BaseObject))
if ($escMenu.Description.ToString() -ne 'ORIG_DESC_escape' -or $cnt.ReviewPageDescription.ToString() -ne $origReview.ToString()) {
    "ERR|StoryMode escape menu or review description not restored for bulgaria"
}
"OK|cc"
'@ | Set-Content -Path $probe -Encoding UTF8
    try {
        $lines = & powershell -NoProfile -ExecutionPolicy Bypass -File $probe -GameDir $GameDir -GameBin $gameBin `
            -VlachDll (Join-Path $ModuleDir 'bin\Win64_Shipping_Client\AD1259.Vlach.dll') -CcStringsXml $ccFile 2>&1
        $refs = @{}
        $ok = $false
        foreach ($l in $lines) {
            $s = "$l"
            if ($s -like 'ERR|*') { $s.Substring(4) }
            elseif ($s -like 'REF|*') { $refs[$s.Substring(4)] = $true }
            elseif ($s -eq 'OK|cc') { $ok = $true }
            elseif ($s -match 'Exception|Error') { "probe error: $s" }
        }
        if (-not $ok) { "character-creation probe did not complete: $($lines -join ' / ')" }
        foreach ($rid in $refs.Keys) {
            if (-not $xmlStrings.ContainsKey($rid)) { "DLL maps string id '$rid' which is missing from vlach_charcreation_strings.xml" }
        }
        foreach ($xid in $xmlStrings.Keys) {
            if (-not $refs.ContainsKey($xid)) { "string '$xid' in vlach_charcreation_strings.xml is not referenced by CharacterCreationTexts" }
        }
    } finally { Remove-Item $probe -ErrorAction SilentlyContinue }
}

# ---------------------------------------------------------------------------------
Invoke-Check '14. Custom Vlach character-creation artwork atlas and sprites are valid' {
    $atlasPath = Join-Path $ModuleDir 'GUI\Textures\vlach_culture_art.png'
    if (-not (Test-Path $atlasPath)) { "missing custom art atlas: $atlasPath"; return }
    Add-Type -AssemblyName System.Drawing
    $bmp = [System.Drawing.Bitmap]::FromFile($atlasPath)
    try {
        if ($bmp.Width -ne 2048 -or $bmp.Height -ne 1024) { "atlas dimensions are $($bmp.Width)x$($bmp.Height), expected 2048x1024" }
        if ($bmp.GetPixel(476, 420).A -lt 200) { 'Posada banner region appears transparent at center' }
        if ($bmp.GetPixel(1140, 300).A -lt 200) { 'Cozia card region appears transparent at center' }
        if ($bmp.GetPixel(1140, 640).A -ne 0) { 'card bottom label strip (y=603..668) should be transparent' }
        if ($bmp.GetPixel(1350, 8).A -ne 0) { 'empty parallax layer region (1344,0,16,16) should be transparent' }
    } finally { $bmp.Dispose() }

    $probe = Join-Path ([IO.Path]::GetTempPath()) ('ad1259vlach_art_' + [guid]::NewGuid().ToString('N') + '.ps1')
    @'
param($GameBin, $VlachDll)
$ErrorActionPreference = 'Stop'
$dirs = @($GameBin, (Split-Path $VlachDll))
$resolving = @{}
[AppDomain]::CurrentDomain.add_AssemblyResolve({ param($s, $e)
    $n = ($e.Name -split ',')[0]
    if ($resolving.ContainsKey($n)) { return $null }
    $resolving[$n] = $true
    try { foreach ($d in $dirs) { $p = Join-Path $d "$n.dll"; if (Test-Path $p) { return [Reflection.Assembly]::LoadFrom($p) } }; return $null }
    finally { $resolving.Remove($n) }
}.GetNewClosure())
[void][Reflection.Assembly]::LoadFrom((Join-Path $GameBin 'TaleWorlds.TwoDimension.dll'))
[void][Reflection.Assembly]::LoadFrom((Join-Path $GameBin 'TaleWorlds.GauntletUI.dll'))
$vl = [Reflection.Assembly]::LoadFrom($VlachDll)
$sd = New-Object TaleWorlds.TwoDimension.SpriteData 'probe'
$tex = [Runtime.Serialization.FormatterServices]::GetUninitializedObject([TaleWorlds.TwoDimension.Texture])
$problems = New-Object 'System.Collections.Generic.List[string]'
$cas = $vl.GetType('AD1259Vlach.CultureArtStyles')
$n = $cas.GetMethod('RegisterCustomSprites').Invoke($null, @($sd.PSObject.BaseObject, $tex.PSObject.BaseObject, 'vlach', $problems.PSObject.BaseObject))
if ($n -ne 5 -or $problems.Count -ne 0) { "ERR|RegisterCustomSprites returned $n with $($problems.Count) problem(s): $($problems -join '; ')" }
foreach ($suf in '', '_1', '_2', '_3', '_4') {
    $sn = 'CharacterCreation\Culture\vlach' + $suf
    if (-not $sd.SpriteExists($sn)) { "ERR|missing custom sprite $sn"; continue }
    $sp = $sd.GetSprite($sn)
    if ($null -eq $sp.Texture) { "ERR|custom sprite $sn has null Texture (category not loaded?)" }
}
$brush = New-Object TaleWorlds.GauntletUI.Brush
$src = New-Object TaleWorlds.GauntletUI.Style (,[TaleWorlds.GauntletUI.BrushLayer[]]@($brush.Layers))
$src.DefaultStyle = $brush.DefaultStyle
$src.Name = 'bulgaria'
$brush.AddStyle($src)
$copy = $cas.GetMethod('CopyStyle').Invoke($null, @($brush.PSObject.BaseObject, 'bulgaria', 'vlach'))
$okAssign = $cas.GetMethod('AssignStyleSprite').Invoke($null, @($copy.PSObject.BaseObject, $sd.PSObject.BaseObject, 'CharacterCreation\Culture\vlach_4'))
if (-not $okAssign -or -not [object]::ReferenceEquals($copy.GetLayer('Default').Sprite, $sd.GetSprite('CharacterCreation\Culture\vlach_4'))) {
    'ERR|AssignStyleSprite did not bind vlach_4 sprite to style layer'
}
"OK|art"
'@ | Set-Content -Path $probe -Encoding UTF8
    try {
        $lines = & powershell -NoProfile -ExecutionPolicy Bypass -File $probe -GameBin $gameBin `
            -VlachDll (Join-Path $ModuleDir 'bin\Win64_Shipping_Client\AD1259.Vlach.dll') 2>&1
        $ok = $false
        foreach ($l in $lines) {
            $s = "$l"
            if ($s -like 'ERR|*') { $s.Substring(4) }
            elseif ($s -eq 'OK|art') { $ok = $true }
            elseif ($s -match 'Exception|Error') { "probe error: $s" }
        }
        if (-not $ok) { "custom art probe did not complete: $($lines -join ' / ')" }
    } finally { Remove-Item $probe -ErrorAction SilentlyContinue }
}

# ---------------------------------------------------------------------------------
Invoke-Check '15. Custom Vlach cultural traits register and patch cleanly' {
    $cu = (Read-XmlFile (Join-Path $data 'vlach_generated_culture.xml')).SelectSingleNode("/SPCultures/Culture[@id='vlach']")
    $cuFeats = @($cu.SelectNodes('cultural_feats/feat') | ForEach-Object { $_.GetAttribute('id') } | Sort-Object)
    $strDoc = Read-XmlFile (Join-Path $data 'vlach_strings.xml')
    $strMap = @{}; foreach ($s in $strDoc.SelectNodes('/strings/string')) { $strMap[$s.GetAttribute('id')] = $s.GetAttribute('text') }
    foreach ($fid in $cuFeats) {
        $sid = 'str_ad1259vlach_feat_' + ($fid -replace '^vlach_', '')
        if (-not $strMap.ContainsKey($sid)) { "missing feat description string '$sid' in vlach_strings.xml" }
        elseif ($strMap[$sid] -notmatch '^\{=ad1259vlach_feat_[a-z0-9_]+\}\S') { "feat string '$sid' lacks localisation id" }
        elseif ($strMap[$sid] -match 'Khuzait|Battanian|Calradia') { "feat string '$sid' mentions a vanilla faction" }
    }

    $probe = Join-Path ([IO.Path]::GetTempPath()) ('ad1259vlach_feats_' + [guid]::NewGuid().ToString('N') + '.ps1')
    @'
param($GameDir, $GameBin, $VlachDll)
$ErrorActionPreference = 'Stop'
$harmonyDir = Join-Path $GameDir 'Modules\Bannerlord.Harmony\bin\Win64_Shipping_Client'
$dirs = @($GameBin, $harmonyDir, (Split-Path $VlachDll))
$resolving = @{}
[AppDomain]::CurrentDomain.add_AssemblyResolve({ param($s, $e)
    $n = ($e.Name -split ',')[0]
    if ($resolving.ContainsKey($n)) { return $null }
    $resolving[$n] = $true
    try { foreach ($d in $dirs) { $p = Join-Path $d "$n.dll"; if (Test-Path $p) { return [Reflection.Assembly]::LoadFrom($p) } }; return $null }
    finally { $resolving.Remove($n) }
}.GetNewClosure())

$os = [Reflection.Assembly]::LoadFrom((Join-Path $GameBin 'TaleWorlds.ObjectSystem.dll'))
$cs = [Reflection.Assembly]::LoadFrom((Join-Path $GameBin 'TaleWorlds.CampaignSystem.dll'))
$harm = [Reflection.Assembly]::LoadFrom((Join-Path $harmonyDir '0Harmony.dll'))
$vl = [Reflection.Assembly]::LoadFrom($VlachDll)

$vf = $vl.GetType('AD1259Vlach.VlachCulturalFeats')
$featIds = @($vf.GetField('FeatIds').GetValue($null))
"FEATS|" + (($featIds | Sort-Object) -join ',')

$hInst = New-Object HarmonyLib.Harmony 'AD1259.Vlach.TestFeats'
$problems = New-Object 'System.Collections.Generic.List[string]'
$patchCount = $vf.GetMethod('Patch').Invoke($null, @($hInst.PSObject.BaseObject, $problems.PSObject.BaseObject))
if ($patchCount -ne 6 -or $problems.Count -ne 0) { "ERR|VlachCulturalFeats.Patch returned $patchCount with $($problems.Count) problem(s): $($problems -join '; ')" }

$om = [TaleWorlds.ObjectSystem.MBObjectManager]::Init()
$regType = $om.GetType().GetMethod('RegisterType', [Reflection.BindingFlags]'Public,Instance').MakeGenericMethod($cs.GetType('TaleWorlds.CampaignSystem.CharacterDevelopment.FeatObject'))
$regType.Invoke($om, @('FeatObject', 'FeatObjects', [uint32]1, $true, $false)) | Out-Null
$vf.GetMethod('RegisterAll').Invoke($null, @($om.PSObject.BaseObject)) | Out-Null
# Idempotent on same ObjectManager and clean across a second ObjectManager (simulating reload/new campaign).
$firstGuides = $vf.GetProperty('CarpathianGuides').GetValue($null)
$vf.GetMethod('RegisterAll').Invoke($null, @($om.PSObject.BaseObject)) | Out-Null
if (-not [object]::ReferenceEquals($firstGuides, $vf.GetProperty('CarpathianGuides').GetValue($null))) { 'ERR|RegisterAll is not idempotent on same ObjectManager' }
$om2 = [TaleWorlds.ObjectSystem.MBObjectManager]::Init()
$regType.Invoke($om2, @('FeatObject', 'FeatObjects', [uint32]1, $true, $false)) | Out-Null
$vf.GetMethod('RegisterAll').Invoke($null, @($om2.PSObject.BaseObject)) | Out-Null
if ([object]::ReferenceEquals($firstGuides, $vf.GetProperty('CarpathianGuides').GetValue($null))) { 'ERR|RegisterAll reused stale FeatObject from previous ObjectManager' }

foreach ($prop in @(@('CarpathianGuides', 0.5), @('TranshumantFlocks', 0.25), @('FrontierHorsemen', -0.1))) {
    $fo = $vf.GetProperty($prop[0]).GetValue($null)
    if ($null -eq $fo) { "ERR|feat property $($prop[0]) is null"; continue }
    if (-not $fo.IsPositive) { "ERR|feat $($prop[0]) is not positive" }
    if ([Math]::Abs($fo.EffectBonus - $prop[1]) -gt 0.0001) { "ERR|feat $($prop[0]) EffectBonus is $($fo.EffectBonus), expected $($prop[1])" }
    if ($fo.Description.ToString() -match 'Khuzait|Battanian|Calradia') { "ERR|feat $($prop[0]) description mentions vanilla faction: $($fo.Description)" }
}
"OK|feats"
'@ | Set-Content -Path $probe -Encoding UTF8
    try {
        $lines = & powershell -NoProfile -ExecutionPolicy Bypass -File $probe -GameDir $GameDir -GameBin $gameBin `
            -VlachDll (Join-Path $ModuleDir 'bin\Win64_Shipping_Client\AD1259.Vlach.dll') 2>&1
        $ok = $false
        $dllFeats = ''
        foreach ($l in $lines) {
            $s = "$l"
            if ($s -like 'ERR|*') { $s.Substring(4) }
            elseif ($s -like 'FEATS|*') { $dllFeats = $s.Substring(6) }
            elseif ($s -eq 'OK|feats') { $ok = $true }
            elseif ($s -match 'Exception|Error') { "probe error: $s" }
        }
        if (-not $ok) { "cultural feats probe did not complete: $($lines -join ' / ')" }
        if ($dllFeats -ne ($cuFeats -join ',')) { "culture feats ($($cuFeats -join ',')) differ from DLL VlachCulturalFeats ($dllFeats)" }
    } finally { Remove-Item $probe -ErrorAction SilentlyContinue }
}

Write-Host ''
if ($script:failed -gt 0) { Write-Host "$script:failed check(s) failed." -ForegroundColor Red; exit 1 }
Write-Host 'All checks passed.' -ForegroundColor Green
exit 0
