#include <Windows.h>
#include <bit>
#include <cassert>
#include <cstdint>
#include <initializer_list>

// The host layout is SKSE::Impl::SKSEInterface; null capabilities prevent game access.
struct Host {
    std::uint32_t skseVersion, runtimeVersion, editorVersion, isEditor;
    void* (*QueryInterface)(std::uint32_t);
    std::uint32_t (*GetPluginHandle)();
    std::uint32_t (*GetReleaseIndex)();
    const void* (*GetPluginInfo)(const char*);
};
static unsigned queries = 0;
static void* MissingInterface(std::uint32_t) { ++queries; return nullptr; }
constexpr std::uint32_t Version(unsigned a, unsigned b, unsigned c) {
    return (a << 24) | (b << 16) | (c << 4);
}
int wmain(int argc, wchar_t** argv) {
    assert(argc == 2);
    const auto module = LoadLibraryW(argv[1]);
    assert(module);
    const auto version = reinterpret_cast<const std::uint32_t*>(GetProcAddress(module, "SKSEPlugin_Version"));
    assert(version && version[1] == Version(2,1,1));
    assert(version[0x34C / 4] == 0); // No numeric minimum SKSE version in exported metadata.
    for (unsigned i = 0; i < 16; ++i) assert(version[0x30C / 4 + i] == 0);
    assert((version[0x308 / 4] & 5) == 5); // Address Library and updated structures, no runtime list.
    const auto load = std::bit_cast<bool (*)(const Host*)>(GetProcAddress(module, "SKSEPlugin_Load"));
    assert(load);
    assert(!load(nullptr));
    for (const auto runtime : {Version(1,6,1170), Version(1,6,1179), Version(1,7,99), Version(1,7,104), Version(1,8,0)}) {
      for (const auto skseVersion : {0u, Version(1,7,3), Version(2,0,0), Version(2,2,0), Version(2,3,1), Version(3,0,0)}) {
        queries = 0;
        Host host{skseVersion, runtime, 0, 0, MissingInterface, nullptr, nullptr, nullptr};
        assert(!load(&host));
        assert(queries == 3); // Every runtime reaches the real capability checks in the built DLL.
        queries = 0;
        host.isEditor = 1;
        assert(!load(&host));
        assert(queries == 0);
      }
    }
    assert(FreeLibrary(module));
}
