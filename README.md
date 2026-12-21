# Flask
A client plugin for TF2 to implement and expose new feature for observation, with Windows and Linux support, always.

## Building
### Windows
- Install Visual Studio with the "Desktop development with C++" workload (CI builds with Visual Studio 2026)
- Install [CMake](https://cmake.org/) 3.19 or later
- Download [ninja](https://ninja-build.org/) and make it `$PATH` accessible
- Clone repository (`git clone --recurse-submodules https://github.com/drunderscore/Flask`)
- Open an "x64 Native Tools Command Prompt" for Visual Studio and `cd` into the source tree
- `mkdir Build` and `cd Build`
- `cmake -G Ninja -DCMAKE_BUILD_TYPE=RelWithDebInfo ..`
  - The first configure needs an internet connection and takes a while: CMake downloads Boost, Abseil and Protobuf itself, so there is nothing else to install.
  - You can omit `-G Ninja` if you want to open it in Visual Studio, but I never use it so you're on your own.
- `ninja`
  - This also builds the Source SDK's `tier1` and `mathlib` libraries from the `source-sdk-2013` submodule.
- You now have `Flask.dll`.
