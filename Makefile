# [DELIVERY-RELEASE-TOOLCHAIN] The published Osprey release pinned by scripts/osprey-toolchain.sh, installed into
# target/osprey with its runtime archives and @osprey packages; never an Osprey checkout.
OSPREY_COMPILER ?= $(CURDIR)/target/osprey/osprey
export OSPREY_COMPILER
# The Swift backend package; its build products stay in the root .build beside the Osprey archives.
SWIFTPM = --package-path src/swift --scratch-path .build

.PHONY: _build _toolchain run _check _python-check _dedup-check _toolchain-check _bounded-read-check _http-stream-check _callback-coverage-check _vendor-source-check _nvd-source-check _nvd-accuracy-check _native-dispatch-check _native-owned-dispatch-check _native-interaction-check _models _hunt test _test-ios _ios _ios-publish _coverage _native-coverage _native-coverage-ios _website ci _logs _simulator-check _native-coverage-gate-check _analyzer-gate-check
# Public targets: `run`, `test` and `ci`; every `_` target is an internal step.
# Builds the Mac app and opens a new instance of it.
run: _build
	open -n .build/Vigil.app

_build: _toolchain
	scripts/build.sh

# Downloads the pinned release once; later runs only re-verify its archive and tree digests.
_toolchain:
	scripts/osprey-toolchain.sh

# The analyzer over the application, its tests and the hunt entry, the release toolchain's integrity check and the
# typeDiagram model's drift check.
_check:
	python3 scripts/osprey-check.py "$(OSPREY_COMPILER)" src/osprey src/osprey/tests src/osprey/hunt
	scripts/osprey-toolchain.sh --verify-only
	python3 scripts/models.py check

# [DELIVERY-ANALYSIS-WARNINGS] Preserve all analyzer entries and refuse warning-only success.
_analyzer-gate-check:
	python3 scripts/analyzer-gate-check.py

# [DELIVERY-ANALYSIS-PYTHON] Pinned offline types; no demotions or suppressions.
_python-check:
	ruff check scripts
	cd scripts && basilisk check . && basilisk analyze .

# [DELIVERY-TOOLS-SHARED] Whole-tree supported-language scan, zero clone threshold.
_dedup-check:
	deslop . --notext --nohtml --no-color --fail-over 0

# Symbolic bug hunting over the dispatcher ([SECURITY-VERIFICATION]): `src/osprey/hunt` starts Vigil and dispatches
# symbolic standard input as events. Needs a compiler that ships `osprey hunt` (Osprey plan 0034) and KLEE.
_hunt:
	"$(OSPREY_COMPILER)" hunt src/osprey/hunt

# [DELIVERY-RELEASE-TOOLCHAIN] Installed CLI runtimes and all supported Apple archives.
_toolchain-check:
	python3 scripts/toolchain-check.py

# [SECURITY-PACKAGES-SOURCES-VENDOR] Live public-source contract; no installed metadata sent.
_vendor-source-check:
	python3 scripts/vendor-source-check.py

# [SECURITY-PACKAGES-SOURCES-NVD] Static public product; production Osprey assertions.
_nvd-source-check:
	python3 scripts/nvd-source-check.py

# [SECURITY-APPS-VULNERABILITIES-NVD-ACCURACY] Actual parser; no network or installed data.
_nvd-accuracy-check:
	python3 scripts/nvd-accuracy-check.py

# Generates Osprey models from typeDiagram and renders the diagram ([SECURITY-EVIDENCE]).
_models:
	python3 scripts/model-generate.py
	typediagram docs/models.td > docs/models.svg

# Builds the app, then runs the Osprey workflow suite, the Swift backend tests and the native host checks.
test: _build _native-dispatch-check _native-owned-dispatch-check
	"$(OSPREY_COMPILER)" test src/osprey/tests
	swift test $(SWIFTPM)
	$(MAKE) _native-interaction-check

# [UI-HOST] Actual external input, all unit cases and immutable issued-event assertions.
_native-interaction-check:
	python3 scripts/native-ui-host-check.py
	python3 scripts/native-ui-project.py --expect 75

# [UI-EFFECTS-NATIVE-DISPATCH] Actual app exports with synthetic Osprey-owned assertions.
_native-dispatch-check: _build
	python3 scripts/native-dispatch-check.py

# [UI-BOUNDARY-IMPORTED-SLICES] Real Swift Library and the same Osprey assertions.
_native-owned-dispatch-check: _build
	python3 scripts/native-owned-dispatch-check.py

# The iPhone app linked and assembled, unsigned; no device run is claimed.
_ios:
	scripts/ios.sh

# A development-signed IPA served on this Mac for an iPhone to install over the air ([PLATFORM-IOS-INSTALL]).
_ios-publish:
	scripts/ios.sh sign
	scripts/ota/publish.sh

# The Swift backend tests on an iPhone simulator ([UI-TESTING]); a simulator is booted when none is.
_test-ios: _simulator-check
	scripts/ios-tests.sh

# [UI-HOST-SIMULATOR-MEMORY] Isolated runner permutations preserve shared runtimes.
_simulator-check:
	python3 scripts/simulator-check.py

# [UI-TESTING] Coverage must be measured, never inferred from passing cases.
_coverage:
	mkdir -p .build
	"$(OSPREY_COMPILER)" test src/osprey/tests --coverage --coverage-json .build/coverage.json
	python3 scripts/coverage-check.py .build/coverage.json

# Generic native bindings are part of the product's coverage contract too.
_native-coverage:
	swift test $(SWIFTPM) --enable-code-coverage
	python3 scripts/coverage-check.py --native "$$(swift test $(SWIFTPM) --show-codecov-path)"

# Measure the same backend on the simulator, including iOS-only document APIs.
_native-coverage-ios: _simulator-check
	VIGIL_COVERAGE=1 scripts/ios-tests.sh
	python3 scripts/coverage-check.py --native .build/ios-tests-coverage/coverage.json

# [UI-TESTING-NATIVE-COVERAGE] Missing or incomplete counters must fail the real Make gate.
_native-coverage-gate-check:
	python3 scripts/native-coverage-gate-check.py

# [WEBSITE-GUIDANCE] Validate every generated page and documentation target.
_website:
	npm --prefix website run check

# [UI-EFFECTS-BOUNDED-READ] Force real file growth after stat, before reading.
_bounded-read-check:
	python3 scripts/bounded-read-check.py

# [UI-EFFECTS-HTTP-BOUNDS] Real loopback TLS, open streams and total deadlines.
_http-stream-check:
	python3 scripts/http-stream-check.py

# [UI-TESTING-CALLBACK-COVERAGE] Keep the executed-mapper counter defect visible.
_callback-coverage-check:
	python3 scripts/callback-coverage-check.py

# Every release gate: analysis, duplication, coverage, website, iPhone build and simulator tests.
ci: _toolchain _dedup-check _python-check _analyzer-gate-check _native-coverage-gate-check _nvd-accuracy-check _http-stream-check _check _toolchain-check _bounded-read-check test _coverage _callback-coverage-check _native-coverage _native-coverage-ios _website _ios _test-ios

# Streams the running app's unified log: regions, events and layout, debug level included ([UI-DIAGNOSTICS]).
_logs:
	/usr/bin/log stream --style compact --level debug --predicate 'subsystem == "local.vigil.security"'
