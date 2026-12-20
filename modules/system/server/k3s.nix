{
  config,
  lib,
  pkgs,
  ...
}:
let
  isServer = config.custom.k3s.role == "server";
in
{
  options.custom.k3s = {
    role = lib.mkOption {
      type = lib.types.enum [
        "server"
        "agent"
      ];
      description = "k3s role of this host";
    };

    masterNodeAddr = lib.mkOption {
      type = lib.types.str;
      description = "IP address of the k3s master node";
    };
  };

  config = {
    # cf . https://nixos.wiki/wiki/Environment_variables for nix env var
    # cf . https://kubernetes.io/docs/reference/kubectl/ for KUBECONFIG
    environment.variables.KUBECONFIG = lib.mkIf isServer "/etc/rancher/k3s/k3s.yaml";

    # cf . https://nixos.wiki/wiki/NFS
    boot.supportedFilesystems = [ "nfs" ];

    networking.firewall = {
      checkReversePath = false;
      allowedTCPPorts = [
        30000 # Traefik NodePort
        10250 # kubelet, called for metrics by prometheus
        9100 # node-exporter, called for metrics by prometheus
      ]
      ++ lib.optionals isServer [
        6443 # k3s: required so that pods and agents can reach the API server
        443 # HTTPS
      ];
      allowedUDPPorts = [
        8472 # k3s, flannel: required if using multi-node for inter-node networking
      ];
      trustedInterfaces = [
        "cni+"
        "flannel.1"
      ];
    };

    services.k3s = {
      enable = true;
      role = config.custom.k3s.role;
      tokenFile = config.age.secrets.k3s-token.path;
      extraFlags = toString [
        "--debug"
        # cf. https://kubernetes.io/docs/concepts/architecture/garbage-collection/#container-image-lifecycle
        # cf. https://kubernetes.io/docs/reference/command-line-tools-reference/kubelet/ (--image-gc-high-threshold, --image-gc-low-threshold)
        # cf. https://docs.k3s.io/cli/agent#customized-flags (--kubelet-arg)
        "--kubelet-arg=image-gc-high-threshold=70"
        "--kubelet-arg=image-gc-low-threshold=50"
      ];
    }
    // (
      if isServer then
        {
          clusterInit = true;
        }
      else
        {
          serverAddr = "https://${config.custom.k3s.masterNodeAddr}:6443";
        }
    );

    # Traefik (server only)
    # cf . https://docs.k3s.io/add-ons/helm#customizing-packaged-components-with-helmchartconfig
    # cf . https://doc.traefik.io/traefik/setup/kubernetes/
    environment.etc = lib.mkIf isServer {
      "k3s/traefik-config.yaml".text = ''
        apiVersion: helm.cattle.io/v1
        kind: HelmChartConfig
        metadata:
          name: traefik
          namespace: kube-system
        spec:
          valuesContent: |-
            # Configure Network Ports and EntryPoints
            # EntryPoints are the network listeners for incoming traffic.
            ports:
              # Defines the HTTP entry point named 'web'
              web:
                port: 80
                nodePort: 30000

              # Defines the HTTPS entry point named 'websecure'
              websecure:
                port: 443
                nodePort: 30001

            # Enables the dashboard in Secure Mode
            api:
              dashboard: true
              insecure: false

            ingressRoute:
              dashboard:
                enabled: true
                matchRule: Host(`traefik.nathan-fouere.com`)
                entryPoints:
                  - web
                  - websecure
                middlewares:
                  - name: dashboard-auth

            # Creates a BasicAuth Middleware for the Dashboard Security
            # Secret is created via systemd service using agenix
            extraObjects:
              - apiVersion: traefik.io/v1alpha1
                kind: Middleware
                metadata:
                  name: dashboard-auth
                spec:
                  basicAuth:
                    secret: dashboard-auth-secret

            # We will route with Gateway API instead.
            ingressClass:
              enabled: false

            # Enable Gateway API Provider & Disables the KubernetesIngress provider
            # Providers tell Traefik where to find routing configuration.
            providers:
              kubernetesIngress:
                 enabled: false
              kubernetesGateway:
                 enabled: true

            ## Gateway Listeners
            gateway:
              listeners:
                web:           # HTTP listener that matches entryPoint `web`
                  port: 80
                  protocol: HTTP
                  namespacePolicy:
                    from: All

                websecure:         # HTTPS listener that matches entryPoint `websecure`
                  port: 443
                  protocol: HTTPS  # TLS terminates inside Traefik
                  namespacePolicy:
                    from: All
                  mode: Terminate
                  certificateRefs:
                    - name: nathan-fouere-com-tls

            # Enable Observability
            logs:
              general:
                level: INFO
              # This enables access logs, outputting them to Traefik's standard output by default.
              access:
                enabled: true

            # Enables Prometheus for Metrics
            metrics:
              prometheus:
                enabled: true
      '';
    };

    # Link the Traefik config into the k3s auto-deploy manifests directory
    systemd.tmpfiles.settings = lib.mkIf isServer {
      "10-k3s-traefik-link" = {
        "/var/lib/rancher/k3s/server/manifests/traefik-config.yaml" = {
          L = {
            argument = "/etc/k3s/traefik-config.yaml";
          };
        };
      };
    };

    environment.systemPackages = lib.mkIf isServer (
      with pkgs;
      [
        kubernetes-helm
        fluxcd
        kubectl
        kubeseal
        fluxcd-operator
      ]
    );

    systemd.services = {
      # k3s node password, managed with agenix
      # k3s reads /etc/rancher/node/password first to authenticate the node
      # cf . https://docs.k3s.io/architecture#node-password-secrets
      # cf . https://blog.carrio.dev/blog/nixos-agenix-systemd-secrets/
      k3s-node-password = {
        description = "Copy k3s node password from agenix secret to expected location";
        before = [ "k3s.service" ];
        wantedBy = [ "multi-user.target" ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
        };
        script = ''
          mkdir -p /etc/rancher/node
          cp ${config.age.secrets.nodes-pswd.path} /etc/rancher/node/password
          chmod 600 /etc/rancher/node/password
        '';
      };
    }
    // lib.optionalAttrs isServer {
      # BasicAuth secret of the Traefik dashboard (middleware dashboard-auth), password managed with agenix
      # cf . https://doc.traefik.io/traefik/reference/routing-configuration/http/middlewares/basicauth/
      create-traefik-dashboard-secret = {
        description = "Create Traefik dashboard BasicAuth secret";
        after = [ "k3s.service" ];
        wants = [ "k3s.service" ];
        wantedBy = [ "multi-user.target" ];
        environment = {
          KUBECONFIG = "/etc/rancher/k3s/k3s.yaml";
        };
        script = ''
          # Wait for k3s to be ready
          echo "Waiting for k3s to be ready..."
          while ! ${pkgs.kubectl}/bin/kubectl get nodes >/dev/null 2>&1; do
              sleep 2
          done

          ${pkgs.kubectl}/bin/kubectl create secret generic dashboard-auth-secret \
            --from-literal=username=admin \
            --from-literal=password="$(cat ${config.age.secrets.traefik-dashboard-pswd.path})" \
            --type=kubernetes.io/basic-auth \
            --namespace=kube-system \
            --dry-run=client -o yaml | ${pkgs.kubectl}/bin/kubectl apply -f -
        '';
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          User = "root";
        };
      };

      # cf . https://fluxoperator.dev/docs/guides/install/
      flux-operator-install = {
        description = "Install flux-operator via Helm";
        after = [ "k3s.service" ];
        wants = [ "k3s.service" ];
        wantedBy = [ "multi-user.target" ];
        environment = {
          KUBECONFIG = "/etc/rancher/k3s/k3s.yaml";
        };
        script = ''
          # Wait for k3s to be ready
          echo "Waiting for k3s to be ready..."
          while ! ${pkgs.kubectl}/bin/kubectl get nodes >/dev/null 2>&1; do
              sleep 2
          done

          # Skip if the release is already deployed
          if ${pkgs.kubernetes-helm}/bin/helm status flux-operator --namespace flux-system >/dev/null 2>&1; then
              echo "flux-operator is already installed, skipping."
              exit 0
          fi

          # cf. https://fluxoperator.dev/docs/guides/install/
          echo "Installing flux-operator via Helm..."
          if ! ${pkgs.kubernetes-helm}/bin/helm install flux-operator \
            oci://ghcr.io/controlplaneio-fluxcd/charts/flux-operator \
            --namespace flux-system \
            --create-namespace >/dev/null 2>&1; then
              echo "flux-operator installation failed."
              exit 1
          fi

          echo "flux-operator installation complete."
        '';

        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          User = "root";
          Restart = "on-failure";
          RestartSec = "30s";
        };
      };
    };
  };
}
