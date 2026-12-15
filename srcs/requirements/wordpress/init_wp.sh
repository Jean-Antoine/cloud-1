#!/bin/bash
until mysql --host=mariadb \
				--user=${DB_WP_USER} \
				--password=${DB_WP_PWD} \
				-e "USE \`${DB_WP_NAME}\`;" ;
do
	echo "Waiting for MariaDB"
	sleep 1
done

#cf https://make.wordpress.org/cli/handbook/how-to/how-to-install/
chmod -R 755 /var/www/wordpress/
cd /var/www/wordpress

if [ ! -f wp-load.php ]; then
	wp core download --allow-root
fi

if [ ! -f wp-config.php ]; then
	wp config create	--dbname=${DB_WP_NAME} \
						--dbuser=${DB_WP_USER} \
						--dbpass=${DB_WP_PWD} \
						--dbhost=mariadb:3306 \
						--allow-root
	wp config set WP_REDIS_HOST redis --allow-root
	wp config set WP_REDIS_PORT 6379 --allow-root
fi

if ! wp core is-installed --allow-root; then
	wp core install	--url=${DOMAIN_NAME} \
					--title="CLOUD-1" \
					--admin_user=${WP_ADMIN_NAME} \
					--admin_password=${WP_ADMIN_PWD} \
					--admin_email=${WP_ADMIN_MAIL} \
					--allow-root
	wp user create	${WP_USER_NAME} \
					${WP_USER_MAIL} \
					--role=${WP_USER_ROLE} \
					--user_pass=${WP_USER_PWD} \
					--allow-root
	wp plugin install redis-cache --allow-root
	wp plugin activate redis-cache --allow-root
	wp redis enable --allow-root
	wp plugin install smtp-mailer --allow-root
	wp plugin activate smtp-mailer --allow-root
	wp plugin install contact-form-7 --allow-root
	wp plugin activate contact-form-7 --allow-root
fi

chown -R www-data:www-data /var/www/wordpress/

mkdir -p /run/php
exec /usr/sbin/php-fpm8.2 -F
