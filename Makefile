.DEFAULT_GOAL := serve

VENV := venv
MKDOCS := $(VENV)/bin/mkdocs
NODE_STAMP := node_modules/.package-lock.json
MARKDOWN := README.md "docs/**/*.md"

.PHONY: serve format lint spell
serve: $(MKDOCS)
	$(MKDOCS) serve

# Format Markdown and fix what markdownlint can fix
format: $(NODE_STAMP)
	npx prettier --write $(MARKDOWN)
	npx markdownlint-cli2 --fix $(MARKDOWN)

# Check formatting and lint rules without changing files
lint: $(NODE_STAMP)
	npx prettier --check $(MARKDOWN)
	npx markdownlint-cli2 $(MARKDOWN)

# Check Dutch spelling and grammar in docs/ with LanguageTool (ltex-ls-plus)
spell:
	python3 scripts/spell.py

# Create the venv and (re)install when requirements.txt changes
$(MKDOCS): requirements.txt
	test -d $(VENV) || python3 -m venv $(VENV)
	$(VENV)/bin/python -m pip install -r requirements.txt
	touch $@

$(NODE_STAMP): package.json package-lock.json
	npm ci
	touch $@
