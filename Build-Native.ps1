param(
    [ValidateSet('1.6.1170','1.7.104')][string]$Runtime='1.7.104',
    [Parameter(Mandatory=$true)][string]$DependencyRoot,
    [string]$PrebuiltSDK,
    [string]$CMake='cmake',
    [string]$Generator='Visual Studio 18 2026',
    [string]$BuildDir
)
$ErrorActionPreference='Stop'
if(!$BuildDir){$BuildDir=Join-Path $PSScriptRoot "build/$Runtime"}
$options=@('-S',$PSScriptRoot,'-B',$BuildDir,'-G',$Generator,'-A','x64',"-DCMAKE_PREFIX_PATH=$DependencyRoot","-DSKYCLIMB_RUNTIME=$Runtime")
if($PrebuiltSDK){$options+="-DSKYCLIMB_PREBUILT_SDK=$PrebuiltSDK"}
& $CMake @options
if($LASTEXITCODE){throw 'CMake configure failed'}
& $CMake --build $BuildDir --config Release --target SkyClimbIdleNative GateTests LoaderTests --parallel 2
if($LASTEXITCODE){throw 'Native build failed'}
& $CMake --build $BuildDir --config Release --target RUN_TESTS
if($LASTEXITCODE){throw 'Native tests failed'}
