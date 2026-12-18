# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, lib, pkgs, inputs, ... }:

let
  g502Hub = pkgs.python3Packages.buildPythonApplication {
    pname = "g502-hub";
    version = "0.7.0";
    pyproject = true;
    src = pkgs.fetchFromGitHub {
      owner = "Ahmedxsaad";
      repo = "g502-hub";
      rev = "081a89f1f9c977c71c129f7e9579cbee37a41697";
      hash = "sha256-urU9zYXsnP2rT+aysIoIoqNblYVC3A98q4hLNonR97g=";
    };
    build-system = [ pkgs.python3Packages.setuptools ];
    dependencies = with pkgs.python3Packages; [ pyside6 numpy ];
    buildInputs = [ pkgs.qt6.qtbase ];
    nativeBuildInputs = [ pkgs.qt6.wrapQtAppsHook ];
    dontWrapQtApps = true;
    preFixup = ''
      makeWrapperArgs+=("''${qtWrapperArgs[@]}")
    '';
    doCheck = false;
  };
in
{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      ../common/common.nix
    ];

  networking.hostName = "desktop"; # Define your hostname.

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.alexj = {
    isNormalUser = true;
    description = "alexj";
    extraGroups = [ "networkmanager" "wheel" "gamemode"];
    shell = pkgs.zsh;
  };

  home-manager = {

    extraSpecialArgs = { inherit inputs;};
    users = {
      "alexj" = import ./home.nix;
    };

  };

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
    dedicatedServer.openFirewall = true; # Open ports in the firewall for Source Dedicated Server
  };

  programs.gamemode.enable = true;
  programs.gamemode.enableRenice = true;
  programs.gamescope.enable = true;

  services.hardware.openrgb.enable = true;
  services.ratbagd.enable = true;

  # Allow the logged-in user to configure the G502 X via its receiver.
  services.udev.extraRules = ''
    KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="046d", ATTRS{idProduct}=="c547", TAG+="uaccess"
    KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="046d", ATTRS{idProduct}=="c098", TAG+="uaccess"
    KERNEL=="hidraw*", SUBSYSTEM=="hidraw", KERNELS=="0003:046D:409F.*", TAG+="uaccess"
  '';

  services.power-profiles-daemon.enable = true;
  powerManagement = {
    enable = true;
    # cpuFreqGovernor = lib.mkDefault "powersave";
  };

  boot.kernelParams = [ "intel_pstate=active" ];

  services.thermald.enable = true;
  services.irqbalance.enable = true;
  systemd.oomd.enable = true;

  
  hardware.graphics.enable = true;
  hardware.graphics.enable32Bit = true;
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia.modesetting.enable = true;
  hardware.nvidia.package = config.boot.kernelPackages.nvidiaPackages.legacy_580;
  hardware.nvidia.open = false; 

  services.xserver.screenSection = ''
  Option "metamodes" "HDMI-0: 1920x1080 +0+0 {ForceCompositionPipeline=On, ForceFullCompositionPipeline=On}, DVI-D-0: 1920x1080 +1920+0 {ForceCompositionPipeline=On, ForceFullCompositionPipeline=On}"
'';



  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    piper
    g502Hub
    (pkgs.makeDesktopItem {
      name = "g502-hub";
      desktopName = "G502 Hub";
      exec = "${g502Hub}/bin/g502hub-gui";
      categories = [ "Settings" "HardwareSettings" ];
    })
  ];
  
  services.xserver = {

    xrandrHeads = [
      {
        output = "HDMI-0";
        primary = true;
      }
      {
        output = "DVI-D-0";
      }
    ];


  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.05"; # Did you read the comment?

}
