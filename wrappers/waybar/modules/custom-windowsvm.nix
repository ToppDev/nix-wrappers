# Start/show a libvirt VM from the bar.
{...}: {
  flake.wrappers.waybar = {
    lib,
    pkgs,
    config,
    ...
  }: {
    options.windowsVmDomain = lib.mkOption {
      type = lib.types.str;
      default = "win10";
      description = ''
        libvirt domain this button starts and shows. A common name as the
        default rather than an assumption about the machine — point it at
        whatever the VM is actually called.
      '';
    };

    config.settings."custom/windowsvm" = let
      inherit (config) windowsVmDomain;
      check-vm = pkgs.writeShellApplication {
        name = "check-vm";
        runtimeInputs = [pkgs.libvirt];
        text = ''
          # No sudo: a systemd user service may not have it in PATH. Needs access to
          # the system libvirt socket, like on-click below (the libvirtd group).
          if [ "$(LC_ALL=C virsh --connect qemu:///system domstate "${windowsVmDomain}" 2>/dev/null)" = "running" ]; then
            printf '{"tooltip": "%s running", "class": "running"}' "${windowsVmDomain}"
          else
            printf '{"tooltip": "Start %s", "class": ""}' "${windowsVmDomain}"
          fi
        '';
      };
    in {
      format = "";
      on-click = "${pkgs.libvirt}/bin/virsh --connect qemu:///system start \"${windowsVmDomain}\"; ${pkgs.systemd}/bin/systemd-run --user --unit=virt-manager-gui ${pkgs.virt-manager}/bin/virt-manager --connect qemu:///system --show-domain-console \"${windowsVmDomain}\"";
      exec = "${check-vm}/bin/check-vm";
      return-type = "json";
      restart-interval = 5;
    };
  };
}
