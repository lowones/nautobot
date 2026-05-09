# nautobot

Production-style Nautobot 3.1 deployment on the homelab. Network source of truth for the netlab project and downstream automation.

## Architecture

- VM: `nautobot` (VMID 252, 192.168.0.252), provisioned via Terraform from cloud-init template 9000 on `grid`. 2 vCPU, 4GB RAM, 32GB disk.
- App stack: Docker Compose (Postgres 16, Redis 7, Nautobot 3.1, Celery worker, Celery beat) deployed via Ansible.
- Secrets: ansible-vault, password file at `~/.vault_pass` (gitignored).

## Layout

    terraform/                # VM provisioning (Proxmox bpg provider)
    ansible/
      ansible.cfg
      inventory.ini
      playbook.yml
      group_vars/all/
        main.yml              # non-secret config
        vault.yml             # ansible-vault encrypted secrets
      templates/
        docker-compose.yml.j2
        nautobot.env.j2

## Operations

Provision/rebuild VM:

    cd terraform && terraform apply -auto-approve

Deploy/update app:

    cd ansible && ansible-playbook playbook.yml

View / edit secrets:

    ansible-vault view ansible/group_vars/all/vault.yml
    ansible-vault edit ansible/group_vars/all/vault.yml

## Access

- Web UI: http://192.168.0.252:8080
- Default user: `admin` (password in `vault.yml`)
- API token: stored in `vault.yml` under `vault_nautobot_api_token`

## Future

- Python tooling against REST and GraphQL APIs to populate inventory, device models, and configurations from CMDB exports plus live discovery
- Integration with the netlab project: render containerlab topologies and FRR configs from Nautobot data

