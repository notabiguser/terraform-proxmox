# terraform-proxmox

Deploy Debian 13 virtual machines on Proxmox using Terraform and Cloud-Init.

## Requirements

- Terraform
- Proxmox VE with ZFS
- Proxmox CA certificate (`/etc/pve/pve-root-ca.pem` on the Proxmox host) trusted by the machine running Terraform

## Create the Terraform user and API token

Run these commands on the Proxmox host to create a dedicated user, grant it the required permissions and generate an API token for Terraform.

```bash
pveum user add terraform@pve
pveum role add Terraform -privs "Datastore.Allocate,Datastore.AllocateSpace,Datastore.AllocateTemplate,Datastore.Audit,SDN.Audit,SDN.Use,Sys.Audit,Sys.Modify,VM.Allocate,VM.Audit,VM.Config.CDROM,VM.Config.CPU,VM.Config.Cloudinit,VM.Config.Disk,VM.Config.HWType,VM.Config.Memory,VM.Config.Network,VM.Config.Options,VM.GuestAgent.Audit,VM.PowerMgmt"
pveum acl modify / --users terraform@pve --roles Terraform
pveum user token add terraform@pve provider --privsep 0
```

Save the token secret from the last command. You will need it in `terraform.tfvars`.

## Usage

```bash
cp terraform.tfvars.example terraform.tfvars
```

Set these values in `terraform.tfvars`:

- `proxmox_api_url` - Proxmox API endpoint, e.g. `https://pve.example.com:8006`
- `proxmox_api_token` - Use `terraform@pve!provider=TOKEN_SECRET`, replacing `TOKEN_SECRET` with the saved secret
- `ssh_public_key` - SSH public key for accessing the VMs

See [variables.tf](variables.tf) for optional settings and VM definitions.

```bash
terraform init
terraform plan
terraform apply
```

## Remote state (optional)

Terraform stores state locally by default. To use GitLab as a remote backend, create a private GitLab project and a personal access token with the `api` scope.

```bash
cp backend.tf.example backend.tf
```

Replace `PROJECT_ID` in `backend.tf` with your GitLab project ID.

Set the following environment variables:

- `TF_HTTP_USERNAME` - GitLab username
- `TF_HTTP_PASSWORD` - GitLab personal access token

To migrate existing local state to GitLab:

```bash
terraform init -migrate-state
```

See [GitLab-managed Terraform state](https://docs.gitlab.com/user/infrastructure/iac/terraform_state/) for more information.
