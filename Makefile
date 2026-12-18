MODULE      := btype
MODULE_VERS := 0.1.8
MODULES := $(wildcard \
	README.rst \
	setup.cfg \
	setup.py \
	btype/*.py \
	)
PYTHON := python3

FLAKE_MODULES := btype tests
LINT_MODULES  := btype tests
WHEEL_PATH    := dist/$(MODULE)-$(MODULE_VERS)-py3-none-any.whl
TGZ_PATH      := dist/$(MODULE)-$(MODULE_VERS).tar.gz

.PHONY: all
all: test packages

.PHONY: clean
clean:
	rm -rf dist $(MODULE).egg-info build
	find . -name "*.pyc" | xargs rm 2>/dev/null || true
	find . -name __pycache__ | xargs rm -r 2>/dev/null || true

.PHONY: test
test: check flake8 lint unittest

# Leftover conflict markers and whitespace errors (trailing spaces, a
# space before a tab, blank lines at the end) in every tracked file,
# committed or not: the diff against the empty tree covers them all.
.PHONY: check
check:
	git diff --check $$(git hash-object -t tree /dev/null)

.PHONY: flake8
flake8:
	$(PYTHON) -m flake8 $(FLAKE_MODULES)

.PHONY: lint
lint:
	$(PYTHON) -m pylint -j2 $(LINT_MODULES)

.PHONY: unittest
unittest:
	$(PYTHON) -m unittest discover -s tests -t .

.PHONY: install
install: $(WHEEL_PATH) | uninstall
	$(PYTHON) -m pip install $(WHEEL_PATH)

.PHONY: uninstall
uninstall:
	$(PYTHON) -m pip uninstall -y $(MODULE)

.PHONY: packages
packages: $(WHEEL_PATH)

.PHONY: publish
publish: all
	$(PYTHON) -m twine upload $(WHEEL_PATH) $(TGZ_PATH)

$(WHEEL_PATH) $(TGZ_PATH): $(MODULES) Makefile
	$(PYTHON) -m build
	$(PYTHON) -m twine check $@
