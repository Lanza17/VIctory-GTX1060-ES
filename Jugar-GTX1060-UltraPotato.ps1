<#
.SYNOPSIS
  Lanzador Ultra Potato (GTX 1060 6 GB / GTX 1660 / 16 GB RAM) para VIctory-GTX1060-ES.
.EXAMPLE
  .\Jugar-GTX1060-UltraPotato.ps1
  .\Jugar-GTX1060-UltraPotato.ps1 -Ram16GB
  .\Jugar-GTX1060-UltraPotato.ps1 -ConSombras -Scale 0.5
  .\Jugar-GTX1060-UltraPotato.ps1 -PrecompilarShaders
#>
param(
    [string]$Exe,
    [double]$Scale = 0.4,
    [switch]$Ram16GB,
    [switch]$ConSombras,
    [switch]$SinHud,
    [switch]$PrecompilarShaders
)

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$cfgFile = Join-Path $root '.game-path.txt'

function Resolve-GameExe([string]$InputPath) {
    if ($InputPath) {
        $clean = $InputPath.Trim().Trim('"')
        if (Test-Path (Join-Path $clean 'game_scarlett_master.exe')) {
            return (Join-Path $clean 'game_scarlett_master.exe')
        }
        if (Test-Path $clean) { return $clean }
    }
    if (Test-Path $cfgFile) {
        $saved = (Get-Content $cfgFile -Raw).Trim().Trim('"')
        if ($saved -and (Test-Path $saved)) { return $saved }
    }
    if ($env:VICTORY_GAME_DIR -and (Test-Path (Join-Path $env:VICTORY_GAME_DIR 'game_scarlett_master.exe'))) {
        return (Join-Path $env:VICTORY_GAME_DIR 'game_scarlett_master.exe')
    }
    Write-Host ""
    Write-Host "=================================================================" -ForegroundColor Cyan
    Write-Host "  VIctory-GTX1060-ES  |  Modo Ultra Potato (6 GB VRAM / 16 GB RAM)" -ForegroundColor Cyan
    Write-Host "=================================================================" -ForegroundColor Cyan
    Write-Host "Arrastra la carpeta de tu copia (o el archivo game_scarlett_master.exe) y presiona Enter:"
    $ans = (Read-Host "Ruta del juego").Trim().Trim('"')
    if (Test-Path (Join-Path $ans 'game_scarlett_master.exe')) {
        $ans = Join-Path $ans 'game_scarlett_master.exe'
    }
    if (-not (Test-Path $ans)) {
        throw "No se encontro game_scarlett_master.exe en '$ans'."
    }
    Set-Content -Path $cfgFile -Value $ans -Encoding UTF8
    return $ans
}

$gameExe = Resolve-GameExe $Exe
$victoryBin = Join-Path $root 'target\release\victory.exe'
if (-not (Test-Path $victoryBin)) {
    Write-Host "[!] No se encontro target\release\victory.exe. Compilando primero con scripts\Compilar-AVX2.ps1..." -ForegroundColor Yellow
    & (Join-Path $root 'scripts\Compilar-AVX2.ps1')
}

# Limpiar cualquier proceso previo para liberar VRAM/RAM
Get-Process -Name 'victory*' -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue

# Carpetas locales portables (fuera del repo si el usuario no definió VICTORY_CACHE_DIR)
$store = Join-Path (Split-Path $root) 'victory-gtx1060-data'
if (-not $env:VICTORY_CACHE_DIR) { $env:VICTORY_CACHE_DIR = Join-Path $store 'cache' }
if (-not $env:VICTORY_DATA_DIR)  { $env:VICTORY_DATA_DIR  = Join-Path $store 'data' }
New-Item -ItemType Directory -Force -Path $env:VICTORY_CACHE_DIR, $env:VICTORY_DATA_DIR | Out-Null

$rtPath = Join-Path $root 'scripts\rt_off_hashes.txt'
$rt = if (Test-Path $rtPath) { (Get-Content $rtPath -Raw).Trim() } else { 'none' }

# Skips quirúrgicos verificados (NUNCA tocan ShadowMasks, ScreenProbes, LocalLights, SSS ni Alpha)
$skips = @(
    'MirrorReflection','PuddleDetect','TrailmapDeform','RTDistantShadow',
    'CS_CloudMap','CS_CloudDensityField','CS_MotionBlurDownSample','PS_LensDistortion','CS_ApplyAeroWakesToWindField',
    'CS_TransmissionVolumetrics','CS_ResolveVolumetrics','CS_RayMiss_Volumetrics','CS_WorldSpaceFogVolumeClusters','CS_FogVolumeMixer','PS_FogBlur',
    'CS_RayPrePass_Opaque_SSR','CS_RayPrePass_Alpha_SSR','CS_RayPrePass_Water_SSR','CS_ResolveScreenSpace_GBufferSSR',
    'CS_BloomDownsampleKaris','PS_DownSampleBloomFilter','PS_UpSampleBloomFilterBlend','CS_DOF2TileClassification',
    'CS_ProjDecalClassify','CS_ProjDecalReduceClassification','CS_ProjDecalResolve','CS_ProjDecalCut',
    'CS_ClassifyWeatheringTiles','CS_GenerateWeatheringIndirectArgs'
)
if (-not $ConSombras) {
    $skips += @(
        'CascadeShadows','Cascade_Transform','ParaboloidShadows','PS_shadow_',
        'VS_Cable_LocalShadow','PS_SmhLocalShadow','CS_RTShadowTrace32','CS_RaytraceShadows',
        'CS_TraceShadowRays','CS_LaserLightShadowRaytracing','CS_DensityShadowMap'
    )
}

