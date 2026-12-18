//go:build integration && (unix||!windows)
// +build integration
// +build unix !windows

package mypackage

import "testing"

func TestMixedBuildTags(*testing.T) {
	// assertions
}
