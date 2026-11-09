/*
Copyright 2024 The Kubernetes Authors.

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

    http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
*/

package k8sclientmocks

// To regenerate the mock client (mockgen version must match go.uber.org/mock in go.mod):
// 1. Install mockgen:
//    go install go.uber.org/mock/mockgen@$(go list -m -f '{{.Version}}' go.uber.org/mock)
// 2. Add it to the path:
//    PATH="$PATH:$(go env GOPATH)/bin"
// 3. Run
//    go generate github.com/kubernetes-csi/external-snapshot-metadata/pkg/k8sclientmocks
// 4. Check in the generated files.
// Or run: make update-mocks

//go:generate mockgen -package=k8sclientmocks -destination=client.mock.go github.com/kubernetes-csi/external-snapshot-metadata/pkg/api SnapshotMetadataClient,SnapshotMetadata_GetMetadataAllocatedClient,SnapshotMetadata_GetMetadataDeltaClient
