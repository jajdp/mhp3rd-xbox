// The way in for an Xbox in Developer Mode (MHP3RD_UWP). This file goes into profiles/mhp3rd/host/platform/.
//
// On UWP, SDL_RunApp creates the view and calls the game on the view's thread. It has to be that one: it is the
// thread whose CoreWindow Dozen presents to, and with /STACK:67108864 it gets the 64 MiB that the recompiled code
// needs. A UWP app is given no environment variables and no command line, so the variables Yakumo reads are set
// here: its data directory is LocalState, and LocalState\entorno.txt adds or changes others, one NAME=value per
// line. What the program prints goes to LocalState\yakumo.log, and the one before is kept as yakumo-previous.log.
// There is no debugger on the console, so serious exceptions are written there too, with the module and the offset
// they happened at.

#include <windows.h>

#include <SDL3/SDL.h>
#define SDL_MAIN_HANDLED
#include <SDL3/SDL_main.h>

#define VK_USE_PLATFORM_WIN32_KHR
#include <vulkan/vulkan.h>

#include <winrt/Windows.Foundation.h>
#include <winrt/Windows.Storage.h>

#include <chrono>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <string>
#include <vector>

int yakumo_main(int argc, char **argv);

// The renderer's two window-system calls on UWP (vulkan_renderer.cpp). SDL has no Vulkan support there, and
// Dozen ignores the window handle: it presents to the CoreWindow of the thread that first creates a swapchain,
// which is this one.
const char *const *mhp3rd_uwp_instance_extensions(std::uint32_t *count) {
    static const char *const names[] = {VK_KHR_SURFACE_EXTENSION_NAME, VK_KHR_WIN32_SURFACE_EXTENSION_NAME};
    *count = 2u;
    return names;
}

bool mhp3rd_uwp_create_surface(VkInstance instance, VkSurfaceKHR *surface) {
    VkWin32SurfaceCreateInfoKHR info{VK_STRUCTURE_TYPE_WIN32_SURFACE_CREATE_INFO_KHR};
    info.hinstance = GetModuleHandleW(nullptr);
    info.hwnd = reinterpret_cast<HWND>(1);
    const VkResult result = vkCreateWin32SurfaceKHR(instance, &info, nullptr, surface);
    std::printf("[uwp] vkCreateWin32SurfaceKHR -> %d\n", static_cast<int>(result));
    return result == VK_SUCCESS;
}

