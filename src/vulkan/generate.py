"""Writes the source of vulkan-1.dll, the stand-in for the Vulkan loader that the console does not have.

An app of the console has no Vulkan loader, and Mesa's Dozen (vulkan_dzn.dll) only offers the interface of a driver:
vk_icdNegotiateLoaderICDInterfaceVersion and vk_icdGetInstanceProcAddr. Yakumo, on the other hand, is linked against
vulkan-1.lib and calls the functions by name. So this DLL exports those functions, and each one asks Dozen for the
real one the first time it is called, and keeps it. Yakumo's renderer does not change.

    generate.py <include folder of Vulkan-Headers> <functions.txt> <out.cpp> <out.def>

functions.txt has one function per line. The prototypes come from vulkan_core.h and vulkan_win32.h.
"""
import pathlib
import re
import sys

PROTOTYPE = re.compile(r"VKAPI_ATTR\s+([\w\s\*]+?)\s+VKAPI_CALL\s+(vk\w+)\s*\(([^;]*?)\)\s*;", re.S)

# The ones written by hand: they note down the instance or the device, or they answer although the driver does not
# have them (a driver lists no layers).
BY_HAND = {
    "vkCreateInstance", "vkDestroyInstance", "vkCreateDevice", "vkDestroyDevice",
    "vkGetInstanceProcAddr", "vkGetDeviceProcAddr",
    "vkEnumerateInstanceLayerProperties", "vkEnumerateDeviceLayerProperties", "vkEnumerateInstanceVersion",
}
OF_DEVICE = ("VkDevice", "VkQueue", "VkCommandBuffer")


def read_prototypes(include):
    prototypes = {}
    for header in ("vulkan_core.h", "vulkan_win32.h"):
        text = (include / "vulkan" / header).read_text(encoding="utf-8")
        for m in PROTOTYPE.finditer(text):
            params = [" ".join(p.split()) for p in m.group(3).split(",")]
            prototypes[m.group(2)] = (" ".join(m.group(1).split()), [] if params == ["void"] else params)
    return prototypes


def param_name(param):
    m = re.search(r"(\w+)\s*(\[\s*\w+\s*\])?$", param)
    if not m:
        sys.exit(f"cannot make out this parameter: {param!r}")
    return m.group(1)


def is_of_device(params):
    words = params[0].split() if params else [""]
    return (words[1] if words[0] == "const" else words[0]) in OF_DEVICE


def failure(ret):
    if ret == "void":
        return "return;"
    if ret == "VkResult":
        return "return VK_ERROR_INITIALIZATION_FAILED;"
    return "return {};"


