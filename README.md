# cloud-1
## Deploy infra
```
cd infra
terraform apply
```
## Configure secrets
`srcs/.env` is encrypted with Ansible Vault. To use your own, start from the example and encrypt it:
```
cp srcs/.env.example srcs/.env
ansible-vault encrypt srcs/.env
```
Set `CERTBOT_STAGING=1` to get an untrusted test certificate and avoid Let's Encrypt rate limits.

View or edit it:
```
ansible-vault view srcs/.env
ansible-vault edit srcs/.env
```
## Deploy Website Infra on EC2
Each server in `ansible/inventory.ini` is served under its host name. For a host given by IP, set the domain with `domain_name`:
```
[webservers]
cloud-1.jeada-si.fr ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/cloud-1-ssh-key.pem
1.2.3.4 ansible_user=ubuntu domain_name=test.duckdns.org
```
Then run:
```
ansible-playbook -i ansible/inventory.ini ansible/playbook.yml --ask-vault-pass
```
Deploy a single service (`mariadb`, `redis`, `wordpress`, `phpmyadmin`, `nginx`):
```
ansible-playbook -i ansible/inventory.ini ansible/playbook.yml --ask-vault-pass --tags wordpress
```
