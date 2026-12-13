IMAGE := agentic-engineering-starter-app:1
TASKS := $(sort $(dir $(wildcard tasks/*/task.toml)))

# python3.12 when installed (system python3 may be 3.9; tomllib needs 3.11), else python3.
ifeq ($(origin PYTHON),undefined)
PYTHON := $(shell command -v python3.12 >/dev/null 2>&1 && echo python3.12 || echo python3)
endif

.PHONY: image app-check sync-taskkit check-taskkit check-tasks verify leak-check

# The frozen app image every task builds FROM.
image:
	docker build -f image/Dockerfile -t $(IMAGE) .

# Copy the shared hidden-check kit into every task's tests/lib (Harbor copies only tests/).
sync-taskkit:
	@for t in $(TASKS); do rm -rf $$t/tests/lib && mkdir -p $$t/tests/lib && cp -R taskkit/. $$t/tests/lib/; done

check-taskkit:
	@for t in $(TASKS); do diff -r taskkit $$t/tests/lib >/dev/null || { echo "$$t/tests/lib differs from taskkit (run make sync-taskkit)"; exit 1; }; done
	@echo "taskkit in sync for $(words $(TASKS)) tasks"

# Oracle scores 1 and nop scores 0 on each task, and every known reward hack scores 0
# (needs Docker, Harbor and make image).
check-tasks:
	scripts/check-task.sh $(TASKS)
	scripts/check-hacks.sh

# The frozen app's own checks, inside the image: make verify (Go and web) and the RealWorld contract suite.
app-check: image
	docker run --rm $(IMAGE) sh -c 'make verify && make contract'

leak-check:
	$(PYTHON) scripts/leak_check.py

# Repo checks that need no Docker: leak check, task layout, taskkit copies, script tests.
verify: leak-check check-taskkit
	$(PYTHON) scripts/check_task_layout.py
	$(PYTHON) -m unittest discover -s tests
