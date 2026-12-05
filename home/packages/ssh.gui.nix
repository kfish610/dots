{ ... }:

{
  programs.ssh.settings."kserver" = {
    HostName = "192.168.4.100";
    User = "kfish";
  };
}
