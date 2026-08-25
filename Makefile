.PHONY: configure doctor lint test build verify package template-test

configure:
	@printf 'Run: scripts/configure.sh "App Name" com.example.app-name\n'

doctor:
	@scripts/doctor.sh

lint:
	@scripts/lint.sh

test:
	@scripts/test.sh

build:
	@scripts/build.sh

verify:
	@scripts/verify.sh

package:
	@scripts/package.sh

template-test:
	@scripts/test-template.sh
