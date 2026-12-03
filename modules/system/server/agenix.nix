{
  ...
}:

{
  age = {
    secrets.cloudflared-tunnel-cred.file = ../../../secrets/cloudflared-tunnel-cred.age;
    secrets.nodes-pswd.file = ../../../secrets/nodes-pswd.age;
    secrets.traefik-dashboard-pswd.file = ../../../secrets/traefik-dashboard-pswd.age;

    secrets.k3s-token = {
      path = "/run/agenix-vm/k3s-token";
      symlink = false;
    };
    secrets.nodes-pswd = {
      path = "/run/agenix-vm/nodes-pswd";
      symlink = false;
    };
    secrets.traefik-dashboard-pswd = {
      path = "/run/agenix-vm/traefik-dashboard-pswd";
      symlink = false;
    };
  };
}
