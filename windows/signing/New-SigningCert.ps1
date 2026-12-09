<#
.SYNOPSIS
    生成一把本地自签名代码签名证书（不进仓库）。

.DESCRIPTION
    仓库不再存放任何私钥。需要给 AntiSleep.exe 签名时，在自己机器上跑一遍
    本脚本，会生成：
        AntiSleep.pfx  —— 带私钥的证书容器（签名用，切勿提交）
        AntiSleep.cer  —— 只含公钥的证书（给人导入用）
    签名：
        signtool sign /f AntiSleep.pfx /p <你设的密码> /fd sha256 AntiSleep.exe
    想在 GitHub Actions 里自动签名，把 pfx 转成 base64 存进仓库 secret：
        [Convert]::ToBase64String([IO.File]::ReadAllBytes("AntiSleep.pfx")) | Set-Clipboard
    然后新建 secrets.ANTISLEEP_PFX_BASE64 与 secrets.ANTISLEEP_PFX_PASSWORD。

.NOTES
    自签名证书只有「让 exe 带上签名、少一次 SmartScreen 提示」的作用，
    不具备任何防伪能力：任何人拿到这份私钥都能冒充发布者。别把别人给的
    根证书装进「受信任的根证书颁发机构」——那等于信任对方签的任何东西。
#>
[CmdletBinding()]
param(
    [string]$Subject = "CN=Lxy-code-c",
    [string]$OutDir = $PSScriptRoot,
    [securestring]$Password
)

$ErrorActionPreference = "Stop"

if (-not $Password) {
    $Password = Read-Host -AsSecureString "给 pfx 设一个密码（签名时需要）"
}

Write-Host "生成自签名代码签名证书：$Subject"
$cert = New-SelfSignedCertificate `
    -Type CodeSigningCert `
    -Subject $Subject `
    -KeyAlgorithm RSA `
    -KeyLength 3072 `
    -HashAlgorithm SHA256 `
    -KeyExportPolicy Exportable `
    -NotAfter (Get-Date).AddYears(10) `
    -CertStoreLocation "Cert:\CurrentUser\My"

$pfx = Join-Path $OutDir "AntiSleep.pfx"
$cer = Join-Path $OutDir "AntiSleep.cer"

Export-PfxCertificate -Cert $cert -FilePath $pfx -Password $Password | Out-Null
Export-Certificate -Cert $cert -FilePath $cer | Out-Null

Write-Host "已生成："
Write-Host "  $pfx  （含私钥，不要提交、不要外传）"
Write-Host "  $cer  （只含公钥，可以分发）"
Write-Host ""
Write-Host "指纹：$($cert.Thumbprint)"
Write-Host "提交前确认：git status 里不应出现 .pfx / .key / .pem"
