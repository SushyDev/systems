# xpad with the XInput "magic" init request skipped for the 8BitDo Ultimate 2
# Wireless receiver (2dc8:310b). That request locks the receiver up: a few
# seconds after it, it stops answering and resets off the bus, dropping the
# pad. Stock xpad sends it on every open of the device, so the pad never
# stayed connected for more than ~5 seconds.
#
# Built as a single out-of-tree module from the running kernel's own xpad.c
# rather than a kernel patch, so it does not rebuild the kernel. It gets its
# own module name and the stock xpad is blacklisted; udev still autoloads it
# through the same device table.
{ config, lib, pkgs, ... }:
let
  kernel = config.boot.kernelPackages.kernel;

  xpad-8bitdo = pkgs.stdenv.mkDerivation {
    pname = "xpad-8bitdo";
    inherit (kernel) version src;

    unpackPhase = ''
      tar -xf $src --wildcards --strip-components=4 '*/drivers/input/joystick/xpad.c'
    '';

    patches = [ ../patches/xpad-8bitdo-ultimate-2.patch ];

    nativeBuildInputs = kernel.moduleBuildDependencies;

    buildPhase = ''
      runHook preBuild
      mv xpad.c xpad_8bitdo.c
      echo 'obj-m := xpad_8bitdo.o' > Kbuild
      make -C ${kernel.dev}/lib/modules/${kernel.modDirVersion}/build M=$PWD \
        ${lib.escapeShellArgs config.boot.kernelPackages.kernelModuleMakeFlags} modules
      runHook postBuild
    '';

    # kbuild's modules_install signs the module with kmodigest and writes the
    # xpad_8bitdo.ko.cer certificate that aggregateModules expects next to it.
    installPhase = ''
      runHook preInstall
      make -C ${kernel.dev}/lib/modules/${kernel.modDirVersion}/build M=$PWD \
        ${lib.escapeShellArgs config.boot.kernelPackages.kernelModuleMakeFlags} \
        INSTALL_MOD_PATH=$out INSTALL_MOD_DIR=extra modules_install
      runHook postInstall
    '';
  };
in
{
  boot.extraModulePackages = [ xpad-8bitdo ];
  boot.blacklistedKernelModules = [ "xpad" ];
}
