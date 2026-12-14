{ pkgs, inputs, outputs, lib, ... }: {
  imports = [
    inputs.home-manager.nixosModules.home-manager
    ./locales.nix
    ./nix.nix
    ./timezone.nix
  ]
  ++ (builtins.attrValues outputs.nixosModules);

  home-manager.extraSpecialArgs = { inherit inputs outputs; };

  nixpkgs = {
    #overlays = builtins.attrValues outputs.overlays;
    hostPlatform.system = "x86_64-linux";
    config = {
      allowUnfree = true;
    };
  };
  hardware.enableRedistributableFirmware = true;
  hardware.enableAllFirmware = true;

  # --- Shared boot, networking, services ---
  # Seniorbook uses GRUB and must mkForce these off.
  boot.kernelPackages = lib.mkDefault (pkgs.linuxKernel.packages.linux_zen);
  boot.extraModulePackages = lib.mkDefault [ ];
  boot.initrd.kernelModules = lib.mkDefault [ ];
  boot.loader.systemd-boot.enable = lib.mkDefault true;
  boot.loader.systemd-boot.configurationLimit = 5;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.initrd.availableKernelModules = lib.mkDefault [
    "xhci_pci"
    "nvme"
    "ahci"
    "usb_storage"
    "sd_mod"
  ];

  services.openssh.enable = true;
  networking.networkmanager.enable = true;
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = lib.mkDefault false;
  services.xserver.enable = true;
}
