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
    const auto load = std::bit_cast<bool (*)(const Host*)>(GetProcAddress(module, "SKSEPlugin_Load"));
    assert(load);
    assert(!load(nullptr));
    for (const auto runtime : {Version(1,6,1170), Version(1,6,1179), Version(1,7,99), Version(1,7,104), Version(1,8,0)}) {
        queries = 0;
        Host host{Version(2,2,0), runtime, 0, 0, MissingInterface, nullptr, nullptr, nullptr};
        assert(!load(&host));
        assert(queries == 3); // Every runtime reaches the real capability checks in the built DLL.
        queries = 0;
        host.isEditor = 1;
        assert(!load(&host));
        assert(queries == 0);
    }
    assert(FreeLibrary(module));
}
