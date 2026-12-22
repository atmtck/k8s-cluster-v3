#!/bin/sh

set -xe

if ! command -v wg > /dev/null; then
    printf 'errore: installare comando wg (wireguard-tools)\n' >&2
    exit 1
fi

if ! command -v kubeadm > /dev/null; then
    printf 'errore: installare comando kubeadm\n' >&2
    exit 1
fi

# generazione variabili comuni
wg_presharedkey=$( wg genkey )
kubeadm_token=$( kubeadm token generate )
kubeadm_cert_key=$( kubeadm certs certificate-key )

# scrittura variabili per-host
printf '%s\n' "$( cat cluster_config.csv | tail -n +2 )" | while IFS=, read -r hostname domain wg_address pod_subnet root_drive timezone root_pubkey root_password luks_password infomaniak_api_token wifi_ssid wifi_passphrase; do

    public_env_file="env/$hostname.$domain.env.public"
    private_env_file="env/$hostname.$domain.env.private"
    mkdir -p env
    chmod 700 env
    > $public_env_file
    > $private_env_file
    chmod 600 $private_env_file
    printf 'NODE_HOSTNAME="%s"\n'        "$hostname.$domain"                  >> $public_env_file
    printf 'WG_ADDRESS="%s"\n'           "$wg_address"                        >> $public_env_file
    printf 'POD_SUBNET="%s"\n'           "$pod_subnet"                        >> $public_env_file
    printf 'TIMEZONE="%s"\n'             "$timezone"                          >> $public_env_file
    printf 'ROOT_DRIVE="%s"\n'           "$root_drive"                        >> $private_env_file
    printf 'ROOT_PUBKEY="%s"\n'          "$root_pubkey"                       >> $private_env_file
    printf 'ROOT_PASSWORD="%s"\n'        "$root_password"                     >> $private_env_file
    printf 'LUKS_PASSWORD="%s"\n'        "$luks_password"                     >> $private_env_file
    printf 'INFOMANIAK_API_TOKEN="%s"\n' "$infomaniak_api_token"              >> $private_env_file
    printf 'WIFI_SSID="%s"\n'            "$wifi_ssid"                         >> $private_env_file
    printf 'WIFI_PASSPHRASE="%s"\n'      "$wifi_passphrase"                   >> $private_env_file
    printf 'KUBEADM_TOKEN="%s"\n'        "$kubeadm_token"                     >> $private_env_file
    printf 'KUBEADM_CERT_KEY="%s"\n'     "$kubeadm_cert_key"                  >> $private_env_file

    wg_privkey=$( wg genkey )
    wg_pubkey=$( printf '%s' $wg_privkey | wg pubkey )
    printf 'WG_PRIVKEY="%s"\n'           "$wg_privkey"                        >> $private_env_file
    printf 'WG_PRESHARED_KEY="%s"\n'     "$wg_presharedkey"                   >> $private_env_file
    printf 'WG_PUBKEY="%s"\n'            "$wg_pubkey"                         >> $public_env_file
done
