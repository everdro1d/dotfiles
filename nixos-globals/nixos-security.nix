{ pkgs, ... }:
{
  security = {
    wrappers.bandwhich = {
      source = "${pkgs.bandwhich}/bin/bandwhich";
      capabilities = "cap_sys_ptrace,cap_dac_read_search,cap_net_raw,cap_net_admin+ep";
      owner = "root";
      group = "root";
      permissions = "0755";
    };
  };
}
