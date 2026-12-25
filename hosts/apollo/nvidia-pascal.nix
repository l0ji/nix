{
  config,
  pkgs,
  ...
}:
{
  nixpkgs.config = {
    allowUnfree = true;
  };

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # Enable NVIDIA kernel & NVENC/NVDEC libraries without starting an X11 server
  services.xserver.enable = false;
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    modesetting.enable = true;
    nvidiaSettings = false;
    open = false;
    package = config.boot.kernelPackages.nvidiaPackages.legacy_580;
    powerManagement.enable = false;
    powerManagement.finegrained = false;
  };

  hardware.nvidia-container-toolkit.enable = true;

  # Ensure /dev/nvidia* nodes exist at boot before Docker containers start
  systemd.services.nvidia-control-devices = {
    wantedBy = [ "multi-user.target" ];
    before = [
      "docker.service"
      "nvidia-container-toolkit-cdi-generator.service"
    ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${config.hardware.nvidia.package.bin}/bin/nvidia-smi";
    };
  };
}
