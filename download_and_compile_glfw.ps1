Param(
    [parameter(Mandatory=$true,Position=0)][String]$GLFW_VERSION,
    [parameter(Mandatory=$false,Position=1)][String]$EXTRA_CMAKE_PARAMETERS
)

New-Item -ItemType Directory -Force -Path tmp

try{
    Invoke-WebRequest -Uri https://github.com/glfw/glfw/releases/download/$GLFW_VERSION/glfw-$GLFW_VERSION.zip -OutFile tmp/source.zip -Resume
} catch [System.NullReferenceException] {
}

Expand-Archive -Path tmp/source.zip -DestinationPath tmp/ -Force
if (Test-Path tmp/src) {
    Remove-Item -Recurse -Path tmp/src
}
Rename-Item -Path tmp/glfw-$GLFW_VERSION -NewName src

mkdir tmp/src/build
Push-Location tmp/src/build
cmake -DCMAKE_BUILD_TYPE=Release -DGLFW_BUILD_EXAMPLES=OFF -DGLFW_BUILD_TESTS=OFF -DGLFW_BUILD_DOCS=OFF -DBUILD_SHARED_LIBS=ON $EXTRA_CMAKE_PARAMETERS ..
if ($LastExitCode -ne 0) {
    throw "Cmake configuration failed with code: $LastExitCode"
}

cmake --build . -j --config Release
if ($LastExitCode -ne 0) {
    throw "GLFW compilation failed with code: $LastExitCode"
}

Pop-Location