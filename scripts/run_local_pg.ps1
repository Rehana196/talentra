param(
    [ValidateSet("start", "stop", "psql", "status")]
    [string]$Action = "status"
)

$PgBin = "C:\Program Files\PostgreSQL\19\bin"
$Root = Split-Path -Parent $PSScriptRoot
$PgData = Join-Path $Root ".pgdata"
$PgLog = Join-Path $Root "outputs\pg_server.log"
$Port = "55439"

switch ($Action) {
    "start" {
        & "$PgBin\pg_ctl.exe" -D $PgData -l $PgLog start
    }
    "stop" {
        & "$PgBin\pg_ctl.exe" -D $PgData stop -m fast
    }
    "status" {
        & "$PgBin\pg_ctl.exe" -D $PgData status
    }
    "psql" {
        & "$PgBin\psql.exe" -h 127.0.0.1 -p $Port -U postgres -d talentra_db
    }
}
