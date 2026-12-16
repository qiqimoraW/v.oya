.PHONY: db check dump restore-test explain stop config
db:
	@sh scripts/docker.sh db
check: db
	@sh scripts/docker.sh check
dump: db
	@sh scripts/docker.sh dump
restore-test:
	@sh scripts/docker.sh restore-test
explain: db
	@sh scripts/docker.sh explain
stop:
	@sh scripts/docker.sh stop
config:
	@sh scripts/docker.sh config
