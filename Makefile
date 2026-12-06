PLATFORM_IOS = iOS Simulator,name=iPad mini (A20 Pro)
IOS_SIM = 4DF1AA75-A2F8-4E1A-AF15-154F8671CBBC
PLATFORM_MACOS = macOS
SCHEME = Knob-Package
XCCOV = xcrun xccov view --report --only-targets
COV = coverage
CTD = -collect-test-diagnostics never
WORKSPACE = $(PWD)/.workspace
BUILD_FLAGS = -skipMacroValidation \
	      -skipPackagePluginValidation \
	      -enableCodeCoverage YES \
	      -collect-test-diagnostics never \
	      -scheme $(SCHEME) \
	      -clonedSourcePackagesDirPath "$(WORKSPACE)"

ifeq ($(GITHUB_ENV),)
XCB = | xcbeautify --renderer github-actions
endif

default: report

report: percentage-iOS percentage-macOS
	@if [[ -n "$$GITHUB_ENV" ]]; then \
          echo "PERCENTAGE=$$(< percentage_macOS.txt)" >> $$GITHUB_ENV; \
	fi

percentage-iOS: coverage-iOS
	awk '/ Knob-iOS / { print $$4 }' $(COV)/coverage_iOS.txt > $(COV)/percentage_iOS.txt
	echo "iOS Coverage Pct:"
	cat $(COV)/percentage_iOS.txt

percentage-macOS: coverage-macOS
	awk '/ Knob-macOS / { print $$4 }' $(COV)/coverage_macOS.txt > $(COV)/percentage_macOS.txt
	echo "macOS Coverage Pct:"
	cat $(COV)/percentage_macOS.txt

coverage-iOS: test-iOS
	-mkdir $(COV)
	$(XCCOV) $(PWD)/.DerivedData-iOS/Logs/Test/*.xcresult > $(COV)/coverage_iOS.txt
	echo "iOS Coverage:"
	cat $(COV)/coverage_iOS.txt

coverage-macOS: test-macOS
	-mkdir $(COV)
	$(XCCOV) $(PWD)/.DerivedData-macOS/Logs/Test/*.xcresult > $(COV)/coverage_macOS.txt
	echo "macOS Coverage:"
	cat $(COV)/coverage_macOS.txt

test-iOS:
	rm -rf "$(PWD)/.DerivedData-iOS"
	set -o pipefail && xcodebuild test \
		$(BUILD_FLAGS) \
		-derivedDataPath "$(PWD)/.DerivedData-iOS" \
		-destination platform="$(PLATFORM_IOS)" \
		$(XCB)

test-macOS:
	rm -rf "$(PWD)/.DerivedData-macOS"
	set -o pipefail && xcodebuild test \
		$(BUILD_FLAGS) \
		-derivedDataPath "$(PWD)/.DerivedData-macOS" \
		-destination platform="$(PLATFORM_MACOS)" \
		$(XCB)

.PHONY: report test-iOS test-macOS coverage-iOS coverage-macOS percentage-iOS percentage-macOS

clean:
	-rm -rf $(PWD)/.DerivedData-macOS $(PWD)/.DerivedData-iOS coverage