HEAD = r'''// Written by generate.py. Do not edit it.
#define VK_USE_PLATFORM_WIN32_KHR
#define NOMINMAX
#include <windows.h>
#include <vulkan/vulkan.h>

#include <cstdio>
#include <cstring>

namespace {

typedef VkResult(VKAPI_PTR *PFN_negotiate)(uint32_t *);

PFN_vkGetInstanceProcAddr g_gipa = nullptr;
PFN_vkGetDeviceProcAddr g_gdpa = nullptr;
VkInstance g_instance = VK_NULL_HANDLE;
VkDevice g_device = VK_NULL_HANDLE;
INIT_ONCE g_once = INIT_ONCE_STATIC_INIT;

BOOL CALLBACK load(PINIT_ONCE, PVOID, PVOID *) {
  HMODULE dzn = LoadPackagedLibrary(L"vulkan_dzn.dll", 0);
  if (dzn == nullptr) {
    std::printf("[vulkan-1] cannot load vulkan_dzn.dll: error %lu\n", GetLastError());
    return TRUE;
  }
  const auto negotiate =
      reinterpret_cast<PFN_negotiate>(GetProcAddress(dzn, "vk_icdNegotiateLoaderICDInterfaceVersion"));
  uint32_t version = 5;
  const VkResult r = negotiate ? negotiate(&version) : VK_ERROR_INCOMPATIBLE_DRIVER;
  g_gipa = reinterpret_cast<PFN_vkGetInstanceProcAddr>(GetProcAddress(dzn, "vk_icdGetInstanceProcAddr"));
  std::printf("[vulkan-1] Dozen loaded: driver interface %u (%d), vk_icdGetInstanceProcAddr %s\n", version, (int)r,
              g_gipa ? "found" : "MISSING");
  return TRUE;
}

PFN_vkVoidFunction resolve(const char *name, bool device) {
  InitOnceExecuteOnce(&g_once, load, nullptr, nullptr);
  PFN_vkVoidFunction f = nullptr;
  if (device && g_gdpa && g_device) f = g_gdpa(g_device, name);
  if (!f && g_gipa) f = g_gipa(g_instance, name);
  if (!f) std::printf("[vulkan-1] the driver does not have %s\n", name);
  return f;
}

}  // namespace

// ---- by hand ----

VKAPI_ATTR VkResult VKAPI_CALL vkCreateInstance(const VkInstanceCreateInfo *pCreateInfo,
                                                const VkAllocationCallbacks *pAllocator, VkInstance *pInstance) {
  static const auto p = reinterpret_cast<PFN_vkCreateInstance>(resolve("vkCreateInstance", false));
  if (!p) return VK_ERROR_INCOMPATIBLE_DRIVER;
  const VkResult r = p(pCreateInfo, pAllocator, pInstance);
  if (r == VK_SUCCESS) g_instance = *pInstance;
  std::printf("[vulkan-1] vkCreateInstance -> %d\n", (int)r);
  return r;
}

VKAPI_ATTR void VKAPI_CALL vkDestroyInstance(VkInstance instance, const VkAllocationCallbacks *pAllocator) {
  static const auto p = reinterpret_cast<PFN_vkDestroyInstance>(resolve("vkDestroyInstance", false));
  if (p) p(instance, pAllocator);
  if (instance == g_instance) g_instance = VK_NULL_HANDLE;
}

VKAPI_ATTR VkResult VKAPI_CALL vkCreateDevice(VkPhysicalDevice physicalDevice, const VkDeviceCreateInfo *pCreateInfo,
                                              const VkAllocationCallbacks *pAllocator, VkDevice *pDevice) {
  static const auto p = reinterpret_cast<PFN_vkCreateDevice>(resolve("vkCreateDevice", false));
  if (!p) return VK_ERROR_INITIALIZATION_FAILED;
  const VkResult r = p(physicalDevice, pCreateInfo, pAllocator, pDevice);
  if (r == VK_SUCCESS) {
    g_device = *pDevice;
    if (!g_gdpa) g_gdpa = reinterpret_cast<PFN_vkGetDeviceProcAddr>(resolve("vkGetDeviceProcAddr", false));
  }
  std::printf("[vulkan-1] vkCreateDevice -> %d\n", (int)r);
  return r;
}

VKAPI_ATTR void VKAPI_CALL vkDestroyDevice(VkDevice device, const VkAllocationCallbacks *pAllocator) {
  static const auto p = reinterpret_cast<PFN_vkDestroyDevice>(resolve("vkDestroyDevice", true));
  if (p) p(device, pAllocator);
  if (device == g_device) g_device = VK_NULL_HANDLE;
}

VKAPI_ATTR PFN_vkVoidFunction VKAPI_CALL vkGetInstanceProcAddr(VkInstance instance, const char *pName) {
  InitOnceExecuteOnce(&g_once, load, nullptr, nullptr);
  return g_gipa ? g_gipa(instance, pName) : nullptr;
}

VKAPI_ATTR PFN_vkVoidFunction VKAPI_CALL vkGetDeviceProcAddr(VkDevice device, const char *pName) {
  if (!g_gdpa) g_gdpa = reinterpret_cast<PFN_vkGetDeviceProcAddr>(resolve("vkGetDeviceProcAddr", false));
  return g_gdpa ? g_gdpa(device, pName) : nullptr;
}

VKAPI_ATTR VkResult VKAPI_CALL vkEnumerateInstanceLayerProperties(uint32_t *pPropertyCount, VkLayerProperties *) {
  *pPropertyCount = 0;  // without a loader there are no layers
  return VK_SUCCESS;
}

VKAPI_ATTR VkResult VKAPI_CALL vkEnumerateDeviceLayerProperties(VkPhysicalDevice, uint32_t *pPropertyCount,
                                                                VkLayerProperties *) {
  *pPropertyCount = 0;
  return VK_SUCCESS;
}

VKAPI_ATTR VkResult VKAPI_CALL vkEnumerateInstanceVersion(uint32_t *pApiVersion) {
  static const auto p = reinterpret_cast<PFN_vkEnumerateInstanceVersion>(resolve("vkEnumerateInstanceVersion", false));
  if (!p) {
    *pApiVersion = VK_API_VERSION_1_0;
    return VK_SUCCESS;
  }
  return p(pApiVersion);
}

// ---- generated ----
'''


def main():
    if len(sys.argv) != 5:
        sys.exit(__doc__)
    include, listed, out_cpp, out_def = map(pathlib.Path, sys.argv[1:])
    names = [line.strip() for line in listed.read_text(encoding="utf-8").splitlines()
             if line.strip() and not line.startswith("#")]
    prototypes = read_prototypes(include)
    missing = [name for name in names if name not in prototypes]
    if missing:
        sys.exit(f"no prototype in the headers for: {', '.join(missing)}")
    body = [HEAD]
    for name in sorted(set(names) - BY_HAND):
        ret, params = prototypes[name]
        passed = ", ".join(param_name(p) for p in params)
        body.append(
            f"VKAPI_ATTR {ret} VKAPI_CALL {name}({', '.join(params)}) {{\n"
            f"  static const auto p = reinterpret_cast<PFN_{name}>(resolve(\"{name}\", {str(is_of_device(params)).lower()}));\n"
            f"  if (!p) {failure(ret)}\n"
            f"  {'return ' if ret != 'void' else ''}p({passed});\n"
            f"}}\n")
    exported = sorted(set(names) | BY_HAND)
    out_cpp.write_text("\n".join(body), encoding="utf-8")
    out_def.write_text("LIBRARY vulkan-1\nEXPORTS\n" + "".join(f"    {name}\n" for name in exported), encoding="utf-8")
    print(f"vulkan-1.dll: {len(exported)} functions, {len(set(names) - BY_HAND)} of them generated")


if __name__ == "__main__":
    main()
