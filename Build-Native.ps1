param(
    [Parameter(Mandatory=$true)][string]$DependencyRoot,
    [string]$PrebuiltSDK,
    [string]$CMake='cmake',
    [string]$Generator='Visual Studio 18 2026',
    [string]$BuildDir
)
$ErrorActionPreference='Stop'
if(!$BuildDir){$BuildDir=Join-Path $PSScriptRoot 'build/native'}
$options=@('-S',$PSScriptRoot,'-B',$BuildDir,'-G',$Generator,'-A','x64',"-DCMAKE_PREFIX_PATH=$DependencyRoot")
if($PrebuiltSDK){$options+="-DSKYCLIMB_PREBUILT_SDK=$PrebuiltSDK"}
& $CMake @options
if($LASTEXITCODE){throw 'CMake configure failed'}
& $CMake --build $BuildDir --config Release --target SkyClimbIdleNative GateTests LoaderTests InputGuardTests --parallel 2
if($LASTEXITCODE){throw 'Native build failed'}
& $CMake --build $BuildDir --config Release --target RUN_TESTS
if($LASTEXITCODE){throw 'Native tests failed'}
