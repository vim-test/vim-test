//go:build integration && (amd64 || arm64) && !386
// +build integration
// +build amd64 arm64
// +build !386

package mypackage

import "testing"

func TestArchBuildTags(*testing.T) {}
