all: 
	mkdir -p /home/acrusoe/data/mariadb
	mkdir -p /home/acrusoe/data/wordpress
	docker compose -f ./srcs/docker-compose.yml build
	docker compose -f ./srcs/docker-compose.yml up -d

restart: down
	@docker compose -f ./srcs/docker-compose.yml up -d --build

down:
	@docker compose -f ./srcs/docker-compose.yml down

logs:
	docker logs wordpress
	docker logs mariadb
	docker logs nginx

clean:
	docker container stop nginx mariadb wordpress
	docker network rm inception

fclean: clean
	@sudo rm -rf /home/acrusoe/data/mariadb/*
	@sudo rm -rf /home/acrusoe/data/wordpress/*
	@docker system prune -af

re: fclean all

.Phony: all logs clean fclean