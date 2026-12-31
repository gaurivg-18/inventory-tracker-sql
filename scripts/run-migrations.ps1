
param(
    [Parameter(Mandatory = $true)]
    [string]$Database,

    [string]$Username = "postgres",

    [string]$PsqlPath = "C:\Program Files\PostgreSQL\19\bin\psql.exe"
)

$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
$MigrationDirectory = Join-Path $ProjectRoot "database\migrations"

if (-not (Test-Path $PsqlPath)) {
    throw "PostgreSQL psql.exe was not found: $PsqlPath"
}

if (-not (Test-Path $MigrationDirectory)) {
    throw "Migration directory not found: $MigrationDirectory"
}

Write-Host "`nStarting database migrations..." -ForegroundColor Cyan
Write-Host "Database: $Database"

# Create migration tracking table
& $PsqlPath -U $Username -d $Database `
    -v ON_ERROR_STOP=1 `
    -c "CREATE TABLE IF NOT EXISTS schema_migrations (
        version VARCHAR(20) PRIMARY KEY,
        description VARCHAR(255) NOT NULL,
        applied_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
    );"

if ($LASTEXITCODE -ne 0) {
    throw "Could not create migration tracking table."
}

# Find and sort migration files
$Migrations = Get-ChildItem $MigrationDirectory -File |
    Where-Object { $_.Name -match '^V(\d+)__.+\.sql$' } |
    Sort-Object { [int]($_.Name -replace '^V(\d+)__.+$', '$1') }

foreach ($Migration in $Migrations) {

    $Version = [regex]::Match(
        $Migration.Name,
        '^V(\d+)__'
    ).Groups[1].Value

    $AlreadyApplied = & $PsqlPath -U $Username -d $Database `
        -t -A `
        -c "SELECT EXISTS (
            SELECT 1 FROM schema_migrations
            WHERE version = '$Version'
        );"

    if ($LASTEXITCODE -ne 0) {
        throw "Could not check migration status."
    }

    if ($AlreadyApplied.Trim() -eq "t") {
        Write-Host "SKIPPED: $($Migration.Name)" -ForegroundColor Yellow
        continue
    }

    Write-Host "Applying: $($Migration.Name)" -ForegroundColor Cyan

    $MigrationSQL = Get-Content $Migration.FullName -Raw

    $TrackingSQL = @"

INSERT INTO schema_migrations (version, description)
VALUES ('$Version', '$($Migration.Name)');
"@

    $TemporaryFile = Join-Path $env:TEMP "inventory_migration_$Version.sql"

    try {
        [System.IO.File]::WriteAllText(
            $TemporaryFile,
            $MigrationSQL + "`r`n" + $TrackingSQL
        )

        & $PsqlPath -U $Username -d $Database `
            -v ON_ERROR_STOP=1 `
            -1 `
            -f $TemporaryFile

        if ($LASTEXITCODE -ne 0) {
            throw "Migration failed: $($Migration.Name)"
        }

        Write-Host "SUCCESS: $($Migration.Name)" -ForegroundColor Green
    }
    finally {
        if (Test-Path $TemporaryFile) {
            Remove-Item $TemporaryFile -Force
        }
    }
}

Write-Host "`nMigration process completed." -ForegroundColor Green
