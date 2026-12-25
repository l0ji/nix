{ ... }:
{
  services.samba = {
    enable = true;
    openFirewall = false; # firewall restricted to eno1 & tailscale0 in default.nix
    nmbd.enable = false;
    winbindd.enable = false;
    settings = {
      global = {
        workgroup = "WORKGROUP";
        "server string" = "apollo";
        "server role" = "standalone server";
        "server min protocol" = "SMB3";
        "smb encrypt" = "desired";
        "interfaces" = "lo eno1 tailscale0";
        "bind interfaces only" = "yes";
        "map to guest" = "never";
        "ea support" = "yes";
        "vfs objects" = "catia fruit streams_xattr";
        "fruit:metadata" = "stream";
        "fruit:model" = "MacSamba";
        "fruit:posix_rename" = "yes";
        "fruit:veto_appledouble" = "no";
        "fruit:nfs_aces" = "no";
        "fruit:wipe_intentionally_left_blank_rfork" = "yes";
        "fruit:delete_empty_adfiles" = "yes";
        "spotlight" = "no";
        "load printers" = "no";
        "printing" = "bsd";
        "printcap name" = "/dev/null";
        "disable spoolss" = "yes";
      };
      backups = {
        comment = "Time Machine backup";
        path = "/mnt/timemachine/backups";
        "valid users" = "keeper penny";
        "read only" = "no";
        "browseable" = "yes";
        "fruit:time machine" = "yes";
      };
    };
  };

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = false; # UDP 5353 restricted to eno1 in default.nix
    allowInterfaces = [ "eno1" ];
    publish = {
      enable = true;
      addresses = true;
      userServices = true;
    };
    extraServiceFiles.timemachine = ''
      <?xml version="1.0" standalone='no'?>
      <!DOCTYPE service-group SYSTEM "avahi-service.dtd">
      <service-group>
        <name replace-wildcards="yes">%h</name>
        <service>
          <type>_smb._tcp</type>
          <port>445</port>
        </service>
        <service>
          <type>_device-info._tcp</type>
          <port>9</port>
          <txt-record>model=Xserve3,1</txt-record>
        </service>
        <service>
          <type>_adisk._tcp</type>
          <port>9</port>
          <txt-record>dk0=adVN=backups,adVF=0x82</txt-record>
          <txt-record>sys=adVF=0x100</txt-record>
        </service>
      </service-group>
    '';
  };
}
