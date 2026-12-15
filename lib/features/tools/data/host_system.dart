import 'dart:ffi';

enum HostOs { macos, windows, linux }

enum HostCpu { x64, arm64 }

/// The kind of computer the app runs on, as far as downloads are concerned.
final class HostSystem {
  const HostSystem(this.os, this.cpu);

  /// Null for a kind of computer that no tool is built for.
  static HostSystem? current() => fromAbi(Abi.current());

  static HostSystem? fromAbi(Abi abi) {
    final known = <Abi, HostSystem>{
      Abi.macosArm64: const HostSystem(HostOs.macos, HostCpu.arm64),
      Abi.macosX64: const HostSystem(HostOs.macos, HostCpu.x64),
      Abi.windowsArm64: const HostSystem(HostOs.windows, HostCpu.arm64),
      Abi.windowsX64: const HostSystem(HostOs.windows, HostCpu.x64),
      Abi.linuxArm64: const HostSystem(HostOs.linux, HostCpu.arm64),
      Abi.linuxX64: const HostSystem(HostOs.linux, HostCpu.x64),
    };
    return known[abi];
  }

  final HostOs os;
  final HostCpu cpu;
}
