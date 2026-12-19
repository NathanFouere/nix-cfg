let
  laptop = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIE/W4/ioRVmnittNFSscL1GdZF7qFy2RtaizNvcHjFZO nathanfouere@tutanota.com";
  laptop-travail = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHVwraAfuJU5Yxp0Ngd2Jc99s6f8kd9Ri84NOmZ9bGd6";

  thinkcentre-1 = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPjeepX6RNKZ7s6HOy3yGlSF+EUDztviuL+iTgFxZQOl nathanfouere@tutanota.com";
  thinkcentre-2 = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFVoTuoNCuqpEVk8q9aRP3XAKrcRjuKOddlW6Te3hokC nathanfouere@tutanota.com";

  systems = [
    thinkcentre-1
    thinkcentre-2
  ];
in
{
  "k3s-token.age".publicKeys = [
    laptop
  ]
  ++ systems;
  "cloudflared-tunnel-cred.age".publicKeys = systems;
  "traefik-dashboard-pswd.age".publicKeys = [
    laptop
  ]
  ++ systems;
  "nodes-pswd.age".publicKeys = systems;
  "tailscale-oauth-id.age".publicKeys = [
    laptop
    laptop-travail
  ]
  ++ systems;
  "tailscale-oauth-key.age".publicKeys = [
    laptop
    laptop-travail
  ]
  ++ systems;
  "proton-vpn.age".publicKeys = [
    laptop
  ];
  "baikal-password.age".publicKeys = [
    laptop
    laptop-travail
  ];
  "noctalia-calendar-account.age".publicKeys = [
    laptop
    laptop-travail
  ];
  "zotero-api-key.age".publicKeys = [
    laptop
    laptop-travail
  ];
  "zotero-library-id.age".publicKeys = [
    laptop
    laptop-travail
  ];
  "github-token.age".publicKeys = [
    laptop
    thinkcentre-1
    thinkcentre-2
    laptop-travail
  ];
}
