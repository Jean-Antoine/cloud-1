# cloud-1
## Deploy infra
```
cd infra
terraform apply
```
This creates two machines: `cloud-1.jeada-si.fr` and the test machine `cloud-1-test.jeada-si.fr`.

Replace both machines with fresh ones (DNS records are updated, allow ~5 min for propagation):
```
terraform apply -replace=aws_instance.main -replace='aws_instance.test[0]'
ssh-keygen -R cloud-1.jeada-si.fr
ssh-keygen -R cloud-1-test.jeada-si.fr
```
Replace only the test machine:
```
terraform apply -replace='aws_instance.test[0]'
ssh-keygen -R cloud-1-test.jeada-si.fr
```
Remove the test machine:
```
terraform apply -var enable_test_instance=false
```
## Configure secrets
`srcs/.env` is encrypted with Ansible Vault. To use your own, write `srcs/.env` with these keys and encrypt it:
```
CERTBOT_EMAIL=
CERTBOT_STAGING=
DB_ROOT_PWD=
DB_WP_NAME=
DB_WP_USER=
DB_WP_PWD=
WP_ADMIN_NAME=
WP_ADMIN_PWD=
WP_ADMIN_MAIL=
WP_USER_NAME=
WP_USER_PWD=
WP_USER_ROLE=
WP_USER_MAIL=
```
```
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
Then run from the repository root, so that `ansible.cfg` is used (host keys of new machines are accepted automatically, changed keys are still refused):
```
ansible-playbook -i ansible/inventory.ini ansible/playbook.yml --ask-vault-pass
```
Deploy a single service (`mariadb`, `redis`, `wordpress`, `phpmyadmin`, `nginx`):
```
ansible-playbook -i ansible/inventory.ini ansible/playbook.yml --ask-vault-pass --tags wordpress
```
