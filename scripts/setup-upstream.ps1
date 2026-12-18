#Requires -Version 5.1
$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$git = (Get-Command git -CommandType Application | Select-Object -First 1).Source
$topLevel = & $git -C $repoRoot rev-parse --show-toplevel
if ($LASTEXITCODE -ne 0 -or [IO.Path]::GetFullPath($topLevel) -ne [IO.Path]::GetFullPath($repoRoot)) {
    throw '请在模板仓库根目录的 scripts 子目录内运行此脚本。'
}

$upstreams = [ordered]@{
    'upstream-backend' = 'https://github.com/YunaiV/ruoyi-vue-pro.git'
    'upstream-web' = 'https://github.com/yudaocode/yudao-ui-admin-vue3.git'
    'upstream-admin-uniapp' = 'https://github.com/yudaocode/yudao-ui-admin-uniapp.git'
    'upstream-mall' = 'https://github.com/yudaocode/yudao-mall-uniapp.git'
}

$remoteNames = & $git -C $repoRoot remote
if ($LASTEXITCODE -ne 0) {
    throw '读取 Git Remote 列表失败。'
}

# 兼容旧版模板中已配置的管理移动端 Remote。
$legacyName = 'upstream-mobile'
$adminName = 'upstream-admin-uniapp'
if ($legacyName -cin $remoteNames) {
    if ($adminName -cin $remoteNames) {
        Write-Warning "两个管理移动端 Remote 均已存在，保留 $legacyName，后续使用 $adminName。"
    } else {
        $legacyUrls = @(& $git -C $repoRoot config --get-all "remote.$legacyName.url")
        if ($LASTEXITCODE -gt 1) {
            throw "读取 $legacyName 的地址失败。"
        }
        if ($legacyUrls.Count -eq 1 -and $legacyUrls[0] -ceq $upstreams[$adminName]) {
            & $git -C $repoRoot remote rename $legacyName $adminName
            if ($LASTEXITCODE -ne 0) {
                throw "将 $legacyName 重命名为 $adminName 失败。"
            }
            Write-Host "已将 $legacyName 重命名为 $adminName"
            $remoteNames = @($remoteNames -cne $legacyName) + $adminName
        } else {
            Write-Warning "$legacyName 的地址与官方地址不同，保留该 Remote 并配置 $adminName。"
        }
    }
}

foreach ($name in $upstreams.Keys) {
    $url = $upstreams[$name]
    if ($name -cnotin $remoteNames) {
        & $git -C $repoRoot remote add $name $url
        if ($LASTEXITCODE -ne 0) {
            throw "添加 $name 失败。"
        }
        Write-Host "已添加 $name"
        continue
    }

    $current = @(& $git -C $repoRoot config --get-all "remote.$name.url")
    if ($LASTEXITCODE -gt 1) {
        throw "读取 $name 的地址失败。"
    }
    if ($current.Count -eq 1 -and $current[0] -ceq $url) {
        Write-Host "$name 已正确配置"
        continue
    }

    Write-Warning "$name 的地址与官方地址不同。官方地址为 $url"
    try {
        $answer = Read-Host '输入 y 确认替换其 fetch URL，其他输入保留现有配置 [y/N]'
    } catch {
        Write-Warning "无法读取确认输入，已保留 $name。"
        continue
    }
    if ($answer -notmatch '^(y|yes)$') {
        Write-Host "已保留 $name"
        continue
    }

    & $git -C $repoRoot config --local --replace-all "remote.$name.url" $url
    if ($LASTEXITCODE -ne 0) {
        throw "更新 $name 失败。"
    }
    Write-Host "已更新 $name"
}

Write-Host ''
Write-Host '当前 Git Remote 配置'
$remoteConfig = & $git -C $repoRoot remote -v
if ($LASTEXITCODE -ne 0) {
    throw '展示 Git Remote 配置失败。'
}
$remoteConfig -replace '(://)[^/\s]+@', '$1[redacted]@'
