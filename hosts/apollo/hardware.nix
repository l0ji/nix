{
  config,
  lib,
  modulesPath,
  ...
}:
{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  boot.initrd.availableKernelModules = [
    "ahci"
    "xhci_pci"
    "usb_storage"
    "usbhid"
    "sd_mod"
  ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ "kvm-amd" ];
  boot.extraModulePackages = [ ];

  # Untouched 4 TB Seagate IronWolf HDD (ata-ST4000VN006-3CW104_ZW60S8X0)
  fileSystems."/mnt/plexy" = {
    device = "/dev/disk/by-uuid/023edb05-11ae-405b-9c89-b98bce1e16eb";
    fsType = "ext4";
    options = [
      "noatime"
      "nofail"
    ];
  };

  fileSystems."/mnt/timemachine" = {
    device = "/dev/disk/by-uuid/f6e367c4-ee22-4fff-a0e6-f54393ddcd63";
    fsType = "xfs";
    options = [
      "noatime"
      "nofail"
    ];
  };

  networking.useDHCP = lib.mkDefault true;
  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
