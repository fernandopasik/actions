verify: format-check lint hooks

venv:
	@python3 -m venv .venv
	@echo 'run `. .venv/bin/activate` to develop'

install:
ifeq ($(CI)$(VIRTUAL_ENV),)
	$(error no virtual environment is active: run `make venv` and `. .venv/bin/activate` first)
endif
	pip install -r requirements-dev.txt
	pre-commit install

format:
	yamlfmt .
	mdformat .

format-check:
	yamlfmt -lint .
	mdformat --check .

hooks:
	pre-commit run --all-files --show-diff-on-failure

lint:
	actionlint
	zizmor --min-severity=low --offline --persona=pedantic .
	yamllint .
	pymarkdownlnt scan -r --respect-gitignore .
	find . -type d \( -name '.venv' -o -name 'node_modules' \) -prune -o -name '*.sh' -exec shellcheck {} +

test-clean:
	find test -type d \( -name '.venv' -o -name 'node_modules' \) -prune -exec rm -rf {} +

update:
	cd test/setup-node/npm && rm -rf package-lock.json && npm i && npm up
	cd test/setup-node/pnpm && rm -rf pnpm-lock.yaml && pnpm approve-builds --all && pnpm i && pnpm up
	cd test/setup-node/yarn1 && rm -rf yarn.lock && yarn && yarn upgrade
	cd test/setup-node/yarn && rm -rf yarn.lock && yarn && yarn up -R
	deactivate || true
	cd test/setup-python/pip && pip-upgrade requirements.txt requirements-dev.txt --non-interactive
	cd test/setup-python/pipenv && pip-upgrade Pipfile --non-interactive && pipenv update
	cd test/setup-python/poetry && pip-upgrade pyproject.toml --non-interactive && poetry update -n
	cd test/setup-ansible && pip-upgrade requirements-dev.txt --non-interactive
