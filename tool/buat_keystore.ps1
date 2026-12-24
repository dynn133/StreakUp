# Membuat keystore untuk menandatangani aplikasi, lalu android/key.properties.
# Kata sandi diketik sendiri dan tidak ditampilkan di layar.
#
# Jalankan dari folder project:
#   powershell -ExecutionPolicy Bypass -File tool\buat_keystore.ps1

$ErrorActionPreference = 'Stop'
$keystore = Join-Path $env:USERPROFILE 'upload-keystore.jks'
$properties = Join-Path $PSScriptRoot '..\android\key.properties'

# Keystore lama tidak boleh tertimpa, karena aplikasi tidak bisa diperbarui
# tanpa keystore yang sama.
if ((Test-Path $keystore) -or (Test-Path $properties)) {
    Write-Host 'Keystore atau key.properties sudah ada. Tidak ada yang diubah.'
    exit 1
}

function Read-Password($text) {
    $secure = Read-Host $text -AsSecureString
    return (New-Object Net.NetworkCredential('', $secure)).Password
}

$password = Read-Password 'Kata sandi keystore (huruf dan angka, minimal 8)'
if ($password -notmatch '^[A-Za-z0-9]{8,}$') {
    Write-Host 'Gunakan minimal 8 huruf atau angka, tanpa spasi dan simbol.'
    exit 1
}
if ($password -cne (Read-Password 'Ulangi kata sandi')) {
    Write-Host 'Kata sandi tidak sama. Jalankan lagi.'
    exit 1
}

# Lewat variabel sementara, supaya kata sandi tidak tercatat di perintah.
$env:KEYSTORE_PASSWORD = $password
try {
    & keytool -genkeypair -keystore $keystore -storetype PKCS12 `
        -keyalg RSA -keysize 2048 -validity 10000 -alias upload `
        -dname 'CN=Syafaruddin, OU=KebiasaanKu, C=ID' `
        -storepass:env KEYSTORE_PASSWORD
    if ($LASTEXITCODE -ne 0) { throw 'keytool gagal membuat keystore.' }
} finally {
    Remove-Item Env:KEYSTORE_PASSWORD
}

$lines = @(
    "storePassword=$password",
    "keyPassword=$password",
    'keyAlias=upload',
    "storeFile=$($keystore -replace '\\', '/')"
)
# Tanpa BOM, karena Gradle tidak bisa membacanya.
[IO.File]::WriteAllLines([IO.Path]::GetFullPath($properties), $lines)

Write-Host ''
Write-Host "Selesai. Keystore: $keystore"
Write-Host 'Simpan salinan keystore dan kata sandinya di tempat aman.'
Write-Host 'Jangan pernah mengunggah keduanya ke GitHub.'
