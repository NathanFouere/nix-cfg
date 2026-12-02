{ ... }:

{
  config = {
    programs.ssh = {
      extraConfig = "
        Host thinkcentre-1
          User admin

        Host thinkcentre-2
          User admin

        Host tour
          Hostname 192.168.1.16
          User nathanf
      ";
    };
  };
}
