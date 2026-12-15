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
```
ansible-playbook -i ansible/inventory.ini ansible/playbook.yml --ask-vault-pass
```
Deploy a single service (`mariadb`, `redis`, `wordpress`, `phpmyadmin`, `nginx`):
```
ansible-playbook -i ansible/inventory.ini ansible/playbook.yml --ask-vault-pass --tags wordpress
```
