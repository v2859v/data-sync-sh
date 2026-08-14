.PHONY: test lint verify

test:
	bash tests/run-tests.sh

lint:
	bash -n bin/data-sync
	bash -n lib/verify.sh
	bash -n tests/run-tests.sh
	shellcheck -S error bin/data-sync lib/verify.sh tests/run-tests.sh

verify:
	bin/data-sync --verify-only
