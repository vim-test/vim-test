//go:build integration && (amd64 || arm64) && !386 && (amd64.v2 || arm64.v8.0) && !arm64.v9.1 && custom.test
// +build integration
// +build amd64 arm64
// +build !386
// +build amd64.v2 arm64.v8.0
// +build !arm64.v9.1
// +build custom.test

package mypackage

import "testing"

func TestArchBuildTags(*testing.T) {}