namespace {

std::string to_utf8(const std::wstring &text) {
    if (text.empty()) return {};
    const int size =
        WideCharToMultiByte(CP_UTF8, 0, text.data(), static_cast<int>(text.size()), nullptr, 0, nullptr, nullptr);
    std::string out(static_cast<std::size_t>(size), '\0');
    WideCharToMultiByte(CP_UTF8, 0, text.data(), static_cast<int>(text.size()), out.data(), size, nullptr, nullptr);
    return out;
}

std::string local_state() {
    try {
        return to_utf8(std::wstring(winrt::Windows::Storage::ApplicationData::Current().LocalFolder().Path()));
    } catch (...) {
        return {};
    }
}

// MSVC has no line buffering (_IOLBF is full buffering), so both streams go unbuffered: a crash
// must not take the last lines with it.
void redirect_output(const std::string &folder) {
    const std::string log = folder + "\\yakumo.log";
    const std::string previous = folder + "\\yakumo-previous.log";
    std::remove(previous.c_str());
    std::rename(log.c_str(), previous.c_str());
    if (std::freopen(log.c_str(), "w", stdout) != nullptr) std::setvbuf(stdout, nullptr, _IONBF, 0);
    if (std::freopen(log.c_str(), "a", stderr) != nullptr) std::setvbuf(stderr, nullptr, _IONBF, 0);
}

void set_environment(const std::string &folder) {
    _putenv_s("MHP3RD_DATA_DIR", folder.c_str());
    std::printf("[uwp] MHP3RD_DATA_DIR=%s\n", folder.c_str());
    std::ifstream in(folder + "\\entorno.txt");
    std::string line;
    while (std::getline(in, line)) {
        while (!line.empty() && (line.back() == '\r' || line.back() == ' ')) line.pop_back();
        if (line.empty() || line[0] == '#') continue;
        const std::size_t equals = line.find('=');
        if (equals == std::string::npos || equals == 0u) continue;
        const std::string name = line.substr(0, equals);
        const std::string value = line.substr(equals + 1u);
        _putenv_s(name.c_str(), value.c_str());
        std::printf("[uwp] %s=%s\n", name.c_str(), value.c_str());
    }
}

// The console's portal answers with an error 500 to files of several hundred MB, so the disc image goes up in
// parts: disc.iso.001, disc.iso.002… and disc.iso.partes, with the number of parts and the total size
// (tools/disco.py). They are joined here, before the game looks for the image, and removed once disc.iso has
// exactly that size.
void join_disc_image_parts(const std::filesystem::path &folder) {
    std::ifstream list(folder / "disc.iso.partes");
    unsigned count = 0u;
    unsigned long long expected = 0u;
    if (!(list >> count >> expected) || count == 0u) return;
    list.close();
    const auto part = [&folder](unsigned n) {
        char suffix[8];
        std::snprintf(suffix, sizeof suffix, ".%03u", n);
        return folder / (std::string("disc.iso") + suffix);
    };
    std::error_code ec;
    unsigned long long present = 0u;
    for (unsigned n = 1u; n <= count; ++n) {
        const auto size = std::filesystem::file_size(part(n), ec);
        if (ec) {
            std::printf("[uwp] disc image: part %u of %u is missing, not joined\n", n, count);
            return;
        }
        present += size;
    }
    if (present != expected) {
        std::printf("[uwp] disc image: the parts add up to %llu B, not %llu B, not joined\n", present, expected);
        return;
    }
    const auto start = std::chrono::steady_clock::now();
    const std::filesystem::path joining = folder / "disc.iso.joining";
    {
        std::ofstream out(joining, std::ios::binary | std::ios::trunc);
        std::vector<char> buffer(8u << 20);
        for (unsigned n = 1u; n <= count && out; ++n) {
            std::ifstream in(part(n), std::ios::binary);
            while (in) {
                in.read(buffer.data(), static_cast<std::streamsize>(buffer.size()));
                out.write(buffer.data(), in.gcount());
            }
        }
        if (!out) {
            std::printf("[uwp] disc image: cannot write %s\n", joining.string().c_str());
            return;
        }
    }
    if (std::filesystem::file_size(joining, ec) != expected || ec) {
        std::printf("[uwp] disc image: the joined file has the wrong size, not used\n");
        return;
    }
    std::filesystem::remove(folder / "disc.iso", ec);
    std::filesystem::rename(joining, folder / "disc.iso", ec);
    if (ec) {
        std::printf("[uwp] disc image: cannot rename the joined file: %s\n", ec.message().c_str());
        return;
    }
    for (unsigned n = 1u; n <= count; ++n) std::filesystem::remove(part(n), ec);
    std::filesystem::remove(folder / "disc.iso.partes", ec);
    const auto seconds =
        std::chrono::duration_cast<std::chrono::milliseconds>(std::chrono::steady_clock::now() - start).count() / 1000.0;
    std::printf("[uwp] disc image joined from %u parts, %llu B, in %.1f s\n", count, expected, seconds);
}

volatile LONG g_reported = 0;

LONG CALLBACK report_exception(EXCEPTION_POINTERS *info) {
    const EXCEPTION_RECORD *record = info->ExceptionRecord;
    // Only errors: C++ exceptions (0xE06D7363) and informational codes are not reported.
    if ((record->ExceptionCode & 0xF0000000u) != 0xC0000000u) return EXCEPTION_CONTINUE_SEARCH;
    if (InterlockedIncrement(&g_reported) > 20) return EXCEPTION_CONTINUE_SEARCH;
    HMODULE module = nullptr;
    wchar_t name[MAX_PATH] = L"?";
    if (GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT,
                           static_cast<LPCWSTR>(record->ExceptionAddress), &module))
        GetModuleFileNameW(module, name, MAX_PATH);
    const wchar_t *base = wcsrchr(name, L'\\');
    const auto offset = reinterpret_cast<std::uintptr_t>(record->ExceptionAddress) -
                        reinterpret_cast<std::uintptr_t>(module);
    std::fprintf(stderr, "[uwp] exception 0x%08lX at %p (%ls+0x%llX) on thread %lu\n", record->ExceptionCode,
                 record->ExceptionAddress, base ? base + 1 : name, static_cast<unsigned long long>(offset),
                 GetCurrentThreadId());
    return EXCEPTION_CONTINUE_SEARCH;
}

int bootstrap(int argc, char **argv) {
    const std::string folder = local_state();
    if (!folder.empty()) {
        redirect_output(folder);
        set_environment(folder);
    }
    AddVectoredExceptionHandler(1, report_exception);
    if (!folder.empty()) join_disc_image_parts(std::filesystem::path(folder));
    ULONG_PTR low = 0u, high = 0u;
    GetCurrentThreadStackLimits(&low, &high);
    std::printf("[uwp] game thread %lu, stack %llu KiB\n", GetCurrentThreadId(),
                static_cast<unsigned long long>(high - low) >> 10);
    // The console's controllers come through Windows.Gaming.Input, which SDL leaves optional.
    SDL_SetHint(SDL_HINT_JOYSTICK_WGI, "1");
    static char program[] = "Yakumo";
    static char *fallback[] = {program, nullptr};
    if (argc < 1 || argv == nullptr) {
        argc = 1;
        argv = fallback;
    }
    const int result = yakumo_main(argc, argv);
    std::printf("[uwp] yakumo_main returned %d\n", result);
    std::fflush(stdout);
    return result;
}

} // namespace

int CALLBACK WinMain(HINSTANCE, HINSTANCE, LPSTR, int) {
    static char program[] = "Yakumo";
    static char *arguments[] = {program, nullptr};
    return SDL_RunApp(1, arguments, bootstrap, nullptr);
}