# Detección automática de hilos según núcleos físicos del CPU
$cores = [Environment]::ProcessorCount
$thinThreads = if ($cores -le 6) { '3' } elseif ($cores -le 8) { '4' } else { '6' }

$more = @{
    VICTORY_NO_WATCHDOG          = '1'
    VICTORY_THIN_THREADS         = $thinThreads
    VICTORY_JOIN_PARTS           = $thinThreads
    VICTORY_HELPER_PRIORITY      = '1'

    # Olas 1-5: estabilidad, CPU lock-free y GPU Pascal
    VICTORY_BVH_INPUT_SKIP       = '1'
    VICTORY_BVH_COPY             = '0'
    VICTORY_CARD_AWAKE           = '0'
    VICTORY_CARD_COMPARE_EVERY   = '30'
    VICTORY_CARD_TOUCHED         = '1'
    VICTORY_TEARING              = '1'
    VICTORY_SAMPLER_ORDER        = '1'
    VICTORY_SYNC_FINE            = '1'
    VICTORY_LAND_SKIP            = '1'
    VICTORY_PRELUDE_POOL         = '1'
    VICTORY_KEEP_LIST_VIEWS      = '1'
    VICTORY_SKIP_IDLE_SYNCS      = '2'
    VICTORY_DYNAMIC_WAIT         = '1'
    VICTORY_PAGE_ASK             = '1'
    VICTORY_DXIL_CACHE_MB        = '16'
    VICTORY_LOW_SHADOWS          = '2'
    VICTORY_LOW_VOLUMETRIC       = '1'
    VICTORY_MAX_ANISO            = '4'
    VICTORY_SHARPEN              = '0.25'
    VICTORY_SHADOW_LIFT          = '0.35'
    VICTORY_AMBIENT              = 'constant:0.15'
    VICTORY_PANEL_POS            = 'top-right'
    VICTORY_SKIP_NAMES           = ($skips -join ',')

    # Memoria 6 GB VRAM + 16-20 GB RAM (punto dulce verificado sin tirones MakeResident)
    VICTORY_FREED_COPIES         = 'drop'
    VICTORY_CARD_CPU_HEAP        = '0'
    VICTORY_CARD_BUFFERS_MIN_KB  = '256'
    VICTORY_CARD_BUFFERS_MB      = if ($Ram16GB) { '1024' } else { '1280' }
    VICTORY_CARD_WINDOWS_MB      = if ($Ram16GB) { '768' }  else { '1024' }
    VICTORY_TEXTURE_MAX          = '512'
    VICTORY_TEXTURE_MAX_DIM      = '512'
    VICTORY_TEXTURE_MAX_DIM_AUX  = '256'
    VICTORY_TEXTURE_PRESSURE_CAP = '1'
    VICTORY_TEXTURE_CATCHUP      = '0'
    VICTORY_TEXTURE_STAGE_MB     = '32'
    VICTORY_TEXTURE_STAGE_MS     = '4'
    VICTORY_EARLY_TEXTURES_MS    = '8'
    VICTORY_PIPELINE_WAIT_MS     = '1'
    VICTORY_TARGET_SWEEP         = '1'
    VICTORY_POOL_BLOCK_MB        = '16'
    VICTORY_WC_NO_BACK           = '1'
    VICTORY_WC_NO_BACK_MIN_KB    = '1024'
    VICTORY_SEND_SPARE_MB        = if ($Ram16GB) { '16' } else { '32' }
    VICTORY_SNAPSHOT_POOL_MB     = if ($Ram16GB) { '64' } else { '128' }
    VICTORY_WINDOW_IDLE_MS       = if ($Ram16GB) { '3000' } else { '5000' }
    VICTORY_SWEEP_ASYNC          = '0'
    VICTORY_BURY_ASYNC           = '0'
    VICTORY_TABLE_MEMO           = '1'
    VICTORY_XMEM_SECTION_KB      = '20000-21000'
    VICTORY_AUTO_A               = '150'
    VICTORY_LOG                  = 'error'
    VICTORY_SKIP_PIPELINES       = $rt
}

if ($Ram16GB) {
    $more['VICTORY_RESIDENCY_LIMITED'] = '1'
    Write-Host "[16 GB RAM] Perfil agresivo de commit/RAM activado (recomendado Pagefile 24-32 GB en SSD)." -ForegroundColor Yellow
}

if ($PrecompilarShaders) {
    $gameDir = Split-Path $gameExe
    Write-Host "Precompilando shaders de $gameDir en $env:VICTORY_CACHE_DIR ..." -ForegroundColor Cyan
    & (Join-Path $root 'scripts\play-1060.ps1') -Shaders @($gameDir) -Build release -Scale $Scale -MipDrop 2 -More $more
    return
}

$hudSwitch = -not $SinHud
& (Join-Path $root 'scripts\play-1060.ps1') `
    -Exe $gameExe -Build release -Scale $Scale -MipDrop 2 -Hud:$hudSwitch -Kbm `
    -More $more
