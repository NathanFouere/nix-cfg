{
  pkgs,
  ...
}:
{
  config = {
    environment.systemPackages = with pkgs; [
      kubectl
      kubeseal
      k9s
      fluxcd
    ];

    # The k3s API (192.168.1.211:6443) is only reachable on the home LAN: forward it to 127.0.0.1:6443
    # through thinkcentre-1 (reachable via tailscale), the kubeconfig points to https://127.0.0.1:6443
    # cf . https://man.openbsd.org/ssh#L
    systemd.user.services.k3s-api-tunnel = {
      description = "SSH tunnel to the k3s API through thinkcentre-1";
      wantedBy = [ "default.target" ];
      serviceConfig = {
        ExecStart = "${pkgs.openssh}/bin/ssh -N -o ExitOnForwardFailure=yes -o ServerAliveInterval=30 -o ServerAliveCountMax=3 -L 127.0.0.1:6443:192.168.1.211:6443 thinkcentre-1";
        Restart = "always";
        RestartSec = 10;
      };
    };
  };
}
