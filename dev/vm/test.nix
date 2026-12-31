let
  np = builtins.getFlake "github:NixOS/nixpkgs/0a961f2ba865a8881a7689536f72d7a37a9b0c9b";
  pkgs = import np { system = "x86_64-linux"; };
in pkgs.testers.runNixOSTest {
  name = "desk";
  nodes.machine = { pkgs, lib, ... }: {
    virtualisation = {
      memorySize = 6144; cores = 4; graphics = true;
      qemu.options = [ "-vga none" "-device virtio-gpu-pci,xres=1440,yres=900" ];
      sharedDirectories.dots = { source = "/w/dots"; target = "/dots"; writable = true; };
    };
    users.users.manos = { isNormalUser = true; password = "x"; extraGroups = [ "wheel" "video" "input" ]; };
    services.getty.autologinUser = "manos";
    programs.hyprland.enable = true;
    hardware.graphics.enable = true;
    networking.networkmanager.enable = true;
    services.pipewire = { enable = true; pulse.enable = true; };
    services.upower.enable = true;
    fonts.packages = [ pkgs.noto-fonts ];
    environment.systemPackages = with pkgs; [ quickshell foot grim slurp wl-clipboard gnome-calculator gnome-text-editor nautilus libnotify jq wtype adwaita-icon-theme hicolor-icon-theme brightnessctl qt6.qtsvg python3 lua5_4 ];
  };
  testScript = "machine.wait_for_unit(\"multi-user.target\")"; skipLint = true; skipTypeCheck = true;
}
