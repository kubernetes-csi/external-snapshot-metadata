# Copyright 2024 The Kubernetes Authors.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

all: build

.PHONY: proto
# Build the Kubernetes SnapshotMetadata gRPC Service Go stubs.
proto:
	protoc -I=proto \
		--go_out=pkg/api --go_opt=paths=source_relative \
		--go-grpc_out=pkg/api --go-grpc_opt=paths=source_relative \
		proto/*.proto

.PHONY: crd
# Generate CRD manifest using controller-gen
crd:
	@ cd client && ./hack/update-crd.sh

.PHONY: codegen
# Generate clientset/informers/listers and deepcopy code
codegen:
	@ cd client && ./hack/update-generated-code.sh

.PHONY: lint
# Run golangci-lint
lint:
	golangci-lint run

# Include release-tools

CMDS=csi-snapshot-metadata

include release-tools/build.make

# Fail CI if gomock clients are stale (interface changed without go generate).
# "make update-mocks" regenerates the clients with the mockgen version pinned
# in go.mod; "make verify-mocks" regenerates and compares the output with the
# committed files, like release-tools' test-vendor target.

MOCK_FILES = pkg/csiclientmocks/client.mock.go pkg/k8sclientmocks/client.mock.go
MOCKGEN_VERSION = $(shell go list -m -f '{{.Version}}' go.uber.org/mock)

.PHONY: update-mocks
# Regenerate the gomock clients with the mockgen version pinned in go.mod.
update-mocks:
	mkdir -p bin
	GOFLAGS= GOBIN="$(CURDIR)/bin" go install go.uber.org/mock/mockgen@$(MOCKGEN_VERSION)
	PATH="$(CURDIR)/bin:$$PATH" go generate ./pkg/csiclientmocks ./pkg/k8sclientmocks

.PHONY: verify-mocks
verify-mocks: update-mocks
	@ echo; echo "### $@:"
	@ if [ -n "$$(git status --porcelain -- $(MOCK_FILES))" ]; then \
		echo "ERROR: generated mocks are out of date or uncommitted: run 'make update-mocks' and commit"; \
		git status --porcelain -- $(MOCK_FILES); git --no-pager diff -- $(MOCK_FILES); exit 1; \
	fi
	@ echo "Generated mock clients are current."

test: verify-mocks

.PHONY: examples
examples:
	mkdir -p bin
	for d in ./examples/* ; do if [[ -f $$d/main.go ]]; then (cd $$d && go build $(GOFLAGS_VENDOR) -a -ldflags '$(FULL_LDFLAGS)' -o "$(abspath ./bin)/" .); fi; done

# Eventually extend the test target to include lint.
# Currently the linter is not available in the CI infrastructure.
#test: lint
