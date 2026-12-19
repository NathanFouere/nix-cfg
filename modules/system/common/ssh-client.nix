{ ... }:

{
  config = {
    programs.ssh = {
      extraConfig = "
        Host thinkcentre-1
          User admin

        Host thinkcentre-2
          User admin
      ";
    };
  };
}
